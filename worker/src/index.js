/**
 * Adhkar Gaza — Cloudflare Worker Router Entrypoint
 */

import { corsHeaders, jsonResponse } from './cors.js';
import { handleScheduled } from './cron.js';
import { handleSubscribe, handleTestPush, handleUnsubscribe, handleVapidKey } from './push.js';
import { handleDumpSubs, handleTestCron, handleUserSyncGet, handleUserSyncPost } from './sync.js';

function dispatchRoute(request, url, env, origin) {
  const key = `${request.method} ${url.pathname}`;
  const handlers = {
    'POST /api/user/sync': () => handleUserSyncPost(request, env, origin),
    'GET /api/user/sync': () => handleUserSyncGet(request, url, env, origin),
    'GET /api/vapid-key': () => handleVapidKey(env, origin),
    'POST /api/subscribe': () => handleSubscribe(request, env, origin),
    'POST /api/unsubscribe': () => handleUnsubscribe(request, env, origin),
    'POST /api/test-push': () => handleTestPush(request, env, origin),
    'GET /api/dump-subs': () => handleDumpSubs(request, env, origin),
    'GET /api/test-cron': () => handleTestCron(request, url, env, origin),
  };

  const handler = handlers[key];
  return handler ? handler() : jsonResponse({ error: 'Not found' }, 404, origin, env.ALLOWED_ORIGIN);
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    const origin = request.headers.get('Origin') || '';

    if (request.method === 'OPTIONS') {
      return new Response(null, {
        status: 204,
        headers: corsHeaders(origin, env.ALLOWED_ORIGIN),
      });
    }

    return dispatchRoute(request, url, env, origin);
  },

  async scheduled(event, env, ctx) {
    ctx.waitUntil(handleScheduled(env));
  },
};
