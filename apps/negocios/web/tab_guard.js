// Session of the salon computer, only in this tab (spec 010, FR-028, P2-A;
// B4 of the security review). Runs before the app, from index.html.
//
// When the session lives in the tab (sessionStorage), three things of the
// browser would carry it further:
// 1. gotrue sends every sign-in and refresh to the other tabs of the site on
//    a BroadcastChannel named "sb-<project>-auth-token", and a tab that
//    receives it keeps the session (and may write it in localStorage). Here
//    a tab-only tab neither sends nor receives on those channels.
// 2. Chrome copies the sessionStorage when a tab is duplicated: the copy
//    asks the other tabs whether its tab id is alive, and a live one makes
//    the copy forget the session.
// 3. Chrome restores the sessionStorage when a closed tab is reopened (and
//    when the browser restores the last tabs): closing marks the tab, and a
//    marked tab that opens without a reload forgets the session.
// The app enters again from the sign-in in both cases. Nothing here reads
// the session itself: it only removes it.

(function (global) {
  'use strict';

  const SESSION_KEY = 'horelia.supabase.session';
  const TAB_ONLY = 'horelia.tab-only';
  const TAB_ID = 'horelia.tab-id';
  const CLOSED_AT = 'horelia.tab-closed-at';
  const TABS_CHANNEL = 'horelia.tabs';
  const AUTH_CHANNEL = /^sb-.+-auth-token$/;
  const ASK_MS = 150;

  // The session of this tab lives in the tab (the salon computer).
  function tabOnly(store) {
    return store.getItem(TAB_ONLY) === '1' || store.getItem(SESSION_KEY) !== null;
  }

  function forget(store) {
    store.removeItem(SESSION_KEY);
    store.removeItem(TAB_ONLY);
  }

  function newId(crypto) {
    if (crypto && typeof crypto.randomUUID === 'function') return crypto.randomUUID();
    return `${Date.now()}-${Math.random().toString(36).slice(2)}`;
  }

  // 1. The auth channels of gotrue: nothing in or out of a tab-only tab.
  function isolate(scope, store) {
    const Original = scope.BroadcastChannel;
    if (typeof Original !== 'function' || Original.horeliaGuarded) return;
    class GuardedChannel extends Original {
      constructor(name) {
        super(name);
        this.horeliaAuth = AUTH_CHANNEL.test(String(name));
      }

      horeliaBlocked() {
        return this.horeliaAuth && tabOnly(store);
      }

      postMessage(message) {
        if (this.horeliaBlocked()) return;
        super.postMessage(message);
      }

      set onmessage(listener) {
        super.onmessage = typeof listener === 'function'
          ? (event) => {
            if (!this.horeliaBlocked()) listener.call(this, event);
          }
          : listener;
      }

      get onmessage() {
        return super.onmessage;
      }

      addEventListener(type, listener, options) {
        if (type !== 'message' || typeof listener !== 'function') {
          super.addEventListener(type, listener, options);
          return;
        }
        super.addEventListener(type, (event) => {
          if (!this.horeliaBlocked()) listener.call(this, event);
        }, options);
      }
    }
    GuardedChannel.horeliaGuarded = true;
    scope.BroadcastChannel = GuardedChannel;
  }

  // 3. Reopened after closing (not a reload): forget.
  function restoredAfterClose(store, navigationType) {
    const closed = store.getItem(CLOSED_AT);
    store.removeItem(CLOSED_AT);
    return closed !== null && navigationType !== 'reload';
  }

  // 2. A copy of a live tab: forget. Answers the copies of this one.
  function checkDuplicate(scope, store, wait) {
    const Channel = scope.BroadcastChannel;
    if (typeof Channel !== 'function') return Promise.resolve(false);
    const channel = new Channel(TABS_CHANNEL);
    const id = store.getItem(TAB_ID);
    const ask = id !== null && tabOnly(store);
    return new Promise((resolve) => {
      let answered = false;
      channel.onmessage = (event) => {
        const data = event.data || {};
        const mine = store.getItem(TAB_ID);
        if (data.type === 'who' && data.id === mine && data.from !== mine) {
          channel.postMessage({ type: 'here', id: mine });
        } else if (data.type === 'here' && ask && data.id === id) {
          answered = true;
        }
      };
      if (!ask) {
        if (id === null) store.setItem(TAB_ID, newId(scope.crypto));
        resolve(false);
        return;
      }
      // The copy asks with a nonce in "from", so it never answers itself.
      channel.postMessage({ type: 'who', id, from: newId(scope.crypto) });
      wait(() => {
        if (answered) {
          forget(store);
          store.setItem(TAB_ID, newId(scope.crypto));
        }
        resolve(answered);
      });
    });
  }

  function navigationTypeOf(scope) {
    try {
      const entry = scope.performance.getEntriesByType('navigation')[0];
      return entry ? entry.type : 'navigate';
    } catch (_) {
      return 'navigate';
    }
  }

  // Starts the guard; the app loads when it resolves.
  function start(scope) {
    let store;
    try {
      store = scope.sessionStorage;
    } catch (_) {
      return Promise.resolve();
    }
    if (!store) return Promise.resolve();
    isolate(scope, store);
    if (restoredAfterClose(store, navigationTypeOf(scope))) forget(store);
    scope.addEventListener('pagehide', (event) => {
      if (!event.persisted) store.setItem(CLOSED_AT, String(Date.now()));
    });
    return checkDuplicate(scope, store, (done) => scope.setTimeout(done, ASK_MS))
      .catch(() => false)
      .then(() => undefined);
  }

  const api = { start, isolate, restoredAfterClose, checkDuplicate, tabOnly, forget };
  if (typeof module !== 'undefined' && module.exports) module.exports = api;
  if (global) global.horeliaTabGuard = api;
})(typeof window !== 'undefined' ? window : null);
