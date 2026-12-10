/* GameVault — ПР18: сповіщення користувача, дзвіночок і сторінка історії */
(function () {
  "use strict";

  var GV = window.GV;
  if (!GV) return;

  var base = GV.base || "";
  var panel = null;

  function state() { return GV.api ? GV.api.state : null; }
  function esc(v) {
    return String(v == null ? "" : v).replace(/[&<>"']/g, function (ch) {
      return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[ch];
    });
  }
  function user() { return state() ? state().user : null; }
  function items() { return (state() && state().notifications) || []; }
  function unread() { return Number(state() && state().notificationsUnread) || 0; }

  function dateLabel(value) {
    if (!value) return "";
    var date = new Date(String(value).replace(" ", "T"));
    if (isNaN(date.getTime())) return String(value);
    return date.toLocaleString("uk-UA", {
      day: "2-digit", month: "2-digit", year: "numeric",
      hour: "2-digit", minute: "2-digit"
    });
  }

  function linkFor(n) {
    if (!n || !n.link) return "";
    return /^https?:\/\//i.test(n.link) ? n.link : base + n.link;
  }

  function icon(type) {
    if (type === "order") return "✓";
    if (type === "balance") return "₴";
    if (type === "library") return "▣";
    if (type === "welcome") return "✦";
    return "i";
  }

  function itemHTML(n) {
    var tag = linkFor(n) ? "a" : "div";
    return "<" + tag + ' class="notif-item' + (n.read ? " is-read" : "") + '"' +
      ' data-notif-id="' + Number(n.id) + '"' +
      (linkFor(n) ? ' href="' + esc(linkFor(n)) + '"' : "") + ">" +
      '<span class="notif-item__icon notif-item__icon--' + esc(n.type) + '">' + icon(n.type) + "</span>" +
      '<span class="notif-item__body"><strong>' + esc(n.title) + "</strong>" +
      "<span>" + esc(n.message) + "</span>" +
      '<time>' + esc(dateLabel(n.createdAt)) + "</time></span></" + tag + ">";
  }

  function bellHTML() {
    return '<svg width="21" height="21" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">' +
      '<path d="M18 8a6 6 0 0 0-12 0c0 7-3 7-3 9h18c0-2-3-2-3-9"/><path d="M10 21h4"/></svg>' +
      '<span class="notif-bell__badge" hidden>0</span>';
  }

  function ensureBell() {
    var actions = document.querySelector("header .header-inner .actions");
    if (!actions || document.getElementById("notif-bell")) return;
    var button = document.createElement("button");
    button.id = "notif-bell";
    button.className = "notif-bell";
    button.type = "button";
    button.setAttribute("aria-label", "Сповіщення");
    button.setAttribute("aria-expanded", "false");
    button.innerHTML = bellHTML();
    var accountLink = actions.querySelector(".icon-link");
    actions.insertBefore(button, accountLink || null);
    button.addEventListener("click", function (e) {
      e.stopPropagation();
      togglePanel();
    });
  }

  function ensurePanel() {
    if (panel) return panel;
    panel = document.createElement("div");
    panel.id = "notif-panel";
    panel.className = "notif-panel";
    panel.hidden = true;
    panel.innerHTML = '<div class="notif-panel__head"><strong>Сповіщення</strong>' +
      '<button type="button" class="notif-panel__all" data-notif-read-all hidden>Прочитати всі</button></div>' +
      '<div class="notif-panel__list" id="notif-panel-list"></div>' +
      '<a class="notif-panel__footer" href="' + base + 'account/notifications.html">Усі сповіщення</a>';
    document.body.appendChild(panel);
    panel.addEventListener("click", function (e) {
      var all = e.target.closest("[data-notif-read-all]");
      if (all) {
        e.preventDefault();
        markAll();
        return;
      }
      var item = e.target.closest("[data-notif-id]");
      if (!item) return;
      markRead(Number(item.getAttribute("data-notif-id")));
      // Посилання обробляє браузер; для div переходимо вручну.
      if (item.tagName !== "A") {
        var n = items().filter(function (x) { return Number(x.id) === Number(item.getAttribute("data-notif-id")); })[0];
        if (n && linkFor(n)) window.location.href = linkFor(n);
      }
    });
    document.addEventListener("click", function (e) {
      if (!panel || panel.hidden) return;
      if (e.target.closest("#notif-bell") || e.target.closest("#notif-panel")) return;
      closePanel();
    });
    document.addEventListener("keydown", function (e) {
      if (e.key === "Escape") closePanel();
    });
    return panel;
  }

  function renderBell() {
    var button = document.getElementById("notif-bell");
    if (!user()) {
      if (button) button.remove();
      if (panel) closePanel();
      return;
    }
    ensureBell();
    button = document.getElementById("notif-bell");
    if (!button) return;
    var badge = button.querySelector(".notif-bell__badge");
    var n = unread();
    if (badge) {
      badge.hidden = n <= 0;
      badge.textContent = n > 99 ? "99+" : String(n);
    }
    button.classList.toggle("has-unread", n > 0);
    button.setAttribute("aria-label", n > 0 ? "Сповіщення: " + n + " нових" : "Сповіщення");
  }

  function renderPanel() {
    ensurePanel();
    var list = document.getElementById("notif-panel-list");
    var all = panel.querySelector("[data-notif-read-all]");
    if (!list) return;
    if (!items().length) {
      list.innerHTML = '<p class="notif-empty">Сповіщень поки немає.</p>';
    } else {
      list.innerHTML = items().slice(0, 10).map(itemHTML).join("");
    }
    if (all) all.hidden = unread() <= 0;
  }

  function renderPage() {
    var host = document.getElementById("notifications-page");
    if (!host) return;
    if (!user()) {
      host.innerHTML = '<div class="catalog-empty"><p>Увійдіть, щоб переглянути сповіщення.</p>' +
        '<p><a href="' + base + 'account/login.html">Увійти в акаунт</a></p></div>';
      return;
    }
    if (!items().length) {
      host.innerHTML = '<div class="catalog-empty"><p>Сповіщень поки немає.</p>' +
        '<p><a href="' + base + 'catalog/">Перейти до каталогу</a></p></div>';
      return;
    }
    host.innerHTML = '<div class="notif-page-list">' + items().map(itemHTML).join("") + "</div>" +
      (unread() > 0 ? '<p><button type="button" class="btn btn-secondary btn-sm" data-notif-read-all>Позначити всі прочитаними</button></p>' : "");
    host.addEventListener("click", function (e) {
      var all = e.target.closest("[data-notif-read-all]");
      if (all) {
        e.preventDefault();
        markAll();
        return;
      }
      var item = e.target.closest("[data-notif-id]");
      if (item) markRead(Number(item.getAttribute("data-notif-id")));
    });
  }

  function applyState(data) {
    var s = state();
    if (!s) return;
    if (data && data.items) s.notifications = data.items;
    if (data && data.unread !== undefined) s.notificationsUnread = Number(data.unread) || 0;
    renderBell();
    renderPanel();
    renderPage();
  }

  function markRead(id) {
    if (!id || !GV.api) return;
    GV.api.request("notifications/read", { id: id }).then(function (res) {
      applyState(res && res.data ? res.data : res);
    }).catch(function () {});
  }

  function markAll() {
    if (!GV.api) return;
    GV.api.request("notifications/read-all").then(function (res) {
      applyState(res && res.data ? res.data : res);
    }).catch(function () {});
  }

  function refresh() {
    if (!GV.api || !user()) return Promise.resolve();
    return GV.api.request("notifications", null, "GET").then(function (res) {
      applyState(res && res.data ? res.data : res);
    }).catch(function () {});
  }

  function togglePanel() {
    if (panel && !panel.hidden) {
      closePanel();
      return;
    }
    ensurePanel();
    renderPanel();
    panel.hidden = false;
    var bell = document.getElementById("notif-bell");
    if (bell) bell.setAttribute("aria-expanded", "true");
  }

  function closePanel() {
    if (!panel) return;
    panel.hidden = true;
    var bell = document.getElementById("notif-bell");
    if (bell) bell.setAttribute("aria-expanded", "false");
  }

  window.GV.notifications = { refresh: refresh, render: applyState };

  document.addEventListener("DOMContentLoaded", function () {
    var boot = (window.GV && GV.api) ? GV.api.ready() : Promise.resolve();
    boot.then(function () {
      renderBell();
      renderPanel();
      renderPage();
      if (user() && document.getElementById("notifications-page")) refresh();
      if (user() && new URLSearchParams(location.search).get("notif") === "1") {
        setTimeout(togglePanel, 150);
      }
    });
  });
})();
