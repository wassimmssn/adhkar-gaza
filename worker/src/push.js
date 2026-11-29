/**
 * Web Push subscription management and delivery handlers.
 */

import { sendNotification } from 'web-push-neo';
import { jsonResponse } from './cors.js';
import { encryptKVData } from './crypto.js';

const DEFAULT_PREFERENCES = {
  morningEnabled: false,
  morningOffset: 15,
  eveningEnabled: false,
  eveningType: 'asr_15',
  latitude: 31.5,
  longitude: 34.4667,
  city: 'غزة',
  timezone: 'Asia/Gaza',
};

export function subscriptionKey(endpoint) {
  const hash = endpoint.replace(/[^a-zA-Z0-9]/g, '').slice(-64);
  return `sub:${hash}`;
}

export function sentTodayKey(subKeyHash, category) {
  const today = new Date().toISOString().slice(0, 10);
  return `sent:${today}:${category}:${subKeyHash}`;
}

export async function sendPush(subscription, payload, env) {
  try {
    await sendNotification(
      { endpoint: subscription.endpoint, keys: subscription.keys },
      JSON.stringify(payload),
      {
        TTL: 86400,
        urgency: 'high',
        vapidDetails: {
          subject: env.VAPID_SUBJECT,
          publicKey: env.VAPID_PUBLIC_KEY,
          privateKey: env.VAPID_PRIVATE_KEY,
        },
      }
    );
    return true;
  } catch (err) {
    console.error('Push send error:', err.message, 'Status:', err.statusCode);
    if (err.statusCode === 410 || err.statusCode === 404) {
      return false;
    }
    throw err;
  }
}

export async function handleSubscribe(request, env, origin) {
  try {
    const { subscription, preferences } = await request.json();
    if (!subscription || !subscription.endpoint || !subscription.keys) {
      return jsonResponse({ error: 'Invalid subscription' }, 400, origin, env.ALLOWED_ORIGIN);
    }

    const key = subscriptionKey(subscription.endpoint);
    const data = {
      endpoint: subscription.endpoint,
      keys: subscription.keys,
      preferences: preferences || DEFAULT_PREFERENCES,
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString(),
    };

    await env.PUSH_SUBSCRIPTIONS.put(key, await encryptKVData(data, env));
    return jsonResponse({ success: true }, 200, origin, env.ALLOWED_ORIGIN);
  } catch (err) {
    console.error('Subscribe error:', err);
    return jsonResponse({ error: 'Server error' }, 500, origin, env.ALLOWED_ORIGIN);
  }
}

export async function handleUnsubscribe(request, env, origin) {
  try {
    const { endpoint } = await request.json();
    if (!endpoint) {
      return jsonResponse({ error: 'Missing endpoint' }, 400, origin, env.ALLOWED_ORIGIN);
    }
    await env.PUSH_SUBSCRIPTIONS.delete(subscriptionKey(endpoint));
    return jsonResponse({ success: true }, 200, origin, env.ALLOWED_ORIGIN);
  } catch (err) {
    console.error('Unsubscribe error:', err);
    return jsonResponse({ error: 'Server error' }, 500, origin, env.ALLOWED_ORIGIN);
  }
}

export function handleVapidKey(env, origin) {
  return jsonResponse({ publicKey: env.VAPID_PUBLIC_KEY }, 200, origin, env.ALLOWED_ORIGIN);
}

export async function handleTestPush(request, env, origin) {
  try {
    const { subscription } = await request.json();
    if (!subscription || !subscription.endpoint || !subscription.keys) {
      return jsonResponse({ error: 'Invalid subscription' }, 400, origin, env.ALLOWED_ORIGIN);
    }

    const success = await sendPush(
      subscription,
      {
        title: 'تنبيه تجريبي 🕌',
        body: 'هذا تنبيه تجريبي من تطبيق أذكار غزة. التنبيهات تعمل بنجاح! ✅',
        category: 'test',
      },
      env
    );

    if (!success) {
      return jsonResponse(
        { error: 'Push failed - subscription may be expired' },
        410,
        origin,
        env.ALLOWED_ORIGIN
      );
    }
    return jsonResponse({ success: true }, 200, origin, env.ALLOWED_ORIGIN);
  } catch (err) {
    console.error('Test push error:', err);
    return jsonResponse({ error: err.message || 'Server error' }, 500, origin, env.ALLOWED_ORIGIN);
  }
}
