// Bootstrap of Horélia Negócios (spec 010, ADR-0040). Flutter fills the two
// markers below at build time; the default bootstrap would also register
// flutter_service_worker.js, which only unregisters itself and would take
// push-sw.js (same scope "/") and the push subscription down with it.
{{flutter_js}}
{{flutter_build_config}}

if ('serviceWorker' in navigator) {
  // Notices in the browser and the offline page (FR-041, FR-042). The app
  // subscribes to push on this registration only after "Ligar".
  navigator.serviceWorker.register('push-sw.js').catch((error) => {
    console.warn('push-sw.js not registered', error);
  });
}

// The session of the salon computer stays in this tab (tab_guard.js, FR-028):
// the app starts after the guard checks for a copied or reopened tab.
const tabGuard = window.horeliaTabGuard
  ? window.horeliaTabGuard.start(window)
  : Promise.resolve();
tabGuard.finally(() => _flutter.loader.load());
