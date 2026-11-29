/**
 * Google OAuth token verification and Admin authorization helpers.
 */

const GOOGLE_CLIENT_ID =
  '712885191318-46e55srndlla0f7eo7qb761p1kfhhnub.apps.googleusercontent.com';

async function resolveGoogleEmail(token) {
  if (token.split('.').length === 3) {
    const res = await fetch(
      `https://oauth2.googleapis.com/tokeninfo?id_token=${encodeURIComponent(token)}`
    );
    if (!res.ok) return { error: 'Invalid Google ID token', status: 401 };
    const info = await res.json();
    if (info.aud && info.aud !== GOOGLE_CLIENT_ID) {
      return { error: 'Token audience mismatch', status: 403 };
    }
    return { email: (info.email || '').toLowerCase().trim() };
  }

  const res = await fetch('https://www.googleapis.com/oauth2/v3/userinfo', {
    headers: { Authorization: `Bearer ${token}` },
  });
  if (!res.ok) return { error: 'Invalid or expired Google access token', status: 401 };
  const info = await res.json();
  return { email: (info.email || '').toLowerCase().trim() };
}

export async function verifyGoogleAuth(request, expectedEmail) {
  const authHeader = request.headers.get('Authorization') || '';
  if (!authHeader.startsWith('Bearer ')) {
    return { ok: false, status: 401, error: 'Missing Authorization Bearer token' };
  }
  const token = authHeader.slice(7).trim();
  if (!token) {
    return { ok: false, status: 401, error: 'Empty Bearer token' };
  }

  try {
    const resolved = await resolveGoogleEmail(token);
    if (resolved.error) {
      return { ok: false, status: resolved.status, error: resolved.error };
    }
    if (!resolved.email || resolved.email !== expectedEmail.toLowerCase().trim()) {
      return { ok: false, status: 403, error: 'Email mismatch with authenticated Google account' };
    }
    return { ok: true, email: resolved.email };
  } catch (err) {
    console.error('Google token verification error:', err);
    return { ok: false, status: 401, error: 'Token verification failed' };
  }
}

export function isAdminAuthorized(request, env) {
  if (!env.ADMIN_SECRET) return false;
  const provided = request.headers.get('X-Admin-Secret') || '';
  return provided.length > 0 && provided === env.ADMIN_SECRET;
}
