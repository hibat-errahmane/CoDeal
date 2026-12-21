// Development-only tests for ../firestore.rules.
//
// Run (needs Node.js and Java, no Firebase project or billing):
//   cd firestore_rules_test
//   npm install
//   npm test
//
// The tests start the local Firestore emulator, load the rules from
// ../firestore.rules and check that:
//   * real notification events are accepted,
//   * fake, spoofed or duplicate notifications are refused,
//   * the two rule fixes work (verificationState, buyer_requests),
//   * notifications cannot be replayed by rewriting group timestamps,
//   * the profile uid field cannot be changed to another user,
//   * existing CoDeal actions are still allowed.

const { test, before, beforeEach, after, describe } = require('node:test');
const fs = require('node:fs');
const path = require('node:path');
const {
  initializeTestEnvironment,
  assertSucceeds,
  assertFails,
} = require('@firebase/rules-unit-testing');
const {
  doc,
  getDoc,
  getDocs,
  collection,
  setDoc,
  updateDoc,
  deleteDoc,
  writeBatch,
  serverTimestamp,
  arrayUnion,
  deleteField,
  increment,
  Timestamp,
} = require('firebase/firestore');

const T_JOIN_A = 1_700_000_000_000;
const T_JOIN_B = 1_700_000_100_000;
const T_UPDATED = 1_700_000_200_000;
const T_MODERATED = 1_700_000_300_000;
const T_SUSPENDED = 1_700_000_400_000;
const T_SUBMITTED = 1_700_000_500_000;
const FUTURE = Timestamp.fromMillis(Date.now() + 7 * 24 * 3600 * 1000);

let env;

function db(uid) {
  return env.authenticatedContext(uid).firestore();
}

function notificationRef(firestore, uid, id) {
  return doc(firestore, 'users', uid, 'notifications', id);
}

function groupNotification(actorId, type, groupId = 'g1', extra = {}) {
  return {
    type,
    actorId,
    groupId,
    subject: 'Rice friends',
    createdAt: serverTimestamp(),
    read: false,
    ...extra,
  };
}

async function seed(extra = async () => {}) {
  await env.withSecurityRulesDisabled(async (context) => {
    const f = context.firestore();
    await setDoc(doc(f, 'users/admin1'), { role: 'admin', fullName: 'Admin One' });
    await setDoc(doc(f, 'users/admin2'), { role: 'admin', fullName: 'Admin Two' });
    await setDoc(doc(f, 'users/seller1'), {
      role: 'seller',
      fullName: 'Sam Seller',
      storeName: 'Sam Store',
      verificationState: 'unverified',
    });
    await setDoc(doc(f, 'users/seller2'), { role: 'seller', fullName: 'Other Seller' });
    await setDoc(doc(f, 'users/buyerA'), { role: 'customer', fullName: 'Alice' });
    await setDoc(doc(f, 'users/buyerB'), { role: 'customer', fullName: 'Bob' });
    await setDoc(doc(f, 'users/buyerC'), { role: 'customer', fullName: 'Cara' });
    await setDoc(doc(f, 'promotions/p1'), {
      sellerId: 'seller1',
      title: 'Rice 25kg',
      stock: 100,
      reservedUnits: 15,
      basePrice: 1000,
      tiers: [],
      lastGroupId: '',
      isActive: true,
      moderationStatus: 'active',
    });
    await setDoc(doc(f, 'groups/g1'), {
      promotionId: 'p1',
      name: 'Rice friends',
      creatorId: 'buyerA',
      creatorName: 'Alice',
      memberIds: ['buyerA', 'buyerB'],
      members: {
        buyerA: { userName: 'Alice', qty: 3, joinedAt: Timestamp.fromMillis(T_JOIN_A) },
        buyerB: { userName: 'Bob', qty: 2, joinedAt: Timestamp.fromMillis(T_JOIN_B) },
      },
      totalUnits: 5,
      targetUnits: 10,
      participantGoal: 4,
      status: 'forming',
      deadline: FUTURE,
      updatedAt: Timestamp.fromMillis(T_UPDATED),
    });
    await setDoc(doc(f, 'groups/g2'), {
      promotionId: 'p1',
      name: 'Full group',
      creatorId: 'buyerA',
      creatorName: 'Alice',
      memberIds: ['buyerA', 'buyerB'],
      members: {
        buyerA: { userName: 'Alice', qty: 5, joinedAt: Timestamp.fromMillis(T_JOIN_A) },
        buyerB: { userName: 'Bob', qty: 5, joinedAt: Timestamp.fromMillis(T_JOIN_B) },
      },
      totalUnits: 10,
      targetUnits: 10,
      participantGoal: 4,
      status: 'targetReached',
      deadline: FUTURE,
      updatedAt: Timestamp.fromMillis(T_UPDATED),
    });
    await extra(f);
  });
}

async function patch(pathName, data) {
  await env.withSecurityRulesDisabled(async (context) => {
    await updateDoc(doc(context.firestore(), pathName), data);
  });
}

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-codeal',
    firestore: {
      rules: fs.readFileSync(path.join(__dirname, '..', 'firestore.rules'), 'utf8'),
    },
  });
});

beforeEach(async () => {
  await env.clearFirestore();
  await seed();
});

after(async () => {
  await env.cleanup();
});

// ---------------------------------------------------------------------------
describe('group notifications', () => {
  test('a real join can notify the seller and other members', async () => {
    const f = db('buyerB');
    const id = `g1_memberJoined_buyerB_${T_JOIN_B}`;
    await assertSucceeds(setDoc(notificationRef(f, 'seller1', id), groupNotification('buyerB', 'memberJoined')));
    await assertSucceeds(setDoc(notificationRef(f, 'buyerA', id), groupNotification('buyerB', 'memberJoined')));
  });

  test('the joiner cannot notify themselves', async () => {
    const id = `g1_memberJoined_buyerB_${T_JOIN_B}`;
    await assertFails(setDoc(notificationRef(db('buyerB'), 'buyerB', id), groupNotification('buyerB', 'memberJoined')));
  });

  test('wrong event id is refused', async () => {
    await assertFails(setDoc(
      notificationRef(db('buyerB'), 'seller1', 'g1_memberJoined_buyerB_123'),
      groupNotification('buyerB', 'memberJoined'),
    ));
  });

  test('writing in somebody else\'s name is refused', async () => {
    const id = `g1_memberJoined_buyerA_${T_JOIN_A}`;
    await assertFails(setDoc(notificationRef(db('buyerB'), 'seller1', id), groupNotification('buyerA', 'memberJoined')));
  });

  test('a non-member cannot announce a join', async () => {
    const id = `g1_memberJoined_buyerC_${T_JOIN_B}`;
    await assertFails(setDoc(notificationRef(db('buyerC'), 'seller1', id), groupNotification('buyerC', 'memberJoined')));
  });

  test('a stranger cannot be a receiver', async () => {
    const id = `g1_memberJoined_buyerB_${T_JOIN_B}`;
    await assertFails(setDoc(notificationRef(db('buyerB'), 'buyerC', id), groupNotification('buyerB', 'memberJoined')));
  });

  test('free text and wrong subject are refused', async () => {
    const id = `g1_memberJoined_buyerB_${T_JOIN_B}`;
    await assertFails(setDoc(
      notificationRef(db('buyerB'), 'seller1', id),
      groupNotification('buyerB', 'memberJoined', 'g1', { message: 'Click this link!' }),
    ));
    await assertFails(setDoc(
      notificationRef(db('buyerB'), 'seller1', id),
      groupNotification('buyerB', 'memberJoined', 'g1', { subject: 'Free money' }),
    ));
  });

  test('read must start false and createdAt must be the server time', async () => {
    const id = `g1_memberJoined_buyerB_${T_JOIN_B}`;
    await assertFails(setDoc(
      notificationRef(db('buyerB'), 'seller1', id),
      groupNotification('buyerB', 'memberJoined', 'g1', { read: true }),
    ));
    await assertFails(setDoc(
      notificationRef(db('buyerB'), 'seller1', id),
      groupNotification('buyerB', 'memberJoined', 'g1', { createdAt: Timestamp.fromMillis(1) }),
    ));
  });

  test('the same event cannot be stored twice', async () => {
    const f = db('buyerB');
    const id = `g1_memberJoined_buyerB_${T_JOIN_B}`;
    await assertSucceeds(setDoc(notificationRef(f, 'seller1', id), groupNotification('buyerB', 'memberJoined')));
    await assertFails(setDoc(notificationRef(f, 'seller1', id), groupNotification('buyerB', 'memberJoined')));
  });

  test('leaving and rejoining is a new event with a new id', async () => {
    const f = db('buyerB');
    const firstId = `g1_memberJoined_buyerB_${T_JOIN_B}`;
    await assertSucceeds(setDoc(notificationRef(f, 'seller1', firstId), groupNotification('buyerB', 'memberJoined')));
    const rejoinedAt = T_JOIN_B + 60_000;
    await patch('groups/g1', { 'members.buyerB.joinedAt': Timestamp.fromMillis(rejoinedAt) });
    // The old id no longer matches the real data ...
    await assertFails(setDoc(notificationRef(f, 'buyerA', firstId), groupNotification('buyerB', 'memberJoined')));
    // ... and the new join gets its own id.
    const secondId = `g1_memberJoined_buyerB_${rejoinedAt}`;
    await assertSucceeds(setDoc(notificationRef(f, 'seller1', secondId), groupNotification('buyerB', 'memberJoined')));
  });

  test('targetReached only when the group really reached its target', async () => {
    const id = `g1_targetReached_${T_UPDATED}`;
    await assertFails(setDoc(notificationRef(db('buyerB'), 'seller1', id), groupNotification('buyerB', 'targetReached')));
    await patch('groups/g1', { status: 'targetReached', totalUnits: 10 });
    await assertSucceeds(setDoc(notificationRef(db('buyerB'), 'seller1', id), groupNotification('buyerB', 'targetReached')));
    await assertSucceeds(setDoc(notificationRef(db('buyerB'), 'buyerA', id), groupNotification('buyerB', 'targetReached')));
  });

  test('reaching the target again later is a separate event', async () => {
    await patch('groups/g1', { status: 'targetReached', totalUnits: 10 });
    const first = `g1_targetReached_${T_UPDATED}`;
    await assertSucceeds(setDoc(notificationRef(db('buyerB'), 'seller1', first), groupNotification('buyerB', 'targetReached')));
    const later = T_UPDATED + 90_000;
    await patch('groups/g1', { updatedAt: Timestamp.fromMillis(later) });
    await assertSucceeds(setDoc(
      notificationRef(db('buyerB'), 'seller1', `g1_targetReached_${later}`),
      groupNotification('buyerB', 'targetReached'),
    ));
  });

  test('only the real seller can announce a seller decision', async () => {
    const id = `g2_sellerConfirmed_${T_UPDATED}`;
    const data = (actor) => groupNotification(actor, 'sellerConfirmed', 'g2', { subject: 'Full group' });
    // Not confirmed yet.
    await assertFails(setDoc(notificationRef(db('seller1'), 'buyerA', id), data('seller1')));
    await patch('groups/g2', { lifecyclePhase: 'sellerConfirmed' });
    await assertSucceeds(setDoc(notificationRef(db('seller1'), 'buyerA', id), data('seller1')));
    // A buyer or another seller cannot.
    await assertFails(setDoc(notificationRef(db('buyerB'), 'buyerA', `${id}x`), data('buyerB')));
    await assertFails(setDoc(notificationRef(db('seller2'), 'buyerB', id), data('seller2')));
    // Sellers do not notify themselves.
    await assertFails(setDoc(notificationRef(db('seller1'), 'seller1', id), data('seller1')));
  });

  test('order progress, rejection, cancellation and expiry', async () => {
    const data = (actor, type) => groupNotification(actor, type, 'g2', { subject: 'Full group' });
    await patch('groups/g2', { lifecyclePhase: 'preparing' });
    await assertSucceeds(setDoc(notificationRef(db('seller1'), 'buyerB', `g2_preparing_${T_UPDATED}`), data('seller1', 'preparing')));
    await assertFails(setDoc(notificationRef(db('seller1'), 'buyerB', `g2_delivered_${T_UPDATED}`), data('seller1', 'delivered')));

    await patch('groups/g2', { status: 'cancelled', cancelledBy: 'seller', lifecyclePhase: 'sellerRejected' });
    await assertSucceeds(setDoc(notificationRef(db('seller1'), 'buyerA', `g2_sellerRejected_${T_UPDATED}`), data('seller1', 'sellerRejected')));
    await assertFails(setDoc(notificationRef(db('seller1'), 'buyerA', `g2_groupCancelled_${T_UPDATED}`), data('seller1', 'groupCancelled')));

    await patch('groups/g1', { status: 'cancelled', cancelledBy: 'creator', lifecyclePhase: 'cancelled' });
    await assertSucceeds(setDoc(notificationRef(db('buyerA'), 'seller1', `g1_groupCancelled_${T_UPDATED}`), groupNotification('buyerA', 'groupCancelled')));
    await assertSucceeds(setDoc(notificationRef(db('buyerA'), 'buyerB', `g1_groupCancelled_${T_UPDATED}`), groupNotification('buyerA', 'groupCancelled')));
    // buyerB is not the creator.
    await assertFails(setDoc(notificationRef(db('buyerB'), 'buyerA', `g1_groupCancelled_${T_UPDATED}`), groupNotification('buyerB', 'groupCancelled')));

    await assertFails(setDoc(notificationRef(db('buyerA'), 'buyerA', 'g2_groupExpired'), data('buyerA', 'groupExpired')));
    await patch('groups/g2', { status: 'expired' });
    // Expiry is detected by whichever app sees it, so the actor may also be a receiver.
    await assertSucceeds(setDoc(notificationRef(db('buyerA'), 'buyerA', 'g2_groupExpired'), data('buyerA', 'groupExpired')));
    await assertSucceeds(setDoc(notificationRef(db('buyerA'), 'seller1', 'g2_groupExpired'), data('buyerA', 'groupExpired')));
  });

  test('group creation notifies the seller', async () => {
    await assertSucceeds(setDoc(notificationRef(db('buyerA'), 'seller1', 'g1_groupCreated'), groupNotification('buyerA', 'groupCreated')));
    await assertFails(setDoc(notificationRef(db('buyerB'), 'seller1', 'g1_groupCreated'), groupNotification('buyerB', 'groupCreated')));
    await assertFails(setDoc(notificationRef(db('buyerA'), 'buyerB', 'g1_groupCreated'), groupNotification('buyerA', 'groupCreated')));
  });

  // Replay protection: notification ids are built from the group's
  // updatedAt and the member's joinedAt, so those must not be rewritable.
  test('a member cannot bump updatedAt without a real change to re-send targetReached', async () => {
    const f = db('buyerB');
    const bumped = T_UPDATED + 1000;
    const batch = writeBatch(f);
    batch.update(doc(f, 'groups/g2'), { updatedAt: Timestamp.fromMillis(bumped) });
    batch.update(doc(f, 'promotions/p1'), { lastGroupId: 'g2' });
    await assertFails(batch.commit());
    // Even with the server time, an update that changes no member is refused.
    const empty = writeBatch(f);
    empty.update(doc(f, 'groups/g2'), { updatedAt: serverTimestamp() });
    empty.update(doc(f, 'promotions/p1'), { lastGroupId: 'g2' });
    await assertFails(empty.commit());
    // So the only valid targetReached id is still the original one.
    await assertFails(setDoc(
      notificationRef(f, 'seller1', `g2_targetReached_${bumped}`),
      groupNotification('buyerB', 'targetReached', 'g2', { subject: 'Full group' }),
    ));
  });

  test('a member who stays cannot re-stamp their own joinedAt to re-send memberJoined', async () => {
    const f = db('buyerB');
    const batch = writeBatch(f);
    batch.update(doc(f, 'groups/g1'), {
      'members.buyerB': { userName: 'Bob', qty: 2, joinedAt: Timestamp.fromMillis(T_JOIN_B + 5000) },
      updatedAt: serverTimestamp(),
    });
    batch.update(doc(f, 'promotions/p1'), { lastGroupId: 'g1' });
    await assertFails(batch.commit());
  });

  test('a non-member cannot touch a group, and a client-chosen updatedAt is refused', async () => {
    const outsider = db('buyerC');
    const batch = writeBatch(outsider);
    batch.update(doc(outsider, 'groups/g1'), { updatedAt: serverTimestamp() });
    batch.update(doc(outsider, 'promotions/p1'), { lastGroupId: 'g1' });
    await assertFails(batch.commit());

    const f = db('buyerB');
    const clientTime = writeBatch(f);
    clientTime.update(doc(f, 'groups/g1'), {
      'members.buyerB': { userName: 'Bob', qty: 3, joinedAt: Timestamp.fromMillis(T_JOIN_B) },
      totalUnits: 6,
      updatedAt: Timestamp.now(),
    });
    clientTime.update(doc(f, 'promotions/p1'), { reservedUnits: 16, lastGroupId: 'g1' });
    await assertFails(clientTime.commit());
  });

  test('anyone may announce an expiry, but only when the group really expired', async () => {
    const data = groupNotification('buyerC', 'groupExpired', 'g1', { subject: 'Rice friends' });
    await assertFails(setDoc(notificationRef(db('buyerC'), 'buyerA', 'g1_groupExpired'), data));
    await patch('groups/g1', { status: 'expired' });
    await assertSucceeds(setDoc(notificationRef(db('buyerC'), 'buyerA', 'g1_groupExpired'), data));
    await assertSucceeds(setDoc(notificationRef(db('buyerC'), 'seller1', 'g1_groupExpired'), data));
    // Still never to someone outside the group.
    await assertFails(setDoc(notificationRef(db('buyerC'), 'buyerC', 'g1_groupExpired'), data));
  });
});

// ---------------------------------------------------------------------------
describe('admin to seller and account notifications', () => {
  function promotionNotification(actorId, type) {
    return { type, actorId, promotionId: 'p1', subject: 'Rice 25kg', createdAt: serverTimestamp(), read: false };
  }

  test('promotion hidden by an admin', async () => {
    const id = `p1_promotionHidden_${T_MODERATED}`;
    await assertFails(setDoc(notificationRef(db('admin1'), 'seller1', id), promotionNotification('admin1', 'promotionHidden')));
    await patch('promotions/p1', {
      moderationStatus: 'hidden',
      isActive: false,
      moderatedBy: 'admin1',
      moderatedAt: Timestamp.fromMillis(T_MODERATED),
    });
    await assertSucceeds(setDoc(notificationRef(db('admin1'), 'seller1', id), promotionNotification('admin1', 'promotionHidden')));
    await assertFails(setDoc(notificationRef(db('admin2'), 'seller1', `${id}`), promotionNotification('admin2', 'promotionHidden')));
    await assertFails(setDoc(notificationRef(db('seller1'), 'seller1', id), promotionNotification('seller1', 'promotionHidden')));
    await assertFails(setDoc(
      notificationRef(db('admin1'), 'seller1', `p1_promotionRestored_${T_MODERATED}`),
      promotionNotification('admin1', 'promotionRestored'),
    ));
  });

  test('account suspended and reactivated', async () => {
    const data = (actor, type) => ({ type, actorId: actor, subject: '', createdAt: serverTimestamp(), read: false });
    const id = `accountSuspended_${T_SUSPENDED}`;
    await assertFails(setDoc(notificationRef(db('admin1'), 'seller1', id), data('admin1', 'accountSuspended')));
    await patch('users/seller1', {
      isSuspended: true,
      suspensionReason: 'Suspended by administrator',
      suspendedAt: Timestamp.fromMillis(T_SUSPENDED),
    });
    await assertSucceeds(setDoc(notificationRef(db('admin1'), 'seller1', id), data('admin1', 'accountSuspended')));
    await assertFails(setDoc(notificationRef(db('buyerA'), 'seller1', `${id}`), data('buyerA', 'accountSuspended')));

    const reactivatedAt = T_SUSPENDED + 1000;
    await patch('users/seller1', { isSuspended: false, updatedAt: Timestamp.fromMillis(reactivatedAt) });
    await assertSucceeds(setDoc(
      notificationRef(db('admin1'), 'seller1', `accountReactivated_${reactivatedAt}`),
      data('admin1', 'accountReactivated'),
    ));
  });
});

// ---------------------------------------------------------------------------
describe('reading and marking notifications', () => {
  beforeEach(async () => {
    await env.withSecurityRulesDisabled(async (context) => {
      await setDoc(doc(context.firestore(), 'users/buyerA/notifications/n1'), {
        type: 'memberJoined', actorId: 'buyerB', groupId: 'g1', subject: 'Rice friends',
        createdAt: Timestamp.fromMillis(T_UPDATED), read: false,
      });
    });
  });

  test('only the owner can read', async () => {
    await assertSucceeds(getDoc(doc(db('buyerA'), 'users/buyerA/notifications/n1')));
    await assertSucceeds(getDocs(collection(db('buyerA'), 'users/buyerA/notifications')));
    await assertFails(getDoc(doc(db('buyerB'), 'users/buyerA/notifications/n1')));
    await assertFails(getDoc(doc(db('admin1'), 'users/buyerA/notifications/n1')));
  });

  test('the owner can only mark as read', async () => {
    const ref = doc(db('buyerA'), 'users/buyerA/notifications/n1');
    await assertFails(updateDoc(ref, { subject: 'changed' }));
    await assertFails(updateDoc(doc(db('buyerB'), 'users/buyerA/notifications/n1'), { read: true, readAt: serverTimestamp() }));
    await assertSucceeds(updateDoc(ref, { read: true, readAt: serverTimestamp() }));
    await assertFails(deleteDoc(ref));
  });
});

// ---------------------------------------------------------------------------
describe('admin_notifications', () => {
  async function submitForReview() {
    await patch('users/seller1', {
      verificationState: 'inReview',
      verificationSubmittedAt: Timestamp.fromMillis(T_SUBMITTED),
    });
  }

  function adminNotification(actorId) {
    return { type: 'verificationSubmitted', actorId, subject: 'Sam Store', createdAt: serverTimestamp(), readBy: [] };
  }

  const id = `verificationSubmitted_seller1_${T_SUBMITTED}`;

  test('a seller in review can notify the admins once', async () => {
    await assertFails(setDoc(doc(db('seller1'), 'admin_notifications', id), adminNotification('seller1')));
    await submitForReview();
    await assertSucceeds(setDoc(doc(db('seller1'), 'admin_notifications', id), adminNotification('seller1')));
    await assertFails(setDoc(doc(db('seller1'), 'admin_notifications', id), adminNotification('seller1')));
    await assertFails(setDoc(doc(db('buyerA'), 'admin_notifications', 'x'), adminNotification('buyerA')));
  });

  test('only admins can read, each admin has their own read status', async () => {
    await submitForReview();
    await assertSucceeds(setDoc(doc(db('seller1'), 'admin_notifications', id), adminNotification('seller1')));
    await assertFails(getDoc(doc(db('seller1'), 'admin_notifications', id)));
    await assertFails(getDocs(collection(db('buyerA'), 'admin_notifications')));
    await assertSucceeds(getDocs(collection(db('admin1'), 'admin_notifications')));

    const ref1 = doc(db('admin1'), 'admin_notifications', id);
    await assertFails(updateDoc(ref1, { readBy: arrayUnion('admin2') }));
    await assertSucceeds(updateDoc(ref1, { readBy: arrayUnion('admin1') }));
    await assertSucceeds(updateDoc(doc(db('admin2'), 'admin_notifications', id), { readBy: arrayUnion('admin2') }));
    await assertFails(updateDoc(ref1, { readBy: ['admin1'] }));
    await assertFails(deleteDoc(ref1));
  });
});

// ---------------------------------------------------------------------------
describe('fix A: sellers cannot verify themselves', () => {
  test('a seller cannot set verified or changesRequired', async () => {
    const ref = doc(db('seller1'), 'users/seller1');
    await assertFails(updateDoc(ref, { verificationState: 'verified' }));
    await assertFails(updateDoc(ref, { verificationState: 'changesRequired' }));
  });

  test('submitVerification still works, also when resubmitting', async () => {
    const ref = doc(db('seller1'), 'users/seller1');
    const submit = {
      storeName: 'Sam Store',
      storeAddress: 'Algiers',
      email: 'sam@example.com',
      phoneNumber: '0555',
      businessType: 'Registered retailer',
      registrationNumber: 'RC',
      taxId: 'NIF',
      verificationState: 'inReview',
      verificationSubmittedAt: serverTimestamp(),
      updatedAt: serverTimestamp(),
    };
    await assertSucceeds(updateDoc(ref, submit));
    // Submitting again while already in review would re-stamp the time and
    // notify every admin again, so it is refused.
    await assertFails(updateDoc(ref, submit));
    await assertFails(updateDoc(ref, { verificationSubmittedAt: serverTimestamp() }));
    // Back to unverified, or a fake submission time, is refused.
    await assertFails(updateDoc(ref, { verificationState: 'unverified' }));
    await assertFails(updateDoc(ref, { verificationSubmittedAt: Timestamp.fromMillis(1) }));
    // Normal edits while in review still work (the time is not touched).
    await assertSucceeds(updateDoc(ref, { storeName: 'Sam Store 2', updatedAt: serverTimestamp() }));
  });

  test('resubmitting after an admin asked for changes still works', async () => {
    await patch('users/seller1', {
      verificationState: 'changesRequired',
      verificationSubmittedAt: Timestamp.fromMillis(T_SUBMITTED),
    });
    await assertSucceeds(updateDoc(doc(db('seller1'), 'users/seller1'), {
      verificationState: 'inReview',
      verificationSubmittedAt: serverTimestamp(),
      updatedAt: serverTimestamp(),
    }));
  });

  test('normal profile edits and document uploads still work', async () => {
    const ref = doc(db('seller1'), 'users/seller1');
    await assertSucceeds(setDoc(ref, { storeName: 'New name', updatedAt: serverTimestamp() }, { merge: true }));
    await assertSucceeds(updateDoc(ref, { registrationDocUploaded: true, updatedAt: serverTimestamp() }));
    await assertSucceeds(updateDoc(ref, { fcmTokens: arrayUnion('token-1') }));
  });

  test('sign-up cannot start as verified', async () => {
    await assertFails(setDoc(doc(db('newSeller'), 'users/newSeller'), { role: 'seller', fullName: 'N', verificationState: 'verified' }));
    await assertSucceeds(setDoc(doc(db('newSeller'), 'users/newSeller'), { role: 'seller', fullName: 'N' }));
  });

  test('isVerifiedSeller on promotions needs a verified seller', async () => {
    const promotion = {
      sellerId: 'seller1', title: 'Oil', stock: 10, basePrice: 500, reservedUnits: 0,
      lastGroupId: '', isActive: true, tiers: [],
    };
    await assertFails(setDoc(doc(db('seller1'), 'promotions/p2'), { ...promotion, isVerifiedSeller: true }));
    await assertSucceeds(setDoc(doc(db('seller1'), 'promotions/p2'), { ...promotion, isVerifiedSeller: false }));
    await assertFails(updateDoc(doc(db('seller1'), 'promotions/p2'), { isVerifiedSeller: true }));
    await assertSucceeds(updateDoc(doc(db('seller1'), 'promotions/p2'), { title: 'Olive oil', updatedAt: serverTimestamp() }));
  });
});

// ---------------------------------------------------------------------------
describe('user profiles and push data', () => {
  test('the uid field can only ever be the owner\'s uid', async () => {
    await assertFails(updateDoc(doc(db('buyerA'), 'users/buyerA'), { uid: 'buyerB' }));
    await assertSucceeds(updateDoc(doc(db('buyerA'), 'users/buyerA'), { uid: 'buyerA' }));
    await assertFails(setDoc(doc(db('newUser'), 'users/newUser'), { uid: 'buyerA', role: 'customer', fullName: 'N' }));
    await assertSucceeds(setDoc(doc(db('newUser'), 'users/newUser'), { uid: 'newUser', role: 'customer', fullName: 'N' }));
  });

  test('a user keeps their own push tokens and language, nobody else can', async () => {
    const own = doc(db('buyerA'), 'users/buyerA');
    await assertSucceeds(updateDoc(own, { fcmTokens: arrayUnion('token-a'), pushLocale: 'ar', updatedAt: serverTimestamp() }));
    await assertFails(updateDoc(doc(db('buyerB'), 'users/buyerA'), { fcmTokens: arrayUnion('token-b') }));
  });

  test('push receipts are backend-only', async () => {
    await env.withSecurityRulesDisabled(async (context) => {
      await setDoc(doc(context.firestore(), 'push_receipts/buyerA__n1'), { status: 'sent' });
    });
    await assertFails(getDoc(doc(db('buyerA'), 'push_receipts/buyerA__n1')));
    await assertFails(setDoc(doc(db('buyerA'), 'push_receipts/buyerA__n2'), { status: 'sent' }));
    await assertFails(getDoc(doc(db('admin1'), 'push_receipts/buyerA__n1')));
  });
});

// ---------------------------------------------------------------------------
describe('fix B: buyer_requests', () => {
  function request(buyerId, buyerName, extra = {}) {
    return {
      buyerId, buyerName, productName: 'Laptop', description: 'Any brand', category: 'Electronics',
      condition: 'New', participantGoal: 3, initialQuantity: 1, targetQuantity: 5,
      wilaya: 'Algiers', city: 'Bab Ezzouar', deliveryAvailable: true, deadline: FUTURE,
      status: 'active', moderationStatus: 'visible', createdAt: serverTimestamp(), updatedAt: serverTimestamp(),
      ...extra,
    };
  }

  test('a buyer can publish a valid request', async () => {
    await assertSucceeds(setDoc(doc(db('buyerA'), 'buyer_requests/r1'), request('buyerA', 'Alice')));
    await assertSucceeds(setDoc(doc(db('buyerA'), 'buyer_requests/r2'), request('buyerA', 'Alice', { deadline: null })));
    await assertSucceeds(getDoc(doc(db('seller1'), 'buyer_requests/r1')));
  });

  test('invalid or foreign requests are refused', async () => {
    await assertFails(setDoc(doc(db('buyerA'), 'buyer_requests/r1'), request('buyerB', 'Bob')));
    await assertFails(setDoc(doc(db('buyerA'), 'buyer_requests/r1'), request('buyerA', 'Someone else')));
    await assertFails(setDoc(doc(db('seller1'), 'buyer_requests/r1'), request('seller1', 'Sam Seller')));
    await assertFails(setDoc(doc(db('buyerA'), 'buyer_requests/r1'), request('buyerA', 'Alice', { status: 'approved' })));
    await assertFails(setDoc(doc(db('buyerA'), 'buyer_requests/r1'), request('buyerA', 'Alice', { initialQuantity: 9 })));
    await assertFails(setDoc(doc(db('buyerA'), 'buyer_requests/r1'), request('buyerA', 'Alice', { extra: 'x' })));
    await assertSucceeds(setDoc(doc(db('buyerA'), 'buyer_requests/r1'), request('buyerA', 'Alice')));
    await assertFails(updateDoc(doc(db('buyerA'), 'buyer_requests/r1'), { productName: 'Phone' }));
    await assertFails(deleteDoc(doc(db('buyerA'), 'buyer_requests/r1')));
  });
});

// ---------------------------------------------------------------------------
describe('existing CoDeal actions still work', () => {
  test('a buyer joins a group (same writes as joinGroup)', async () => {
    const f = db('buyerC');
    const batch = writeBatch(f);
    batch.update(doc(f, 'groups/g1'), {
      'members.buyerC': { userName: 'Cara', qty: 2, joinedAt: Timestamp.now() },
      memberIds: ['buyerA', 'buyerB', 'buyerC'],
      targetUnits: 10,
      participantGoal: 4,
      totalUnits: 7,
      status: 'forming',
      updatedAt: serverTimestamp(),
    });
    batch.update(doc(f, 'promotions/p1'), { reservedUnits: 17, lastGroupId: 'g1' });
    await assertSucceeds(batch.commit());
  });

  test('a member adds quantity, keeping their joinedAt (same writes as joinGroup)', async () => {
    const f = db('buyerB');
    const batch = writeBatch(f);
    batch.update(doc(f, 'groups/g1'), {
      members: {
        buyerA: { userName: 'Alice', qty: 3, joinedAt: Timestamp.fromMillis(T_JOIN_A) },
        buyerB: { userName: 'Bob', qty: 4, joinedAt: Timestamp.fromMillis(T_JOIN_B) },
      },
      memberIds: ['buyerA', 'buyerB'],
      targetUnits: 10,
      participantGoal: 4,
      totalUnits: 7,
      status: 'forming',
      updatedAt: serverTimestamp(),
    });
    batch.update(doc(f, 'promotions/p1'), { reservedUnits: 17, lastGroupId: 'g1' });
    await assertSucceeds(batch.commit());
  });

  test('a member leaves partly (same writes as leaveGroup)', async () => {
    const f = db('buyerB');
    const batch = writeBatch(f);
    batch.update(doc(f, 'groups/g1'), {
      members: {
        buyerA: { userName: 'Alice', qty: 3, joinedAt: Timestamp.fromMillis(T_JOIN_A) },
        buyerB: { userName: 'Bob', qty: 1, joinedAt: Timestamp.fromMillis(T_JOIN_B) },
      },
      memberIds: ['buyerA', 'buyerB'],
      targetUnits: 10,
      participantGoal: 4,
      totalUnits: 4,
      creatorId: 'buyerA',
      creatorName: 'Alice',
      status: 'forming',
      updatedAt: serverTimestamp(),
    });
    batch.update(doc(f, 'promotions/p1'), { reservedUnits: 14, lastGroupId: 'g1' });
    await assertSucceeds(batch.commit());
  });

  test('the creator leaves completely and the group gets a new creator', async () => {
    const f = db('buyerA');
    const batch = writeBatch(f);
    batch.update(doc(f, 'groups/g1'), {
      members: { buyerB: { userName: 'Bob', qty: 2, joinedAt: Timestamp.fromMillis(T_JOIN_B) } },
      memberIds: ['buyerB'],
      targetUnits: 10,
      participantGoal: 4,
      totalUnits: 2,
      creatorId: 'buyerB',
      creatorName: 'Bob',
      status: 'forming',
      updatedAt: serverTimestamp(),
    });
    batch.update(doc(f, 'promotions/p1'), { reservedUnits: 12, lastGroupId: 'g1' });
    await assertSucceeds(batch.commit());
  });

  test('a member leaves a full group and it goes back to forming', async () => {
    await patch('groups/g2', { lifecyclePhase: 'awaitingSeller' });
    const f = db('buyerB');
    const batch = writeBatch(f);
    batch.update(doc(f, 'groups/g2'), {
      members: {
        buyerA: { userName: 'Alice', qty: 5, joinedAt: Timestamp.fromMillis(T_JOIN_A) },
        buyerB: { userName: 'Bob', qty: 3, joinedAt: Timestamp.fromMillis(T_JOIN_B) },
      },
      memberIds: ['buyerA', 'buyerB'],
      targetUnits: 10,
      participantGoal: 4,
      totalUnits: 8,
      creatorId: 'buyerA',
      creatorName: 'Alice',
      status: 'forming',
      lifecyclePhase: 'forming',
      updatedAt: serverTimestamp(),
    });
    batch.update(doc(f, 'promotions/p1'), { reservedUnits: 13, lastGroupId: 'g2' });
    await assertSucceeds(batch.commit());
  });

  test('the seller confirms a full group (same writes as approveGroup)', async () => {
    const f = db('seller1');
    const batch = writeBatch(f);
    batch.update(doc(f, 'groups/g2'), { lifecyclePhase: 'sellerConfirmed', updatedAt: serverTimestamp() });
    batch.update(doc(f, 'promotions/p1'), { lastGroupId: 'g2' });
    await assertSucceeds(batch.commit());
  });

  test('the seller moves an order to the next phase (same writes as advanceOrderPhase)', async () => {
    await patch('groups/g2', { lifecyclePhase: 'sellerConfirmed' });
    const f = db('seller1');
    const batch = writeBatch(f);
    batch.update(doc(f, 'groups/g2'), { lifecyclePhase: 'orderConfirmed', updatedAt: serverTimestamp() });
    batch.update(doc(f, 'promotions/p1'), { lastGroupId: 'g2' });
    await assertSucceeds(batch.commit());
    // A phone-chosen updatedAt is refused.
    const bad = writeBatch(f);
    bad.update(doc(f, 'groups/g2'), { lifecyclePhase: 'preparing', updatedAt: Timestamp.now() });
    bad.update(doc(f, 'promotions/p1'), { lastGroupId: 'g2' });
    await assertFails(bad.commit());
  });

  test('an overdue group is expired by anyone (same writes as _expireGroup)', async () => {
    await patch('groups/g1', { deadline: Timestamp.fromMillis(Date.now() - 60_000) });
    const f = db('buyerC');
    const batch = writeBatch(f);
    batch.update(doc(f, 'groups/g1'), { status: 'expired' });
    batch.update(doc(f, 'promotions/p1'), { reservedUnits: 10, lastGroupId: 'g1' });
    await assertSucceeds(batch.commit());
  });

  test('the creator cancels a group (same writes as cancelGroup)', async () => {
    const f = db('buyerA');
    const batch = writeBatch(f);
    batch.update(doc(f, 'groups/g1'), {
      status: 'cancelled', cancelledBy: 'creator', lifecyclePhase: 'cancelled', updatedAt: serverTimestamp(),
    });
    batch.update(doc(f, 'promotions/p1'), { reservedUnits: increment(-5), lastGroupId: 'g1' });
    await assertSucceeds(batch.commit());
  });

  test('cancelling with a phone-chosen updatedAt is refused', async () => {
    const f = db('buyerA');
    const batch = writeBatch(f);
    batch.update(doc(f, 'groups/g1'), {
      status: 'cancelled', cancelledBy: 'creator', lifecyclePhase: 'cancelled', updatedAt: Timestamp.now(),
    });
    batch.update(doc(f, 'promotions/p1'), { reservedUnits: increment(-5), lastGroupId: 'g1' });
    await assertFails(batch.commit());
  });

  test('an admin suspends and reactivates an account', async () => {
    const ref = doc(db('admin1'), 'users/buyerA');
    await assertSucceeds(updateDoc(ref, {
      isSuspended: true, suspensionReason: 'Suspended by administrator',
      suspendedAt: serverTimestamp(), updatedAt: serverTimestamp(),
    }));
    await assertSucceeds(updateDoc(ref, {
      isSuspended: false, suspensionReason: deleteField(), suspendedAt: deleteField(), updatedAt: serverTimestamp(),
    }));
  });

  test('an admin hides a promotion', async () => {
    await assertSucceeds(updateDoc(doc(db('admin1'), 'promotions/p1'), {
      isActive: false, moderationStatus: 'hidden', moderatedBy: 'admin1',
      moderatedAt: serverTimestamp(), updatedAt: serverTimestamp(),
    }));
  });
});
