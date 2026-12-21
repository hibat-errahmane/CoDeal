'use strict';

// Builds the push title and body in the recipient's language.
// The texts come from the app's lib/l10n/*.arb files (see
// scripts/sync-messages.js), so a push reads exactly like the same
// notification in the in-app list.

const messages = require('./messages.json');

const SUPPORTED_LOCALES = ['en', 'ar'];

// Firestore `type` value -> the key prefix used in the .arb files.
const KEY_BY_TYPE = {
  groupCreated: 'notifGroupCreated',
  memberJoined: 'notifMemberJoined',
  targetReached: 'notifTargetReached',
  sellerConfirmed: 'notifSellerConfirmed',
  sellerRejected: 'notifSellerRejected',
  orderConfirmed: 'notifOrderConfirmed',
  preparing: 'notifPreparing',
  delivered: 'notifDelivered',
  completed: 'notifCompleted',
  groupCancelled: 'notifGroupCancelled',
  groupExpired: 'notifGroupExpired',
  promotionHidden: 'notifPromotionHidden',
  promotionRestored: 'notifPromotionRestored',
  accountSuspended: 'notifAccountSuspended',
  accountReactivated: 'notifAccountReactivated',
  verificationSubmitted: 'notifVerificationSubmitted',
};

function normalizeLocale(value) {
  const code = typeof value === 'string' ? value.toLowerCase().slice(0, 2) : '';
  return SUPPORTED_LOCALES.includes(code) ? code : 'en';
}

function fill(template, subject) {
  return template.replace(/\{subject\}/g, subject);
}

/**
 * @param {string} type      Firestore notification type
 * @param {string} subject   group name / promotion title / store name
 * @param {string} locale    'en' or 'ar' (anything else falls back to 'en')
 * @returns {{title: string, body: string}}
 */
function buildMessage(type, subject, locale) {
  const texts = messages[normalizeLocale(locale)];
  const prefix = KEY_BY_TYPE[type] || 'notifUnknown';
  const safeSubject = String(subject ?? '').slice(0, 120);
  return {
    title: fill(texts[`${prefix}Title`] ?? texts.notifUnknownTitle, safeSubject),
    body: fill(texts[`${prefix}Body`] ?? texts.notifUnknownBody, safeSubject),
  };
}

module.exports = { buildMessage, normalizeLocale, KEY_BY_TYPE, SUPPORTED_LOCALES };
