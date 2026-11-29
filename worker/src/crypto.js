/**
 * AES-256-GCM encryption helpers for Cloudflare KV storage at rest.
 */

const ENC_PREFIX = 'enc:v1:';

function bytesToBase64(bytes) {
  return btoa(Array.from(bytes, (b) => String.fromCharCode(b)).join(''));
}

function base64ToBytes(b64) {
  return Uint8Array.from(atob(b64), (c) => c.charCodeAt(0));
}

async function getKvCryptoKey(env) {
  if (!env.DATA_ENCRYPTION_KEY) return null;
  const rawBytes = base64ToBytes(env.DATA_ENCRYPTION_KEY);
  return crypto.subtle.importKey(
    'raw',
    rawBytes,
    { name: 'AES-GCM' },
    false,
    ['encrypt', 'decrypt']
  );
}

export async function encryptKVData(dataObj, env) {
  const jsonStr = JSON.stringify(dataObj);
  const key = await getKvCryptoKey(env);
  if (!key) return jsonStr;

  const iv = crypto.getRandomValues(new Uint8Array(12));
  const encoded = new TextEncoder().encode(jsonStr);
  const cipherBuf = await crypto.subtle.encrypt({ name: 'AES-GCM', iv }, key, encoded);
  return `${ENC_PREFIX}${bytesToBase64(iv)}:${bytesToBase64(new Uint8Array(cipherBuf))}`;
}

export async function decryptKVData(rawStr, env) {
  if (!rawStr) return null;
  if (!rawStr.startsWith(ENC_PREFIX)) {
    return { data: JSON.parse(rawStr), isLegacyPlaintext: true };
  }
  const key = await getKvCryptoKey(env);
  if (!key) throw new Error('DATA_ENCRYPTION_KEY secret is not configured');

  const parts = rawStr.slice(ENC_PREFIX.length).split(':');
  if (parts.length !== 2) throw new Error('Malformed encrypted KV payload');
  const iv = base64ToBytes(parts[0]);
  const cipherBytes = base64ToBytes(parts[1]);
  const plainBuf = await crypto.subtle.decrypt({ name: 'AES-GCM', iv }, key, cipherBytes);
  return { data: JSON.parse(new TextDecoder().decode(plainBuf)), isLegacyPlaintext: false };
}
