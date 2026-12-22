'use strict';

// Runs against the Firestore and Auth emulators (started by `npm test`)
// with a fake FCM sender, so no real project or key is needed.

const { test, before, beforeEach, after } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');

const { initializeApp } = require('firebase-admin/app');
const { getAuth } = require('firebase-admin/auth');
const { getFirestore, Timestamp, FieldValue } = require('firebase-admin/firestore');

const { createApp } = require('../src/app');
const { tokenKey, STALE_CLAIM_MS } = require('../src/push');
const { build, l10nDir } = require('../scripts/sync-messages');

const PROJECT = 'demo-codeal';
assert.ok(process.env.FIRESTORE_EMULATOR_HOST, 'run with `npm test` (emulators)');
assert.ok(process.env.FIREBASE_AUTH_EMULATOR_HOST, 'run with `npm test` (emulators)');

const firebaseApp = initializeApp({ projectId: PROJECT });
const db = getFirestore(firebaseApp);
const auth = getAuth(firebaseApp);

let server;
let baseUrl;
let sent; // messages given to the fake FCM sender
let fcmBehaviour; // (token) => result for the fake sender
let clock;
let sentHook = async () => {}; // runs after the fake FCM answers
const tokens = {}; // uid -> ID token

const silentLogger = { log() {}, warn() {}, error() {} };

async function signUp(uid) {
  // Creates the account in the Auth emulator and signs in to get a real
  // (emulator-signed) ID token.
  await auth.createUser({ uid, email: `${uid}@test.dev`, password: 'secret123' });
  const response = await fetch(
    `http://${process.env.FIREBASE_AUTH_EMULATOR_HOST}/identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=fake`,
    {
      method: 'POST',
      headers: { 'content-type': 'application/json' },
      body: JSON.stringify({ email: `${uid}@test.dev`, password: 'secret123', returnSecureToken: true }),
    },
  );
  const body = await response.json();
  tokens[uid] = body.idToken;
}

async function clearFirestore() {
  await fetch(
    `http://${process.env.FIRESTORE_EMULATOR_HOST}/emulator/v1/projects/${PROJECT}/databases/(default)/documents`,
    { method: 'DELETE' },
  );
}

function push(uid, items, token = tokens[uid]) {
  return fetch(`${baseUrl}/push`, {
    method: 'POST',
    headers: {
      'content-type': 'application/json',
      ...(token ? { authorization: `Bearer ${token}` } : {}),
    },
    body: JSON.stringify({ items }),
  });
}

async function pushOk(uid, items) {
  const response = await push(uid, items);
  assert.equal(response.status, 200);
  return (await response.json()).results;
}

const NOW = Date.UTC(2026, 11, 20, 12, 0, 0);

async function seedWorld() {
  await db.doc('users/buyerA').set({ role: 'customer', fcmTokens: ['tokA'], pushLocale: 'en' });
  await db.doc('users/buyerB').set({ role: 'customer', fcmTokens: ['tokB1', 'tokB2'], pushLocale: 'ar' });
  await db.doc('users/seller1').set({ role: 'seller', fcmTokens: ['tokS'], pushLocale: 'ar' });
  await db.doc('users/admin1').set({ role: 'admin', fcmTokens: ['tokAdmin1'] });
  await db.doc('users/admin2').set({ role: 'admin', fcmTokens: ['tokAdmin2'], pushLocale: 'ar' });
  await db.doc('users/outsider').set({ role: 'customer', fcmTokens: ['tokOut'] });
  await db.doc('promotions/p1').set({ sellerId: 'seller1', title: 'Rice 25kg' });
  await db.doc('groups/g1').set({
    promotionId: 'p1',
    name: 'Rice friends',
    creatorId: 'buyerA',
    memberIds: ['buyerA', 'buyerB'],
  });
}

function record(fields = {}) {
  const data = {
    type: 'memberJoined',
    actorId: 'buyerB',
    groupId: 'g1',
    subject: 'Rice friends',
    read: false,
    createdAt: Timestamp.fromMillis(NOW - 60 * 1000),
    ...fields,
  };
  // null = leave the field out
  return Object.fromEntries(Object.entries(data).filter(([, v]) => v !== null));
}

async function addRecord(recipient, id, fields) {
  await db.doc(`users/${recipient}/notifications/${id}`).set(record(fields));
}

before(async () => {
  for (const uid of ['buyerA', 'buyerB', 'seller1', 'admin1', 'admin2', 'outsider']) {
    await signUp(uid);
  }
  const app = createApp({
    db,
    auth,
    now: () => clock,
    logger: silentLogger,
    sendMulticast: async (message) => {
      sent.push(message);
      const responses = message.tokens.map((token) => fcmBehaviour(token));
      await sentHook();
      return { responses };
    },
  });
  await new Promise((resolve) => {
    server = app.listen(0, resolve);
  });
  baseUrl = `http://127.0.0.1:${server.address().port}`;
});

beforeEach(async () => {
  await clearFirestore();
  await seedWorld();
  sent = [];
  clock = NOW;
  fcmBehaviour = () => ({ success: true });
});

after(() => server.close());

// ---------------------------------------------------------------------------

test('health check answers without a token', async () => {
  const response = await fetch(`${baseUrl}/health`);
  assert.equal(response.status, 200);
  assert.equal((await response.json()).ok, true);
});

test('a request without an ID token is refused', async () => {
  const response = await push('buyerB', [{ recipientId: 'seller1', notificationId: 'n1' }], null);
  assert.equal(response.status, 401);
});

test('a forged ID token is refused', async () => {
  const response = await push('buyerB', [{ recipientId: 'seller1', notificationId: 'n1' }], 'not-a-token');
  assert.equal(response.status, 401);
  assert.equal(sent.length, 0);
});

test('a real record is pushed once, in the recipient language, to the existing channel', async () => {
  await addRecord('seller1', 'g1_memberJoined_buyerB_1', {});
  const results = await pushOk('buyerB', [{ recipientId: 'seller1', notificationId: 'g1_memberJoined_buyerB_1' }]);
  assert.equal(results[0].status, 'sent');
  assert.equal(sent.length, 1);

  const message = sent[0];
  assert.deepEqual(message.tokens, ['tokS']);
  // Arabic text copied from app_ar.arb
  assert.equal(message.notification.title, 'انضمام عضو جديد');
  assert.match(message.notification.body, /Rice friends/);
  assert.equal(message.android.notification.channelId, 'co_deal_default');
  assert.equal(message.android.notification.tag, 'g1_memberJoined_buyerB_1');
  assert.equal(message.apns.headers['apns-collapse-id'], tokenKey('g1_memberJoined_buyerB_1'));
  assert.equal(message.android.priority, 'high');
  // Same keys as AppNotification.toPayload() so a tap opens the group
  assert.deepEqual(message.data, {
    id: 'g1_memberJoined_buyerB_1',
    type: 'memberJoined',
    admin: '0',
    groupId: 'g1',
  });

  const receipt = await db.doc('push_receipts/seller1__g1_memberJoined_buyerB_1').get();
  assert.equal(receipt.get('status'), 'sent');
});

test('English is used when the recipient chose English or nothing', async () => {
  await addRecord('buyerA', 'n-en', {});
  await db.doc('users/buyerA').update({ pushLocale: FieldValue.delete() });
  await pushOk('buyerB', [{ recipientId: 'buyerA', notificationId: 'n-en' }]);
  assert.equal(sent[0].notification.title, 'New member joined');
  assert.equal(sent[0].notification.body, 'A buyer joined "Rice friends".');
});

test('the same record is never pushed twice', async () => {
  await addRecord('seller1', 'dup', {});
  const first = await pushOk('buyerB', [{ recipientId: 'seller1', notificationId: 'dup' }]);
  const second = await pushOk('buyerB', [{ recipientId: 'seller1', notificationId: 'dup' }]);
  assert.equal(first[0].status, 'sent');
  assert.equal(second[0].status, 'duplicate');
  assert.equal(sent.length, 1);
});

test('two simultaneous requests for one record send exactly one push', async () => {
  await addRecord('seller1', 'race', {});
  const item = [{ recipientId: 'seller1', notificationId: 'race' }];
  const results = await Promise.all([pushOk('buyerB', item), pushOk('buyerB', item), pushOk('buyerB', item)]);
  const statuses = results.map((r) => r[0].status).sort();
  assert.equal(statuses.filter((s) => s === 'sent').length, 1);
  assert.equal(sent.length, 1);
});

test('someone who did not create the record cannot trigger its push', async () => {
  await addRecord('seller1', 'n2', { actorId: 'buyerB' });
  const results = await pushOk('outsider', [{ recipientId: 'seller1', notificationId: 'n2' }]);
  assert.equal(results[0].status, 'rejected');
  assert.equal(results[0].reason, 'not_actor');
  assert.equal(sent.length, 0);
});

test('a missing record is "retry" (sender write not synced yet), then sent once it exists', async () => {
  const item = [{ recipientId: 'seller1', notificationId: 'late' }];
  const first = await pushOk('buyerB', item);
  assert.equal(first[0].status, 'retry');
  assert.equal(first[0].reason, 'not_found');

  await addRecord('seller1', 'late', {});
  const second = await pushOk('buyerB', item);
  assert.equal(second[0].status, 'sent');
  assert.equal(sent.length, 1);
});

test('records older than 24 hours are not pushed', async () => {
  await addRecord('seller1', 'old', { createdAt: Timestamp.fromMillis(NOW - 25 * 3600 * 1000) });
  const results = await pushOk('buyerB', [{ recipientId: 'seller1', notificationId: 'old' }]);
  assert.equal(results[0].reason, 'too_old');
  assert.equal(sent.length, 0);
});

test('a recipient outside the group is refused even if a record exists', async () => {
  // Written with the Admin SDK, i.e. bypassing firestore.rules, to prove
  // the backend checks membership itself.
  await addRecord('outsider', 'spam', {});
  const results = await pushOk('buyerB', [{ recipientId: 'outsider', notificationId: 'spam' }]);
  assert.equal(results[0].reason, 'recipient_not_in_group');
  assert.equal(sent.length, 0);
});

test('a caller outside the group is refused', async () => {
  await addRecord('seller1', 'spam2', { actorId: 'outsider' });
  const results = await pushOk('outsider', [{ recipientId: 'seller1', notificationId: 'spam2' }]);
  assert.equal(results[0].reason, 'caller_not_in_group');
});

test('nobody can push a notification to themselves (except group expired)', async () => {
  await addRecord('buyerB', 'self', {});
  const results = await pushOk('buyerB', [{ recipientId: 'buyerB', notificationId: 'self' }]);
  assert.equal(results[0].reason, 'self_notification');

  await db.doc('groups/g1').update({ status: 'expired' });
  await addRecord('buyerB', 'g1_groupExpired', { type: 'groupExpired' });
  const expired = await pushOk('buyerB', [{ recipientId: 'buyerB', notificationId: 'g1_groupExpired' }]);
  assert.equal(expired[0].status, 'sent');
});

test('group expiry: an outsider who expired the group can push it to members and the seller', async () => {
  // In the app, whichever signed-in user notices an overdue group expires it
  // and writes the records (firestore.rules allows any actor for this type).
  await db.doc('groups/g1').update({ status: 'expired' });
  await addRecord('buyerA', 'g1_groupExpired', { type: 'groupExpired', actorId: 'outsider' });
  await addRecord('seller1', 'g1_groupExpired', { type: 'groupExpired', actorId: 'outsider' });
  const results = await pushOk('outsider', [
    { recipientId: 'buyerA', notificationId: 'g1_groupExpired' },
    { recipientId: 'seller1', notificationId: 'g1_groupExpired' },
  ]);
  assert.deepEqual(results.map((r) => r.status), ['sent', 'sent']);
  assert.deepEqual(sent.map((m) => m.tokens[0]).sort(), ['tokA', 'tokS']);
});

test('group expiry: refused while the group is not expired, and never to outsiders', async () => {
  await addRecord('buyerA', 'g1_groupExpired', { type: 'groupExpired', actorId: 'outsider' });
  const notExpired = await pushOk('outsider', [{ recipientId: 'buyerA', notificationId: 'g1_groupExpired' }]);
  assert.equal(notExpired[0].status, 'rejected');
  assert.equal(notExpired[0].reason, 'group_not_expired');

  await db.doc('groups/g1').update({ status: 'expired' });
  await addRecord('outsider', 'g1_groupExpired', { type: 'groupExpired', actorId: 'outsider' });
  const toOutsider = await pushOk('outsider', [{ recipientId: 'outsider', notificationId: 'g1_groupExpired' }]);
  assert.equal(toOutsider[0].reason, 'recipient_not_in_group');
  assert.equal(sent.length, 0);
});

test('seller order events are pushed only when the promotion seller sent them', async () => {
  // Written with the Admin SDK, i.e. bypassing firestore.rules.
  for (const type of ['sellerConfirmed', 'sellerRejected', 'orderConfirmed', 'preparing', 'delivered', 'completed']) {
    await addRecord('buyerA', `fake_${type}`, { type, actorId: 'buyerB' });
    const results = await pushOk('buyerB', [{ recipientId: 'buyerA', notificationId: `fake_${type}` }]);
    assert.equal(results[0].status, 'rejected', type);
    assert.equal(results[0].reason, 'caller_not_seller', type);
  }
  await addRecord('buyerA', 'real', { type: 'orderConfirmed', actorId: 'seller1' });
  const real = await pushOk('seller1', [{ recipientId: 'buyerA', notificationId: 'real' }]);
  assert.equal(real[0].status, 'sent');
  assert.equal(sent.length, 1);
});

test('verification requests to admins are pushed only for a seller caller', async () => {
  await db.doc('admin_notifications/verificationSubmitted_buyerA_1').set({
    type: 'verificationSubmitted', actorId: 'buyerA', subject: 'Not a shop', readBy: [],
    createdAt: Timestamp.fromMillis(NOW - 1000),
  });
  const results = await pushOk('buyerA', [{ admin: true, notificationId: 'verificationSubmitted_buyerA_1' }]);
  assert.equal(results[0].status, 'rejected');
  assert.equal(results[0].reason, 'caller_not_seller');
  assert.equal(sent.length, 0);
});

test('a bad service-account value stops the server without printing any of it', () => {
  const { spawnSync } = require('node:child_process');
  const os = require('node:os');
  const serverFile = path.join(__dirname, '..', 'src', 'server.js');
  const secretish = 'MIIEvQIBADANBgkqhkiG9w0BAQEFAASC-not-json';
  const env = { ...process.env };
  delete env.GOOGLE_APPLICATION_CREDENTIALS;

  const fromEnv = spawnSync(process.execPath, [serverFile], {
    env: { ...env, FIREBASE_SERVICE_ACCOUNT_JSON: secretish },
    encoding: 'utf8',
  });
  assert.equal(fromEnv.status, 1);
  assert.match(fromEnv.stderr, /FIREBASE_SERVICE_ACCOUNT_JSON is not a valid service-account JSON/);
  assert.ok(!fromEnv.stderr.includes('MIIEv') && !fromEnv.stdout.includes('MIIEv'));

  const file = path.join(fs.mkdtempSync(path.join(os.tmpdir(), 'codeal-')), 'key.json');
  fs.writeFileSync(file, `{"private_key": "${secretish}" oops}`);
  const fromFile = spawnSync(process.execPath, [serverFile], {
    env: { ...env, FIREBASE_SERVICE_ACCOUNT_JSON: '', GOOGLE_APPLICATION_CREDENTIALS: file },
    encoding: 'utf8',
  });
  fs.rmSync(path.dirname(file), { recursive: true, force: true });
  assert.equal(fromFile.status, 1);
  assert.match(fromFile.stderr, /GOOGLE_APPLICATION_CREDENTIALS is not a valid service-account JSON/);
  assert.ok(!fromFile.stderr.includes('MIIEv') && !fromFile.stderr.includes('oops'));
});

test('unknown types and malformed ids are refused', async () => {
  await addRecord('seller1', 'weird', { type: 'sendMeMoney' });
  const results = await pushOk('buyerB', [
    { recipientId: 'seller1', notificationId: 'weird' },
    { recipientId: '../users', notificationId: 'x' },
    { recipientId: 'seller1', notificationId: 'a/b' },
  ]);
  assert.deepEqual(results.map((r) => r.reason), ['bad_type', 'bad_recipient_id', 'bad_notification_id']);
});

test('invalid tokens are removed from the user, valid ones stay', async () => {
  await addRecord('buyerA', 'tok', { type: 'groupCancelled', actorId: 'seller1' });
  await db.doc('users/buyerA').update({ fcmTokens: ['good', 'gone', 'broken'] });
  fcmBehaviour = (token) => {
    if (token === 'gone') return { success: false, error: { code: 'messaging/registration-token-not-registered' } };
    if (token === 'broken') return { success: false, error: { code: 'messaging/invalid-registration-token' } };
    return { success: true };
  };
  const results = await pushOk('seller1', [{ recipientId: 'buyerA', notificationId: 'tok' }]);
  assert.equal(results[0].status, 'sent');
  assert.equal(results[0].removedTokens, 2);
  const user = await db.doc('users/buyerA').get();
  assert.deepEqual(user.get('fcmTokens'), ['good']);
});

test('a temporary FCM failure releases the claim so the retry can succeed', async () => {
  await addRecord('seller1', 'flaky', {});
  const item = [{ recipientId: 'seller1', notificationId: 'flaky' }];
  fcmBehaviour = () => ({ success: false, error: { code: 'messaging/server-unavailable' } });
  const first = await pushOk('buyerB', item);
  assert.equal(first[0].status, 'retry');
  const receipt = await db.doc('push_receipts/seller1__flaky').get();
  assert.equal(receipt.get('status'), 'partial');
  assert.equal(receipt.get('claimId'), undefined); // claim released

  fcmBehaviour = () => ({ success: true });
  const second = await pushOk('buyerB', item);
  assert.equal(second[0].status, 'sent');
});

test('a recipient with no device is marked sent without calling FCM', async () => {
  await db.doc('users/seller1').update({ fcmTokens: [] });
  await addRecord('seller1', 'nodev', {});
  const results = await pushOk('buyerB', [{ recipientId: 'seller1', notificationId: 'nodev' }]);
  assert.equal(results[0].status, 'sent');
  assert.equal(results[0].sent, 0);
  assert.equal(sent.length, 0);
});

test('verification requests go to every admin except the caller', async () => {
  await db.doc('admin_notifications/verificationSubmitted_seller1_1').set({
    type: 'verificationSubmitted',
    actorId: 'seller1',
    subject: 'Rice Shop',
    readBy: [],
    createdAt: Timestamp.fromMillis(NOW - 1000),
  });
  const results = await pushOk('seller1', [{ admin: true, notificationId: 'verificationSubmitted_seller1_1' }]);
  assert.equal(results[0].status, 'sent');
  const byToken = Object.fromEntries(sent.map((m) => [m.tokens[0], m]));
  assert.deepEqual(Object.keys(byToken).sort(), ['tokAdmin1', 'tokAdmin2']);
  assert.equal(byToken.tokAdmin1.notification.title, 'Verification request');
  assert.equal(byToken.tokAdmin2.notification.title, 'طلب توثيق');
  assert.equal(byToken.tokAdmin1.data.admin, '1');
});

test('promotion moderation pushes only when an admin sends them to the real seller', async () => {
  await addRecord('seller1', 'hidden', {
    type: 'promotionHidden', actorId: 'admin1', groupId: null, promotionId: 'p1', subject: 'Rice 25kg',
  });
  const ok = await pushOk('admin1', [{ recipientId: 'seller1', notificationId: 'hidden' }]);
  assert.equal(ok[0].status, 'sent');
  assert.equal(sent[0].data.promotionId, 'p1');

  await addRecord('buyerA', 'fakeHidden', {
    type: 'promotionHidden', actorId: 'admin1', groupId: null, promotionId: 'p1',
  });
  const wrongRecipient = await pushOk('admin1', [{ recipientId: 'buyerA', notificationId: 'fakeHidden' }]);
  assert.equal(wrongRecipient[0].reason, 'recipient_not_seller');

  await addRecord('seller1', 'notAdmin', {
    type: 'promotionHidden', actorId: 'buyerA', groupId: null, promotionId: 'p1',
  });
  const notAdmin = await pushOk('buyerA', [{ recipientId: 'seller1', notificationId: 'notAdmin' }]);
  assert.equal(notAdmin[0].reason, 'caller_not_admin');
});

test('account notices need an admin caller', async () => {
  await addRecord('buyerA', 'susp', { type: 'accountSuspended', actorId: 'admin2', groupId: null, subject: '' });
  const ok = await pushOk('admin2', [{ recipientId: 'buyerA', notificationId: 'susp' }]);
  assert.equal(ok[0].status, 'sent');
  assert.equal(sent[0].notification.title, 'Account suspended');

  await addRecord('buyerA', 'fakeSusp', { type: 'accountSuspended', actorId: 'buyerB', groupId: null });
  const fake = await pushOk('buyerB', [{ recipientId: 'buyerA', notificationId: 'fakeSusp' }]);
  assert.equal(fake[0].reason, 'caller_not_admin');
});

test('requests with too many items or none are refused', async () => {
  const many = Array.from({ length: 51 }, (_, i) => ({ recipientId: 'seller1', notificationId: `n${i}` }));
  assert.equal((await push('buyerB', many)).status, 400);
  assert.equal((await push('buyerB', [])).status, 400);
});

test('a caller is rate limited after 30 requests a minute', async () => {
  const item = [{ recipientId: 'seller1', notificationId: 'missing' }];
  let last;
  for (let i = 0; i < 31; i += 1) last = await push('buyerA', item);
  assert.equal(last.status, 429);
});

test('src/messages.json matches the app .arb texts', (t) => {
  if (!fs.existsSync(path.join(l10nDir, 'app_en.arb'))) {
    t.skip('lib/l10n not found next to push_backend');
    return;
  }
  const bundled = JSON.parse(fs.readFileSync(path.join(__dirname, '..', 'src', 'messages.json'), 'utf8'));
  assert.deepEqual(bundled, build(), 'run `npm run sync-messages`');
});

// ---------------------------------------------------------------------------
// Recovery after a crash, and partial failures
// ---------------------------------------------------------------------------

test('partial failure: only the devices that failed temporarily are retried', async () => {
  await addRecord('buyerB', 'part', { type: 'sellerConfirmed', actorId: 'seller1' });
  const item = [{ recipientId: 'buyerB', notificationId: 'part' }];

  // buyerB has two phones: tokB1 works, tokB2 hits a temporary FCM error.
  fcmBehaviour = (token) =>
    token === 'tokB2'
      ? { success: false, error: { code: 'messaging/server-unavailable' } }
      : { success: true };
  const first = await pushOk('seller1', item);
  assert.equal(first[0].status, 'retry');
  assert.equal(first[0].reason, 'partial');
  assert.deepEqual(sent.map((m) => m.tokens), [['tokB1', 'tokB2']]);

  const receipt = await db.doc('push_receipts/buyerB__part').get();
  assert.equal(receipt.get('status'), 'partial');
  assert.deepEqual(receipt.get('delivered'), [tokenKey('tokB1')]);
  // Receipts never store raw tokens.
  assert.doesNotMatch(JSON.stringify(receipt.data()), /tokB/);

  // The retry goes to tokB2 only.
  fcmBehaviour = () => ({ success: true });
  const second = await pushOk('seller1', item);
  assert.equal(second[0].status, 'sent');
  assert.deepEqual(sent.map((m) => m.tokens), [['tokB1', 'tokB2'], ['tokB2']]);

  const third = await pushOk('seller1', item);
  assert.equal(third[0].status, 'duplicate');
  assert.equal(sent.length, 2);
});

test('partial failure across admins: only the admin who missed it is retried', async () => {
  await db.doc('admin_notifications/verificationSubmitted_seller1_2').set({
    type: 'verificationSubmitted', actorId: 'seller1', subject: 'Rice Shop', readBy: [],
    createdAt: Timestamp.fromMillis(NOW - 1000),
  });
  const item = [{ admin: true, notificationId: 'verificationSubmitted_seller1_2' }];
  fcmBehaviour = (token) =>
    token === 'tokAdmin2'
      ? { success: false, error: { code: 'messaging/internal-error' } }
      : { success: true };
  const first = await pushOk('seller1', item);
  assert.equal(first[0].status, 'retry');

  fcmBehaviour = () => ({ success: true });
  sent = [];
  const second = await pushOk('seller1', item);
  assert.equal(second[0].status, 'sent');
  assert.deepEqual(sent.map((m) => m.tokens), [['tokAdmin2']]);
});

test('a permanent (non-temporary) token error is not retried', async () => {
  await addRecord('buyerB', 'perm', { type: 'preparing', actorId: 'seller1' });
  fcmBehaviour = (token) =>
    token === 'tokB2'
      ? { success: false, error: { code: 'messaging/invalid-argument' } }
      : { success: true };
  const results = await pushOk('seller1', [{ recipientId: 'buyerB', notificationId: 'perm' }]);
  assert.equal(results[0].status, 'sent');
  assert.equal(results[0].failed, 1);
  // Not a "dead token" code, so the token stays on the user.
  assert.deepEqual((await db.doc('users/buyerB').get()).get('fcmTokens'), ['tokB1', 'tokB2']);
});

test('crash before anything was recorded: the abandoned claim is taken over after it expires', async () => {
  await addRecord('seller1', 'crash1', {});
  const item = [{ recipientId: 'seller1', notificationId: 'crash1' }];
  // State left by a server that claimed the record, got FCM to accept the
  // message, and died before saving the result.
  await db.doc('push_receipts/seller1__crash1').set({
    status: 'sending', claimId: 'dead-process', claimedAt: Timestamp.fromMillis(NOW - 1000),
  });

  // While the claim is fresh, nothing is sent and the app is told to retry.
  const early = await pushOk('buyerB', item);
  assert.equal(early[0].status, 'retry');
  assert.equal(early[0].reason, 'in_progress');
  assert.equal(sent.length, 0);

  // After the claim expires the record is recovered: sent once more with
  // the same Android tag, so the phone replaces the earlier copy.
  clock = NOW + STALE_CLAIM_MS + 1000;
  const recovered = await pushOk('buyerB', item);
  assert.equal(recovered[0].status, 'sent');
  assert.equal(sent.length, 1);
  assert.equal(sent[0].android.notification.tag, 'crash1');

  const receipt = await db.doc('push_receipts/seller1__crash1').get();
  assert.equal(receipt.get('status'), 'sent');
  assert.equal(receipt.get('claimId'), undefined);

  const again = await pushOk('buyerB', item);
  assert.equal(again[0].status, 'duplicate');
  assert.equal(sent.length, 1);
});

test('crash after some devices were recorded: recovery skips the recorded devices', async () => {
  await addRecord('buyerB', 'crash2', { type: 'delivered', actorId: 'seller1' });
  await db.doc('push_receipts/buyerB__crash2').set({
    status: 'sending',
    claimId: 'dead-process',
    claimedAt: Timestamp.fromMillis(NOW - STALE_CLAIM_MS - 1000),
    delivered: [tokenKey('tokB1')],
  });
  const results = await pushOk('seller1', [{ recipientId: 'buyerB', notificationId: 'crash2' }]);
  assert.equal(results[0].status, 'sent');
  assert.deepEqual(sent.map((m) => m.tokens), [['tokB2']]);
});

test('crash after every device was recorded: recovery sends nothing and closes the receipt', async () => {
  await addRecord('buyerB', 'crash3', { type: 'completed', actorId: 'seller1' });
  await db.doc('push_receipts/buyerB__crash3').set({
    status: 'sending',
    claimId: 'dead-process',
    claimedAt: Timestamp.fromMillis(NOW - STALE_CLAIM_MS - 1000),
    delivered: [tokenKey('tokB1'), tokenKey('tokB2')],
  });
  const results = await pushOk('seller1', [{ recipientId: 'buyerB', notificationId: 'crash3' }]);
  assert.equal(results[0].status, 'sent');
  assert.equal(sent.length, 0);
  assert.equal((await db.doc('push_receipts/buyerB__crash3').get()).get('status'), 'sent');
});

test('an error in the middle keeps what was delivered and releases the claim', async () => {
  await db.doc('admin_notifications/verificationSubmitted_seller1_3').set({
    type: 'verificationSubmitted', actorId: 'seller1', subject: 'Rice Shop', readBy: [],
    createdAt: Timestamp.fromMillis(NOW - 1000),
  });
  const item = [{ admin: true, notificationId: 'verificationSubmitted_seller1_3' }];
  let calls = 0;
  fcmBehaviour = (token) => {
    calls += 1;
    if (calls === 2) throw new Error('network dropped'); // second admin
    return { success: true };
  };
  const first = await pushOk('seller1', item);
  assert.equal(first[0].status, 'retry');
  const receipt = await db.doc('push_receipts/admin__verificationSubmitted_seller1_3').get();
  assert.equal(receipt.get('status'), 'partial');
  assert.equal(receipt.get('delivered').length, 1);
  const firstToken = sent[0].tokens[0];

  fcmBehaviour = () => ({ success: true });
  sent = [];
  const second = await pushOk('seller1', item);
  assert.equal(second[0].status, 'sent');
  assert.equal(sent.length, 1);
  assert.notEqual(sent[0].tokens[0], firstToken);
});

test('a request whose claim was taken over stops sending', async () => {
  await db.doc('admin_notifications/verificationSubmitted_seller1_5').set({
    type: 'verificationSubmitted', actorId: 'seller1', subject: 'Rice Shop', readBy: [],
    createdAt: Timestamp.fromMillis(NOW - 1000),
  });
  // While FCM answers for the first admin, another server instance takes
  // over the claim (as if ours had expired).
  let takeovers = 0;
  sentHook = async () => {
    if (takeovers++ === 0) {
      await db
        .doc('push_receipts/admin__verificationSubmitted_seller1_5')
        .update({ claimId: 'other-instance' });
    }
  };
  try {
    const results = await pushOk('seller1', [{ admin: true, notificationId: 'verificationSubmitted_seller1_5' }]);
    assert.equal(results[0].status, 'retry');
    assert.equal(results[0].reason, 'claim_lost');
    assert.equal(sent.length, 1); // the second admin was left to the other instance
    const receipt = await db.doc('push_receipts/admin__verificationSubmitted_seller1_5').get();
    assert.equal(receipt.get('claimId'), 'other-instance');
  } finally {
    sentHook = async () => {};
  }
});
