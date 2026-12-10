-- GameVault — схема бази даних (ПР17–18)
-- СКБД: MySQL 8.0 / MariaDB 10.11, кодування utf8mb4

CREATE DATABASE IF NOT EXISTS gamevault
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE gamevault;

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS sessions;
DROP TABLE IF EXISTS messages;
DROP TABLE IF EXISTS friendships;
DROP TABLE IF EXISTS support_tickets;
DROP TABLE IF EXISTS notifications;
DROP TABLE IF EXISTS game_screenshots;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS library;
DROP TABLE IF EXISTS game_requirements;
DROP TABLE IF EXISTS game_features;
DROP TABLE IF EXISTS game_about;
DROP TABLE IF EXISTS game_tags;
DROP TABLE IF EXISTS games;
DROP TABLE IF EXISTS genres;
DROP TABLE IF EXISTS platforms;
DROP TABLE IF EXISTS promos;
DROP TABLE IF EXISTS events;
DROP TABLE IF EXISTS users;

SET FOREIGN_KEY_CHECKS = 1;

-- 1. Користувачі: покупці та адміністратор.
--    Пароль зберігається лише як хеш (password_hash, bcrypt).
CREATE TABLE users (
  id            INT UNSIGNED     NOT NULL AUTO_INCREMENT,
  email         VARCHAR(190)     NOT NULL,
  password_hash VARCHAR(255)     NOT NULL,
  role          ENUM('user','admin') NOT NULL DEFAULT 'user',
  balance       DECIMAL(10,2)    NOT NULL DEFAULT 0.00,
  friend_code   CHAR(10)         NULL,
  display_name  VARCHAR(60)      NOT NULL DEFAULT '',
  avatar        VARCHAR(20)      NOT NULL DEFAULT 'q',
  avatar_path   VARCHAR(255)     NULL,
  avatar_updated_at DATETIME     NULL,
  profile_frame VARCHAR(20)      NOT NULL DEFAULT 'none',
  profile_bio   VARCHAR(500)     NULL,
  created_at    DATETIME         NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_users_email (email),
  UNIQUE KEY uq_users_friend_code (friend_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 2. Довідник жанрів.
CREATE TABLE genres (
  id   TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
  name VARCHAR(40)      NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_genres_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 3. Довідник платформ.
CREATE TABLE platforms (
  id   TINYINT UNSIGNED NOT NULL AUTO_INCREMENT,
  name VARCHAR(40)      NOT NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_platforms_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 4. Ігри (товари каталогу).
CREATE TABLE games (
  id            INT UNSIGNED      NOT NULL AUTO_INCREMENT,
  slug          VARCHAR(120)      NOT NULL,
  title         VARCHAR(160)      NOT NULL,
  genre_id      TINYINT UNSIGNED  NOT NULL,
  platform_id   TINYINT UNSIGNED  NOT NULL,
  price         DECIMAL(10,2)     NOT NULL,
  old_price     DECIMAL(10,2)     NULL,
  rating        DECIMAL(3,2)      NOT NULL DEFAULT 0.00,
  reviews_count INT UNSIGNED      NOT NULL DEFAULT 0,
  cover         TINYINT UNSIGNED  NOT NULL DEFAULT 1,
  popularity    TINYINT UNSIGNED  NOT NULL DEFAULT 0,
  release_date  DATE              NULL,
  description   TEXT              NULL,
  platform_detail VARCHAR(190)    NULL,
  developer     VARCHAR(120)      NULL,
  age_rating    VARCHAR(8)        NULL,
  language      VARCHAR(60)       NULL,
  rawg_id       INT UNSIGNED      NULL,
  rawg_slug     VARCHAR(160)      NULL,
  rawg_url      VARCHAR(255)      NULL,
  metacritic    TINYINT UNSIGNED  NULL,
  background_image VARCHAR(500)   NULL,
  rawg_added    INT UNSIGNED      NOT NULL DEFAULT 0,
  rawg_updated_at DATETIME        NULL,
  created_at    DATETIME          NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_games_slug (slug),
  UNIQUE KEY uq_games_rawg_id (rawg_id),
  KEY idx_games_genre (genre_id),
  KEY idx_games_platform (platform_id),
  CONSTRAINT fk_games_genre    FOREIGN KEY (genre_id)    REFERENCES genres (id),
  CONSTRAINT fk_games_platform FOREIGN KEY (platform_id) REFERENCES platforms (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 5. Теги ігор (new, sale, hit...).
CREATE TABLE game_tags (
  game_id INT UNSIGNED NOT NULL,
  tag     ENUM('new','sale','top','hit') NOT NULL,
  PRIMARY KEY (game_id, tag),
  CONSTRAINT fk_tags_game FOREIGN KEY (game_id) REFERENCES games (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 6. Абзаци опису гри.
CREATE TABLE game_about (
  id       INT UNSIGNED  NOT NULL AUTO_INCREMENT,
  game_id  INT UNSIGNED  NOT NULL,
  position TINYINT UNSIGNED NOT NULL DEFAULT 1,
  text     TEXT          NOT NULL,
  PRIMARY KEY (id),
  KEY idx_about_game (game_id, position),
  CONSTRAINT fk_about_game FOREIGN KEY (game_id) REFERENCES games (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 7. Особливості гри.
CREATE TABLE game_features (
  id       INT UNSIGNED     NOT NULL AUTO_INCREMENT,
  game_id  INT UNSIGNED     NOT NULL,
  position TINYINT UNSIGNED NOT NULL DEFAULT 1,
  text     VARCHAR(190)     NOT NULL,
  PRIMARY KEY (id),
  KEY idx_features_game (game_id, position),
  CONSTRAINT fk_features_game FOREIGN KEY (game_id) REFERENCES games (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 8. Системні вимоги: kind = min або rec.
CREATE TABLE game_requirements (
  id       INT UNSIGNED     NOT NULL AUTO_INCREMENT,
  game_id  INT UNSIGNED     NOT NULL,
  kind     ENUM('min','rec') NOT NULL,
  position TINYINT UNSIGNED NOT NULL DEFAULT 1,
  text     VARCHAR(190)     NOT NULL,
  PRIMARY KEY (id),
  KEY idx_req_game (game_id, kind, position),
  CONSTRAINT fk_req_game FOREIGN KEY (game_id) REFERENCES games (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 9. Скриншоти гри з RAWG (ПР18).
CREATE TABLE game_screenshots (
  id       INT UNSIGNED     NOT NULL AUTO_INCREMENT,
  game_id  INT UNSIGNED     NOT NULL,
  position TINYINT UNSIGNED NOT NULL DEFAULT 1,
  image_url VARCHAR(500)    NOT NULL,
  PRIMARY KEY (id),
  KEY idx_screenshots_game (game_id, position),
  CONSTRAINT fk_screenshots_game FOREIGN KEY (game_id) REFERENCES games (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 10. Бібліотека покупця (придбані ігри).
CREATE TABLE library (
  user_id      INT UNSIGNED NOT NULL,
  game_id      INT UNSIGNED NOT NULL,
  activated_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  status       ENUM('new','playing','completed') NOT NULL DEFAULT 'new',
  user_rating  TINYINT UNSIGNED NULL,
  note         VARCHAR(500) NULL,
  updated_at   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (user_id, game_id),
  CONSTRAINT fk_library_user FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE,
  CONSTRAINT fk_library_game FOREIGN KEY (game_id) REFERENCES games (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 11. Промокоди.
CREATE TABLE promos (
  id         INT UNSIGNED     NOT NULL AUTO_INCREMENT,
  code       VARCHAR(32)      NOT NULL,
  percent    TINYINT UNSIGNED NOT NULL,
  active     TINYINT(1)       NOT NULL DEFAULT 1,
  created_at DATETIME         NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_promos_code (code),
  CONSTRAINT chk_promos_percent CHECK (percent BETWEEN 1 AND 90)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 12. Заходи (акції) з періодом дії.
CREATE TABLE events (
  id         INT UNSIGNED     NOT NULL AUTO_INCREMENT,
  title      VARCHAR(120)     NOT NULL,
  percent    TINYINT UNSIGNED NOT NULL,
  starts_on  DATE             NULL,
  ends_on    DATE             NULL,
  active     TINYINT(1)       NOT NULL DEFAULT 1,
  created_at DATETIME         NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  CONSTRAINT chk_events_percent CHECK (percent BETWEEN 1 AND 90)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 13. Замовлення.
CREATE TABLE orders (
  id         INT UNSIGNED   NOT NULL AUTO_INCREMENT,
  number     VARCHAR(20)    NOT NULL,
  user_id    INT UNSIGNED   NOT NULL,
  total      DECIMAL(10,2)  NOT NULL,
  status     ENUM('paid','pending','refunded') NOT NULL DEFAULT 'paid',
  created_at DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_orders_number (number),
  KEY idx_orders_user (user_id),
  CONSTRAINT fk_orders_user FOREIGN KEY (user_id) REFERENCES users (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 14. Позиції замовлення; ціна фіксується на момент покупки.
CREATE TABLE order_items (
  id       INT UNSIGNED     NOT NULL AUTO_INCREMENT,
  order_id INT UNSIGNED     NOT NULL,
  game_id  INT UNSIGNED     NOT NULL,
  qty      SMALLINT UNSIGNED NOT NULL DEFAULT 1,
  price    DECIMAL(10,2)    NOT NULL,
  PRIMARY KEY (id),
  KEY idx_items_order (order_id),
  CONSTRAINT fk_items_order FOREIGN KEY (order_id) REFERENCES orders (id) ON DELETE CASCADE,
  CONSTRAINT fk_items_game  FOREIGN KEY (game_id)  REFERENCES games (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 15. Сесії авторизації (токени).
CREATE TABLE sessions (
  token      CHAR(64)     NOT NULL,
  user_id    INT UNSIGNED NOT NULL,
  created_at DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  expires_at DATETIME     NOT NULL,
  PRIMARY KEY (token),
  KEY idx_sessions_user (user_id),
  CONSTRAINT fk_sessions_user FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 16. Сповіщення користувача (ПР18).
CREATE TABLE notifications (
  id         INT UNSIGNED  NOT NULL AUTO_INCREMENT,
  user_id    INT UNSIGNED  NOT NULL,
  type       VARCHAR(24)   NOT NULL DEFAULT 'info',
  title      VARCHAR(160)  NOT NULL,
  message    VARCHAR(500)  NOT NULL,
  link       VARCHAR(190)  NULL,
  is_read    TINYINT(1)    NOT NULL DEFAULT 0,
  created_at DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_notif_user (user_id, is_read, created_at),
  CONSTRAINT fk_notif_user FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 17. Дружба між користувачами (ПР18).
CREATE TABLE friendships (
  id           INT UNSIGNED NOT NULL AUTO_INCREMENT,
  requester_id INT UNSIGNED NOT NULL,
  addressee_id INT UNSIGNED NOT NULL,
  status       ENUM('pending','accepted','declined') NOT NULL DEFAULT 'pending',
  created_at   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at   DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_friendship_pair (requester_id, addressee_id),
  KEY idx_friendship_addressee (addressee_id, status),
  CONSTRAINT fk_friendship_requester FOREIGN KEY (requester_id) REFERENCES users (id) ON DELETE CASCADE,
  CONSTRAINT fk_friendship_addressee FOREIGN KEY (addressee_id) REFERENCES users (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 18. Повідомлення чату між друзями (ПР18).
CREATE TABLE messages (
  id           BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  sender_id    INT UNSIGNED    NOT NULL,
  recipient_id INT UNSIGNED    NOT NULL,
  body         VARCHAR(1000)   NOT NULL,
  is_read      TINYINT(1)      NOT NULL DEFAULT 0,
  created_at   DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_messages_pair (sender_id, recipient_id, id),
  KEY idx_messages_recipient (recipient_id, is_read),
  CONSTRAINT fk_messages_sender FOREIGN KEY (sender_id) REFERENCES users (id) ON DELETE CASCADE,
  CONSTRAINT fk_messages_recipient FOREIGN KEY (recipient_id) REFERENCES users (id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 19. Звернення до адміністратора через чат-бота (ПР18).
CREATE TABLE support_tickets (
  id          INT UNSIGNED  NOT NULL AUTO_INCREMENT,
  user_id     INT UNSIGNED  NULL,
  email       VARCHAR(190)  NOT NULL,
  subject     VARCHAR(160)  NOT NULL,
  message     VARCHAR(2000) NOT NULL,
  status      ENUM('new','answered','closed') NOT NULL DEFAULT 'new',
  reply       VARCHAR(2000) NULL,
  replied_by  INT UNSIGNED  NULL,
  replied_at  DATETIME      NULL,
  created_at  DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_support_status (status, created_at),
  KEY idx_support_user (user_id),
  CONSTRAINT fk_support_user FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE SET NULL,
  CONSTRAINT fk_support_admin FOREIGN KEY (replied_by) REFERENCES users (id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Подання для каталогу: плоскі дані гри для API.
CREATE OR REPLACE VIEW v_games AS
SELECT g.id, g.slug, g.title,
       ge.name AS genre, g.genre_id,
       p.name  AS platform, g.platform_id,
       g.price, g.old_price, g.rating, g.reviews_count,
       g.cover, g.popularity, g.release_date,
       g.description, g.platform_detail, g.developer, g.age_rating, g.language,
       g.rawg_id, g.rawg_slug, g.rawg_url, g.metacritic, g.background_image,
       g.rawg_added, g.rawg_updated_at,
       (SELECT GROUP_CONCAT(t.tag ORDER BY t.tag) FROM game_tags t WHERE t.game_id = g.id) AS tags
FROM games g
JOIN genres ge    ON ge.id = g.genre_id
JOIN platforms p  ON p.id  = g.platform_id;
