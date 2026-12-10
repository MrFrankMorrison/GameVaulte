/* GameVault — клієнт HTTP API (ПР17: замість localStorage працює PHP + MySQL) */
(function () {
  "use strict";

  var base = window.GV_BASE || "";
  var url = base + "api/index.php";

  var state = {
    user: null,
    users: [],
    orders: [],
    promos: [],
    events: [],
    catalog: null,
    notifications: [],
    notificationsUnread: 0,
    rawg: null,
    support: [],
    error: null,
    loaded: false
  };

  function request(action, payload, method) {
    var opts = {
      method: method || "POST",
      credentials: "same-origin",
      headers: {
        "Accept": "application/json",
        "Content-Type": "application/json"
      }
    };
    if (opts.method !== "GET" && opts.method !== "HEAD") {
      opts.body = JSON.stringify(payload || {});
    }
    return fetch(url + "?action=" + encodeURIComponent(action), opts)
      .then(function (res) {
        return res.json().catch(function () {
          throw new Error("Сервер повернув некоректну відповідь");
        }).then(function (data) {
          if (!res.ok || !data.ok) {
            throw new Error(data && data.error ? data.error : "Помилка запиту (" + res.status + ")");
          }
          return data;
        });
      });
  }

  function apply(data) {
    state.catalog = data.catalog || null;
    state.user = data.user || null;
    state.users = data.users || state.users || [];
    state.orders = data.orders || state.orders || [];
    state.promos = data.promos || [];
    state.events = data.events || [];
    state.notifications = data.notifications || state.notifications || [];
    state.notificationsUnread = data.notificationsUnread !== undefined
      ? Number(data.notificationsUnread) || 0
      : (state.notificationsUnread || 0);
    state.rawg = data.rawg || state.rawg || null;
    state.support = data.support || state.support || [];
    state.loaded = true;

    if (data.catalog && data.catalog.games) {
      window.GV_DATA = {
        games: data.catalog.games,
        genres: data.catalog.genres || [],
        platforms: data.catalog.platforms || []
      };
      if (window.GV) {
        window.GV.data = window.GV_DATA;
      }
    }
    return state;
  }

  function refresh() {
    return request("bootstrap", null, "GET").then(function (res) {
      return apply(res.data);
    });
  }

  var readyPromise = null;

  function ready() {
    if (readyPromise) {
      return readyPromise;
    }
    readyPromise = request("bootstrap", null, "GET")
      .then(function (res) {
        apply(res.data);
        return state;
      })
      .catch(function (err) {
        state.error = err.message || String(err);
        state.loaded = true;
        // Без відповіді API каталог лишається порожнім: резервних даних у JS немає.
        window.GV_DATA = window.GV_DATA || { games: [], genres: [], platforms: [] };
        return state;
      })
      .then(function (result) {
        document.dispatchEvent(new CustomEvent("gv:ready", { detail: result }));
        return result;
      });
    return readyPromise;
  }

  window.GV = window.GV || {};
  window.GV.api = {
    url: url,
    state: state,
    request: request,
    refresh: refresh,
    ready: ready,
    apply: apply
  };

  // Одразу починаємо завантаження, щоб не втрачати час до DOMContentLoaded.
  ready();
})();
