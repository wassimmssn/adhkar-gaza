/**
 * Scheduled prayer-time calculation and Web Push dispatch cron job.
 */

import { Coordinates, CalculationMethod, PrayerTimes, Madhab } from 'adhan';
import { decryptKVData, encryptKVData } from './crypto.js';
import { sendPush, sentTodayKey } from './push.js';

function getPrayerTimes(latitude, longitude, date) {
  const coordinates = new Coordinates(latitude, longitude);
  const params = CalculationMethod.MuslimWorldLeague();
  params.madhab = Madhab.Shafi;
  const pt = new PrayerTimes(coordinates, date, params);
  return { fajr: pt.fajr, asr: pt.asr, maghrib: pt.maghrib };
}

function getReminderTime(prayerTimes, category, type, offset) {
  if (category === 'morning') {
    return new Date(prayerTimes.fajr.getTime() + offset * 60000);
  }
  const offsets = {
    asr_0: prayerTimes.asr.getTime(),
    asr_15: prayerTimes.asr.getTime() + 15 * 60000,
    asr_30: prayerTimes.asr.getTime() + 30 * 60000,
    maghrib_before_30: prayerTimes.maghrib.getTime() - 30 * 60000,
    maghrib_after_15: prayerTimes.maghrib.getTime() + 15 * 60000,
  };
  return new Date(offsets[type] ?? offsets.asr_15);
}

async function dispatchReminderIfDue(sub, kvName, reminderTime, now, payload, env, logs) {
  const diffMinutes = (now - reminderTime) / 60000;
  const subHash = kvName.replace('sub:', '');
  if (diffMinutes < 0 || diffMinutes >= 60) return true;

  const sentKey = sentTodayKey(subHash, payload.category);
  const alreadySent = await env.PUSH_SUBSCRIPTIONS.get(sentKey);
  if (alreadySent) return true;

  const success = await sendPush(sub, payload, env);
  if (!success) {
    await env.PUSH_SUBSCRIPTIONS.delete(kvName);
    logs.push(`[Cron] Removed dead subscription ${subHash.slice(0, 8)}`);
    return false;
  }

  await env.PUSH_SUBSCRIPTIONS.put(sentKey, '1', { expirationTtl: 93600 });
  logs.push(`[Cron] Sent ${payload.category} push to ${subHash.slice(0, 8)}`);
  return true;
}

async function sendMorningIfEnabled(sub, kvKeyName, prayerTimes, now, env, logs) {
  if (!sub.preferences.morningEnabled) return true;
  const morningTime = getReminderTime(
    prayerTimes,
    'morning',
    null,
    sub.preferences.morningOffset || 15
  );
  return dispatchReminderIfDue(
    sub,
    kvKeyName,
    morningTime,
    now,
    {
      title: 'أذكار الصباح ☀️',
      body: 'حان الآن وقت قراءة أذكار الصباح. حافظ على وردك اليومي.',
      category: 'morning',
    },
    env,
    logs
  );
}

async function sendEveningIfEnabled(sub, kvKeyName, prayerTimes, now, env, logs) {
  if (!sub.preferences.eveningEnabled) return;
  const eveningTime = getReminderTime(
    prayerTimes,
    'evening',
    sub.preferences.eveningType || 'asr_15',
    0
  );
  await dispatchReminderIfDue(
    sub,
    kvKeyName,
    eveningTime,
    now,
    {
      title: 'أذكار المساء 🌙',
      body: 'حان الآن وقت قراءة أذكار المساء. حصّن نفسك بذكر الله.',
      category: 'evening',
    },
    env,
    logs
  );
}

async function processSubscriptionKey(kvKey, now, env, logs) {
  const raw = await env.PUSH_SUBSCRIPTIONS.get(kvKey.name);
  if (!raw) return;

  const decrypted = await decryptKVData(raw, env);
  if (!decrypted || !decrypted.data) return;
  const sub = decrypted.data;

  if (decrypted.isLegacyPlaintext && env.DATA_ENCRYPTION_KEY) {
    await env.PUSH_SUBSCRIPTIONS.put(kvKey.name, await encryptKVData(sub, env));
  }
  if (!sub.preferences) return;

  const prayerTimes = getPrayerTimes(sub.preferences.latitude, sub.preferences.longitude, now);
  const alive = await sendMorningIfEnabled(sub, kvKey.name, prayerTimes, now, env, logs);
  if (!alive) return;
  await sendEveningIfEnabled(sub, kvKey.name, prayerTimes, now, env, logs);
}

export async function handleScheduled(env, simulatedNow = null, logs = []) {
  const now = simulatedNow || new Date();
  const listResult = await env.PUSH_SUBSCRIPTIONS.list({ prefix: 'sub:' });
  if (!listResult.keys || listResult.keys.length === 0) return logs;

  for (const kvKey of listResult.keys) {
    try {
      await processSubscriptionKey(kvKey, now, env, logs);
    } catch (err) {
      console.error(`[Cron] Error processing ${kvKey.name}:`, err);
      logs.push(`[ERR] ${kvKey.name}: ${err.message}`);
    }
  }
  return logs;
}
