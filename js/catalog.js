/* GameVault — каталог (фільтри, сортування, пагінація) і сторінка гри */
(function () {
  "use strict";

  var GV = window.GV;
  if (!GV) return;
  var DATA = GV.data;
  var base = GV.base;

  function data() { return window.GV_DATA || DATA; }

  function $(sel, root) { return (root || document).querySelector(sel); }
  function $$(sel, root) { return Array.prototype.slice.call((root || document).querySelectorAll(sel)); }
  function esc(v) { return GV.esc(v); }
  function money(v) { return GV.money(v); }

  function params() {
    return new URLSearchParams(window.location.search);
  }

  var PRICE_MAX = 0;

  function sameSet(selected, value) {
    return selected.indexOf(value) !== -1;
  }

  /* ---------------- filters ---------------- */
  function renderFilters() {
    var genres = data().genres || [];
    var platforms = data().platforms || [];
    var gbox = $("#genre-filters");
    if (gbox) {
      gbox.innerHTML = genres.map(function (name) {
        return '<label class="check"><input type="checkbox" name="genre" value="' + esc(name) + '"><span>' + esc(name) + "</span></label>";
      }).join("");
    }
    var pbox = $("#platform-filters");
    if (pbox) {
      pbox.innerHTML = platforms.map(function (name) {
        return '<label class="check"><input type="checkbox" name="platform" value="' + esc(name) + '"><span>' + esc(name) + "</span></label>";
      }).join("");
    }
    var prices = data().games.map(function (g) { return Number(g.price) || 0; });
    var top = Math.max.apply(null, prices.concat([0]));
    PRICE_MAX = top > 0 ? Math.ceil(top / 100) * 100 : 0;
    var range = $("#max-price");
    if (range) {
      range.max = String(PRICE_MAX);
      range.value = String(PRICE_MAX);
    }
    var out = $("#price-value");
    if (out) out.textContent = money(PRICE_MAX);
  }

  /* ---------------- catalog ---------------- */
  function renderCatalog() {
    var grid = $("#catalog-grid");
    if (!grid) return;

    var q = params();
    var query = (q.get("q") || "").trim().toLowerCase();
    var genres = q.getAll("genre");
    var platforms = q.getAll("platform");
    var max = Number(q.get("max") || PRICE_MAX);
    var sort = q.get("sort") || "pop";
    var tag = q.get("tag") || "";
    var page = Math.max(1, Number(q.get("page") || 1));

    var list = data().games.filter(function (g) {
      if (query && (g.title + " " + g.genre).toLowerCase().indexOf(query) === -1) return false;
      if (genres.length && genres.indexOf(g.genre) === -1) return false;
      if (platforms.length && platforms.indexOf(g.platform) === -1) return false;
      if (g.price > max) return false;
      if (tag && g.tags.indexOf(tag) === -1) return false;
      return true;
    });

    var sorters = {
      pop: function (a, b) { return (b.rawgAdded || b.popularity) - (a.rawgAdded || a.popularity); },
      cheap: function (a, b) { return a.price - b.price; },
      expensive: function (a, b) { return b.price - a.price; },
      new: function (a, b) { return b.date.localeCompare(a.date); },
      title: function (a, b) { return a.title.localeCompare(b.title, "uk"); }
    };
    list.sort(sorters[sort] || sorters.pop);

    var perPage = 6;
    var pages = Math.max(1, Math.ceil(list.length / perPage));
    page = Math.min(page, pages);
    var slice = list.slice((page - 1) * perPage, page * perPage);

    grid.innerHTML = slice.length
      ? slice.map(GV.gameCard).join("")
      : '<div class="catalog-empty"><p>За цими фільтрами ігор не знайдено.</p>' +
        '<p><a href="' + base + 'catalog/">Скинути фільтри</a></p></div>';

    var count = $("#result-count");
    if (count) count.textContent = "Знайдено " + list.length + " " + plural(list.length);

    var pag = $("#pagination");
    if (pag) {
      pag.innerHTML = "";
      if (pages > 1) {
        var html = "";
        for (var i = 1; i <= pages; i += 1) {
          var p = params();
          p.set("page", String(i));
          if (i === page) {
            html += '<span aria-current="page">' + i + "</span>";
          } else {
            html += '<a href="?' + esc(p.toString()) + '">' + i + "</a>";
          }
        }
        pag.innerHTML = html;
      }
    }

    prefill(q);
  }

  function plural(n) {
    var mod10 = n % 10;
    var mod100 = n % 100;
    if (mod10 === 1 && mod100 !== 11) return "гра";
    if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) return "гри";
    return "ігор";
  }

  function prefill(q) {
    var form = $("#filters");
    if (!form) return;
    var genres = q.getAll("genre");
    var platforms = q.getAll("platform");
    $$('input[name="genre"]', form).forEach(function (input) {
      input.checked = sameSet(genres, input.value);
    });
    $$('input[name="platform"]', form).forEach(function (input) {
      input.checked = sameSet(platforms, input.value);
    });
    var range = $('#max-price', form);
    var out = $("#price-value");
    if (range) {
      range.value = q.get("max") || range.value;
      if (out) out.textContent = money(range.value);
      range.addEventListener("input", function () {
        if (out) out.textContent = money(range.value);
      });
    }
    var sort = $('select[name="sort"]', form);
    if (sort && q.get("sort")) sort.value = q.get("sort");
    var tag = $('input[name="tag"]', form);
    if (tag) tag.value = q.get("tag") || "";
  }

  /* ---------------- game page ---------------- */
  function renderGame() {
    var root = $("#game-root");
    if (!root) return;

    var id = params().get("id");
    var game = null;
    var games = data().games;
    for (var i = 0; i < games.length; i += 1) {
      if (games[i].id === id) game = games[i];
    }
    if (!game) {
      document.title = "Гру не знайдено — GameVault";
      root.innerHTML = '<div class="catalog-empty"><p>Гру не знайдено.</p>' +
        '<p><a href="' + base + 'catalog/">Повернутися до каталогу</a></p></div>';
      return;
    }

    document.title = game.title + " — GameVault";
    var crumb = $("#crumb-title");
    if (crumb) crumb.textContent = game.title;

    var shots = [
      { src: game.backgroundImage || (base + "img/covers/cover-" + game.cover + ".svg"), label: "Фон гри" }
    ].concat((game.screenshots || []).map(function (src, i) {
      return { src: src, label: "Скриншот " + (i + 1) };
    }));

    var oldPrice = game.oldPrice ? "<s>" + money(game.oldPrice) + "</s>" : "";
    var reviewsCount = Number(game.reviews) || 0;
    var ratingValue = Number(game.rating) || 0;
    var ratingHTML = reviewsCount > 0
      ? '<p class="rating">' + star() + "<strong>" + ratingValue.toFixed(2) +
        "</strong><span>· " + reviewsCount.toLocaleString("uk-UA") + " оцінок RAWG</span></p>"
      : '<p class="rating"><span>Оцінок RAWG ще немає</span></p>';
    var rawgPanel = '<div class="rawg-panel">' +
      (reviewsCount > 0
        ? '<p class="rawg-panel__score">' + star() + '<strong>' + ratingValue.toFixed(2) + '</strong><span>/ 5</span></p>' +
          '<p>Оцінок у RAWG: <strong>' + reviewsCount.toLocaleString("uk-UA") + '</strong></p>'
        : '<p>Оцінок у RAWG ще немає.</p>') +
      (game.metacritic ? '<p>Metacritic: <strong>' + Number(game.metacritic) + '</strong></p>' : '') +
      (game.rawgUrl ? '<p><a class="btn btn-secondary btn-sm" href="' + esc(game.rawgUrl) +
        '" target="_blank" rel="noopener noreferrer">Сторінка гри на RAWG</a></p>' : '') +
      '<p class="field-note">Інформацію про гру отримано з RAWG Video Games Database API.</p>' +
      '</div>';
    var spec = function (value) { return esc(value || "—"); };
    var about = (game.about && game.about.length) ? game.about : [game.description || "Опис недоступний."];
    var features = game.features || [];
    var minReq = (game.requirements && game.requirements.min) || [];
    var recReq = (game.requirements && game.requirements.rec) || [];

    var topClass = "game-top" + (game.backgroundImage ? " game-top--backdrop" : "");
    var topStyle = game.backgroundImage
      ? ' style="--game-bg:url(\'' + esc(game.backgroundImage) + '\')"'
      : "";
    root.innerHTML =
      '<div class="' + topClass + '"' + topStyle + '>' +
        '<div class="gallery">' +
          '<div class="gallery__main"><img id="shot-main" src="' + esc(shots[0].src) + '" alt="Зображення гри ' + esc(game.title) + '" width="1280" height="720" decoding="async"></div>' +
          '<div class="gallery__thumbs" role="group" aria-label="Галерея зображень">' +
            shots.map(function (s, idx) {
              return '<button type="button" data-shot="' + esc(s.src) + '" aria-pressed="' + (idx === 0 ? "true" : "false") + '" aria-label="' + esc(s.label) + '">' +
                '<img src="' + esc(s.src) + '" alt="" width="320" height="180" loading="lazy" decoding="async"></button>';
            }).join("") +
          "</div>" +
        "</div>" +
        '<div class="game-info">' +
          "<h2 class=\"game-title\">" + esc(game.title) + "</h2>" +
          ratingHTML +
          '<p class="game-price"><strong>' + money(game.price) + "</strong>" + oldPrice + "</p>" +
          '<div class="game-actions">' +
            '<button class="btn btn-primary" type="button" data-add="' + esc(game.id) + '">Купити</button>' +
          "</div>" +
          '<dl class="specs">' +
            "<div><dt>Платформа</dt><dd>" + spec(game.specs.platform) + "</dd></div>" +
            "<div><dt>Мова</dt><dd>" + spec(game.specs.language) + "</dd></div>" +
            "<div><dt>Вікове обмеження</dt><dd>" + spec(game.specs.age) + "</dd></div>" +
            "<div><dt>Розробник</dt><dd>" + spec(game.specs.developer) + "</dd></div>" +
            "<div><dt>Дата виходу</dt><dd>" + spec(game.specs.release) + "</dd></div>" +
            "<div><dt>Оцінка RAWG</dt><dd>" + (reviewsCount > 0 ? ratingValue.toFixed(2) + " / 5" : "—") + "</dd></div>" +
            "<div><dt>Metacritic</dt><dd>" + (game.metacritic ? Number(game.metacritic) : "—") + "</dd></div>" +
          "</dl>" +
        "</div>" +
      "</div>" +
      '<div class="tabs">' +
        '<div class="tabs__nav" role="tablist" aria-label="Інформація про гру">' +
          '<button type="button" role="tab" id="tab-about" aria-controls="panel-about" aria-selected="true">Опис</button>' +
          '<button type="button" role="tab" id="tab-req" aria-controls="panel-req" aria-selected="false">Системні вимоги</button>' +
          '<button type="button" role="tab" id="tab-rev" aria-controls="panel-rev" aria-selected="false">Оцінка RAWG</button>' +
        "</div>" +
        '<div class="tabs__panel" role="tabpanel" id="panel-about" aria-labelledby="tab-about">' +
          about.map(function (p) { return "<p>" + esc(p) + "</p>"; }).join("") +
          "<h3>Особливості</h3><ul>" +
          features.map(function (f) { return "<li>" + esc(f) + "</li>"; }).join("") +
          "</ul>" +
        "</div>" +
        '<div class="tabs__panel" role="tabpanel" id="panel-req" aria-labelledby="tab-req" hidden>' +
          "<h3>Мінімальні</h3><ul>" +
          minReq.map(function (r) { return "<li>" + esc(r) + "</li>"; }).join("") +
          "</ul><h3>Рекомендовані</h3><ul>" +
          recReq.map(function (r) { return "<li>" + esc(r) + "</li>"; }).join("") +
          "</ul>" +
        "</div>" +
        '<div class="tabs__panel" role="tabpanel" id="panel-rev" aria-labelledby="tab-rev" hidden>' +
          rawgPanel +
        "</div>" +
      "</div>" +
      '<section class="similar"><div class="section-head"><h2>Схожі ігри</h2>' +
        '<a class="section-link" href="' + base + 'catalog/">Увесь каталог</a></div>' +
        '<div class="grid-cards">' +
          data().games.filter(function (g) { return g.id !== game.id && g.genre === game.genre; })
            .concat(data().games.filter(function (g) { return g.id !== game.id; }))
            .slice(0, 4).map(GV.gameCard).join("") +
        "</div></section>";

    var main = $("#shot-main");
    $$("[data-shot]", root).forEach(function (btn) {
      btn.addEventListener("click", function () {
        main.src = btn.getAttribute("data-shot");
        $$("[data-shot]", root).forEach(function (b) {
          b.setAttribute("aria-pressed", b === btn ? "true" : "false");
        });
      });
    });

    $$("[role='tab']", root).forEach(function (tab) {
      tab.addEventListener("click", function () {
        $$("[role='tab']", root).forEach(function (t) {
          var panel = document.getElementById(t.getAttribute("aria-controls"));
          var on = t === tab;
          t.setAttribute("aria-selected", on ? "true" : "false");
          if (panel) panel.hidden = !on;
        });
      });
    });
  }

  function star() {
    return '<svg width="20" height="20" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true">' +
      '<path d="m12 3 2.7 5.6 6.1.9-4.4 4.3 1 6.1-5.4-2.9-5.4 2.9 1-6.1L3.2 9.5l6.1-.9z"/></svg>';
  }

  document.addEventListener("DOMContentLoaded", function () {
    var boot = (window.GV && GV.api) ? GV.api.ready() : Promise.resolve();
    boot.then(function () {
      renderFilters();
      renderCatalog();
      renderGame();
    });
  });
})();
