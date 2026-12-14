/* GameVault — акаунти, гаманець, бібліотека, замовлення, промокоди, заходи.
   ПР17: усі дані зберігаються в MySQL і доступні через PHP API (js/api.js). */
(function () {
  "use strict";

  var base = window.GV_BASE || "";
  var DEFAULT_BALANCE = 0;
  var ADMIN_EMAIL = "admin@gamevault.ua";

  function A() { return window.GV.api; }

  function S() {
    return A() ? A().state : { user: null, users: [], orders: [], promos: [], events: [] };
  }

  function games() {
    return (window.GV_DATA && window.GV_DATA.games) || [];
  }

  function gameById(id) {
    var list = games();
    for (var i = 0; i < list.length; i += 1) {
      if (list[i].id === id) return list[i];
    }
    return null;
  }

  function plural(n, one, few, many) {
    var tail = n % 100;
    if (tail >= 11 && tail <= 14) return many;
    tail = n % 10;
    if (tail === 1) return one;
    if (tail >= 2 && tail <= 4) return few;
    return many;
  }

  /** Поточний користувач у форматі, звичному для сторінок. */
  function currentUser() {
    var u = S().user;
    if (!u) return null;
    return {
      id: u.id,
      email: u.email,
      role: u.role,
      balance: Number(u.balance) || 0,
      friendCode: u.friendCode || "",
      displayName: u.displayName || "Гравець",
      avatar: u.avatar || "q",
      avatarUrl: u.avatarUrl || "",
      frame: u.frame || "none",
      bio: u.bio || "",
      library: (u.library || []).map(function (row) { return row.id; }),
      libraryRows: u.library || [],
      orders: u.orders || [],
      createdAt: u.createdAt
    };
  }

  function readUsers() {
    return S().users || [];
  }

  function findUser(email) {
    var target = String(email || "").trim().toLowerCase();
    var list = readUsers();
    for (var i = 0; i < list.length; i += 1) {
      if (String(list[i].email).toLowerCase() === target) return list[i];
    }
    var me = currentUser();
    return me && me.email === target ? me : null;
  }

  /* ----------------------------- авторизація ----------------------------- */

  function login(email, password) {
    return A().request("login", {
      email: String(email || "").trim().toLowerCase(),
      password: String(password || "")
    }).then(function (res) {
      S().user = res.user || null;
      return A().refresh().then(function () {
        return currentUser();
      });
    });
  }

  function logout() {
    return A().request("logout").then(function () {
      S().user = null;
      S().users = [];
      S().orders = [];
      return true;
    });
  }

  function register(email, password) {
    return A().request("register", {
      email: String(email || "").trim().toLowerCase(),
      password: String(password || "")
    }).then(function (res) {
      return A().refresh().then(function () { return res.user; });
    });
  }

  /* ----------------------- адміністрування користувачів ------------------ */

  function createUser(email, password, balance) {
    return A().request("admin/user/create", {
      email: email, password: password, balance: balance
    }).then(function (res) {
      S().users = res.users || [];
      return findUser(email);
    });
  }

  function getBalance(email) {
    var user = findUser(email);
    return user ? Number(user.balance) || 0 : 0;
  }

  function setBalance(email, value) {
    return A().request("admin/balance", { email: email, balance: value }).then(function (res) {
      S().users = res.users || [];
      return findUser(email);
    });
  }

  function addLibrary(email, gameId) {
    return A().request("admin/library/add", { email: email, game: gameId }).then(function (res) {
      S().users = res.users || [];
      return true;
    });
  }

  function clearLibrary(email) {
    return A().request("admin/library/clear", { email: email }).then(function (res) {
      S().users = res.users || [];
      return true;
    });
  }

  function removeLibrary(email, gameId) {
    // Видалення окремої гри виконується очищенням і повторним додаванням решти.
    var user = findUser(email);
    var keep = user ? (user.library || []).filter(function (id) { return id !== gameId; }) : [];
    return clearLibrary(email).then(function () {
      return keep.reduce(function (chain, id) {
        return chain.then(function () { return addLibrary(email, id); });
      }, Promise.resolve(true));
    });
  }

  /* ----------------------------- бібліотека ------------------------------ */

  function library(email) {
    var user = currentUser();
    if (!user || (email && String(email).toLowerCase() !== user.email)) return [];
    return (user.libraryRows || []).map(function (row) {
      var game = gameById(row.id);
      return game ? {
        game: game,
        activatedAt: row.activatedAt,
        status: row.status || "new",
        userRating: row.userRating || 0,
        note: row.note || ""
      } : null;
    }).filter(Boolean);
  }

  function updateLibrary(gameId, data) {
    return A().request("library/update", {
      game: gameId,
      status: data.status || "new",
      rating: Number(data.rating) || 0,
      note: data.note || ""
    }).then(function (res) {
      if (res.user) S().user = res.user;
      return res.user;
    });
  }

  /* ----------------------------- замовлення ------------------------------ */

  function addOrder(user, rows, total, orderId) {
    var first = rows && rows[0] ? rows[0] : null;
    if (!first || !first.game) return Promise.reject(new Error("Порожнє замовлення"));
    return A().request("admin/order/create", {
      email: user ? user.email : "",
      game: first.game.id,
      qty: first.qty || 1,
      total: total
    }).then(function (res) {
      S().orders = res.orders || [];
      S().users = res.users || [];
      return { id: res.number, email: user ? user.email : "", items: rows, total: total, status: "paid", createdAt: new Date().toISOString() };
    });
  }

  function ordersFor(email) {
    var me = currentUser();
    var target = String(email || "").toLowerCase();
    if (me && me.email === target) return me.orders || [];
    return (S().orders || []).filter(function (o) { return String(o.email).toLowerCase() === target; });
  }

  function ordersAll() {
    return S().orders || [];
  }

  function updateOrderStatus(id, status) {
    return A().request("admin/order/status", { id: id, status: status }).then(function (res) {
      S().orders = res.orders || [];
      S().users = res.users || [];
      return true;
    });
  }

  /* ------------------------------ промокоди ------------------------------ */

  function readPromos() { return S().promos || []; }

  function getPromo(code) {
    var target = String(code || "").trim().toUpperCase();
    if (!target) return null;
    var list = readPromos();
    for (var i = 0; i < list.length; i += 1) {
      if (list[i].code === target && list[i].active === true) return list[i];
    }
    return null;
  }

  function createPromo(code, percent) {
    return A().request("admin/promo/save", { code: code, percent: percent }).then(function (res) {
      S().promos = res.promos || [];
      return getPromo(code);
    });
  }

  function deletePromo(code) {
    return A().request("admin/promo/delete", { code: code }).then(function (res) {
      S().promos = res.promos || [];
      return true;
    });
  }

  function togglePromo(code) {
    return A().request("admin/promo/toggle", { code: code }).then(function (res) {
      S().promos = res.promos || [];
      return getPromo(code);
    });
  }

  /* -------------------------------- заходи ------------------------------- */

  function todayISO() {
    var d = new Date();
    var m = String(d.getMonth() + 1);
    var day = String(d.getDate());
    if (m.length < 2) m = "0" + m;
    if (day.length < 2) day = "0" + day;
    return d.getFullYear() + "-" + m + "-" + day;
  }

  function readEvents() { return S().events || []; }

  function createEvent(title, percent, start, end) {
    return A().request("admin/event/save", {
      title: title, percent: percent, start: start || "", end: end || ""
    }).then(function (res) {
      S().events = res.events || [];
      return (res.events || [])[0] || null;
    });
  }

  function deleteEvent(id) {
    return A().request("admin/event/delete", { id: id }).then(function (res) {
      S().events = res.events || [];
      return true;
    });
  }

  function toggleEvent(id) {
    return A().request("admin/event/toggle", { id: id }).then(function (res) {
      S().events = res.events || [];
      return true;
    });
  }

  function eventIsLive(event) {
    if (!event || event.active !== true) return false;
    var today = todayISO();
    if (event.start && today < event.start) return false;
    if (event.end && today > event.end) return false;
    return true;
  }

  function getActiveEvents() {
    return readEvents().filter(eventIsLive);
  }

  /* ------------------------------- подання ------------------------------- */

  function userCardHTML(user) {
    var list = (user.library || []).map(gameById).filter(Boolean);
    return {
      email: user.email,
      role: user.role || "user",
      balance: Number(user.balance) || 0,
      friendCode: user.friendCode || "",
      library: (user.library || []).length,
      libraryTitles: list.map(function (g) { return g.title; }).join(", "),
      createdAt: user.createdAt
    };
  }

  function renderLibrary() {
    var grid = document.querySelector("#library-grid");
    if (!grid) return;
    var user = currentUser();
    if (!user) {
      grid.innerHTML = '<div class="catalog-empty"><p>Увійдіть, щоб переглянути бібліотеку.</p>' +
        '<p><a href="' + base + 'account/login.html">Увійти в акаунт</a></p></div>';
      return;
    }
    var rows = library(user.email);
    if (!rows.length) {
      grid.innerHTML = '<div class="catalog-empty"><p>Бібліотека порожня. Придбайте ігри в каталозі.</p><p><a href="' + base + 'catalog/">Перейти до каталогу</a></p></div>';
      return;
    }

    var query = ((document.querySelector("#library-search") || {}).value || "").trim().toLowerCase();
    var statusFilter = (document.querySelector("#library-status-filter") || {}).value || "all";
    var sort = (document.querySelector("#library-sort") || {}).value || "recent";

    var filtered = rows.filter(function (row) {
      if (statusFilter !== "all" && row.status !== statusFilter) return false;
      if (!query) return true;
      return (row.game.title + " " + row.game.genre).toLowerCase().indexOf(query) !== -1;
    });
    if (!filtered.length) {
      grid.innerHTML = '<div class="catalog-empty"><p>Нічого не знайдено.</p></div>';
      return;
    }
    if (sort === "title") {
      filtered.sort(function (a, b) { return a.game.title.localeCompare(b.game.title, "uk"); });
    } else if (sort === "rating") {
      filtered.sort(function (a, b) { return (b.userRating || 0) - (a.userRating || 0); });
    } else if (sort === "status") {
      filtered.sort(function (a, b) { return a.status.localeCompare(b.status); });
    }

    var statusLabel = { new: "Нова", playing: "Граю", completed: "Пройдено" };
    grid.innerHTML = filtered.map(function (row) {
      var g = row.game;
      var cover = window.GV && window.GV.cover ? window.GV.cover(g) : base + "img/covers/cover-" + g.cover + ".svg";
      var stars = "";
      for (var i = 1; i <= 5; i += 1) stars += i <= row.userRating ? "★" : "☆";
      var statusOptions = ["new", "playing", "completed"].map(function (value) {
        return '<option value="' + value + '"' + (row.status === value ? " selected" : "") + ">" + statusLabel[value] + "</option>";
      }).join("");
      var ratingOptions = ['<option value="0">—</option>'];
      for (var r = 1; r <= 5; r += 1) {
        ratingOptions.push('<option value="' + r + '"' + (row.userRating === r ? " selected" : "") + ">" + r + " / 5</option>");
      }
      return '<article class="library-card" data-library-card="' + window.GV.esc(g.id) + '">' +
        '<div class="game-card__cover"><img src="' + cover + '" alt="Обкладинка гри ' + window.GV.esc(g.title) + '" width="600" height="400" loading="lazy" decoding="async"></div>' +
        '<div class="game-card__body"><div class="library-card__top"><h3 class="game-card__title"><a href="' + (window.GV ? window.GV.link(g) : base + "catalog/game.html?id=" + g.id) + '">' + window.GV.esc(g.title) + '</a></h3>' +
        '<span class="status ' + (row.status === "completed" ? "status--on" : "status--off") + '">' + statusLabel[row.status] + '</span></div>' +
        '<p class="game-card__meta">Активовано ' + row.activatedAt + " · " + window.GV.esc(g.genre) + '</p>' +
        '<p class="library-card__stars" data-lib-stars>' + stars + '</p>' +
        '<div class="library-card__controls">' +
          '<label class="library-card__field"><span>Статус</span><select data-lib-status>' + statusOptions + '</select></label>' +
          '<label class="library-card__field"><span>Оцінка</span><select data-lib-rating>' + ratingOptions.join("") + '</select></label>' +
          '<label class="library-card__field library-card__note"><span>Нотатка</span><input data-lib-note maxlength="500" value="' + window.GV.esc(row.note) + '" placeholder="Коротка нотатка про гру"></label>' +
          '<button class="btn btn-primary btn-sm" type="button" data-lib-save>Зберегти</button>' +
        '</div>' +
        '<div class="game-card__footer"><a class="btn btn-sm btn-secondary" href="' + (window.GV ? window.GV.link(g) : base + "catalog/game.html?id=" + g.id) + '">Сторінка</a></div>' +
        '</div></article>';
    }).join("");
  }

  function renderWallet() {
    var host = document.querySelector(".account-layout > div");
    if (!host) return;
    var user = currentUser();
    host.innerHTML = '<div class="account-wallet"><div class="account-wallet__item"><span>Баланс гаманця</span><strong id="wallet-balance">' + (user ? window.GV.money(Number(user.balance) || 0) : window.GV.money(DEFAULT_BALANCE)) + '</strong></div>' +
      '<div class="account-wallet__item"><span>Ігор у бібліотеці</span><strong id="wallet-library">' + (user ? (user.library || []).length : 0) + '</strong></div>' +
      '<div class="account-wallet__item"><span>Активних замовлень</span><strong id="wallet-orders">' + (user ? (user.orders || []).length : 0) + '</strong></div></div>' +
      '<div class="library-tools">' +
        '<label class="library-search"><span class="visually-hidden">Пошук у бібліотеці</span><input id="library-search" type="search" placeholder="Пошук у бібліотеці…" autocomplete="off"></label>' +
        '<label class="library-filter"><span class="visually-hidden">Фільтр статусу</span><select id="library-status-filter"><option value="all">Усі статуси</option><option value="new">Нові</option><option value="playing">Граю</option><option value="completed">Пройдено</option></select></label>' +
        '<label class="library-filter"><span class="visually-hidden">Сортування</span><select id="library-sort"><option value="recent">Спочатку нові</option><option value="title">За назвою</option><option value="rating">За оцінкою</option><option value="status">За статусом</option></select></label>' +
      '</div>' +
      '<div class="library-grid" id="library-grid"></div>';
    ["library-search", "library-status-filter", "library-sort"].forEach(function (id) {
      var el = document.getElementById(id);
      if (el) el.addEventListener(el.tagName === "SELECT" ? "change" : "input", renderLibrary);
    });
    renderLibrary();
  }

  function renderOrders() {
    var host = document.querySelector("#account-list");
    if (!host) return;
    var user = currentUser();
    if (!user) {
      host.innerHTML = '<div class="catalog-empty"><p>Увійдіть, щоб переглянути замовлення.</p>' +
        '<p><a href="' + base + 'account/login.html">Увійти в акаунт</a></p></div>';
      return;
    }
    var rows = ordersFor(user.email);
    var html = "";
    if (!rows.length) {
      html = '<div class="catalog-empty"><p>Замовлень поки немає.</p><p><a href="' + base + 'catalog/">Перейти до каталогу</a></p></div>';
    }
    rows.forEach(function (o) {
      var count = (o.items || []).reduce(function (n, i) { return n + (i.qty || 1); }, 0);
      var statusLabel = { paid: "Оплачено", refunded: "Повернено", pending: "Очікує" };
      html += '<article class="order-card"><div><h3>Замовлення ' + o.id + '</h3><p>' + new Date(o.createdAt).toLocaleString('uk-UA') + ' · ' + count + ' ' + plural(count, "товар", "товари", "товарів") + ' · ' + window.GV.money(o.total) + '</p></div><span class="status ' + (o.status === 'paid' ? 'status--on' : 'status--off') + '">' + (statusLabel[o.status] || o.status) + '</span></article>';
    });
    host.innerHTML = html;
  }

  function updateAuthUI() {
    var hosts = document.querySelectorAll("header .actions .icon-link");
    var user = currentUser();
    hosts.forEach(function (el) {
      if (user) {
        el.setAttribute("href", base + "account/profile.html");
        var avatar = user.avatar === "custom" && user.avatarUrl
          ? base + user.avatarUrl
          : base + "img/avatars/" + (["q","a1","a2","a3","a4","a5","a6","a7","a8"].indexOf(user.avatar) === -1 ? "q" : user.avatar) + ".svg";
        el.innerHTML = '<img class="user-avatar" src="' + avatar + '" alt="" width="24" height="24"><span>' +
          window.GV.esc(user.displayName || "Гравець") + "</span>";
      } else {
        el.setAttribute("href", base + "account/login.html");
        el.innerHTML = '<svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><circle cx="12" cy="8" r="4"/><path d="M4 21c0-4 3.6-6 8-6s8 2 8 6"/></svg><span>Увійти</span>';
      }
    });
    var actions = document.querySelector("header .header-inner .actions");
    if (actions) {
      var adminLink = document.getElementById("admin-shortcut");
      if (user && user.role === "admin") {
        if (!adminLink) {
          adminLink = document.createElement("a");
          adminLink.id = "admin-shortcut";
          adminLink.className = "admin-shortcut";
          adminLink.href = base + "admin/";
          adminLink.innerHTML = '<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" aria-hidden="true"><path d="M4 20V10M10 20V4M16 20v-7M22 20H2"/></svg><span>Адмінпанель</span>';
          actions.insertBefore(adminLink, actions.firstChild);
        }
      } else if (adminLink) {
        adminLink.remove();
      }
    }
  }

  function refreshUI() {
    updateAuthUI();
    if (document.querySelector("#library-grid")) renderWallet();
    if (document.querySelector("#account-list")) renderOrders();
  }

  function syncRawg() {
    return A().request("admin/rawg/sync").then(function (res) {
      if (res.rawg) S().rawg = res.rawg;
      return res;
    });
  }

  document.addEventListener("click", function (e) {
    var btn = e.target.closest("[data-lib-save]");
    if (!btn) return;
    var card = btn.closest("[data-library-card]");
    if (!card) return;
    var gameId = card.getAttribute("data-library-card");
    var status = card.querySelector("[data-lib-status]");
    var rating = card.querySelector("[data-lib-rating]");
    var note = card.querySelector("[data-lib-note]");
    btn.disabled = true;
    updateLibrary(gameId, {
      status: status ? status.value : "new",
      rating: rating ? rating.value : 0,
      note: note ? note.value : ""
    }).then(function () {
      renderLibrary();
      if (window.GV.toast) window.GV.toast("Бібліотеку оновлено");
    }).catch(function (err) {
      if (window.GV.toast) window.GV.toast(err.message || "Не вдалося зберегти");
    }).then(function () {
      btn.disabled = false;
    });
  });

  window.GV = window.GV || {};
  window.GV.accounts = {
    ready: function () { return A().ready(); },
    currentUser: currentUser,
    readUsers: readUsers,
    findUser: findUser,
    login: login,
    logout: logout,
    register: register,
    createUser: createUser,
    getBalance: getBalance,
    setBalance: setBalance,
    addLibrary: addLibrary,
    removeLibrary: removeLibrary,
    clearLibrary: clearLibrary,
    library: library,
    updateLibrary: updateLibrary,
    addOrder: addOrder,
    ordersFor: ordersFor,
    ordersAll: ordersAll,
    updateOrderStatus: updateOrderStatus,
    syncRawg: syncRawg,
    readPromos: readPromos,
    getPromo: getPromo,
    createPromo: createPromo,
    deletePromo: deletePromo,
    togglePromo: togglePromo,
    readEvents: readEvents,
    createEvent: createEvent,
    deleteEvent: deleteEvent,
    toggleEvent: toggleEvent,
    getActiveEvents: getActiveEvents,
    userCard: userCardHTML,
    renderLibrary: renderLibrary,
    renderWallet: renderWallet,
    renderOrders: renderOrders,
    updateAuthUI: updateAuthUI,
    refreshUI: refreshUI
  };

  document.addEventListener("DOMContentLoaded", function () {
    A().ready().then(function () {
      refreshUI();
      if (A().state.error && document.querySelector(".account-layout, #login-form")) {
        window.GV.toast("Сервер недоступний: " + A().state.error);
      }
    });
  });

  document.addEventListener("click", function (e) {
    var link = e.target.closest("[data-logout]");
    if (!link || !A()) return;
    e.preventDefault();
    A().request("logout").then(function () {
      A().state.user = null;
      A().state.users = [];
      A().state.orders = [];
      window.location.href = base + "account/login.html";
    });
  });
})();
