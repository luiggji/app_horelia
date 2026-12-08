// Tests of web/tab_guard.js (spec 010, FR-028, B4): node --test, no browser.
'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const path = require('node:path');

const guard = require(path.join(__dirname, '..', '..', 'web', 'tab_guard.js'));

const SESSION = 'horelia.supabase.session';

function memoryStore(initial = {}) {
  const values = new Map(Object.entries(initial));
  return {
    values,
    getItem: (key) => (values.has(key) ? values.get(key) : null),
    setItem: (key, value) => values.set(key, String(value)),
    removeItem: (key) => values.delete(key),
  };
}

// A bus of channels shared by the "tabs" of one test.
function bus() {
  const channels = [];
  class Channel {
    constructor(name) {
      this.name = name;
      this.handler = null;
      this.listeners = [];
      channels.push(this);
    }

    // An accessor, as on the BroadcastChannel of the browsers.
    get onmessage() {
      return this.handler;
    }

    set onmessage(listener) {
      this.handler = listener;
    }

    postMessage(data) {
      for (const other of channels) {
        if (other === this || other.name !== this.name) continue;
        const event = { data };
        if (typeof other.onmessage === 'function') other.onmessage(event);
        for (const listener of other.listeners) listener(event);
      }
    }

    addEventListener(type, listener) {
      if (type === 'message') this.listeners.push(listener);
    }
  }
  return Channel;
}

const now = (done) => done();

test('a tab-only tab neither sends nor receives the sign-ins of gotrue', () => {
  const Channel = bus();
  const salon = { BroadcastChannel: Channel };
  const other = { BroadcastChannel: Channel };
  const salonStore = memoryStore({ 'horelia.tab-only': '1' });
  guard.isolate(salon, salonStore);
  guard.isolate(other, memoryStore());
  const name = 'sb-abc-auth-token';
  const fromSalon = new salon.BroadcastChannel(name);
  const atOther = new other.BroadcastChannel(name);
  const received = [];
  atOther.onmessage = (event) => received.push(event.data);
  fromSalon.postMessage({ event: 'SIGNED_IN' });
  assert.deepEqual(received, [], 'the sign-in stays in the salon tab');

  const heard = [];
  fromSalon.onmessage = (event) => heard.push(event.data);
  fromSalon.addEventListener('message', (event) => heard.push(event.data));
  atOther.postMessage({ event: 'SIGNED_OUT' });
  assert.deepEqual(heard, [], 'another sign-out does not reach it');

  // Another channel of the site is not touched.
  const plain = new salon.BroadcastChannel('horelia.tabs');
  const plainOther = new other.BroadcastChannel('horelia.tabs');
  const plainHeard = [];
  plainOther.onmessage = (event) => plainHeard.push(event.data);
  plain.postMessage('x');
  assert.deepEqual(plainHeard, ['x']);
});

test('a browser tab keeps the sign-ins between tabs', () => {
  const Channel = bus();
  const a = { BroadcastChannel: Channel };
  const b = { BroadcastChannel: Channel };
  guard.isolate(a, memoryStore());
  guard.isolate(b, memoryStore());
  const received = [];
  new b.BroadcastChannel('sb-abc-auth-token').onmessage = (event) =>
    received.push(event.data);
  new a.BroadcastChannel('sb-abc-auth-token').postMessage('in');
  assert.deepEqual(received, ['in']);
  assert.equal(guard.tabOnly(memoryStore({ [SESSION]: '{}' })), true);
  assert.equal(guard.tabOnly(memoryStore()), false);
});

test('a tab reopened after closing forgets; a reload keeps', () => {
  const reloaded = memoryStore({ 'horelia.tab-closed-at': '1' });
  assert.equal(guard.restoredAfterClose(reloaded, 'reload'), false);
  assert.equal(reloaded.getItem('horelia.tab-closed-at'), null);
  for (const type of ['navigate', 'back_forward']) {
    const reopened = memoryStore({ 'horelia.tab-closed-at': '1' });
    assert.equal(guard.restoredAfterClose(reopened, type), true, type);
  }
  assert.equal(guard.restoredAfterClose(memoryStore(), 'navigate'), false);
});

test('a copy of a live tab forgets the session; the original keeps it', async () => {
  const Channel = bus();
  const original = memoryStore({
    [SESSION]: '{"access_token":"a"}',
    'horelia.tab-only': '1',
    'horelia.tab-id': 't1',
  });
  // The original starts and listens.
  assert.equal(
    await guard.checkDuplicate({ BroadcastChannel: Channel }, original, now),
    false,
  );
  // Chrome copied its sessionStorage into the duplicate.
  const copy = memoryStore(Object.fromEntries(original.values));
  assert.equal(
    await guard.checkDuplicate({ BroadcastChannel: Channel }, copy, now),
    true,
  );
  assert.equal(copy.getItem(SESSION), null);
  assert.equal(copy.getItem('horelia.tab-only'), null);
  assert.notEqual(copy.getItem('horelia.tab-id'), 't1');
  assert.equal(original.getItem(SESSION), '{"access_token":"a"}');
});

test('alone, the tab keeps its session and gets an id', async () => {
  const Channel = bus();
  const alone = memoryStore({ [SESSION]: '{}', 'horelia.tab-id': 't9' });
  assert.equal(
    await guard.checkDuplicate({ BroadcastChannel: Channel }, alone, now),
    false,
  );
  assert.equal(alone.getItem(SESSION), '{}');
  const fresh = memoryStore();
  await guard.checkDuplicate({ BroadcastChannel: Channel }, fresh, now);
  assert.ok(fresh.getItem('horelia.tab-id'));
});

test('start forgets a reopened tab and marks the tab when it closes', async () => {
  const Channel = bus();
  const store = memoryStore({
    [SESSION]: '{}',
    'horelia.tab-only': '1',
    'horelia.tab-closed-at': '1',
  });
  const handlers = {};
  const scope = {
    BroadcastChannel: Channel,
    sessionStorage: store,
    performance: { getEntriesByType: () => [{ type: 'back_forward' }] },
    addEventListener: (type, handler) => { handlers[type] = handler; },
    setTimeout: (done) => done(),
  };
  await guard.start(scope);
  assert.equal(store.getItem(SESSION), null);
  handlers.pagehide({ persisted: true });
  assert.equal(store.getItem('horelia.tab-closed-at'), null, 'bfcache keeps');
  handlers.pagehide({ persisted: false });
  assert.ok(store.getItem('horelia.tab-closed-at'));
  // No sessionStorage at all: nothing to guard.
  await guard.start({
    get sessionStorage() {
      throw new Error('blocked');
    },
  });
});
