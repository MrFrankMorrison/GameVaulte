/* GameVault — кошик, оформлення замовлення, підтвердження */
(function () {
  "use strict";

  var GV = window.GV;
  if (!GV) return;
  var cart = GV.cart;
  var base = GV.base;
  var PROMO_KEY = "gv_promo";
  var ORDER_KEY = "gv_order";

  function $(sel, root) { return (root || document).querySelector(sel); }
  function $$(sel, root) { return Array.prototype.slice.call((root || document).querySelectorAll(sel)); }
  function esc(v) { return GV.esc(v); }
  function money(v) { return GV.money(v); }

  function promoCode() {
    return sessionStorage.getItem(PROMO_KEY) || "";
  }

  function promo() {
    return (window.GV && window.GV.accounts) ? window.GV.accounts.getPromo(promoCode()) : null;
  }

  function activeEvent() {
    var A = window.GV && window.GV.accounts;
    if (!A || typeof A.getActiveEvents !== "function") return null;
    var best = null;
    A.getActiveEvents().forEach(function (ev) {
      if (!best || Number(ev.percent) > Number(best.percent)) best = ev;
    });
    return best;
  }

  function discountInfo(subtotal) {
    var p = promo();
    var ev = activeEvent();
    var percent = 0;
    var label = "";
    if (p && Number(p.percent) > percent) {
      percent = Number(p.percent);
      label = "Промокод " + p.code;
    }
    if (ev && Number(ev.percent) > percent) {
      percent = Number(ev.percent);
      label = ev.title;
    }
    return { percent: percent, label: label, amount: Math.round(subtotal * percent) / 100 };
  }

  function discount(subtotal) {
    return discountInfo(subtotal).amount;
  }

  function totals() {
    var sub = cart.subtotal();
    var info = discountInfo(sub);
    return { sub: sub, dis: info.amount, label: info.label, delivery: 0, total: sub - info.amount };
  }

  function itemRow(row) {
    var g = row.game;
    return (
      '<article class="cart-item" data-id="' + esc(g.id) + '">' +
        '<a class="cart-item__cover" href="' + GV.link(g) + '" aria-hidden="true" tabindex="-1">' +
          '<img src="' + GV.cover(g) + '" alt="" width="200" height="200" decoding="async">' +
        "</a>" +
        "<div>" +
          '<h3 class="cart-item__title"><a href="' + GV.link(g) + '">' + esc(g.title) + "</a></h3>" +
          '<p class="cart-item__meta">' + esc(g.platform) + " · " + esc(g.genre) + "</p>" +
          '<div class="qty">' +
            '<button type="button" data-delta="-1" aria-label="Зменшити кількість">−</button>' +
            "<span>" + row.qty + "</span>" +
            '<button type="button" data-delta="1" aria-label="Збільшити кількість">+</button>' +
          "</div>" +
        "</div>" +
        '<div class="cart-item__side">' +
          '<p class="price">' + money(g.price * row.qty) + "</p>" +
          '<button class="remove" type="button" data-remove>Видалити</button>' +
        "</div>" +
      "</article>"
    );
  }

  function summaryHTML(button) {
    var t = totals();
    var dis = t.dis
      ? '<div class="summary-row"><span>Знижка (' + esc(t.label || promoCode()) + ')</span><strong class="positive">−' + money(t.dis) + '</strong></div>'
      : "";
    return (
      "<h2>Ваше замовлення</h2>" +
      '<div class="summary-row"><span>Товари (' + cart.count() + ")</span><strong>" + money(t.sub) + "</strong></div>" +
      dis +
      '<div class="summary-total"><span>До сплати</span><strong>' + money(t.total) + "</strong></div>" +
      (button ? '<button class="btn btn-primary btn-block" type="submit" form="checkout-form">Оформити замовлення</button>' : "") +
      '<div class="trust">' + shield() + "Оплата з балансу гаманця</div>"
    );
  }

  function shield() {
    return '<svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" aria-hidden="true">' +
      '<path d="M12 3l7 3v6c0 4.4-3 7.6-7 9-4-1.4-7-4.6-7-9V6l7-3z"/><path d="m9 12 2 2 4-4"/></svg>';
  }

  function emptyCart() {
    return (
      '<div class="empty">' +
        '<svg width="52" height="52" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.6" aria-hidden="true">' +
        '<path d="M3 4h2l2.4 11.2a2 2 0 0 0 2 1.6h8.6a2 2 0 0 0 2-1.6L21 8H6"/>' +
        '<circle cx="10" cy="20" r="1.4"/><circle cx="18" cy="20" r="1.4"/></svg>' +
        "<h2>Кошик порожній</h2>" +
        "<p>Додайте ігри з каталогу, щоб оформити замовлення.</p>" +
        '<a class="btn btn-primary" href="' + base + 'catalog/">Перейти до каталогу</a>' +
      "</div>"
    );
  }

  function renderCart() {
    var root = $("#cart-root");
    if (!root) return;
    var rows = cart.details();
    if (!rows.length) {
      root.classList.remove("cart-layout");
      root.innerHTML = emptyCart();
      return;
    }
    root.classList.add("cart-layout");
    root.innerHTML =
      '<div class="cart-list">' + rows.map(itemRow).join("") +
        '<p><a href="' + base + 'catalog/">Продовжити покупки</a></p>' +
        '<p class="field-note">Після оплати ігри з’являться в бібліотеці кабінету.</p>' +
      "</div>" +
      '<aside class="summary" aria-label="Підсумок замовлення">' +
        summaryHTML(false) +
        '<form class="promo" id="promo-form">' +
          '<label class="visually-hidden" for="promo">Промокод</label>' +
          '<input id="promo" name="promo" type="text" placeholder="Промокод" value="' + esc(promoCode()) + '">' +
          '<button class="btn-ghost" type="submit">Застосувати</button>' +
        "</form>" +
        '<p class="field-note">Промокоди та активні заходи застосовуються автоматично.</p>' +
        '<a class="btn btn-primary btn-block" href="' + base + 'cart/checkout.html">Оформити замовлення</a>' +
      "</aside>";

    $$("[data-delta]", root).forEach(function (btn) {
      btn.addEventListener("click", function () {
        var id = btn.closest(".cart-item").getAttribute("data-id");
        var row = cart.details().filter(function (r) { return r.game.id === id; })[0];
        if (!row) return;
        cart.setQty(id, row.qty + Number(btn.getAttribute("data-delta")));
        renderCart();
      });
    });

    $$("[data-remove]", root).forEach(function (btn) {
      btn.addEventListener("click", function () {
        cart.remove(btn.closest(".cart-item").getAttribute("data-id"));
        renderCart();
      });
    });

    var promoForm = $("#promo-form");
    if (promoForm) {
      promoForm.addEventListener("submit", function (e) {
        e.preventDefault();
        var value = $("#promo").value.trim().toUpperCase();
        sessionStorage.setItem(PROMO_KEY, value);
        var found = value ? window.GV.accounts.getPromo(value) : null;
        GV.toast(value ? (found ? "Знижку " + found.percent + "% застосовано" : "Промокод не знайдено") : "Промокод скасовано");
        renderCart();
      });
    }
  }

  function renderCheckout() {
    var box = $("#checkout-summary");
    if (!box) return;
    var rows = cart.details();
    if (!rows.length) {
      box.innerHTML = emptyCart();
      var submit = $('button[type="submit"]', $("#checkout-form") || document);
      if (submit) submit.disabled = true;
      return;
    }
    box.innerHTML = summaryHTML(false) +
      '<div class="summary-row"><span>Покупець</span><strong>' +
      (window.GV.accounts.currentUser() ? esc(window.GV.accounts.currentUser().email) : "Увійдіть в акаунт") +
      '</strong></div>';

    var form = $("#checkout-form");
    if (!form) return;
    var me = window.GV.accounts ? window.GV.accounts.currentUser() : null;
    var emailField = form.querySelector('input[name="email"]');
    if (me && emailField && !emailField.value) emailField.value = me.email;
    form.addEventListener("submit", function (e) {
      e.preventDefault();
      var user = (window.GV && window.GV.accounts) ? window.GV.accounts.currentUser() : null;
      if (!user) {
        GV.toast("Будь ласка, увійдіть у кабінет для оформлення замовлення");
        window.location.href = base + "account/login.html?next=checkout";
        return;
      }
      if (!form.checkValidity()) {
        form.reportValidity();
        return;
      }
      var rows = cart.details();
      if (!rows.length) {
        window.location.href = base + "cart/";
        return;
      }
      var finalTotal = totals().total;
      if (Number(user.balance) < finalTotal) {
        GV.toast("Недостатньо балансу гаманця для оформлення замовлення", "error");
        return;
      }

      // Замовлення створює сервер: він перевіряє ціни, знижку й баланс у транзакції.
      var submit = $('button[type="submit"]', form);
      if (submit) {
        submit.disabled = true;
        submit.textContent = "Оформлення…";
      }
      GV.api.request("purchase", {
        promo: promoCode(),
        items: rows.map(function (row) { return { id: row.game.id, qty: row.qty }; })
      }).then(function (res) {
        cart.clear();
        sessionStorage.setItem(ORDER_KEY, res.number);
        window.location.href = "success.html";
      }).catch(function (err) {
        GV.toast(err.message || "Не вдалося оформити замовлення", "error");
        if (submit) {
          submit.disabled = false;
          submit.textContent = "Оформити замовлення";
        }
      });
    });
  }

  function renderSuccess() {
    var out = $("#order-number");
    if (!out) return;
    var fromLink = new URLSearchParams(window.location.search).get("order");
    out.textContent = fromLink || sessionStorage.getItem(ORDER_KEY) || "—";
  }

  function showAuthTab(name) {
    var loginForm = $("#login-form");
    var registerForm = $("#register-form");
    if (!loginForm || !registerForm) return;
    var isRegister = name === "register";
    var loginPanel = $("#login-panel");
    var registerPanel = $("#register-panel");
    if (loginPanel) loginPanel.hidden = isRegister;
    if (registerPanel) registerPanel.hidden = !isRegister;
    loginForm.hidden = false;
    registerForm.hidden = false;
    $$("[data-auth-tab]").forEach(function (btn) {
      var on = btn.getAttribute("data-auth-tab") === name;
      btn.classList.toggle("is-active", on);
      btn.setAttribute("aria-selected", on ? "true" : "false");
    });
  }

  function afterAuth(user) {
    user = user || GV.accounts.currentUser();
    GV.accounts.updateAuthUI();
    if (!user) {
      GV.toast("Не вдалося завершити вхід. Спробуйте ще раз.");
      return;
    }
    GV.toast("Ви ввійшли як " + (user.displayName || user.email));
    var next = new URLSearchParams(window.location.search).get("next");
    var target = base + "account/library.html";
    if (next === "admin" || (user && user.role === "admin" && next !== "checkout")) {
      target = base + "admin/";
    } else if (next === "checkout") {
      target = base + "cart/checkout.html";
    }
    window.location.href = target;
  }

  function setupAuth() {
    var loginForm = $("#login-form");
    var registerForm = $("#register-form");
    if (!loginForm && !registerForm) return;

    $$("[data-auth-tab]").forEach(function (btn) {
      btn.addEventListener("click", function () { showAuthTab(btn.getAttribute("data-auth-tab")); });
    });
    $$("[data-auth-tab-link]").forEach(function (link) {
      link.addEventListener("click", function (e) {
        e.preventDefault();
        showAuthTab(link.getAttribute("data-auth-tab-link"));
      });
    });
    showAuthTab(window.location.hash === "#register" ? "register" : "login");

    if (loginForm) {
      loginForm.addEventListener("submit", function (e) {
        e.preventDefault();
        if (!loginForm.checkValidity()) {
          loginForm.reportValidity();
          return;
        }
        var emailInput = loginForm.querySelector('input[name="email"]');
        var passwordInput = loginForm.querySelector('input[name="password"]');
        var submit = loginForm.querySelector('button[type="submit"]');
        if (submit) submit.disabled = true;
        GV.accounts.login(emailInput.value.trim().toLowerCase(), passwordInput.value)
          .then(function (user) {
            if (!user) {
              GV.toast("Невірний e-mail або пароль", "error");
              if (submit) submit.disabled = false;
              return;
            }
            afterAuth(user);
          })
          .catch(function (err) {
            GV.toast(err.message || "Невірний e-mail або пароль", "error");
            if (submit) submit.disabled = false;
          });
      });
    }

    if (registerForm) {
      registerForm.addEventListener("submit", function (e) {
        e.preventDefault();
        if (!registerForm.checkValidity()) {
          registerForm.reportValidity();
          return;
        }
        var emailInput = registerForm.querySelector('input[name="email"]');
        var passwordInput = registerForm.querySelector('input[name="password"]');
        var repeatInput = registerForm.querySelector('input[name="password2"]');
        if (passwordInput.value !== repeatInput.value) {
          GV.toast("Паролі не збігаються", "error");
          repeatInput.focus();
          return;
        }
        var submit = registerForm.querySelector('button[type="submit"]');
        if (submit) {
          submit.disabled = true;
          submit.textContent = "Створення…";
        }
        GV.accounts.register(emailInput.value.trim().toLowerCase(), passwordInput.value)
          .then(function (user) {
            GV.toast("Акаунт створено");
            afterAuth(user || GV.accounts.currentUser());
          })
          .catch(function (err) {
            GV.toast(err.message || "Не вдалося створити акаунт", "error");
            if (submit) {
              submit.disabled = false;
              submit.textContent = "Створити акаунт";
            }
          });
      });
    }
  }

  document.addEventListener("DOMContentLoaded", function () {
    var boot = (window.GV && GV.api) ? GV.api.ready() : Promise.resolve();
    boot.then(function () {
      renderCart();
      renderCheckout();
      renderSuccess();
      setupAuth();
    });
  });
})();
