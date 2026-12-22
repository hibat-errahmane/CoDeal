'use strict';

const crypto = require('node:crypto');
const { FieldValue, Timestamp } = require('firebase-admin/firestore');
const { buildMessage, normalizeLocale } = require('./messages');

// Must match the channel created in android/app/src/main/kotlin/.../MainActivity.kt
// and named in AndroidManifest.xml (default_notification_channel_id).
const ANDROID_CHANNEL_ID = 'co_deal_default';

// A claim older than this is treated as abandoned (for example the server
// restarted halfway) and may be taken again. A normal attempt takes a few
// seconds at most.
const STALE_CLAIM_MS = 2 * 60 * 1000;

// FCM error codes meaning "this token will never work again".
const DEAD_TOKEN_CODES = [
  'registration-token-not-registered',
  'invalid-registration-token',
  'installation-id-not-registered',
];

// FCM error codes worth retrying later.
const TRANSIENT_CODES = [
  'server-unavailable',
  'internal-error',
  'unknown-error',
  'message-rate-exceeded',
  'device-message-rate-exceeded',
  'quota-exceeded',
];

const codeOf = (error) => String(error?.code ?? '').replace(/^messaging\//, '');
const isDeadToken = (error) => DEAD_TOKEN_CODES.includes(codeOf(error));
const isTransient = (error) => TRANSIENT_CODES.includes(codeOf(error));

function receiptId(item) {
  return item.admin === true
    ? `admin__${item.notificationId}`
    : `${item.recipientId}__${item.notificationId}`;
}

/**
 * Short, one-way id for a token. Receipts store this instead of the token
 * itself, so a receipt never exposes a device token.
 */
function tokenKey(token) {
  return crypto.createHash('sha256').update(token).digest('hex').slice(0, 24);
}

/**
 * Claims the right to push one record.
 *
 * A receipt remembers, per device, what is already finished:
 *   delivered  FCM accepted the message for that token
 *   failed     the token failed permanently (never retried)
 * A later attempt only sends to devices that are in neither list, so a
 * partial failure is retried without resending to devices that already got
 * it.
 *
 * Returns {state: 'claimed', claimId, done: Set} or {state: 'duplicate'} or
 * {state: 'busy'}.
 */
async function claim(db, id, callerUid, nowMs) {
  const ref = db.collection('push_receipts').doc(id);
  const claimId = crypto.randomUUID();
  return db.runTransaction(async (tx) => {
    const snap = await tx.get(ref);
    const data = snap.exists ? snap.data() : {};
    if (data.status === 'sent') return { state: 'duplicate' };
    const claimedAt = data.claimedAt?.toMillis?.() ?? 0;
    if (data.status === 'sending' && nowMs - claimedAt < STALE_CLAIM_MS) {
      return { state: 'busy' };
    }
    // New record, a released partial attempt, or an abandoned claim (the
    // server stopped mid-way): take it over and keep what was recorded.
    tx.set(
      ref,
      {
        status: 'sending',
        claimId,
        claimedAt: Timestamp.fromMillis(nowMs),
        callerUid,
        attempts: FieldValue.increment(1),
      },
      { merge: true },
    );
    const done = new Set([
      ...(Array.isArray(data.delivered) ? data.delivered : []),
      ...(Array.isArray(data.failed) ? data.failed : []),
    ]);
    return { state: 'claimed', claimId, done };
  });
}

/**
 * Saves the outcome for some devices right after FCM answered, only if this
 * request still holds the claim. Returns false if the claim was lost.
 */
async function recordProgress(db, id, claimId, delivered, failed) {
  if (delivered.length === 0 && failed.length === 0) return true;
  const ref = db.collection('push_receipts').doc(id);
  return db.runTransaction(async (tx) => {
    const snap = await tx.get(ref);
    if (!snap.exists || snap.get('claimId') !== claimId) return false;
    const update = {};
    if (delivered.length > 0) update.delivered = FieldValue.arrayUnion(...delivered);
    if (failed.length > 0) update.failed = FieldValue.arrayUnion(...failed);
    tx.update(ref, update);
    return true;
  });
}

/** Ends this attempt: 'sent' (final) or 'partial' (released for a retry). */
async function finish(db, id, claimId, fields) {
  const ref = db.collection('push_receipts').doc(id);
  return db.runTransaction(async (tx) => {
    const snap = await tx.get(ref);
    if (!snap.exists || snap.get('claimId') !== claimId) return false;
    tx.update(ref, { ...fields, claimId: FieldValue.delete(), claimedAt: FieldValue.delete() });
    return true;
  });
}

/** Reads the tokens and language of one user. */
async function loadDevice(db, uid) {
  const snap = await db.collection('users').doc(uid).get();
  if (!snap.exists) return { uid, tokens: [], locale: 'en' };
  const raw = snap.get('fcmTokens');
  const tokens = Array.isArray(raw)
    ? [...new Set(raw.filter((t) => typeof t === 'string' && t.length > 0))]
    : [];
  return { uid, tokens, locale: normalizeLocale(snap.get('pushLocale')) };
}

async function loadAdmins(db, excludeUid) {
  const snap = await db.collection('users').where('role', '==', 'admin').get();
  return Promise.all(
    snap.docs
      .filter((doc) => doc.id !== excludeUid)
      .map((doc) => loadDevice(db, doc.id)),
  );
}

function buildFcmMessage({ device, item, record, type, tokens = device.tokens }) {
  const { title, body } = buildMessage(type, record.subject, device.locale);
  // Same keys as AppNotification.toPayload(), so a tap opens the right
  // screen through the app's existing code.
  const data = {
    id: item.notificationId,
    type,
    admin: item.admin === true ? '1' : '0',
  };
  if (typeof record.groupId === 'string') data.groupId = record.groupId;
  if (typeof record.promotionId === 'string') data.promotionId = record.promotionId;

  return {
    tokens: tokens.slice(0, 500),
    notification: { title, body },
    data,
    android: {
      priority: 'high',
      notification: {
        channelId: ANDROID_CHANNEL_ID,
        // Same tag = if this record ever reaches a phone twice (see
        // "Delivery guarantee" in README.md), Android replaces the first
        // notification instead of showing a second one.
        tag: item.notificationId.slice(0, 200),
      },
    },
    apns: {
      // Same purpose as the Android tag (max 64 bytes, hence the hash).
      headers: { 'apns-collapse-id': tokenKey(item.notificationId) },
      payload: { aps: { sound: 'default' } },
    },
  };
}

/**
 * Sends one validated record to every device of its recipient(s).
 *
 * Delivery guarantee: at least once per device, never knowingly twice.
 * The outcome of every FCM answer is saved immediately (`delivered` /
 * `failed`). The only gap is a crash in the moment between FCM accepting a
 * message and that save; the claim then expires after STALE_CLAIM_MS and the
 * next attempt resends to those devices. The Android tag and APNs collapse
 * id make the phone replace the first copy, so the user still sees one
 * notification. This is not exactly-once delivery.
 *
 * @returns {Promise<{status: string, reason?: string, sent?: number, failed?: number, removedTokens?: number}>}
 */
async function pushRecord({ db, sendMulticast, logger, callerUid, item, record, type, nowMs }) {
  const id = receiptId(item);
  const claimed = await claim(db, id, callerUid, nowMs);
  if (claimed.state === 'duplicate') return { status: 'duplicate' };
  if (claimed.state === 'busy') return { status: 'retry', reason: 'in_progress' };
  const { claimId, done } = claimed;

  let sent = 0;
  let failed = 0;
  let waiting = 0; // devices that failed temporarily and will be retried
  let removedTokens = 0;

  try {
    const devices = item.admin === true
      ? await loadAdmins(db, callerUid)
      : [await loadDevice(db, item.recipientId)];

    for (const device of devices) {
      // Skip devices that already got this record or failed for good.
      const tokens = device.tokens.filter((token) => !done.has(tokenKey(token)));
      if (tokens.length === 0) continue;

      const message = buildFcmMessage({ device, item, record, type, tokens });
      const response = await sendMulticast(message);

      const delivered = [];
      const permanent = [];
      const dead = [];
      response.responses.forEach((result, index) => {
        const token = message.tokens[index];
        if (result.success) {
          sent += 1;
          delivered.push(tokenKey(token));
        } else if (isTransient(result.error)) {
          waiting += 1;
        } else {
          failed += 1;
          permanent.push(tokenKey(token));
          if (isDeadToken(result.error)) dead.push(token);
          else logger.warn(`[push] ${id}: ${codeOf(result.error)}`);
        }
      });

      // Save right away, so a crash later in this request cannot cause
      // these devices to be sent to again.
      const stillOurs = await recordProgress(db, id, claimId, delivered, permanent);

      if (dead.length > 0) {
        removedTokens += dead.length;
        await db
          .collection('users')
          .doc(device.uid)
          .update({ fcmTokens: FieldValue.arrayRemove(...dead) })
          .catch((error) => logger.warn(`[push] token clean-up failed: ${error.message}`));
      }

      if (!stillOurs) {
        // Another request took over after our claim expired. Stop here and
        // let the app ask again; the receipt decides what is left.
        return { status: 'retry', reason: 'claim_lost', sent, failed };
      }
    }

    if (waiting > 0) {
      // Some devices failed temporarily: release the claim so the app's
      // retry sends to those devices only.
      await finish(db, id, claimId, { status: 'partial' });
      return { status: 'retry', reason: 'partial', sent, failed, waiting, removedTokens };
    }

    await finish(db, id, claimId, {
      status: 'sent',
      sentAt: Timestamp.fromMillis(nowMs),
      type,
    });
    return { status: 'sent', sent, failed, removedTokens };
  } catch (error) {
    // Keep what was recorded and release the claim for a retry.
    await finish(db, id, claimId, { status: 'partial' }).catch(() => {});
    throw error;
  }
}

module.exports = {
  pushRecord,
  tokenKey,
  STALE_CLAIM_MS,
  buildFcmMessage,
  receiptId,
  ANDROID_CHANNEL_ID,
  isDeadToken,
  isTransient,
};
