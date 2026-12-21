# CoDeal push backend

A small Node.js server that sends **FCM push notifications** for CoDeal's
existing in-app notifications. It runs outside Firebase (on Render's free
plan), so the Firebase project stays on the free **Spark** plan: no Blaze,
no Cloud Functions, no billing.

## How it works

1. A user does something in the app (for example joins a group). The app
   saves the action and writes the in-app notification records to
   `users/{uid}/notifications/{id}` exactly as before. `firestore.rules`
   checks each record (real event, real sender, real recipient).
2. The app saves a small "push request" on the phone and sends it to this
   server: `POST /push` with the user's Firebase ID token and the ids of the
   records it just wrote. Nothing else: no recipient list, no text.
3. The server:
   - verifies the ID token with the Admin SDK (signature, expiry, revoked);
   - reads each record with the Admin SDK and refuses it unless it exists,
     was created by the caller, is less than 24 hours old, and its
     recipient still belongs to the group / promotion / account. Seller
     order events must come from the promotion's seller, verification
     requests from a seller, and "group expired" (which any app may detect)
     only while the group really is expired. The real authority check is
     `firestore.rules`, which accepts a record only for a real event;
     these checks only re-confirm facts that cannot change later;
   - claims it in `push_receipts/{recipient}__{id}` inside a transaction,
     so two requests for the same record never send at the same time;
   - writes the title and text in the recipient's language (`pushLocale`,
     English or Arabic, same wording as `lib/l10n/*.arb`);
   - sends it to all of the recipient's tokens (`users/{uid}.fcmTokens`) on
     the existing Android channel `co_deal_default`;
   - records, per device, which tokens FCM accepted (`delivered`) or
     refused for good (`failed`) right after each FCM answer, so a retry
     only sends to devices that still need it;
   - removes tokens that FCM reports as no longer registered.
4. Android shows the push in the notification bar when CoDeal is in the
   background or closed. Tapping it opens the right screen.

If the sender is offline or the server is asleep, the request stays saved on
the sender's phone and is retried (app start, return to foreground, sign-in,
and a timer while the app is open) for up to 23 hours. The server's receipts
make sure a retry does not resend to devices that already got the push.

### Delivery guarantee (honest version)

**At least once per device, never knowingly twice. Not exactly-once.**

- Every FCM answer is saved to the receipt immediately (`delivered`,
  `failed`, stored as one-way hashes, never raw tokens).
- If some devices fail temporarily, the receipt becomes `partial`, the claim
  is released, and the app's retry sends **only to those devices**.
- If the server crashes mid-attempt, its claim expires after 2 minutes and
  the next attempt continues from what was saved.
- The one gap: a crash in the split second **after FCM accepted** a message
  and **before** that was saved. The next attempt cannot know the device
  got it and sends it again. Each push carries the record id as the Android
  notification `tag` (and an APNs collapse id), so the phone **replaces** the
  first notification instead of showing a second one. The phone may make
  its sound again.
- A user with several phones gets the notification on each phone, as with
  any app.

### Receipt states

| `push_receipts` status | Meaning |
|---|---|
| `sending` | an attempt holds the claim (`claimId`, `claimedAt`) |
| `partial` | some devices still need it; the claim is released for a retry |
| `sent` | every device got it or failed for good; never sent again |

### Answers

| Status | Meaning | App keeps retrying? |
|---|---|---|
| `sent` | pushed (or the recipient has no device) | no |
| `duplicate` | already pushed earlier | no |
| `rejected` | not allowed (reason in `reason`) | no |
| `retry` | record not synced yet, some devices failed temporarily (`partial`), another request is pushing it (`in_progress`), or our claim expired (`claim_lost`) | yes |

## Files

| File | Purpose |
|---|---|
| `src/server.js` | Starts the server, loads the service account from the environment |
| `src/app.js` | HTTP routes: `GET /health`, `POST /push`, ID-token check, rate limit |
| `src/validate.js` | Checks each notification record and the caller |
| `src/push.js` | Claims and per-device receipts (`push_receipts`), FCM send, token clean-up |
| `src/messages.js`, `src/messages.json` | English and Arabic texts, copied from `lib/l10n/*.arb` |
| `scripts/sync-messages.js` | `npm run sync-messages` re-copies the texts after you change them in the app |
| `test/push.test.js` | 31 tests on the Firebase emulators with a fake FCM |
| `firebase.json` | Emulator ports for the tests only |
| `.env.example` | Template for local settings. Copy to `.env` (git-ignored) |

## Credentials: never in Git, never in a chat

The server needs a Firebase **service-account key** (a JSON file from
Firebase Console → Project settings → Service accounts). It gives full admin
access to the project, so:

- keep the file **outside** the project folder on your computer;
- never commit it (`.gitignore` blocks `.env` and `*service-account*.json`);
- never paste it into a chat, an issue or a screenshot;
- on Render, paste it only into Render's secret settings.

If a key ever leaks, delete it in Google Cloud Console → IAM & Admin →
Service accounts → your account → Keys, and generate a new one.

## Run locally

Needs Node.js 20 or newer.

```bash
cd push_backend
npm install
cp .env.example .env        # Windows: copy .env.example .env
# edit .env: GOOGLE_APPLICATION_CREDENTIALS = path to your key file
npm run dev
```

Check it: open http://localhost:8080/health. It should show
`{"ok":true,"service":"codeal-push-backend"}`.

The local run is for checking that your key and settings work. For phone
tests use the Render URL: Android refuses plain `http://` addresses by
default, and CoDeal's Android settings are not changed to allow them.

## Tests

Needs Java 25 or newer (for the Firebase emulators).

```bash
cd push_backend
npm install
npm test
```

No real project or key is used: the tests start the Firestore and Auth
emulators with the demo project `demo-codeal` and replace FCM with a fake.

## Deploy on Render (free)

1. Render dashboard → **New** → **Web Service** → connect the GitHub repository.
2. **Root Directory:** `push_backend`
3. **Runtime:** Node. **Build Command:** `npm ci --omit=dev`. **Start Command:** `npm start`.
4. **Instance type:** Free.
5. **Environment:**
   - `FIREBASE_SERVICE_ACCOUNT_JSON` = the whole contents of the key file (secret), **or**
     add a **Secret File** named `firebase-service-account.json` and set
     `GOOGLE_APPLICATION_CREDENTIALS` = `/etc/secrets/firebase-service-account.json`
   - `EXPECTED_PROJECT_ID` = `codeal-352d0`
   - `NODE_VERSION` = `22`
6. **Health Check Path:** `/health`
7. Deploy, then open `https://<your-service>.onrender.com/health`.

Run the app with `--dart-define=PUSH_BACKEND_URL=https://<your-service>.onrender.com`.

## Limitations of the free Render plan

- **It sleeps.** A free web service stops after 15 minutes without requests
  and needs about a minute to wake up. The first push after a quiet period
  can therefore arrive up to about a minute late. The app reduces this by
  calling `/health` when it starts (so the server wakes while the user is
  browsing) and by waiting up to 75 seconds per request; if that is not
  enough, the request is retried later.
- **750 free hours per month** per workspace. One service that sleeps when
  idle stays within this.
- **No guaranteed uptime.** If Render is down, requests wait on the sender's
  phone and are retried for up to 23 hours. In-app notifications are not
  affected.

## Other limitations

- The push is requested by the **sender's** phone. If that phone never comes
  back online within 23 hours, no push is sent (the in-app notification
  still exists once the write syncs).
- Android does not deliver pushes to an app the user has **force-stopped**
  (Settings → Apps → Force stop, or aggressive battery savers on some
  phones) until it is opened again. This is the same for every app.
- iOS needs an Apple developer account and an APNs key in Firebase. The
  server already sends an `apns` section, but iOS was not set up or tested.
- Registration tokens are deprecated by Google in favour of Firebase
  Installation IDs but still work. Moving to FIDs later only changes the
  token code in the app and `tokens` → `fids` here.
