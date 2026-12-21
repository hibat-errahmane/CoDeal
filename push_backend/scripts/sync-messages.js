#!/usr/bin/env node
// Copies the notification texts (keys starting with "notif") from the
// Flutter app's lib/l10n/app_en.arb and app_ar.arb into src/messages.json,
// so push notifications use exactly the same English and Arabic wording as
// the in-app notification list.
//
// Run it from push_backend/ after changing those texts in the app:
//   npm run sync-messages
'use strict';

const fs = require('node:fs');
const path = require('node:path');

const l10nDir = path.resolve(__dirname, '..', '..', 'lib', 'l10n');
const output = path.resolve(__dirname, '..', 'src', 'messages.json');

function extract(locale) {
  const file = path.join(l10nDir, `app_${locale}.arb`);
  const arb = JSON.parse(fs.readFileSync(file, 'utf8'));
  const texts = {};
  for (const [key, value] of Object.entries(arb)) {
    if (/^notif[A-Z]/.test(key) && typeof value === 'string') {
      texts[key] = value;
    }
  }
  return texts;
}

function build() {
  return { en: extract('en'), ar: extract('ar') };
}

if (require.main === module) {
  const messages = build();
  fs.writeFileSync(output, `${JSON.stringify(messages, null, 2)}\n`, 'utf8');
  console.log(
    `Wrote ${Object.keys(messages.en).length} English and ` +
      `${Object.keys(messages.ar).length} Arabic texts to ${output}`,
  );
}

module.exports = { build, l10nDir };
