/* GameVault — ПР18: профіль гравця, аватар, рамка, бібліотека, друзі */
(function () {
  "use strict";

  var GV = window.GV;
  if (!GV) return;

  var base = GV.base || "";
  var avatars = ["q", "a1", "a2", "a3", "a4", "a5", "a6", "a7", "a8"];
  var frames = { none: "Без рамки", gold: "Золота", cyan: "Блакитна", red: "Червона" };
  var current = null;
  var pendingImage = "";

  function $(s) { return document.querySelector(s); }
  function esc(v) {
    return String(v == null ? "" : v).replace(/[&<>"']/g, function (ch) {
      return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[ch];
    });
  }
  function toast(t) { if (GV.toast) GV.toast(t); }
  function user() { return GV.api && GV.api.state ? GV.api.state.user : null; }
  function avatarSrc(value, url) {
    if (value === "custom" && url) return base + url;
    var id = avatars.indexOf(value) === -1 ? "q" : value;
    return base + "img/avatars/" + id + ".svg";
  }
  function cover(row) { return row.backgroundImage || base + "img/covers/cover-" + row.cover + ".svg"; }
  function statusLabel(s) { return { new: "Нова", playing: "Граю", completed: "Пройдено" }[s] || s; }
  function plural(n, one, few, many) {
    var t = n % 100;
    if (t >= 11 && t <= 14) return many;
    t = n % 10;
    if (t === 1) return one;
    if (t >= 2 && t <= 4) return few;
    return many;
  }

  function load(code) {
    return GV.api.request("profile", { code: code || "" }).then(function (res) {
      current = res && res.data ? res.data : res;
      render();
    }).catch(function (err) {
      var host = $("#profile-page");
      if (host) {
        host.innerHTML = '<div class="catalog-empty"><p>' + esc(err.message || "Профіль недоступний") + '</p>' +
          '<p><a href="' + base + 'account/login.html">Увійти в акаунт</a></p></div>';
      }
    });
  }

  function libraryHTML(rows) {
    if (!rows || !rows.length) {
      return '<p class="field-note">У бібліотеці поки немає ігор.</p>';
    }
    return '<div class="profile-library-grid">' + rows.map(function (g) {
      return '<a class="profile-game" href="' + base + 'catalog/game.html?id=' + encodeURIComponent(g.id) + '">' +
        '<img src="' + esc(cover(g)) + '" alt="" width="320" height="180" loading="lazy">' +
        '<span><strong>' + esc(g.title) + '</strong>' +
        '<em>' + esc(g.genre) + ' · ' + esc(statusLabel(g.status)) +
        (g.userRating ? ' · ' + '★'.repeat(g.userRating) : '') + '</em></span></a>';
    }).join("") + '</div>';
  }

  function actionHTML(p) {
    if (p.isSelf) {
      return '<button class="btn btn-primary btn-sm" type="button" id="profile-edit-btn">Редагувати профіль</button>';
    }
    if (!user()) {
      return '<a class="btn btn-primary btn-sm" href="' + base + 'account/login.html">Увійти, щоб додати</a>';
    }
    if (p.relation === "friend") {
      return '<a class="btn btn-primary btn-sm" href="' + base + 'account/friends.html?chat=' + encodeURIComponent(p.friendCode) + '">Написати</a>';
    }
    if (p.relation === "outgoing") {
      return '<span class="status status--off">Запит надіслано</span>';
    }
    if (p.relation === "incoming") {
      return '<button class="btn btn-primary btn-sm" type="button" data-profile-accept="' + p.friendshipId + '">Прийняти запит</button>';
    }
    return '<button class="btn btn-primary btn-sm" type="button" data-profile-add="' + esc(p.friendCode) + '">Додати в друзі</button>';
  }

  function render() {
    var host = $("#profile-page");
    if (!host || !current) return;
    var p = current;
    pendingImage = "";
    host.innerHTML =
      '<section class="profile-hero">' +
        '<div class="profile-avatar frame--' + esc(p.frame) + '"><img src="' + esc(avatarSrc(p.avatar, p.avatarUrl)) + '" alt="Аватар ' + esc(p.displayName) + '" width="150" height="150"></div>' +
        '<div class="profile-info"><div class="profile-info__top"><h2>' + esc(p.displayName) + '</h2>' + actionHTML(p) + '</div>' +
          '<p class="profile-code">Код друга: <strong>' + esc(p.friendCode || "—") + '</strong></p>' +
          '<p class="profile-bio">' + (p.bio ? esc(p.bio) : "Опис профілю ще не додано.") + '</p>' +
          '<div class="profile-stats"><span><strong>' + p.stats.games + '</strong> ' + plural(p.stats.games, "гра", "гри", "ігор") + '</span>' +
          '<span><strong>' + p.stats.completed + '</strong> пройдено</span>' +
          '<span><strong>' + (p.stats.averageRating || "—") + '</strong> середня оцінка</span></div>' +
        '</div>' +
      '</section>' +
      '<form class="profile-form" id="profile-form" hidden>' +
        '<h3>Редагування профілю</h3>' +
        '<label class="field"><span>Нікнейм</span><input id="profile-name" maxlength="60" value="' + esc(p.displayName) + '" placeholder="Ваш нікнейм"></label>' +
        '<span class="profile-label">Аватар</span>' +
        '<div class="profile-avatar-picker">' + avatars.map(function (id) {
          return '<label><input type="radio" name="avatar" value="' + id + '"' + (id === p.avatar ? " checked" : "") + '>' +
            '<img src="' + esc(avatarSrc(id)) + '" alt="" width="54" height="54"></label>';
        }).join("") + '</div>' +
        '<label class="profile-upload"><span>Завантажити власне зображення</span>' +
          '<input type="file" id="profile-avatar-file" accept="image/png,image/jpeg,image/webp">' +
          '<img id="profile-avatar-preview" src="' + esc(avatarSrc(p.avatar, p.avatarUrl)) + '" alt="" width="72" height="72"></label>' +
        '<label class="field"><span>Рамка</span><select id="profile-frame">' + Object.keys(frames).map(function (key) {
          return '<option value="' + key + '"' + (key === p.frame ? " selected" : "") + '>' + frames[key] + "</option>";
        }).join("") + '</select></label>' +
        '<label class="field"><span>Про себе</span><textarea id="profile-bio" rows="4" maxlength="500" placeholder="Коротко про себе…">' + esc(p.bio) + '</textarea></label>' +
        '<div class="profile-form__actions"><button class="btn btn-primary btn-sm" type="submit">Зберегти</button>' +
        '<button class="btn btn-ghost btn-sm" type="button" id="profile-cancel">Скасувати</button></div>' +
      '</form>' +
      '<section class="profile-library"><div class="section-head"><h2>Ігри на профілі</h2><span>' + p.stats.games + '</span></div>' +
      libraryHTML(p.library) + '</section>';

    var edit = $("#profile-edit-btn");
    var form = $("#profile-form");
    if (edit && form) edit.addEventListener("click", function () {
      form.hidden = !form.hidden;
      edit.textContent = form.hidden ? "Редагувати профіль" : "Закрити редактор";
    });
    var cancel = $("#profile-cancel");
    if (cancel) cancel.addEventListener("click", function () { form.hidden = true; if (edit) edit.textContent = "Редагувати профіль"; });
    if (form) form.addEventListener("submit", save);
    var file = $("#profile-avatar-file");
    if (file) file.addEventListener("change", function () {
      var f = file.files && file.files[0];
      if (!f) return;
      if (f.size > 2 * 1024 * 1024) {
        toast("Файл завеликий (до 2 МБ)");
        file.value = "";
        return;
      }
      var reader = new FileReader();
      reader.onload = function (ev) {
        var img = new Image();
        img.onload = function () {
          var canvas = document.createElement("canvas");
          canvas.width = 320;
          canvas.height = 320;
          var ctx = canvas.getContext("2d");
          var side = Math.min(img.width, img.height);
          var sx = (img.width - side) / 2;
          var sy = (img.height - side) / 2;
          ctx.drawImage(img, sx, sy, side, side, 0, 0, 320, 320);
          pendingImage = canvas.toDataURL("image/jpeg", 0.86);
          var preview = $("#profile-avatar-preview");
          if (preview) preview.src = pendingImage;
        };
        img.src = ev.target.result;
      };
      reader.readAsDataURL(f);
    });
  }

  function save(e) {
    e.preventDefault();
    var avatar = $('input[name="avatar"]:checked');
    GV.api.request("profile/update", {
      display_name: $("#profile-name") ? $("#profile-name").value : "",
      avatar: pendingImage ? "custom" : (avatar ? avatar.value : (current && current.avatar === "custom" ? "custom" : "q")),
      avatar_image: pendingImage,
      frame: $("#profile-frame") ? $("#profile-frame").value : "none",
      bio: $("#profile-bio") ? $("#profile-bio").value : ""
    }).then(function () {
      toast("Профіль оновлено");
      return load(new URLSearchParams(location.search).get("code") || "");
    }).catch(function (err) { toast(err.message || "Не вдалося зберегти"); });
  }

  document.addEventListener("click", function (e) {
    var add = e.target.closest("[data-profile-add]");
    if (add) {
      if (!user()) {
        window.location.href = base + "account/login.html";
        return;
      }
      GV.api.request("friends/request", { code: add.getAttribute("data-profile-add") }).then(function () {
        toast("Запит у друзі надіслано");
        load(new URLSearchParams(location.search).get("code") || "");
      }).catch(function (err) { toast(err.message || "Не вдалося додати"); });
      return;
    }
    var accept = e.target.closest("[data-profile-accept]");
    if (accept) {
      GV.api.request("friends/respond", {
        id: Number(accept.getAttribute("data-profile-accept")),
        action: "accept"
      }).then(function () {
        toast("Друга додано");
        load(new URLSearchParams(location.search).get("code") || "");
      }).catch(function (err) { toast(err.message || "Не вдалося прийняти"); });
    }
  });

  document.addEventListener("DOMContentLoaded", function () {
    var boot = (window.GV && GV.api) ? GV.api.ready() : Promise.resolve();
    boot.then(function () {
      var code = new URLSearchParams(location.search).get("code") || "";
      load(code);
    });
  });
})();
