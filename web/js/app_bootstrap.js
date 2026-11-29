// Service Worker Registration and Flutter Web Bootstrap (ES Module)
function dismissSplash() {
  setTimeout(() => {
    const splash = document.getElementById('app-splash');
    if (!splash) return;
    splash.classList.add('fade-out');
    setTimeout(() => splash.remove(), 500);
  }, 120);
}

function registerServiceWorker() {
  if (!('serviceWorker' in navigator)) return;
  const swUrl = 'flutter_service_worker.js?v=' + Date.now();
  navigator.serviceWorker.register(swUrl).catch((error) => {
    console.error('Service Worker registration failed:', error);
  });

  navigator.serviceWorker.getRegistrations().then((registrations) => {
    for (const reg of registrations) {
      if (reg.active && reg.active.scriptURL.includes('offline_worker.js')) {
        reg.unregister();
      }
    }
  });
}

window.addEventListener('load', () => {
  registerServiceWorker();
  window._flutter.loader.loadEntrypoint({
    onEntrypointLoaded: (engineInitializer) => {
      engineInitializer
        .initializeEngine({ renderer: 'html', useColorEmoji: true })
        .then((appRunner) => appRunner.runApp().then(dismissSplash));
    },
  });
});
