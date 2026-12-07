// Service worker of Horélia Negócios (spec 010, ADR-0040). Lives at the site
// root next to Flutter's flutter_service_worker.js, which the app no longer
// registers (web/flutter_bootstrap.js): both would share the scope "/", and
// Flutter's worker unregisters its own registration when it activates, which
// would drop this worker and the push subscription with it.
//
// It does three things and nothing else:
// 1. push: shows "Novo horário" or "Horário cancelado pela cliente" from the
//    short payload of dispatch-notifications (no name, phone or note of the
//    client: FR-044), one notification per appointment (tag).
// 2. notificationclick: opens or focuses the appointment in the panel, which
//    reads its state of now.
// 3. fetch: when opening the panel fails for lack of internet, answers with
//    offline.html (FR-041). Nothing else is cached: never an old agenda.
//
// The texts live here because a service worker does not run Dart. They must
// match the ARB keys of the panel (spec 010, T064; checked by a test).

'use strict';

const OFFLINE_CACHE = 'horelia-offline-v1';
const OFFLINE_URL = 'offline.html';

const TEXTS = {
  newTitle: 'Novo horário',
  cancelledTitle: 'Horário cancelado pela cliente',
};

const KINDS = {
  establishment_new_appointment: 'new',
  establishment_appointment_cancelled: 'cancelled',
};

const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;

// "terça 10/12, 14:30" in the salon's time zone, never the device's.
function formatWhen(startsAt, timeZone) {
  const date = new Date(startsAt);
  if (Number.isNaN(date.getTime())) return null;
  let parts;
  try {
    parts = new Intl.DateTimeFormat('pt-BR', {
      timeZone,
      weekday: 'long',
      day: '2-digit',
      month: '2-digit',
      hour: '2-digit',
      minute: '2-digit',
      hourCycle: 'h23',
    }).formatToParts(date);
  } catch (_) {
    return null; // unknown time zone
  }
  const get = (type) => (parts.find((p) => p.type === type) || {}).value || '';
  const weekday = get('weekday').replace(/-feira$/, '');
  return `${weekday} ${get('day')}/${get('month')}, ${get('hour')}:${get('minute')}`;
}

// The notification for a payload, or null when the payload is not ours.
function notificationFor(data) {
  if (!data || data.v !== 1) return null;
  const kind = KINDS[data.kind];
  if (!kind) return null;
  if (!UUID.test(data.establishment_id) || !UUID.test(data.appointment_id)) return null;
  const when = formatWhen(data.starts_at, data.time_zone);
  if (!when) return null;
  const service = typeof data.service_name === 'string' ? data.service_name.trim() : '';
  const body = kind === 'new' && service ? `${when} · ${service}` : when;
  return {
    title: kind === 'new' ? TEXTS.newTitle : TEXTS.cancelledTitle,
    options: {
      body,
      tag: data.appointment_id,
      renotify: true,
      icon: 'icons/Icon-192.png',
      badge: 'icons/Icon-maskable-192.png',
      lang: 'pt-BR',
      data: {
        path: `/#/e/${data.establishment_id}/appointments/${data.appointment_id}`,
        establishmentId: data.establishment_id,
      },
    },
  };
}

// Apple delivers to the panel on the home screen only if every push shows a
// notification; there the worker always shows it.
function mustAlwaysShow() {
  const agent = (self.navigator && self.navigator.userAgent) || '';
  return /iPhone|iPad|iPod/.test(agent) ||
    (/Macintosh/.test(agent) && /Safari/.test(agent) && !/Chrome|Chromium|Edg/.test(agent));
}

// A visible window showing the same salon already updates live (spec 005): no
// second notice for the same thing (US-107, scenario 8). The worker cannot see
// the route (Client.url keeps the address the window opened with and ignores
// hash changes, checked in Chromium), so it asks each visible window:
//   message {type: 'horelia.isShowingSalon', establishmentId} on a MessageChannel,
//   answer  {showing: true} when that window shows the salon's agenda.
// No answer within ASK_TIMEOUT_MS (an app that does not listen yet) shows it.
const ASK_TIMEOUT_MS = 500;

function askWindow(client, establishmentId) {
  return new Promise((resolve) => {
    const channel = new MessageChannel();
    const done = (showing) => {
      clearTimeout(timer);
      channel.port1.close();
      resolve(showing);
    };
    const timer = setTimeout(() => done(false), ASK_TIMEOUT_MS);
    channel.port1.onmessage = (event) => done(Boolean(event.data && event.data.showing === true));
    try {
      client.postMessage({ type: 'horelia.isShowingSalon', establishmentId }, [channel.port2]);
    } catch (_) {
      done(false);
    }
  });
}

async function salonIsVisible(establishmentId) {
  const windows = await self.clients.matchAll({ type: 'window', includeUncontrolled: true });
  const visible = windows.filter((client) => client.visibilityState === 'visible');
  const answers = await Promise.all(visible.map((client) => askWindow(client, establishmentId)));
  return answers.some(Boolean);
}

async function onPush(event) {
  let data = null;
  try {
    data = event.data ? event.data.json() : null;
  } catch (_) {
    data = null;
  }
  const notification = notificationFor(data);
  if (!notification) return;
  if (!mustAlwaysShow() && await salonIsVisible(notification.options.data.establishmentId)) {
    return;
  }
  await self.registration.showNotification(notification.title, notification.options);
}

async function onNotificationClick(event) {
  event.notification.close();
  const path = (event.notification.data && event.notification.data.path) || '/';
  const target = new URL(path, self.registration.scope).href;
  const windows = await self.clients.matchAll({ type: 'window', includeUncontrolled: true });
  const open = windows.find((client) => client.url.startsWith(self.registration.scope));
  if (open) {
    const focused = await open.focus();
    // Only the hash changes: the app follows it without reloading.
    if ('navigate' in focused && focused.url !== target) {
      try {
        await focused.navigate(target);
        return;
      } catch (_) {
        // Not controlled by this worker yet: open a new window below.
      }
    } else {
      return;
    }
  }
  await self.clients.openWindow(target);
}

async function onNavigate(request) {
  try {
    return await fetch(request);
  } catch (error) {
    const cache = await caches.open(OFFLINE_CACHE);
    const offline = await cache.match(OFFLINE_URL);
    if (offline) return offline;
    throw error;
  }
}

self.addEventListener('install', (event) => {
  event.waitUntil(
    caches.open(OFFLINE_CACHE)
      .then((cache) => cache.add(new Request(OFFLINE_URL, { cache: 'reload' })))
      .then(() => self.skipWaiting()),
  );
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    caches.keys()
      .then((keys) => Promise.all(keys.filter((key) => key !== OFFLINE_CACHE).map((key) => caches.delete(key))))
      .then(() => self.clients.claim()),
  );
});

self.addEventListener('push', (event) => {
  event.waitUntil(onPush(event));
});

self.addEventListener('notificationclick', (event) => {
  event.waitUntil(onNotificationClick(event));
});

self.addEventListener('fetch', (event) => {
  if (event.request.mode === 'navigate') {
    event.respondWith(onNavigate(event.request));
  }
});

// For the Node tests (tools/quality/push_sw_test.mjs); unused in the browser.
if (typeof module !== 'undefined') {
  module.exports = { TEXTS, formatWhen, notificationFor };
}
