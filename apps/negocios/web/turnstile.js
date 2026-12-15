// Script of turnstile.html (spec 010, ADR-0039). A file of the site, not an
// inline script, so the CSP keeps script-src without 'unsafe-inline'.
'use strict';

(function () {
  const status = () => document.getElementById('status');

  function siteKey() {
    const key = new URLSearchParams(window.location.search).get('sitekey') || '';
    // Turnstile site keys: letters, digits, "_" and "-".
    return /^[0-9A-Za-z_-]{10,64}$/.test(key) ? key : '';
  }

  // Android WebView of the client app: a JavaScript channel named
  // TurnstileBridge (webview_flutter addJavaScriptChannel).
  function send(message) {
    if (window.TurnstileBridge && typeof window.TurnstileBridge.postMessage === 'function') {
      window.TurnstileBridge.postMessage(JSON.stringify(message));
      return true;
    }
    return false;
  }

  function showToken(token) {
    const field = document.getElementById('token');
    field.value = token;
    field.hidden = false;
    document.getElementById('token-label').hidden = false;
    field.focus();
    field.select();
  }

  window.horeliaTurnstileReady = function () {
    const key = siteKey();
    if (!key) {
      status().textContent = 'Endereço sem a chave do site.';
      send({ error: 'missing_sitekey' });
      return;
    }
    window.turnstile.render('#widget', {
      sitekey: key,
      language: 'pt-BR',
      appearance: 'interaction-only',
      callback(token) {
        status().textContent = 'Pronto.';
        if (!send({ token })) showToken(token);
      },
      // The widget is about to ask something of the person: the client app
      // moves its invisible web view into a sheet she can answer.
      'before-interactive-callback'() {
        send({ interactive: true });
      },
      'error-callback'(code) {
        status().textContent = 'Não deu para conferir. Tente de novo.';
        send({ error: String(code || 'turnstile_error') });
      },
      'expired-callback'() {
        send({ error: 'expired' });
      },
      'timeout-callback'() {
        send({ error: 'timeout' });
      },
    });
  };
})();
