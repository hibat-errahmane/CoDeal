'use strict';

const express = require('express');
const { validateItem } = require('./validate');
const { pushRecord } = require('./push');

const DEFAULTS = {
  // A record older than this is not pushed any more. The app's offline
  // outbox gives up a little earlier (23 h).
  maxAgeMs: 24 * 60 * 60 * 1000,
  maxItemsPerRequest: 50,
  rateLimitPerMinute: 30,
};

/**
 * Creates the HTTP app. All Firebase access is passed in, so tests can use
 * the emulators and a fake FCM sender.
 *
 * @param {object} deps
 * @param {FirebaseFirestore.Firestore} deps.db
 * @param {{verifyIdToken: Function}} deps.auth
 * @param {(message: object) => Promise<{responses: Array}>} deps.sendMulticast
 * @param {() => number} [deps.now]
 * @param {Console} [deps.logger]
 */
function createApp(deps) {
  const options = { ...DEFAULTS, ...deps.options };
  const now = deps.now ?? (() => Date.now());
  const logger = deps.logger ?? console;
  const { db, auth, sendMulticast } = deps;

  const app = express();
  app.disable('x-powered-by');
  app.use(express.json({ limit: '32kb' }));

  // Used by Render's health check and by the app to wake the server early.
  app.get(['/', '/health'], (_req, res) => {
    res.json({ ok: true, service: 'codeal-push-backend' });
  });

  const hits = new Map();
  function rateLimited(uid) {
    const minute = Math.floor(now() / 60000);
    const entry = hits.get(uid);
    if (!entry || entry.minute !== minute) {
      hits.set(uid, { minute, count: 1 });
      if (hits.size > 10000) hits.clear();
      return false;
    }
    entry.count += 1;
    return entry.count > options.rateLimitPerMinute;
  }

  app.post('/push', async (req, res) => {
    // 1. Who is calling? Only a valid, non-revoked Firebase ID token counts.
    const header = req.get('authorization') ?? '';
    const match = /^Bearer (.+)$/.exec(header);
    if (!match) return res.status(401).json({ error: 'missing_token' });

    let callerUid;
    try {
      const decoded = await auth.verifyIdToken(match[1], true);
      callerUid = decoded.uid;
    } catch (error) {
      logger.warn(`[push] rejected token: ${error.code ?? error.message}`);
      return res.status(401).json({ error: 'invalid_token' });
    }

    if (rateLimited(callerUid)) {
      return res.status(429).json({ error: 'rate_limited' });
    }

    const items = req.body?.items;
    if (!Array.isArray(items) || items.length === 0) {
      return res.status(400).json({ error: 'no_items' });
    }
    if (items.length > options.maxItemsPerRequest) {
      return res.status(400).json({ error: 'too_many_items' });
    }

    // 2. Validate and push each record on its own, so one bad item does
    //    not block the others.
    const results = [];
    for (const item of items) {
      const base = {
        notificationId: item?.notificationId ?? null,
        recipientId: item?.admin === true ? null : item?.recipientId ?? null,
        admin: item?.admin === true,
      };
      try {
        const nowMs = now();
        const check = await validateItem({
          db,
          callerUid,
          item,
          nowMs,
          maxAgeMs: options.maxAgeMs,
        });
        if (!check.ok) {
          results.push({ ...base, status: check.status, reason: check.reason });
          continue;
        }
        const outcome = await pushRecord({
          db,
          sendMulticast,
          logger,
          callerUid,
          item,
          record: check.record,
          type: check.type,
          nowMs,
        });
        results.push({ ...base, ...outcome });
      } catch (error) {
        logger.error(`[push] ${base.notificationId}: ${error.stack ?? error}`);
        results.push({ ...base, status: 'retry', reason: 'server_error' });
      }
    }

    const summary = results.map((r) => r.status).join(',');
    logger.log(`[push] caller=${callerUid} items=${items.length} -> ${summary}`);
    return res.json({ results });
  });

  app.use((_req, res) => res.status(404).json({ error: 'not_found' }));

  return app;
}

module.exports = { createApp, DEFAULTS };
