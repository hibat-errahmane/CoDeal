'use strict';

// Checks that a push request points at a real notification record that
// the caller created, for a recipient who really belongs to the event.
//
// The record itself could only be created if firestore.rules accepted it
// (the rules check the event, the sender and the recipient). This module
// re-checks the important parts with the Admin SDK, so the backend never
// relies on anything the app claims.

const GROUP_TYPES = new Set([
  'groupCreated',
  'memberJoined',
  'targetReached',
  'sellerConfirmed',
  'sellerRejected',
  'orderConfirmed',
  'preparing',
  'delivered',
  'completed',
  'groupCancelled',
  'groupExpired',
]);
// Group events that only the promotion's seller can cause (firestore.rules:
// `me == p.sellerId`). A promotion's seller never changes, so this check is
// still true when the push is retried later.
const SELLER_TYPES = new Set([
  'sellerConfirmed',
  'sellerRejected',
  'orderConfirmed',
  'preparing',
  'delivered',
  'completed',
]);
const PROMOTION_TYPES = new Set(['promotionHidden', 'promotionRestored']);
const ACCOUNT_TYPES = new Set(['accountSuspended', 'accountReactivated']);
const ADMIN_TYPES = new Set(['verificationSubmitted']);

const ID_PATTERN = /^[A-Za-z0-9_\-.:]{1,400}$/;

/** Outcome helpers. `retry` means "try again later", the others are final. */
const ok = (extra) => ({ ok: true, ...extra });
const reject = (reason) => ({ ok: false, status: 'rejected', reason });
const retry = (reason) => ({ ok: false, status: 'retry', reason });

function isValidId(value) {
  return typeof value === 'string' && ID_PATTERN.test(value);
}

/** Validates the shape of one request item. Returns null if it is fine. */
function checkItemShape(item) {
  if (!item || typeof item !== 'object') return 'bad_item';
  if (!isValidId(item.notificationId)) return 'bad_notification_id';
  if (item.admin === true) return null;
  if (!isValidId(item.recipientId)) return 'bad_recipient_id';
  return null;
}

function toMillis(value) {
  if (value && typeof value.toMillis === 'function') return value.toMillis();
  return null;
}

async function roleOf(db, uid) {
  const snap = await db.collection('users').doc(uid).get();
  return snap.exists ? snap.get('role') : undefined;
}

async function isAdmin(db, uid) {
  return (await roleOf(db, uid)) === 'admin';
}

/**
 * @param {object} params
 * @param {FirebaseFirestore.Firestore} params.db
 * @param {string} params.callerUid   uid from the verified ID token
 * @param {object} params.item        {recipientId, notificationId} or {admin: true, notificationId}
 * @param {number} params.nowMs
 * @param {number} params.maxAgeMs    how old a record may be and still be pushed
 */
async function validateItem({ db, callerUid, item, nowMs, maxAgeMs }) {
  const shapeError = checkItemShape(item);
  if (shapeError) return reject(shapeError);

  const isAdminRecord = item.admin === true;
  const ref = isAdminRecord
    ? db.collection('admin_notifications').doc(item.notificationId)
    : db
        .collection('users')
        .doc(item.recipientId)
        .collection('notifications')
        .doc(item.notificationId);

  const snap = await ref.get();
  // The sender's Firestore write may still be waiting to sync (for example
  // it was offline). The app keeps the request and asks again later.
  if (!snap.exists) return retry('not_found');
  const record = snap.data();

  if (record.actorId !== callerUid) return reject('not_actor');

  const createdAt = toMillis(record.createdAt);
  if (createdAt == null) return reject('no_created_at');
  if (createdAt > nowMs + 5 * 60 * 1000) return reject('created_in_future');
  if (nowMs - createdAt > maxAgeMs) return reject('too_old');

  const type = record.type;

  if (isAdminRecord) {
    if (!ADMIN_TYPES.has(type)) return reject('bad_type');
    // Only sellers can submit verification (firestore.rules: isSeller()).
    // A user's role never changes, so this stays true on a later retry.
    if ((await roleOf(db, callerUid)) !== 'seller') return reject('caller_not_seller');
    return ok({ record, type, admin: true });
  }

  const recipientId = item.recipientId;
  // Only "group expired" may be addressed to the sender as well (the app
  // keeps the actor for that event).
  if (recipientId === callerUid && type !== 'groupExpired') {
    return reject('self_notification');
  }

  if (GROUP_TYPES.has(type)) {
    if (!isValidId(record.groupId)) return reject('no_group');
    const groupSnap = await db.collection('groups').doc(record.groupId).get();
    if (!groupSnap.exists) return reject('group_missing');
    const group = groupSnap.data();
    const memberIds = Array.isArray(group.memberIds) ? group.memberIds : [];
    let sellerId = '';
    if (isValidId(group.promotionId)) {
      const promoSnap = await db
        .collection('promotions')
        .doc(group.promotionId)
        .get();
      sellerId = promoSnap.exists ? String(promoSnap.get('sellerId') ?? '') : '';
    }
    const belongs = (uid) =>
      uid !== '' && (memberIds.includes(uid) || uid === sellerId);
    if (!belongs(recipientId)) return reject('recipient_not_in_group');

    if (type === 'groupExpired') {
      // Expiry is detected by whichever signed-in app notices it first,
      // often someone outside the group, so any verified caller may ask
      // (same as firestore.rules). The group must really be expired; that
      // status is final, so a later retry still passes.
      if (group.status !== 'expired') return reject('group_not_expired');
      return ok({ record, type, admin: false });
    }

    if (!belongs(callerUid) && callerUid !== group.creatorId) {
      return reject('caller_not_in_group');
    }
    if (SELLER_TYPES.has(type) && callerUid !== sellerId) {
      return reject('caller_not_seller');
    }
    return ok({ record, type, admin: false });
  }

  if (PROMOTION_TYPES.has(type)) {
    if (!isValidId(record.promotionId)) return reject('no_promotion');
    const promoSnap = await db
      .collection('promotions')
      .doc(record.promotionId)
      .get();
    if (!promoSnap.exists) return reject('promotion_missing');
    if (promoSnap.get('sellerId') !== recipientId) {
      return reject('recipient_not_seller');
    }
    if (!(await isAdmin(db, callerUid))) return reject('caller_not_admin');
    return ok({ record, type, admin: false });
  }

  if (ACCOUNT_TYPES.has(type)) {
    if (!(await isAdmin(db, callerUid))) return reject('caller_not_admin');
    return ok({ record, type, admin: false });
  }

  return reject('bad_type');
}

module.exports = {
  validateItem,
  checkItemShape,
  GROUP_TYPES,
  SELLER_TYPES,
  PROMOTION_TYPES,
  ACCOUNT_TYPES,
  ADMIN_TYPES,
};
