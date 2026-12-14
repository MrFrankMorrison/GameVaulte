/* GameVault — ПР18: чат-бот «Допомога» для звернень до адміністратора */
(function () {
  "use strict";

  var GV = window.GV;
  if (!GV) return;

  var panel = null;
  var loaded = false;

  function $(sel) { return document.querySelector(sel); }
  function esc(v) {
    return String(v == null ? "" : v).replace(/[&<>"']/g, function (ch) {
      return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[ch];
    });
  }
  function user() { return GV.api && GV.api.state ? GV.api.state.user : null; }
  function toast(text) { if (GV.toast) GV.toast(text); }

  function addFooterLink() {
    var blocks = document.querySelectorAll(".footer-grid > div");
    for (var i = 0; i < blocks.length; i += 1) {
      var h = blocks[i].querySelector("h2, h3");
      if (!h || h.textContent.trim() !== "Допомога") continue;
      var ul = blocks[i].querySelector("ul");
      if (!ul || ul.querySelector("[data-support-open]")) return;
      var li = document.createElement("li");
      li.innerHTML = '<a href="#" data-support-open>Чат з підтримкою</a>';
      ul.appendChild(li);
      return;
    }
  }

  function ensureButton() {
    if (document.getElementById("support-fab")) return;
    var button = document.createElement("button");
    button.id = "support-fab";
    button.type = "button";
    button.className = "support-fab";
    button.setAttribute("aria-label", "Відкрити чат підтримки");
    button.innerHTML = '<svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M21 12a8 8 0 0 1-8 8H7l-4 3v-7a8 8 0 0 1 8-8h2a8 8 0 0 1 8 4z"/><path d="M8 10h.01M12 10h.01M16 10h.01"/></svg><span>Допомога</span>';
    button.addEventListener("click", open);
    document.body.appendChild(button);
  }

  function ensurePanel() {
    if (panel) return panel;
    panel = document.createElement("section");
    panel.id = "support-panel";
    panel.className = "support-panel";
    panel.hidden = true;
    panel.setAttribute("aria-label", "Чат-бот підтримки");
    panel.innerHTML =
      '<div class="support-panel__head"><div><strong>Vault Bot</strong><span>підтримка GameVault</span></div>' +
      '<button type="button" class="support-panel__close" aria-label="Закрити">×</button></div>' +
      '<div class="support-panel__body" id="support-body"></div>';
    document.body.appendChild(panel);
    panel.querySelector(".support-panel__close").addEventListener("click", close);
    panel.addEventListener("click", function (e) {
      var chip = e.target.closest("[data-support-subject]");
      if (chip) {
        var input = $("#support-subject");
        if (input) input.value = chip.getAttribute("data-support-subject");
        return;
      }
    });
    return panel;
  }

  function formHTML() {
    var me = user();
    if (!me) {
      return '<div class="support-bot"><span>🤖</span><p>Щоб надіслати звернення адміністратору, увійдіть у свій акаунт.</p></div>' +
        '<a class="btn btn-primary btn-block" href="' + (GV.base || "") + 'account/login.html">Увійти</a>';
    }
    return '<div class="support-bot"><span>🤖</span><p>Вітаю, ' + esc(me.displayName || me.email) + '! Оберіть тему або напишіть своє питання — адміністратор відповість у сповіщеннях.</p></div>' +
      '<div class="support-chips">' +
        '<button type="button" data-support-subject="Питання щодо замовлення">Замовлення</button>' +
        '<button type="button" data-support-subject="Оплата з балансу">Оплата</button>' +
        '<button type="button" data-support-subject="Питання щодо бібліотеки">Бібліотека</button>' +
        '<button type="button" data-support-subject="Інше питання">Інше</button>' +
      '</div>' +
      '<form id="support-form" class="support-form">' +
        '<label class="field"><span>Тема</span><input id="support-subject" maxlength="160" placeholder="Наприклад, питання щодо замовлення" required></label>' +
        '<label class="field"><span>Повідомлення</span><textarea id="support-message" rows="4" maxlength="2000" placeholder="Опишіть ситуацію…" required></textarea></label>' +
        '<button class="btn btn-primary btn-block" type="submit">Надіслати адміністратору</button>' +
      '</form>' +
      '<div id="support-history" class="support-history"></div>';
  }

  function render() {
    ensurePanel();
    var body = $("#support-body");
    if (!body) return;
    body.innerHTML = formHTML();
    var form = $("#support-form");
    if (form) form.addEventListener("submit", submit);
    if (user()) loadHistory();
  }

  function submit(e) {
    e.preventDefault();
    var subject = $("#support-subject");
    var message = $("#support-message");
    var data = {
      subject: subject ? subject.value.trim() : "",
      message: message ? message.value.trim() : ""
    };
    if (!data.subject || !data.message) return;
    GV.api.request("support/create", data).then(function (res) {
      var ticket = res && res.data ? res.data : res;
      var body = $("#support-body");
      if (body) {
        body.innerHTML = '<div class="support-bot"><span>🤖</span><p>Звернення №' + ticket.id +
          ' надіслано. Адміністратор відповість, а відповідь з’явиться в сповіщеннях.</p></div>' +
          '<button type="button" class="btn btn-secondary btn-block" id="support-new">Створити ще звернення</button>' +
          '<div id="support-history" class="support-history"></div>';
        body.querySelector("#support-new").addEventListener("click", render);
      }
      loadHistory();
    }).catch(function (err) { toast(err.message || "Не вдалося надіслати звернення"); });
  }

  function loadHistory() {
    if (!user() || !GV.api) return;
    GV.api.request("support/my", null, "GET").then(function (res) {
      var rows = res && res.data ? res.data : (res || []);
      var host = $("#support-history");
      if (!host) return;
      if (!rows.length) {
        host.innerHTML = "";
        return;
      }
      var status = { new: "очікує", answered: "відповідь", closed: "закрито" };
      host.innerHTML = '<h3>Мої звернення</h3>' + rows.slice(0, 5).map(function (t) {
        return '<div class="support-ticket"><strong>' + esc(t.subject) + '</strong>' +
          '<span>' + esc(status[t.status] || t.status) + '</span>' +
          (t.reply ? '<p><b>Адміністратор:</b> ' + esc(t.reply) + '</p>' : '') + '</div>';
      }).join("");
    }).catch(function () {});
  }

  function open() {
    ensurePanel();
    render();
    panel.hidden = false;
    loaded = true;
  }

  function close() {
    if (panel) panel.hidden = true;
  }

  window.GV.support = { open: open, close: close };

  document.addEventListener("click", function (e) {
    if (e.target.closest("[data-support-open]")) {
      e.preventDefault();
      open();
    }
  });

  document.addEventListener("DOMContentLoaded", function () {
    var boot = (window.GV && GV.api) ? GV.api.ready() : Promise.resolve();
    boot.then(function () {
      ensureButton();
      addFooterLink();
      if (!loaded && user()) ensurePanel();
      if (user() && new URLSearchParams(location.search).get("support") === "1") open();
    });
  });
})();
