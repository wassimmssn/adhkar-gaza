// Google Identity Services (GIS) Sign-In Bridge (ES Module)
const GOOGLE_CLIENT_ID =
  '712885191318-46e55srndlla0f7eo7qb761p1kfhhnub.apps.googleusercontent.com';
let tokenClient = null;
let gisLoading = false;

function parseJwt(token) {
  try {
    const base64 = token.split('.')[1].replace(/-/g, '+').replace(/_/g, '/');
    const jsonPayload = decodeURIComponent(
      atob(base64)
        .split('')
        .map((c) => '%' + ('00' + c.charCodeAt(0).toString(16)).slice(-2))
        .join('')
    );
    return JSON.parse(jsonPayload);
  } catch (_) {
    return null;
  }
}

function emitAuthSuccess(authData) {
  try {
    localStorage.setItem('auth_google_pending_login', JSON.stringify(authData));
  } catch (_) {}
  window.dispatchEvent(
    new CustomEvent('google-auth-success', { detail: JSON.stringify(authData) })
  );
}

function handleGoogleCredentialResponse(response) {
  if (!response || !response.credential) return;
  const profile = parseJwt(response.credential);
  if (!profile) return;
  emitAuthSuccess({
    type: 'GOOGLE_SIGN_IN_SUCCESS',
    displayName: profile.name || profile.given_name || 'Utilisateur Google',
    email: profile.email,
    photoUrl: profile.picture || '',
    accessToken: response.credential,
  });
}

async function onOAuthTokenReceived(tokenResponse) {
  if (!tokenResponse || !tokenResponse.access_token) return;
  try {
    const res = await fetch('https://www.googleapis.com/oauth2/v3/userinfo', {
      headers: { Authorization: 'Bearer ' + tokenResponse.access_token },
    });
    const profile = await res.json();
    emitAuthSuccess({
      type: 'GOOGLE_SIGN_IN_SUCCESS',
      displayName: profile.name || profile.given_name || 'Utilisateur Google',
      email: profile.email,
      photoUrl: profile.picture || '',
      accessToken: tokenResponse.access_token,
    });
  } catch (e) {
    console.error('Error fetching Google profile:', e);
  }
}

function initGoogleOAuthClient() {
  if (!window.google || !window.google.accounts || !window.google.accounts.oauth2) return;
  tokenClient = window.google.accounts.oauth2.initTokenClient({
    client_id: GOOGLE_CLIENT_ID,
    scope:
      'https://www.googleapis.com/auth/userinfo.profile https://www.googleapis.com/auth/userinfo.email',
    callback: onOAuthTokenReceived,
  });
}

function loadGisSdkIfOnline(onReady) {
  if (window.google && window.google.accounts) {
    if (onReady) onReady();
    return;
  }
  if (!navigator.onLine || gisLoading) return;
  gisLoading = true;
  const script = document.createElement('script');
  script.src = 'https://accounts.google.com/gsi/client';
  script.async = true;
  script.defer = true;
  script.onload = function () {
    gisLoading = false;
    window.initOfficialGoogleAuth();
    if (onReady) onReady();
  };
  script.onerror = function () {
    gisLoading = false;
  };
  document.head.appendChild(script);
}

window.initOfficialGoogleAuth = function () {
  if (window.google && window.google.accounts && window.google.accounts.id) {
    window.google.accounts.id.initialize({
      client_id: GOOGLE_CLIENT_ID,
      callback: handleGoogleCredentialResponse,
      auto_select: false,
      cancel_on_tap_outside: true,
    });
  }
  initGoogleOAuthClient();
};

window.launchOfficialGoogleSignIn = function () {
  if (!window.google || !window.google.accounts) {
    loadGisSdkIfOnline(() => window.launchOfficialGoogleSignIn());
    return;
  }
  if (!tokenClient) initGoogleOAuthClient();
  if (tokenClient) {
    tokenClient.requestAccessToken({ prompt: 'select_account' });
  } else if (window.google.accounts.id) {
    window.google.accounts.id.prompt();
  }
};

window.triggerOfficialGooglePrompt = function () {
  if (window.google && window.google.accounts && window.google.accounts.id) {
    window.google.accounts.id.prompt();
  }
};

window.addEventListener('launch-official-google-auth', () => {
  window.launchOfficialGoogleSignIn();
});

window.addEventListener('load', () => {
  setTimeout(() => loadGisSdkIfOnline(null), 800);
});

window.addEventListener('message', (event) => {
  if (event.data && event.data.type === 'GOOGLE_SIGN_IN_SUCCESS') {
    emitAuthSuccess(event.data);
  }
});
