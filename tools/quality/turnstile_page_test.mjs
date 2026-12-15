// Tests for apps/negocios/web/turnstile.js (spec 010, ADR-0039), with the page
// and the Turnstile widget faked in a vm: what the page hands the client app
// through the TurnstileBridge channel, and the token shown to be copied when
// there is no channel (the admin tool).
//   node --test tools/quality/turnstile_page_test.mjs
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import vm from 'node:vm';

const source = readFileSync(
  fileURLToPath(new URL('../../apps/negocios/web/turnstile.js', import.meta.url)),
  'utf8',
);

const KEY = '1x00000000000000000000AA';

// Loads the page with [search] in its address and, when [bridge], the channel
// of the client app. Returns the widget options, the messages and the fields.
function load({ search = `?sitekey=${KEY}`, bridge = true } = {}) {
  const elements = {};
  const element = (id) =>
    (elements[id] ??= { id, textContent: '', value: '', hidden: true, focus() {}, select() {} });
  const posted = [];
  const rendered = [];
  const window = {
    location: { search },
    turnstile: { render: (selector, options) => rendered.push({ selector, options }) },
  };
  if (bridge) window.TurnstileBridge = { postMessage: (text) => posted.push(JSON.parse(text)) };
  const context = vm.createContext({
    window,
    document: { getElementById: element },
    URLSearchParams,
    JSON,
    String,
  });
  vm.runInContext(source, context);
  window.horeliaTurnstileReady();
  return { options: rendered[0]?.options, rendered, posted, element };
}

test('renders the widget with the key of the address, interaction only', () => {
  const { rendered, options } = load();
  assert.equal(rendered.length, 1);
  assert.equal(options.sitekey, KEY);
  assert.equal(options.appearance, 'interaction-only');
});

test('a key that cannot be right is not handed to the widget', () => {
  const { rendered, posted, element } = load({ search: '?sitekey=<script>' });
  assert.equal(rendered.length, 0);
  assert.deepEqual(posted, [{ error: 'missing_sitekey' }]);
  assert.match(element('status').textContent, /sem a chave/);
});

test('the token goes to the client app through the channel', () => {
  const { options, posted, element } = load();
  options.callback('XXXX.DUMMY.TOKEN.XXXX');
  assert.deepEqual(posted, [{ token: 'XXXX.DUMMY.TOKEN.XXXX' }]);
  assert.equal(element('token').hidden, true);
});

test('before asking something, the page tells the client app', () => {
  const { options, posted } = load();
  options['before-interactive-callback']();
  assert.deepEqual(posted, [{ interactive: true }]);
});

test('errors, expiry and time limit go to the client app', () => {
  const { options, posted } = load();
  options['error-callback']('110200');
  options['expired-callback']();
  options['timeout-callback']();
  assert.deepEqual(posted, [{ error: '110200' }, { error: 'expired' }, { error: 'timeout' }]);
});

test('without the channel (admin tool) the token is shown to be copied', () => {
  const { options, element } = load({ bridge: false });
  options.callback('token-to-copy');
  assert.equal(element('token').value, 'token-to-copy');
  assert.equal(element('token').hidden, false);
  assert.equal(element('token-label').hidden, false);
  // Interaction without the channel does nothing more.
  options['before-interactive-callback']();
});
