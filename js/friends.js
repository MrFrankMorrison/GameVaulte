/* GameVault — ПР18: друзі за кодом і чат */
(function () {
  "use strict";

  var GV = window.GV;
  if (!GV) return;

  var base = GV.base || "";
  var state = null;
  var active = null;
  var poll = null;

  function $(sel) { return document.querySelector(sel); }
  function esc(v) {
    return String(v == null ? "" : v).replace(/[&<>"']/g, function (ch) {
      return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[ch];
    });
  }
  function user() { return GV.api && GV.api.state ? GV.api.state.user : null; }
  function api(action, payload, method) { return GV.api.request(action, payload || {}, method || "POST"); }
  function toast(text) { if (GV.toast) GV.toast(text); }
  function dateLabel(value) {
    if (!value) return "";
    var d = new Date(String(value).replace(" ", "T"));
    return isNaN(d.getTime()) ? String(value) : d.toLocaleString("uk-UA", {
      day: "2-digit", month: "2-digit", hour: "2-digit", minute: "2-digit"
    });
  }

  function setState(data) {
    if (!data) return;
    state = data;
    render();
  }

  function loadFriends() {
    return api("friends", null, "GET").then(function (res) {
      setState(res && res.data ? res.data : res);
    }).catch(function (err) { toast(err.message || "Не вдалося завантажити друзів"); });
  }

  function requestHTML(item) {
    return '<div class="friend-request"><div><strong>' + esc(item.displayName) + '</strong>' +
      '<span>Код: ' + esc(item.friendCode) + '</span></div>' +
      '<div class="friend-request__actions">' +
        '<button class="btn btn-primary btn-sm" type="button" data-friend-accept="' + item.friendshipId + '">Прийняти</button>' +
        '<button class="btn btn-ghost btn-sm" type="button" data-friend-decline="' + item.friendshipId + '">Відхилити</button>' +
      '</div></div>';
  }

  function friendHTML(item) {
    return '<button type="button" class="friend-row' + (active === item.friendCode ? " is-active" : "") + '" data-chat-code="' + esc(item.friendCode) + '">' +
      '<span class="friend-row__avatar">' + esc((item.displayName || "?").charAt(0).toUpperCase()) + '</span>' +
      '<span class="friend-row__body"><strong>' + esc(item.displayName) + '</strong>' +
      '<span>' + (item.lastMessage ? esc(item.lastMessage) : "Почніть діалог") + '</span></span>' +
      '<span class="friend-row__side">' + (item.unread ? '<b class="friend-row__unread">' + item.unread + '</b>' : "") +
      '<time>' + (item.lastAt ? esc(dateLabel(item.lastAt)) : "") + '</time></span>' +
      '</button>';
  }

  function render() {
    if (!state) return;
    var code = $("#my-friend-code");
    if (code) code.textContent = state.me.friendCode || "—";

    var requests = $("#friend-requests");
    if (requests) {
      var incoming = state.incoming || [];
      var outgoing = state.outgoing || [];
      var html = "";
      if (incoming.length) {
        html += '<div class="friends-block"><h2>Запити до вас</h2>' + incoming.map(requestHTML).join("") + '</div>';
      }
      if (outgoing.length) {
        html += '<div class="friends-block"><h2>Надіслані запити</h2><p class="field-note">' +
          outgoing.map(function (x) { return esc(x.displayName) + " · " + esc(x.friendCode); }).join("<br>") + '</p></div>';
      }
      requests.innerHTML = html;
    }

    var list = $("#friends-list");
    var count = $("#friends-count");
    if (count) count.textContent = (state.friends || []).length;
    if (list) {
      list.innerHTML = (state.friends || []).length
        ? state.friends.map(friendHTML).join("")
        : '<p class="field-note">Друзів поки немає. Додайте першого за кодом.</p>';
    }
    if (active) {
      var current = (state.friends || []).filter(function (f) { return f.friendCode === active; })[0];
      if (current) renderChatHead(current);
    }
  }

  function renderChatHead(friend) {
    var title = $("#chat-title");
    var sub = $("#chat-subtitle");
    if (title) title.textContent = friend.displayName || "Друг";
    if (sub) sub.textContent = "Код друга: " + friend.friendCode;
  }

  function renderChat(payload) {
    var box = $("#chat-messages");
    if (!box) return;
    var messages = payload.messages || [];
    if (!messages.length) {
      box.innerHTML = '<p class="field-note">Повідомлень ще немає.</p>';
      return;
    }
    box.innerHTML = messages.map(function (m) {
      return '<div class="chat-message' + (m.mine ? " is-mine" : "") + '">' +
        '<p>' + esc(m.body) + '</p><time>' + esc(dateLabel(m.createdAt)) + '</time></div>';
    }).join("");
    box.scrollTop = box.scrollHeight;
  }

  function openChat(code) {
    active = code;
    var panel = $("#chat-panel");
    if (panel) panel.hidden = false;
    if (poll) clearInterval(poll);
    return api("messages", { with: code }).then(function (res) {
      var data = res && res.data ? res.data : res;
      if (data.state) setState(data.state);
      renderChat(data);
      renderChatHead(data.friend || {});
      if (state) {
        var f = (state.friends || []).filter(function (x) { return x.friendCode === code; })[0];
        if (f) f.unread = 0;
        render();
      }
      poll = setInterval(function () {
        if (active) api("messages", { with: active }).then(function (r) {
          var d = r && r.data ? r.data : r;
          renderChat(d);
        }).catch(function () {});
      }, 10000);
    }).catch(function (err) { toast(err.message || "Не вдалося відкрити чат"); });
  }

  function bind() {
    var addForm = $("#friend-add-form");
    if (addForm) addForm.addEventListener("submit", function (e) {
      e.preventDefault();
      var input = $("#friend-code-input");
      var code = input ? input.value.trim() : "";
      if (!code) return;
      api("friends/request", { code: code }).then(function (res) {
        setState(res && res.data ? res.data : res);
        input.value = "";
        toast("Запит у друзі надіслано");
      }).catch(function (err) { toast(err.message || "Не вдалося надіслати запит"); });
    });

    var copy = $("#copy-friend-code");
    if (copy) copy.addEventListener("click", function () {
      var text = $("#my-friend-code") ? $("#my-friend-code").textContent : "";
      if (!text || text === "—") return;
      if (navigator.clipboard) {
        navigator.clipboard.writeText(text).then(function () { toast("Код скопійовано"); });
      } else {
        window.prompt("Ваш код друга:", text);
      }
    });

    document.addEventListener("click", function (e) {
      var accept = e.target.closest("[data-friend-accept]");
      if (accept) {
        api("friends/respond", { id: Number(accept.getAttribute("data-friend-accept")), action: "accept" })
          .then(function (res) { setState(res.data || res); toast("Друга додано"); })
          .catch(function (err) { toast(err.message); });
        return;
      }
      var decline = e.target.closest("[data-friend-decline]");
      if (decline) {
        api("friends/respond", { id: Number(decline.getAttribute("data-friend-decline")), action: "decline" })
          .then(function (res) { setState(res.data || res); })
          .catch(function (err) { toast(err.message); });
        return;
      }
      var row = e.target.closest("[data-chat-code]");
      if (row) {
        openChat(row.getAttribute("data-chat-code"));
      }
    });

    var close = $("#chat-close");
    if (close) close.addEventListener("click", function () {
      active = null;
      if (poll) clearInterval(poll);
      var panel = $("#chat-panel");
      if (panel) panel.hidden = true;
      render();
    });

    var chatForm = $("#chat-form");
    if (chatForm) chatForm.addEventListener("submit", function (e) {
      e.preventDefault();
      var input = $("#chat-input");
      var body = input ? input.value.trim() : "";
      if (!body || !active) return;
      api("messages/send", { to: active, body: body }).then(function (res) {
        if (input) input.value = "";
        return api("messages", { with: active }).then(function (r) {
          renderChat(r && r.data ? r.data : r);
        });
      }).catch(function (err) { toast(err.message || "Не вдалося надіслати"); });
    });
  }

  document.addEventListener("DOMContentLoaded", function () {
    var boot = (window.GV && GV.api) ? GV.api.ready() : Promise.resolve();
    boot.then(function () {
      if (!user()) {
        var panel = $(".friends-layout");
        if (panel) panel.innerHTML = '<div class="catalog-empty"><p>Увійдіть, щоб керувати друзями та чатом.</p>' +
          '<p><a href="' + base + 'account/login.html">Увійти в акаунт</a></p></div>';
        return;
      }
      bind();
      loadFriends().then(function () {
        var initial = new URLSearchParams(location.search).get("chat");
        if (initial) openChat(initial);
      });
    });
  });
})();
