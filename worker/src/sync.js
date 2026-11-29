/**
 * Authenticated user cloud sync and protected admin diagnostic endpoints.
 */

import { verifyGoogleAuth, isAdminAuthorized } from './auth.js';
import { jsonResponse } from './cors.js';
import { handleScheduled } from './cron.js';
import { decryptKVData, encryptKVData } from './crypto.js';

export async function handleUserSyncPost(request, env, origin) {
  try {
    const { email, profile, settings, streakData } = await request.json();
    if (!email) {
      return jsonResponse({ error: 'Email required' }, 400, origin, env.ALLOWED_ORIGIN);
    }

    const authCheck = await verifyGoogleAuth(request, email);
    if (!authCheck.ok) {
      return jsonResponse({ error: authCheck.error }, authCheck.status, origin, env.ALLOWED_ORIGIN);
    }

    const userData = {
      profile,
      settings,
      streakData,
      updatedAt: new Date().toISOString(),
    };
    await env.PUSH_SUBSCRIPTIONS.put(
      `user:${authCheck.email}`,
      await encryptKVData(userData, env)
    );
    return jsonResponse({ success: true, updatedAt: userData.updatedAt }, 200, origin, env.ALLOWED_ORIGIN);
  } catch (err) {
    return jsonResponse({ error: err.message }, 500, origin, env.ALLOWED_ORIGIN);
  }
}

export async function handleUserSyncGet(request, url, env, origin) {
  try {
    const email = url.searchParams.get('email');
    if (!email) {
      return jsonResponse({ error: 'Email required' }, 400, origin, env.ALLOWED_ORIGIN);
    }

    const authCheck = await verifyGoogleAuth(request, email);
    if (!authCheck.ok) {
      return jsonResponse({ error: authCheck.error }, authCheck.status, origin, env.ALLOWED_ORIGIN);
    }

    const userKey = `user:${authCheck.email}`;
    const raw = await env.PUSH_SUBSCRIPTIONS.get(userKey);
    if (!raw) {
      return jsonResponse({ exists: false }, 200, origin, env.ALLOWED_ORIGIN);
    }

    const decrypted = await decryptKVData(raw, env);
    if (decrypted.isLegacyPlaintext && env.DATA_ENCRYPTION_KEY) {
      await env.PUSH_SUBSCRIPTIONS.put(userKey, await encryptKVData(decrypted.data, env));
    }
    return jsonResponse({ exists: true, data: decrypted.data }, 200, origin, env.ALLOWED_ORIGIN);
  } catch (err) {
    return jsonResponse({ error: err.message }, 500, origin, env.ALLOWED_ORIGIN);
  }
}

export async function handleDumpSubs(request, env, origin) {
  if (!isAdminAuthorized(request, env)) {
    return jsonResponse({ error: 'Unauthorized' }, 401, origin, env.ALLOWED_ORIGIN);
  }
  try {
    const listResult = await env.PUSH_SUBSCRIPTIONS.list({ prefix: 'sub:' });
    const subs = [];
    for (const kvKey of listResult.keys) {
      const raw = await env.PUSH_SUBSCRIPTIONS.get(kvKey.name);
      const decrypted = await decryptKVData(raw, env);
      subs.push({ name: kvKey.name, data: decrypted ? decrypted.data : null });
    }
    return jsonResponse({ subs }, 200, origin, env.ALLOWED_ORIGIN);
  } catch (err) {
    return jsonResponse({ error: err.message }, 500, origin, env.ALLOWED_ORIGIN);
  }
}

export async function handleTestCron(request, url, env, origin) {
  if (!isAdminAuthorized(request, env)) {
    return jsonResponse({ error: 'Unauthorized' }, 401, origin, env.ALLOWED_ORIGIN);
  }
  try {
    const timeParam = url.searchParams.get('time');
    const simulatedNow = timeParam ? new Date(timeParam) : null;
    const logs = await handleScheduled(env, simulatedNow, []);
    return jsonResponse({ success: true, logs }, 200, origin, env.ALLOWED_ORIGIN);
  } catch (err) {
    return jsonResponse({ error: err.toString(), stack: err.stack }, 500, origin, env.ALLOWED_ORIGIN);
  }
}
