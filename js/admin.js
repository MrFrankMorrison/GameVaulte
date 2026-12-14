/* GameVault — адміністративна панель: користувачі, знижки, заходи, замовлення.
   ПР17: усі операції виконуються через PHP API, права перевіряє сервер. */
(function () {
  "use strict";

  var GV = window.GV;
  if (!GV) return;

  function $(sel, root) { return (root || document).querySelector(sel); }

  function toast(message) { GV.toast(message); }

  function fail(err) {
    GV.toast(err && err.message ? err.message : "Помилка виконання операції", "error");
  }
  function money(value) { return GV.money(value); }

  function isAdmin() {
    var me = GV.accounts.currentUser();
    return Boolean(me && me.role === "admin");
  }

  /* ------------------------------ користувачі ---------------------------- */

  function renderUsers() {
    var box = $("#admin-users");
    if (!box) return;
    var users = GV.accounts.readUsers();
    var query = (($("#admin-user-search") || {}).value || "").trim().toLowerCase();
    if (query) {
      users = users.filter(function (u) { return String(u.email).toLowerCase().indexOf(query) !== -1; });
    }
    if (!users.length) {
      box.innerHTML = '<p class="field-note">' + (query ? "Нічого не знайдено." : "Користувачі ще не зареєстровані.") + '</p>';
      return;
    }
    var games = (GV.data && GV.data.games ? GV.data.games : []);
    var html = '<div class="admin-users-list">';
    users.forEach(function (u) {
      var card = GV.accounts.userCard(u);
      var options = games.map(function (g) {
        return '<option value="' + g.id + '">' + g.title + "</option>";
      }).join("");
      html += '<div class="admin-user">' +
        '<div class="admin-user__head"><strong>' + u.email + '</strong>' +
        '<span>' + (u.role === "admin" ? "адміністратор" : "покупець") + '</span>' +
        '<span>Баланс: ' + money(card.balance) + '</span></div>' +
        '<div class="admin-user__meta">Код друга: <strong>' + GV.esc(card.friendCode || "—") + '</strong> · Бібліотека: ' + card.library + ' ігор' +
        (card.libraryTitles ? " — " + card.libraryTitles : "") + '.</div>' +
        '<div class="admin-user__controls">' +
          '<label class="admin-user__field">Баланс гаманця <input type="number" min="0" step="1" value="' + card.balance + '" data-admin-balance="' + u.email + '"></label>' +
          '<button class="btn btn-primary btn-sm" type="button" data-admin-balance-save="' + u.email + '">Зберегти баланс</button>' +
          '<label class="admin-user__field">Гра для бібліотеки <select data-admin-library-add="' + u.email + '">' + options + "</select></label>" +
          '<button class="btn btn-secondary btn-sm" type="button" data-admin-library-add-btn="' + u.email + '">Додати в бібліотеку</button>' +
          '<button class="btn btn-ghost btn-sm" type="button" data-admin-library-clear="' + u.email + '">Очистити бібліотеку</button>' +
        "</div></div>";
    });
    html += "</div>";
    box.innerHTML = html;
  }

  /* ------------------------------- промокоди ----------------------------- */

  function renderPromos() {
    var box = $("#admin-promos");
    if (!box) return;
    var promos = GV.accounts.readPromos();
    var html = '<div class="admin-promos-list">';
    if (!promos.length) {
      html += '<p class="field-note">Промокодів ще немає. Створіть перший у формі праворуч.</p>';
    }
    promos.forEach(function (p) {
      html += '<div class="admin-promo"><span><strong>' + p.code + "</strong> — −" + p.percent + '%</span>' +
        '<span class="status ' + (p.active ? "status--on" : "status--off") + '">' + (p.active ? "Активна" : "Відключена") + "</span>" +
        '<div class="admin-promo__actions">' +
          '<button class="btn btn-ghost btn-sm" type="button" data-promo-action="use" data-promo-code="' + p.code + '">Використати</button>' +
          '<button class="btn btn-secondary btn-sm" type="button" data-promo-action="toggle" data-promo-code="' + p.code + '">' + (p.active ? "Відключити" : "Увімкнути") + "</button>" +
          '<button class="btn btn-primary btn-sm" type="button" data-promo-action="delete" data-promo-code="' + p.code + '">Видалити</button>' +
        "</div></div>";
    });
    html += "</div>";
    box.innerHTML = html;
  }

  /* -------------------------------- заходи -------------------------------- */

  function renderEvents() {
    var box = $("#admin-events");
    if (!box) return;
    var events = GV.accounts.readEvents();
    var html = '<div class="admin-events-list">';
    if (!events.length) {
      html += '<p class="field-note">Заходів ще немає. Створіть першу акцію у формі нижче.</p>';
    }
    var today = new Date();
    var todayISO = today.getFullYear() + "-" + (today.getMonth() + 1 < 10 ? "0" : "") +
      (today.getMonth() + 1) + "-" + (today.getDate() < 10 ? "0" : "") + today.getDate();
    events.forEach(function (ev) {
      var inRange = (!ev.start || todayISO >= ev.start) && (!ev.end || todayISO <= ev.end);
      var isLive = ev.active === true && inRange;
      var period = (ev.start || "—") + " … " + (ev.end || "—");
      html += '<div class="admin-event"><div class="admin-event__head"><strong>' + ev.title + "</strong>" +
        '<span class="admin-event__percent">−' + ev.percent + "%</span>" +
        '<span class="status ' + (isLive ? "status--on" : "status--off") + '">' +
          (isLive ? "Активний" : (ev.active ? "Поза датами" : "Відключений")) + "</span></div>" +
        '<div class="admin-event__meta">Період: ' + period + '</div>' +
        '<div class="admin-event__actions">' +
          '<button class="btn btn-secondary btn-sm" type="button" data-event-action="toggle" data-event-id="' + ev.id + '">' + (ev.active ? "Відключити" : "Увімкнути") + "</button>" +
          '<button class="btn btn-primary btn-sm" type="button" data-event-action="delete" data-event-id="' + ev.id + '">Видалити</button>' +
        "</div></div>";
    });
    html += "</div>";
    box.innerHTML = html;
  }

  /* ------------------------------ замовлення ------------------------------ */

  function renderOrders() {
    var box = $("#admin-orders");
    if (!box) return;
    var orders = GV.accounts.ordersAll();
    var filter = (($("#admin-order-filter") || {}).value || "all");
    if (filter !== "all") {
      orders = orders.filter(function (o) { return o.status === filter; });
    }
    var html = '<div class="admin-orders-list">';
    if (!orders.length) {
      html += '<p class="field-note">' + (filter === "all" ? "Замовлень поки немає." : "Немає замовлень із таким статусом.") + '</p>';
    }
    orders.forEach(function (o) {
      var items = (o.items || []).map(function (i) {
        return (i.title || i.id) + (i.qty > 1 ? " ×" + i.qty : "");
      }).join(", ");
      var statusLabel = { paid: "Оплачено", refunded: "Повернено", pending: "Очікує" };
      html += '<div class="admin-order"><div class="admin-order__head">' +
        "<strong>" + o.id + "</strong><span>" + o.email + "</span>" +
        "<span>" + new Date(o.createdAt).toLocaleString("uk-UA") + "</span>" +
        "<span>" + money(o.total) + "</span>" +
        '<span class="status ' + (o.status === "paid" ? "status--on" : "status--off") + '">' + (statusLabel[o.status] || o.status) + "</span></div>" +
        '<div class="admin-order__items"><strong>Товари:</strong> ' + items + "</div>" +
        '<div class="admin-order__actions">' +
          '<button class="btn btn-secondary btn-sm" type="button" data-order-action="paid" data-order-id="' + o.id + '">Позначити оплачено</button>' +
          '<button class="btn btn-secondary btn-sm" type="button" data-order-action="refunded" data-order-id="' + o.id + '">Повернути кошти</button>' +
        "</div></div>";
    });
    html += "</div>";
    box.innerHTML = html;
  }

  function renderCatalogTable() {
    var body = $("#admin-games-body");
    if (!body) return;
    var games = (GV.data && GV.data.games) || [];
    var query = (($("#admin-game-search") || {}).value || "").trim().toLowerCase();
    if (query) {
      games = games.filter(function (g) {
        return (String(g.title) + " " + String(g.genre)).toLowerCase().indexOf(query) !== -1;
      });
    }
    body.innerHTML = games.map(function (g) {
      var rating = Number(g.reviews) > 0 ? "★ " + Number(g.rating).toFixed(2) : "—";
      return "<tr><td>" + GV.esc(g.title) + "</td><td>" + GV.esc(g.genre) + "</td><td>" + money(g.price) +
        "</td><td>" + (g.specs && g.specs.release ? GV.esc(g.specs.release) : "—") +
        "</td><td>" + rating + '</td><td><span class="status status--on">Активна</span></td></tr>';
    }).join("");
    var count = $("#admin-games-count");
    if (count) count.textContent = games.length + " ігор";
    renderOrderGames();
  }

  function renderOrderGames() {
    var select = $("#admin-order-game");
    if (!select) return;
    var games = (GV.data && GV.data.games) || [];
    var current = select.value;
    select.innerHTML = '<option value="">Оберіть гру</option>' + games.map(function (g) {
      return '<option value="' + GV.esc(g.id) + '">' + GV.esc(g.title) + "</option>";
    }).join("");
    if (current && games.some(function (g) { return g.id === current; })) select.value = current;
  }

  function renderStats() {
    var orders = GV.accounts.ordersAll() || [];
    var paid = orders.filter(function (o) { return o.status === "paid"; });
    var avg = paid.length ? Math.round(paid.reduce(function (sum, o) { return sum + Number(o.total); }, 0) / paid.length) : 0;
    var games = (GV.data && GV.data.games) || [];
    var set = function (id, value) {
      var el = $("#" + id);
      if (el) el.textContent = value;
    };
    set("stat-games", games.length);
    set("stat-orders", orders.length);
    set("stat-avg", money(avg));
  }

  function renderRawg() {
    var el = $("#rawg-status");
    if (!el) return;
    var rawg = GV.api && GV.api.state ? GV.api.state.rawg : null;
    if (!rawg) {
      el.textContent = "Статус RAWG недоступний.";
      return;
    }
    var date = rawg.updatedAt
      ? new Date(String(rawg.updatedAt).replace(" ", "T")).toLocaleString("uk-UA")
      : "—";
    el.textContent = "Оновлено з RAWG: " + rawg.synced + " із " + rawg.total +
      " ігор. Остання синхронізація: " + date + ".";
  }

  function renderSupport() {
    var box = $("#admin-support");
    if (!box) return;
    var rows = GV.api && GV.api.state ? (GV.api.state.support || []) : [];
    var count = $("#admin-support-count");
    if (count) count.textContent = rows.length + " звернень";
    if (!rows.length) {
      box.innerHTML = '<p class="field-note">Звернень поки немає. Вони надходитимуть із чат-бота «Допомога».</p>';
      return;
    }
    var statusLabel = { new: "Нове", answered: "Відповідь надано", closed: "Закрито" };
    box.innerHTML = rows.map(function (item) {
      return '<article class="support-card">' +
        '<div class="support-card__head"><div><strong>' + GV.esc(item.subject) + '</strong>' +
        '<span>' + GV.esc(item.email) + ' · ' + GV.esc(dateLabel(item.createdAt)) + '</span></div>' +
        '<span class="status ' + (item.status === "new" ? "status--off" : "status--on") + '">' +
        statusLabel[item.status] + '</span></div>' +
        '<p class="support-card__message">' + GV.esc(item.message) + '</p>' +
        (item.reply ? '<div class="support-card__reply"><strong>Відповідь:</strong> ' + GV.esc(item.reply) + '</div>' : '') +
        '<label class="field"><span>Відповідь адміністратора</span>' +
        '<textarea data-support-reply-input="' + item.id + '" rows="3" placeholder="Напишіть відповідь…"></textarea></label>' +
        '<button class="btn btn-primary btn-sm" type="button" data-support-reply="' + item.id + '">Надіслати відповідь</button>' +
        '</article>';
    }).join("");
  }

  function dateLabel(value) {
    if (!value) return "—";
    var d = new Date(String(value).replace(" ", "T"));
    return isNaN(d.getTime()) ? String(value) : d.toLocaleString("uk-UA");
  }

  function renderAll() {
    renderStats();
    renderRawg();
    renderSupport();
    renderCatalogTable();
    renderUsers();
    renderPromos();
    renderEvents();
    renderOrders();
  }

  function denyAccess() {
    var base = GV.base || "../";
    var me = GV.accounts ? GV.accounts.currentUser() : null;
    window.location.replace(me ? base + "index.html" : base + "account/login.html?next=admin");
  }

  function setupAdminTabs() {
    var views = document.querySelectorAll("[data-admin-view]");
    var tabs = document.querySelectorAll("[data-admin-tab]");
    if (!views.length || !tabs.length) return;

    function show(name) {
      var found = false;
      views.forEach(function (view) {
        var on = view.getAttribute("data-admin-view") === name;
        view.hidden = !on;
        if (on) found = true;
      });
      if (!found) {
        views.forEach(function (view) { view.hidden = view.getAttribute("data-admin-view") !== "overview"; });
        name = "overview";
      }
      document.querySelectorAll(".admin-nav [data-admin-tab]").forEach(function (tab) {
        if (tab.getAttribute("data-admin-tab") === name) {
          tab.setAttribute("aria-current", "page");
        } else {
          tab.removeAttribute("aria-current");
        }
      });
    }

    tabs.forEach(function (tab) {
      tab.addEventListener("click", function (e) {
        e.preventDefault();
        var name = tab.getAttribute("data-admin-tab");
        show(name);
        if (history.replaceState) history.replaceState(null, "", "#" + name);
      });
    });

    var initial = (location.hash || "#overview").slice(1);
    show(initial);
  }

  /* -------------------------------- події --------------------------------- */

  function bindForms() {
    var userForm = $("#admin-user-form");
    if (userForm) {
      userForm.addEventListener("submit", function (e) {
        e.preventDefault();
        var email = $("#admin-user-email").value.trim().toLowerCase();
        var pass = $("#admin-user-pass").value;
        var balance = $("#admin-user-balance").value;
        GV.accounts.createUser(email, pass, balance).then(function () {
          toast("Користувача створено: " + email);
          renderAll();
          userForm.reset();
          $("#admin-user-balance").value = 0;
          $("#admin-user-pass").value = "";
        }).catch(fail);
      });
    }

    var promoForm = $("#admin-promo-form");
    if (promoForm) {
      promoForm.addEventListener("submit", function (e) {
        e.preventDefault();
        var code = $("#promo-code").value.trim().toUpperCase();
        var percent = $("#promo-percent").value;
        GV.accounts.createPromo(code, percent).then(function (promo) {
          toast("Знижку створено: " + (promo ? promo.code : code));
          renderPromos();
          promoForm.reset();
          $("#promo-percent").value = 10;
        }).catch(fail);
      });
    }

    var promosBox = $("#admin-promos");
    if (promosBox) {
      promosBox.addEventListener("click", function (e) {
        var btn = e.target.closest("[data-promo-action]");
        if (!btn) return;
        var code = btn.getAttribute("data-promo-code");
        var action = btn.getAttribute("data-promo-action");
        if (action === "use") {
          sessionStorage.setItem("gv_promo", code);
          toast("Промокод " + code + " обрано для кошика");
          return;
        }
        var task = action === "toggle" ? GV.accounts.togglePromo(code) : GV.accounts.deletePromo(code);
        task.then(function () {
          renderPromos();
          toast(action === "toggle" ? "Статус промокоду змінено" : "Промокод видалено");
        }).catch(fail);
      });
    }

    var eventForm = $("#admin-event-form");
    if (eventForm) {
      eventForm.addEventListener("submit", function (e) {
        e.preventDefault();
        GV.accounts.createEvent(
          $("#event-title").value,
          $("#event-percent").value,
          $("#event-start").value,
          $("#event-end").value
        ).then(function (created) {
          toast("Захід створено: " + (created ? created.title : ""));
          renderEvents();
          eventForm.reset();
          $("#event-percent").value = 15;
        }).catch(fail);
      });
    }

    var eventsBox = $("#admin-events");
    if (eventsBox) {
      eventsBox.addEventListener("click", function (e) {
        var btn = e.target.closest("[data-event-action]");
        if (!btn) return;
        var id = btn.getAttribute("data-event-id");
        var action = btn.getAttribute("data-event-action");
        var task = action === "toggle" ? GV.accounts.toggleEvent(id) : GV.accounts.deleteEvent(id);
        task.then(function () {
          renderEvents();
          toast("Захід оновлено");
        }).catch(fail);
      });
    }

    var usersBox = $("#admin-users");
    if (usersBox) {
      usersBox.addEventListener("click", function (e) {
        var btn = e.target.closest("[data-admin-balance-save], [data-admin-library-add-btn], [data-admin-library-clear]");
        if (!btn) return;
        var email = btn.getAttribute("data-admin-balance-save") ||
          btn.getAttribute("data-admin-library-add-btn") ||
          btn.getAttribute("data-admin-library-clear");
        var task;
        if (btn.hasAttribute("data-admin-balance-save")) {
          var input = document.querySelector("[data-admin-balance='" + email + "']");
          task = GV.accounts.setBalance(email, input ? input.value : 0);
        } else if (btn.hasAttribute("data-admin-library-add-btn")) {
          var select = document.querySelector("[data-admin-library-add='" + email + "']");
          if (!select || !select.value) return;
          task = GV.accounts.addLibrary(email, select.value);
        } else {
          task = GV.accounts.clearLibrary(email);
        }
        task.then(function () {
          renderUsers();
          toast("Дані користувача оновлено");
        }).catch(fail);
      });
    }

    var ordersBox = $("#admin-orders");
    if (ordersBox) {
      ordersBox.addEventListener("click", function (e) {
        var btn = e.target.closest("[data-order-action]");
        if (!btn) return;
        GV.accounts.updateOrderStatus(btn.getAttribute("data-order-id"), btn.getAttribute("data-order-action"))
          .then(function () {
            renderOrders();
            renderUsers();
            renderStats();
            toast("Статус замовлення оновлено");
          }).catch(fail);
      });
    }

    var orderForm = $("#admin-order-form");
    if (orderForm) {
      orderForm.addEventListener("submit", function (e) {
        e.preventDefault();
        var email = $("#admin-order-user").value.trim();
        var gameId = $("#admin-order-game").value;
        var qty = Number($("#admin-order-qty").value) || 1;
        if (!email || !gameId) {
          toast("Оберіть користувача та гру для створення замовлення");
          return;
        }
        var user = GV.accounts.findUser(email);
        var game = null;
        var games = (GV.data && GV.data.games) || [];
        for (var i = 0; i < games.length; i += 1) {
          if (games[i].id === gameId) game = games[i];
        }
        if (!user || !game) {
          toast("Не знайдено користувача або гру");
          return;
        }
        GV.accounts.addOrder(user, [{ game: game, qty: qty }]).then(function (order) {
          toast("Замовлення створено: " + order.id);
          renderOrders();
          renderUsers();
          renderStats();
          orderForm.reset();
        }).catch(fail);
      });
    }
    var rawgButton = $("#rawg-sync");
    if (rawgButton) {
      rawgButton.addEventListener("click", function () {
        rawgButton.disabled = true;
        rawgButton.textContent = "Синхронізація…";
        GV.accounts.syncRawg()
          .then(function (res) {
            return GV.api.refresh().then(function () {
              if (window.GV_DATA) GV.data = window.GV_DATA;
              renderAll();
              toast("RAWG: оновлено " + res.synced + " ігор" +
                (res.failed ? ", помилок: " + res.failed : ""));
            });
          })
          .catch(fail)
          .then(function () {
            rawgButton.disabled = false;
            rawgButton.textContent = "Синхронізувати з RAWG";
          });
      });
    }

    var rawgImport = $("#rawg-import");
    if (rawgImport) {
      rawgImport.addEventListener("click", function () {
        rawgImport.disabled = true;
        rawgImport.textContent = "Імпорт…";
        GV.api.request("admin/rawg/import").then(function (res) {
          return GV.api.refresh().then(function () {
            if (window.GV_DATA) GV.data = window.GV_DATA;
            renderAll();
            toast("RAWG: додано " + res.inserted + " ігор, усього " + res.total);
          });
        }).catch(fail).then(function () {
          rawgImport.disabled = false;
          rawgImport.textContent = "Імпортувати ще 24 гри";
        });
      });
    }

    var gameSearch = $("#admin-game-search");
    if (gameSearch) gameSearch.addEventListener("input", renderCatalogTable);
    var userSearch = $("#admin-user-search");
    if (userSearch) userSearch.addEventListener("input", renderUsers);
    var orderFilter = $("#admin-order-filter");
    if (orderFilter) orderFilter.addEventListener("change", renderOrders);

    var supportBox = $("#admin-support");
    if (supportBox) {
      supportBox.addEventListener("click", function (e) {
        var btn = e.target.closest("[data-support-reply]");
        if (!btn) return;
        var id = Number(btn.getAttribute("data-support-reply"));
        var input = supportBox.querySelector('[data-support-reply-input="' + id + '"]');
        var reply = input ? input.value.trim() : "";
        if (!reply) {
          toast("Напишіть відповідь");
          return;
        }
        btn.disabled = true;
        GV.api.request("admin/support/reply", { id: id, reply: reply }).then(function (res) {
          if (res && res.data) GV.api.state.support = res.data;
          renderSupport();
          toast("Відповідь надіслано користувачу");
        }).catch(fail).then(function () { btn.disabled = false; });
      });
    }
  }

  document.addEventListener("DOMContentLoaded", function () {
    setupAdminTabs();
    var boot = (window.GV && GV.api) ? GV.api.ready() : Promise.resolve();
    boot.then(function () {
      if (!isAdmin()) {
        denyAccess();
        return;
      }
      document.body.classList.remove("admin-pending");
      renderAll();
      bindForms();
    });
  });
})();
