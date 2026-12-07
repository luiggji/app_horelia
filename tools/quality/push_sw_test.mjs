// Tests for apps/negocios/web/push-sw.js (spec 010, T100; ADR-0040), with the
// service worker globals faked in a vm. The check of the two texts against the
// ARB keys of the panel waits for those keys (T064).
//   node --test tools/quality/push_sw_test.mjs
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import vm from 'node:vm';

const source = readFileSync(
  fileURLToPath(new URL('../../apps/negocios/web/push-sw.js', import.meta.url)),
  'utf8',
);

const EST = '11111111-1111-4111-8111-111111111111';
const APPT = '22222222-2222-4222-8222-222222222222';
const SCOPE = 'https://negocios.example/';
const base = {
  v: 1,
  establishment_id: EST,
  appointment_id: APPT,
  starts_at: '2026-12-10T17:30:00Z',
  time_zone: 'America/Sao_Paulo',
  service_name: 'Escova',
};

// A worker with fake clients: each window may answer the "is showing" question.
function load({ windows = [], userAgent = 'Mozilla/5.0 (Linux; Android 14) Chrome/140' } = {}) {
  const listeners = {};
  const shown = [];
  const opened = [];
  const self = {
    navigator: { userAgent },
    registration: {
      scope: SCOPE,
      showNotification: async (title, options) => { shown.push({ title, options }); },
    },
    clients: {
      matchAll: async () => windows,
      openWindow: async (url) => { opened.push(url); },
      claim: async () => {},
    },
    addEventListener: (type, fn) => { listeners[type] = fn; },
    skipWaiting: async () => {},
  };
  const module = { exports: {} };
  const context = vm.createContext({
    self, module, URL, Intl, MessageChannel, setTimeout, clearTimeout, Promise, Boolean, Number,
    Date, JSON, Request: class {}, caches: {}, fetch: async () => { throw new Error('offline'); },
  });
  vm.runInContext(source, context);
  const run = async (type, event) => {
    let pending;
    listeners[type]({ ...event, waitUntil: (p) => { pending = p; }, respondWith: () => {} });
    await pending;
  };
  return { api: module.exports, run, shown, opened };
}

function pushEvent(data) {
  return { data: { json: () => (typeof data === 'string' ? JSON.parse(data) : data) } };
}

// A visible window that answers like the panel would (or never answers).
function windowShowing(salonId, { answers = true, visibility = 'visible', url = `${SCOPE}?x` } = {}) {
  const calls = { navigated: [], focused: 0 };
  const client = {
    url,
    visibilityState: visibility,
    postMessage: (message, [port]) => {
      calls.asked = message;
      if (answers) port.postMessage({ showing: message.establishmentId === salonId });
    },
    focus: async () => { calls.focused += 1; return client; },
    navigate: async (target) => { calls.navigated.push(target); return client; },
    calls,
  };
  return client;
}

test('the two texts of the contract', () => {
  const { api } = load();
  assert.deepEqual({ ...api.TEXTS }, {
    newTitle: 'Novo horário',
    cancelledTitle: 'Horário cancelado pela cliente',
  });
});

test('day and time in the salon time zone, without "-feira"', () => {
  const { api } = load();
  assert.equal(api.formatWhen('2026-12-10T17:30:00Z', 'America/Sao_Paulo'), 'quinta 10/12, 14:30');
  assert.equal(api.formatWhen('2026-12-10T17:30:00Z', 'America/Manaus'), 'quinta 10/12, 13:30');
  assert.equal(api.formatWhen('2026-12-08T02:05:00Z', 'America/Sao_Paulo'), 'segunda 07/12, 23:05');
  assert.equal(api.formatWhen('2026-12-10T17:30:00Z', 'Mars/Base'), null);
  assert.equal(api.formatWhen('ontem', 'America/Sao_Paulo'), null);
});

test('new appointment: service in the body, one notification per appointment', () => {
  const { api } = load();
  const n = api.notificationFor({ ...base, kind: 'establishment_new_appointment' });
  assert.equal(n.title, 'Novo horário');
  assert.equal(n.options.body, 'quinta 10/12, 14:30 · Escova');
  assert.equal(n.options.tag, APPT);
  assert.equal(n.options.data.path, `/#/e/${EST}/appointments/${APPT}`);
});

test('cancelled: no service, same tag replaces the notice of that appointment', () => {
  const { api } = load();
  const n = api.notificationFor({ ...base, kind: 'establishment_appointment_cancelled' });
  assert.equal(n.title, 'Horário cancelado pela cliente');
  assert.equal(n.options.body, 'quinta 10/12, 14:30');
  assert.equal(n.options.tag, APPT);
});

test('never shows client data, even if it arrives (FR-044)', () => {
  const { api } = load();
  const n = api.notificationFor({
    ...base, kind: 'establishment_new_appointment', client_name: 'Ana Souza', phone: '43999990000', note: 'alergia',
  });
  const text = JSON.stringify(n);
  for (const value of ['Ana Souza', '43999990000', 'alergia']) assert.ok(!text.includes(value), value);
});

test('payloads that are not ours show nothing', () => {
  const { api } = load();
  for (const data of [
    null,
    { ...base, v: 2, kind: 'establishment_new_appointment' },
    { ...base, kind: 'client_reminder' },
    { ...base, kind: 'establishment_new_appointment', appointment_id: '../../x' },
    { ...base, kind: 'establishment_new_appointment', establishment_id: 'abc' },
    { ...base, kind: 'establishment_new_appointment', time_zone: 'Mars/Base' },
  ]) {
    assert.equal(api.notificationFor(data), null, JSON.stringify(data));
  }
});

test('push with no window open shows the notice', async () => {
  const worker = load();
  await worker.run('push', pushEvent({ ...base, kind: 'establishment_new_appointment' }));
  assert.equal(worker.shown.length, 1);
  assert.equal(worker.shown[0].title, 'Novo horário');
});

test('a visible window showing the same salon suppresses the notice', async () => {
  const win = windowShowing(EST);
  const worker = load({ windows: [win] });
  await worker.run('push', pushEvent({ ...base, kind: 'establishment_new_appointment' }));
  assert.deepEqual(JSON.parse(JSON.stringify(win.calls.asked)), { type: 'horelia.isShowingSalon', establishmentId: EST });
  assert.equal(worker.shown.length, 0);
});

test('a visible window of another salon does not suppress it', async () => {
  const worker = load({ windows: [windowShowing('99999999-9999-4999-8999-999999999999')] });
  await worker.run('push', pushEvent({ ...base, kind: 'establishment_new_appointment' }));
  assert.equal(worker.shown.length, 1);
});

test('a window that does not answer (app without the listener) does not suppress it', async () => {
  const worker = load({ windows: [windowShowing(EST, { answers: false })] });
  await worker.run('push', pushEvent({ ...base, kind: 'establishment_new_appointment' }));
  assert.equal(worker.shown.length, 1);
});

test('a hidden window is not asked', async () => {
  const win = windowShowing(EST, { visibility: 'hidden' });
  const worker = load({ windows: [win] });
  await worker.run('push', pushEvent({ ...base, kind: 'establishment_new_appointment' }));
  assert.equal(win.calls.asked, undefined);
  assert.equal(worker.shown.length, 1);
});

test('on the iPhone every push shows a notice', async () => {
  const worker = load({
    windows: [windowShowing(EST)],
    userAgent: 'Mozilla/5.0 (iPhone; CPU iPhone OS 18_0 like Mac OS X) AppleWebKit/605.1.15 Mobile/15E148',
  });
  await worker.run('push', pushEvent({ ...base, kind: 'establishment_new_appointment' }));
  assert.equal(worker.shown.length, 1);
});

test('a broken payload shows nothing and does not throw', async () => {
  const worker = load();
  await worker.run('push', { data: { json: () => { throw new SyntaxError('bad'); } } });
  await worker.run('push', { data: null });
  assert.equal(worker.shown.length, 0);
});

test('tap with the panel open focuses it and goes to the appointment', async () => {
  const win = windowShowing(EST, { url: `${SCOPE}#/e/${EST}/agenda` });
  const worker = load({ windows: [win] });
  let closed = false;
  await worker.run('notificationclick', {
    notification: { close: () => { closed = true; }, data: { path: `/#/e/${EST}/appointments/${APPT}` } },
  });
  assert.ok(closed);
  assert.equal(win.calls.focused, 1);
  assert.deepEqual(win.calls.navigated, [`${SCOPE}#/e/${EST}/appointments/${APPT}`]);
  assert.deepEqual(worker.opened, []);
});

test('tap with the panel closed opens the appointment', async () => {
  const worker = load();
  await worker.run('notificationclick', {
    notification: { close: () => {}, data: { path: `/#/e/${EST}/appointments/${APPT}` } },
  });
  assert.deepEqual(worker.opened, [`${SCOPE}#/e/${EST}/appointments/${APPT}`]);
});
