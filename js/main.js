/* GameVault — спільні функції: меню, кошик, картки, головна */
(function () {
  "use strict";

  var base = window.GV_BASE || "";
  var DATA = window.GV_DATA || { games: [] };
  var KEY = "gv_cart_v1";

  function data() { return window.GV_DATA || DATA; }

  function $(sel, root) {
    return (root || document).querySelector(sel);
  }

  function $$(sel, root) {
    return Array.prototype.slice.call((root || document).querySelectorAll(sel));
  }

  function esc(value) {
    return String(value).replace(/[&<>"']/g, function (ch) {
      return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[ch];
    });
  }

  function money(value) {
    var n = Number(value) || 0;
    return n.toLocaleString("uk-UA", {
      minimumFractionDigits: n % 1 ? 2 : 0,
      maximumFractionDigits: 2
    }) + " ₴";
  }

  function cover(game) {
    if (game && game.coverImage) return game.coverImage;
    if (game && game.backgroundImage) return game.backgroundImage;
    return base + "img/covers/cover-" + game.cover + ".svg";
  }

  function link(game) {
    return base + "catalog/game.html?id=" + encodeURIComponent(game.id);
  }

  function readCart() {
    try {
      var raw = JSON.parse(localStorage.getItem(KEY));
      return Array.isArray(raw) ? raw : [];
    } catch (e) {
      return [];
    }
  }

  function writeCart(items) {
    localStorage.setItem(KEY, JSON.stringify(items));
    updateBadge();
  }

  var cart = {
    items: readCart,
    add: function (id, qty) {
      var items = readCart();
      var found = null;
      for (var i = 0; i < items.length; i += 1) {
        if (items[i].id === id) found = items[i];
      }
      if (found) {
        found.qty += qty || 1;
      } else {
        items.push({ id: id, qty: qty || 1 });
      }
      writeCart(items);
    },
    setQty: function (id, qty) {
      var items = readCart();
      items = items.map(function (it) {
        return it.id === id ? { id: it.id, qty: qty } : it;
      }).filter(function (it) { return it.qty > 0; });
      writeCart(items);
    },
    remove: function (id) {
      writeCart(readCart().filter(function (it) { return it.id !== id; }));
    },
    clear: function () {
      writeCart([]);
    },
    count: function () {
      return readCart().reduce(function (sum, it) { return sum + it.qty; }, 0);
    },
    details: function () {
      var games = data().games;
      return readCart().map(function (it) {
        var game = null;
        for (var i = 0; i < games.length; i += 1) {
          if (games[i].id === it.id) game = games[i];
        }
        return game ? { game: game, qty: it.qty } : null;
      }).filter(Boolean);
    },
    subtotal: function () {
      return cart.details().reduce(function (sum, row) {
        return sum + row.game.price * row.qty;
      }, 0);
    }
  };

  function updateBadge() {
    var n = cart.count();
    $$("[data-cart-count]").forEach(function (el) {
      el.textContent = n;
      if (n > 0) {
        el.removeAttribute("hidden");
      } else {
        el.setAttribute("hidden", "");
      }
    });
  }

  var toastTimer = null;
  function toast(message, type) {
    var el = $("#gv-toast");
    if (!el) {
      el = document.createElement("div");
      el.id = "gv-toast";
      el.className = "toast";
      el.setAttribute("role", "status");
      document.body.appendChild(el);
    }
    el.className = "toast" + (type === "error" ? " toast--error" : "");
    el.textContent = message;
    el.classList.add("is-visible");
    clearTimeout(toastTimer);
    toastTimer = setTimeout(function () {
      el.classList.remove("is-visible");
    }, 3200);
  }

  function gameCard(game) {    var sale = game.oldPrice
      ? '<span class="game-card__badge">−' +
        Math.round((1 - game.price / game.oldPrice) * 100) + '%</span>'
      : "";
    var old = game.oldPrice
      ? '<s class="price-old">' + money(game.oldPrice) + "</s>"
      : "";
    var rating = Number(game.reviews) > 0
      ? " · ★ " + Number(game.rating).toFixed(2) + " RAWG"
      : "";
    return (
      '<article class="game-card">' +
        '<div class="game-card__cover">' +
          sale +
          '<a href="' + link(game) + '" aria-label="' + esc(game.title) + '">' +
            '<img src="' + cover(game) + '" alt="Обкладинка гри ' + esc(game.title) + '" loading="lazy" decoding="async" width="600" height="400">' +
          "</a>" +
        "</div>" +
        '<div class="game-card__body">' +
          '<h3 class="game-card__title"><a href="' + link(game) + '">' + esc(game.title) + "</a></h3>" +
          '<p class="game-card__meta">' + esc(game.genre) + rating + "</p>" +
          '<div class="game-card__footer">' +
            '<p class="price">' + money(game.price) + old + "</p>" +
            '<button class="btn btn-sm btn-primary" type="button" data-add="' + esc(game.id) + '">Купити</button>' +
          "</div>" +
        "</div>" +
      "</article>"
    );
  }

  function renderGrid(selector, games) {
    var grid = $(selector);
    if (!grid) return;
    grid.innerHTML = games.map(gameCard).join("");
  }

  function pluralGames(n) {
    var mod10 = n % 10;
    var mod100 = n % 100;
    if (mod10 === 1 && mod100 !== 11) return "гра";
    if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) return "гри";
    return "ігор";
  }

  function discountPercent(game) {
    if (!game.oldPrice || Number(game.oldPrice) <= Number(game.price)) return 0;
    return Math.round((1 - Number(game.price) / Number(game.oldPrice)) * 100);
  }

  function renderHero(games, sale) {
    var best = 0;
    games.forEach(function (g) { best = Math.max(best, discountPercent(g)); });
    var accounts = window.GV && window.GV.accounts;
    if (accounts && typeof accounts.getActiveEvents === "function") {
      accounts.getActiveEvents().forEach(function (ev) {
        best = Math.max(best, Number(ev.percent) || 0);
      });
    }

    var value = best > 0 ? "−" + best + "%" : "—";
    ["#hero-discount", "#hero-tag-percent"].forEach(function (sel) {
      var el = $(sel);
      if (el) el.textContent = value;
    });

    var count = $("#hero-sale-count");
    if (count) count.textContent = sale.length + " " + pluralGames(sale.length);

    var picks = (sale.length ? sale : games).slice(0, 3);
    picks.forEach(function (g, i) {
      var img = $("#hero-cover-" + (i + 1));
      if (img) {
        img.src = cover(g);
        img.alt = "";
      }
    });
  }

  function renderGenres() {
    var box = $("#genre-chips");
    if (!box) return;
    var list = (data().genres || []).slice();
    if (!list.length) {
      data().games.forEach(function (g) {
        if (list.indexOf(g.genre) === -1) list.push(g.genre);
      });
    }
    box.innerHTML = list.map(function (genre) {
      return '<a class="chip" href="' + base + 'catalog/?genre=' +
        encodeURIComponent(genre) + '">' + esc(genre) + "</a>";
    }).join("");
  }

  function renderHome() {
    if (!$("#new-grid")) return;
    var games = data().games;
    var fresh = games.filter(function (g) { return g.tags.indexOf("new") !== -1; });
    var sale = games.filter(function (g) { return g.tags.indexOf("sale") !== -1; });
    var popular = games.slice().sort(function (a, b) {
      return (Number(b.rawgAdded) || Number(b.popularity) || 0) -
             (Number(a.rawgAdded) || Number(a.popularity) || 0);
    });
    renderGrid("#new-grid", fresh.slice(0, 4));
    renderGrid("#sale-grid", sale.slice(0, 4));
    renderGrid("#popular-grid", popular.slice(0, 8));

    var newCount = $("#new-count");
    if (newCount) newCount.textContent = fresh.length + " " + pluralGames(fresh.length);
    var saleCount = $("#sale-count");
    if (saleCount) saleCount.textContent = sale.length + " " + pluralGames(sale.length);
    var popularCount = $("#popular-count");
    if (popularCount) popularCount.textContent = games.length + " " + pluralGames(games.length);

    renderHero(games, sale);
    renderGenres();
  }

  function formatDate(iso) {
    var parts = String(iso || "").split("-");
    if (parts.length !== 3) return "";
    return parts[2] + "." + parts[1] + "." + parts[0];
  }

  function renderEvents() {
    var host = $("#events-grid");
    var section = $("#events-section");
    if (!host || !section) return;
    var api = window.GV && window.GV.accounts;
    if (!api || typeof api.getActiveEvents !== "function") {
      section.hidden = true;
      return;
    }
    var events = api.getActiveEvents();
    if (!events.length) {
      section.hidden = true;
      return;
    }
    section.hidden = false;
    var count = $("#events-count");
    if (count) count.textContent = events.length + " активн" + (events.length === 1 ? "а подія" : "і події");
    host.innerHTML = events.map(function (ev) {
      var period = "";
      if (ev.start && ev.end) period = "з " + formatDate(ev.start) + " до " + formatDate(ev.end);
      else if (ev.end) period = "до " + formatDate(ev.end);
      else if (ev.start) period = "з " + formatDate(ev.start);
      return '<article class="event-card"><div class="event-card__badge">−' + ev.percent + '%</div>' +
        '<div class="event-card__body"><h3>' + esc(ev.title) + '</h3>' +
        '<p class="event-card__meta">' + (period ? esc(period) : "Постійна акція") + '</p>' +
        '<a class="btn btn-primary btn-sm" href="' + base + 'catalog/?tag=sale">До знижок</a></div></article>';
    }).join("");
  }

  function setupMenu() {
    var burger = $(".burger");
    var nav = $("#site-nav");
    if (!burger || !nav) return;

    function close() {
      nav.classList.remove("is-open");
      burger.setAttribute("aria-expanded", "false");
    }

    burger.addEventListener("click", function () {
      var open = nav.classList.toggle("is-open");
      burger.setAttribute("aria-expanded", open ? "true" : "false");
    });

    nav.addEventListener("click", function (e) {
      if (e.target.tagName === "A") close();
    });

    document.addEventListener("keydown", function (e) {
      if (e.key === "Escape") close();
    });

    window.addEventListener("resize", function () {
      if (window.innerWidth > 960) close();
    });
  }

  function markActiveNav() {
    var path = window.location.pathname.replace(/\/index\.html$/, "/");
    var params = new URLSearchParams(window.location.search);
    $$(".nav a").forEach(function (link) {
      var href = link.getAttribute("href");
      if (!href) return;
      var url;
      try { url = new URL(href, window.location.href); } catch (e) { return; }
      var target = url.pathname.replace(/\/index\.html$/, "/");
      var active = false;
      if (target === path && !url.search) {
        active = true;
      } else if (path.indexOf("/catalog/") === 0 && target.indexOf("/catalog/") === 0) {
        if (url.searchParams.get("tag")) {
          active = params.get("tag") === url.searchParams.get("tag");
        } else {
          active = !params.get("tag");
        }
      }
      if (!url.hash && window.location.hash && target === path && path.indexOf("/catalog/") === 0) {
        active = false;
      }
      if (active) link.setAttribute("aria-current", "page");
      else link.removeAttribute("aria-current");
      if (url.hash && url.hash !== window.location.hash) {
        link.removeAttribute("aria-current");
      }
    });
  }

  function setupToTop() {
    if (document.getElementById("to-top")) return;
    var button = document.createElement("button");
    button.id = "to-top";
    button.type = "button";
    button.className = "to-top";
    button.setAttribute("aria-label", "Повернутися догори");
    button.textContent = "↑";
    document.body.appendChild(button);
    var toggle = function () {
      button.classList.toggle("is-visible", window.scrollY > 520);
    };
    window.addEventListener("scroll", toggle, { passive: true });
    toggle();
    button.addEventListener("click", function () {
      window.scrollTo({ top: 0, behavior: "smooth" });
    });
  }

  document.addEventListener("click", function (e) {
    var add = e.target.closest("[data-add]");
    if (!add) return;
    e.preventDefault();
    cart.add(add.getAttribute("data-add"), 1);
    toast("Товар додано в кошик");
  });

  window.GV = Object.assign(window.GV || {}, {
    base: base,
    data: DATA,
    money: money,
    esc: esc,
    cover: cover,
    link: link,
    cart: cart,
    toast: toast,
    updateBadge: updateBadge,
    gameCard: gameCard
  });

  document.addEventListener("DOMContentLoaded", function () {
    var boot = (window.GV && GV.api) ? GV.api.ready() : Promise.resolve();
    boot.then(function () {
      if (window.GV_DATA) window.GV.data = window.GV_DATA;
      updateBadge();
      renderHome();
      renderEvents();
      setupMenu();
      markActiveNav();
      setupToTop();
      var year = $("[data-year]");
      if (year) year.textContent = new Date().getFullYear();
    });
  });
})();
