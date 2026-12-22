'use strict';

// Entry point used locally (`npm run dev`) and on Render (`npm start`).
//
// Credentials (never commit them):
//   * FIREBASE_SERVICE_ACCOUNT_JSON  the service-account JSON as one env var, or
//   * GOOGLE_APPLICATION_CREDENTIALS path to the JSON file (for example a
//     Render "Secret File" at /etc/secrets/firebase-service-account.json).
// EXPECTED_PROJECT_ID (default codeal-352d0) stops the server if the key
// belongs to another Firebase project.

const { initializeApp, cert, applicationDefault } = require('firebase-admin/app');
const { getAuth } = require('firebase-admin/auth');
const { getFirestore } = require('firebase-admin/firestore');
const { getMessaging } = require('firebase-admin/messaging');
const { createApp } = require('./app');

// JSON.parse error messages quote part of the input, which here is the
// private key. Never let them reach the logs.
function parseSecretJson(text, source) {
  try {
    const json = JSON.parse(text);
    if (!json || typeof json !== 'object') throw new Error('not an object');
    return json;
  } catch {
    throw new Error(`${source} is not a valid service-account JSON.`);
  }
}

function loadCredential() {
  const raw = process.env.FIREBASE_SERVICE_ACCOUNT_JSON;
  if (raw && raw.trim()) {
    const json = parseSecretJson(raw, 'FIREBASE_SERVICE_ACCOUNT_JSON');
    return { credential: cert(json), projectId: json.project_id };
  }
  if (process.env.GOOGLE_APPLICATION_CREDENTIALS) {
    let text;
    try {
      text = require('node:fs').readFileSync(
        process.env.GOOGLE_APPLICATION_CREDENTIALS,
        'utf8',
      );
    } catch {
      throw new Error('The file in GOOGLE_APPLICATION_CREDENTIALS cannot be read.');
    }
    const json = parseSecretJson(text, 'The file in GOOGLE_APPLICATION_CREDENTIALS');
    return { credential: applicationDefault(), projectId: json.project_id };
  }
  throw new Error(
    'No Firebase credentials. Set FIREBASE_SERVICE_ACCOUNT_JSON or ' +
      'GOOGLE_APPLICATION_CREDENTIALS (see push_backend/README.md).',
  );
}

function main() {
  const expected = process.env.EXPECTED_PROJECT_ID || 'codeal-352d0';
  const { credential, projectId } = loadCredential();
  if (projectId !== expected) {
    throw new Error(
      `The service account is for project "${projectId}", expected "${expected}".`,
    );
  }

  const firebaseApp = initializeApp({ credential, projectId });
  const messaging = getMessaging(firebaseApp);
  const app = createApp({
    db: getFirestore(firebaseApp),
    auth: getAuth(firebaseApp),
    sendMulticast: (message) => messaging.sendEachForMulticast(message),
  });

  const port = Number(process.env.PORT) || 8080;
  app.listen(port, () => {
    console.log(`CoDeal push backend listening on port ${port} (project ${projectId})`);
  });
}

try {
  main();
} catch (error) {
  console.error(`[startup] ${error.message}`);
  process.exit(1);
}
