// Web Push & Notification Helpers (ES Module)
const WORKER_URL = 'https://adhkar-push.wassimbousmaa.workers.dev';
let cachedVapidKey = null;

function urlBase64ToUint8Array(base64String) {
  const padding = '='.repeat((4 - (base64String.length % 4)) % 4);
  const base64 = (base64String + padding).replace(/-/g, '+').replace(/_/g, '/');
  const rawData = window.atob(base64);
  const outputArray = new Uint8Array(rawData.length);
  for (let i = 0; i < rawData.length; ++i) {
    outputArray[i] = rawData.charCodeAt(i);
  }
  return outputArray;
}

function arrayBufferToBase64Url(buffer) {
  const bytes = new Uint8Array(buffer);
  let binary = '';
  for (let i = 0; i < bytes.byteLength; i++) {
    binary += String.fromCharCode(bytes[i]);
  }
  return btoa(binary).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
}

function serializeSubscription(sub) {
  return {
    endpoint: sub.endpoint,
    keys: {
      p256dh: arrayBufferToBase64Url(sub.getKey('p256dh')),
      auth: arrayBufferToBase64Url(sub.getKey('auth')),
    },
  };
}

window.getVapidPublicKey = async function () {
  if (cachedVapidKey) return cachedVapidKey;
  if (!navigator.onLine) return null;
  try {
    const resp = await fetch(WORKER_URL + '/api/vapid-key');
    const data = await resp.json();
    cachedVapidKey = data.publicKey;
    return cachedVapidKey;
  } catch (e) {
    console.error('Failed to fetch VAPID key:', e);
    return null;
  }
};

window.subscribeToPush = async function (preferencesJson) {
  try {
    const vapidKey = await window.getVapidPublicKey();
    if (!vapidKey) throw new Error('No VAPID key');
    const reg = await navigator.serviceWorker.ready;
    let sub = await reg.pushManager.getSubscription();
    if (!sub) {
      sub = await reg.pushManager.subscribe({
        userVisibleOnly: true,
        applicationServerKey: urlBase64ToUint8Array(vapidKey),
      });
    }
    await fetch(WORKER_URL + '/api/subscribe', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        subscription: serializeSubscription(sub),
        preferences: JSON.parse(preferencesJson),
      }),
    });
    return JSON.stringify({ success: true, endpoint: sub.endpoint });
  } catch (e) {
    console.error('Push subscribe error:', e);
    return JSON.stringify({ success: false, error: e.message });
  }
};

window.unsubscribeFromPush = async function () {
  try {
    const reg = await navigator.serviceWorker.ready;
    const sub = await reg.pushManager.getSubscription();
    if (!sub) return 'ok';
    await fetch(WORKER_URL + '/api/unsubscribe', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ endpoint: sub.endpoint }),
    });
    await sub.unsubscribe();
    return 'ok';
  } catch (e) {
    console.error('Push unsubscribe error:', e);
    return 'error';
  }
};

window.sendTestPushViaWorker = async function () {
  try {
    const reg = await navigator.serviceWorker.ready;
    const sub = await reg.pushManager.getSubscription();
    if (!sub) return JSON.stringify({ success: false, error: 'not_subscribed' });
    const resp = await fetch(WORKER_URL + '/api/test-push', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ subscription: serializeSubscription(sub) }),
    });
    return JSON.stringify(await resp.json());
  } catch (e) {
    console.error('Test push error:', e);
    return JSON.stringify({ success: false, error: e.message });
  }
};

window.getPushSubscriptionStatus = async function () {
  try {
    const reg = await navigator.serviceWorker.ready;
    const sub = await reg.pushManager.getSubscription();
    return sub ? 'subscribed' : 'not_subscribed';
  } catch (_) {
    return 'error';
  }
};

window.showImmediateNotification = function (title, body, category) {
  if (!('Notification' in window) || Notification.permission !== 'granted') return;
  if (!('serviceWorker' in navigator)) {
    new Notification(title, { body: body });
    return;
  }
  navigator.serviceWorker.ready
    .then((reg) =>
      reg.showNotification(title, {
        body: body,
        data: { category: category },
        icon: '/icons/Icon-192.png',
        badge: '/icons/Icon-192.png',
        tag: 'adhkar_immediate_' + Date.now(),
        requireInteraction: true,
      })
    )
    .catch(() => new Notification(title, { body: body }));
};

window.requestNotificationPermission = async function () {
  if (!('Notification' in window)) return 'unsupported';
  return Notification.requestPermission();
};

window.getNotificationPermission = function () {
  if (!('Notification' in window)) return 'unsupported';
  return Notification.permission;
};

if (navigator.onLine) window.getVapidPublicKey();
