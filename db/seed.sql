-- GameVault — початкові дані каталогу (ПР17–18)
SET NAMES utf8mb4;
USE gamevault;

DELETE FROM notifications;
DELETE FROM messages;
DELETE FROM friendships;
DELETE FROM support_tickets;
DELETE FROM sessions;
DELETE FROM order_items;
DELETE FROM orders;
DELETE FROM library;
DELETE FROM game_screenshots;
DELETE FROM game_requirements;
DELETE FROM game_features;
DELETE FROM game_about;
DELETE FROM game_tags;
DELETE FROM games;
DELETE FROM genres;
DELETE FROM platforms;
DELETE FROM promos;
DELETE FROM events;
DELETE FROM users;
ALTER TABLE games AUTO_INCREMENT = 1;
ALTER TABLE genres AUTO_INCREMENT = 1;
ALTER TABLE platforms AUTO_INCREMENT = 1;
ALTER TABLE users AUTO_INCREMENT = 1;
ALTER TABLE notifications AUTO_INCREMENT = 1;
ALTER TABLE friendships AUTO_INCREMENT = 1;
ALTER TABLE messages AUTO_INCREMENT = 1;
ALTER TABLE support_tickets AUTO_INCREMENT = 1;

-- Довідники
INSERT INTO genres (id, name) VALUES
  (1, 'Екшн'),
  (2, 'Рогалик'),
  (3, 'Стратегія'),
  (4, 'RPG'),
  (5, 'Космос');
INSERT INTO platforms (id, name) VALUES
  (1, 'PC'),
  (2, 'Xbox'),
  (3, 'PlayStation');

-- 1. Elden Ring
INSERT INTO games (id, slug, title, genre_id, platform_id, price, old_price, rating, reviews_count, cover, popularity, release_date, description, platform_detail, developer, age_rating, language) VALUES (1, 'elden-ring', 'Elden Ring', 1, 1, 1299, 1620, 0.0, 0, 5, 98, '2026-11-20', 'Elden Ring — рольова гра з відкритим світом від FromSoftware та Джорджа Мартіна. Досліджуйте Проміжні землі, збирайте фрагменти Кільця Елден і боріться з легендарними босами.', 'PC (Steam)', 'FromSoftware', '16+', 'Українська');
INSERT INTO game_tags (game_id, tag) VALUES (1, 'new'), (1, 'sale');
INSERT INTO game_about (game_id, position, text) VALUES (1, 1, 'Elden Ring — рольова гра з відкритим світом від FromSoftware та Джорджа Мартіна. Досліджуйте Проміжні землі, збирайте фрагменти Кільця Елден і боріться з легендарними босами.');
INSERT INTO game_about (game_id, position, text) VALUES (1, 2, 'Доступні різні класи героїв, зброя, магія та кооперативний режим для двох гравців. Світ реагує на ваші дії, а необов’язкові локації приховують найсильніші нагороди.');
INSERT INTO game_features (game_id, position, text) VALUES (1, 1, 'Відкритий світ без швів');
INSERT INTO game_features (game_id, position, text) VALUES (1, 2, 'Кооператив до двох гравців');
INSERT INTO game_features (game_id, position, text) VALUES (1, 3, 'Понад 100 босів');
INSERT INTO game_features (game_id, position, text) VALUES (1, 4, 'Українська локалізація');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (1, 'min', 1, 'Windows 10 64-bit');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (1, 'min', 2, 'Intel Core i5-8400 / Ryzen 5 2600');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (1, 'min', 3, '12 ГБ RAM');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (1, 'min', 4, 'GeForce GTX 1060 6 ГБ');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (1, 'min', 5, '60 ГБ на диску');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (1, 'rec', 1, 'Windows 11 64-bit');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (1, 'rec', 2, 'Intel Core i7-10700 / Ryzen 7 3700X');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (1, 'rec', 3, '16 ГБ RAM');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (1, 'rec', 4, 'GeForce RTX 3060 8 ГБ');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (1, 'rec', 5, '60 ГБ SSD');

-- 2. Hades II
INSERT INTO games (id, slug, title, genre_id, platform_id, price, old_price, rating, reviews_count, cover, popularity, release_date, description, platform_detail, developer, age_rating, language) VALUES (2, 'hades-2', 'Hades II', 2, 1, 649, NULL, 0.0, 0, 2, 92, '2026-11-28', 'Hades II — рогалик з ізометричним боєм, у якому Меліноя кидає виклик титану часу. Кожен забіг змінює набір здібностей, зброї та благословень богів.', 'PC (Steam)', 'Supergiant Games', '12+', 'Українська');
INSERT INTO game_tags (game_id, tag) VALUES (2, 'new');
INSERT INTO game_about (game_id, position, text) VALUES (2, 1, 'Hades II — рогалик з ізометричним боєм, у якому Меліноя кидає виклик титану часу. Кожен забіг змінює набір здібностей, зброї та благословень богів.');
INSERT INTO game_about (game_id, position, text) VALUES (2, 2, 'Між забігами розвиваються стосунки з персонажами, відкриваються нові маршрути та історії, а музика й художній стиль продовжують традиції першої частини.');
INSERT INTO game_features (game_id, position, text) VALUES (2, 1, 'Понад 30 здібностей');
INSERT INTO game_features (game_id, position, text) VALUES (2, 2, 'Незворотна смерть і метапрогрес');
INSERT INTO game_features (game_id, position, text) VALUES (2, 3, 'Оновлена музика');
INSERT INTO game_features (game_id, position, text) VALUES (2, 4, 'Український інтерфейс');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (2, 'min', 1, 'Windows 10 64-bit');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (2, 'min', 2, 'Intel Core i5-8400');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (2, 'min', 3, '8 ГБ RAM');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (2, 'min', 4, 'GeForce GTX 950');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (2, 'min', 5, '20 ГБ на диску');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (2, 'rec', 1, 'Windows 11 64-bit');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (2, 'rec', 2, 'Intel Core i7-8700');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (2, 'rec', 3, '16 ГБ RAM');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (2, 'rec', 4, 'GeForce GTX 1660');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (2, 'rec', 5, '20 ГБ SSD');

-- 3. Frostpunk 2
INSERT INTO games (id, slug, title, genre_id, platform_id, price, old_price, rating, reviews_count, cover, popularity, release_date, description, platform_detail, developer, age_rating, language) VALUES (3, 'frostpunk-2', 'Frostpunk 2', 3, 1, 899, 1120, 0.0, 0, 3, 88, '2026-11-15', 'Frostpunk 2 — міська стратегія про виживання в замерзлому світі. Ви очолюєте місто через політичні конфлікти, дефіцит ресурсів і боротьбу фракцій.', 'PC (Steam)', '11 bit studios', '16+', 'Українська');
INSERT INTO game_tags (game_id, tag) VALUES (3, 'new'), (3, 'sale');
INSERT INTO game_about (game_id, position, text) VALUES (3, 1, 'Frostpunk 2 — міська стратегія про виживання в замерзлому світі. Ви очолюєте місто через політичні конфлікти, дефіцит ресурсів і боротьбу фракцій.');
INSERT INTO game_about (game_id, position, text) VALUES (3, 2, 'Рішення ухвалюються на раді, а кожна реформа змінює баланс сил. Місто росте кварталами, потребує тепла, їжі та порядку.');
INSERT INTO game_features (game_id, position, text) VALUES (3, 1, 'Місто на 100 тисяч мешканців');
INSERT INTO game_features (game_id, position, text) VALUES (3, 2, 'Політичні фракції');
INSERT INTO game_features (game_id, position, text) VALUES (3, 3, 'Сюжетна кампанія');
INSERT INTO game_features (game_id, position, text) VALUES (3, 4, 'Пісочниця');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (3, 'min', 1, 'Windows 10 64-bit');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (3, 'min', 2, 'Ryzen 5 1600 / Core i5-8400');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (3, 'min', 3, '8 ГБ RAM');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (3, 'min', 4, 'GeForce GTX 1060');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (3, 'min', 5, '30 ГБ на диску');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (3, 'rec', 1, 'Windows 11 64-bit');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (3, 'rec', 2, 'Ryzen 7 3700X / Core i7-10700');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (3, 'rec', 3, '16 ГБ RAM');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (3, 'rec', 4, 'GeForce RTX 2060');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (3, 'rec', 5, '30 ГБ SSD');

-- 4. Cyberpunk 2077
INSERT INTO games (id, slug, title, genre_id, platform_id, price, old_price, rating, reviews_count, cover, popularity, release_date, description, platform_detail, developer, age_rating, language) VALUES (4, 'cyberpunk-2077', 'Cyberpunk 2077', 4, 1, 999, 1250, 0.0, 0, 4, 95, '2026-11-30', 'Cyberpunk 2077 — рольова гра у відкритому місті Найт-Сіті. Ви граєте за V, найманця, який шукає спосіб продовжити життя після експерименту з імплантом.', 'PC (GOG)', 'CD Projekt RED', '18+', 'Українська');
INSERT INTO game_tags (game_id, tag) VALUES (4, 'new'), (4, 'sale');
INSERT INTO game_about (game_id, position, text) VALUES (4, 1, 'Cyberpunk 2077 — рольова гра у відкритому місті Найт-Сіті. Ви граєте за V, найманця, який шукає спосіб продовжити життя після експерименту з імплантом.');
INSERT INTO game_about (game_id, position, text) VALUES (4, 2, 'Вибір у діалогах, кібер-модифікації та стиль проходження змінюють фінал історії. Місто наповнене побічними завданнями, бандами й корпоративними інтригами.');
INSERT INTO game_features (game_id, position, text) VALUES (4, 1, 'Відкритий Найт-Сіті');
INSERT INTO game_features (game_id, position, text) VALUES (4, 2, 'Три шляхи героя');
INSERT INTO game_features (game_id, position, text) VALUES (4, 3, 'Кібер-модифікації');
INSERT INTO game_features (game_id, position, text) VALUES (4, 4, 'Фоторежим');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (4, 'min', 1, 'Windows 10 64-bit');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (4, 'min', 2, 'Core i5-7600 / Ryzen 3 3200G');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (4, 'min', 3, '12 ГБ RAM');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (4, 'min', 4, 'GTX 1060 6 ГБ');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (4, 'min', 5, '70 ГБ SSD');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (4, 'rec', 1, 'Windows 11 64-bit');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (4, 'rec', 2, 'Core i7-12700 / Ryzen 7 5800X');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (4, 'rec', 3, '16 ГБ RAM');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (4, 'rec', 4, 'RTX 3070');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (4, 'rec', 5, '70 ГБ SSD');

-- 5. Baldur's Gate 3
INSERT INTO games (id, slug, title, genre_id, platform_id, price, old_price, rating, reviews_count, cover, popularity, release_date, description, platform_detail, developer, age_rating, language) VALUES (5, 'baldurs-gate-3', 'Baldur''s Gate 3', 4, 1, 1299, NULL, 0.0, 0, 1, 97, '2026-10-10', 'Baldur’s Gate 3 — покрокова рольова гра за мотивами Dungeons & Dragons. Загін із чотирьох героїв шукає ліки від паразита й розплутує змову в місті.', 'PC (Steam)', 'Larian Studios', '18+', 'Українська');
INSERT INTO game_tags (game_id, tag) VALUES (5, 'top');
INSERT INTO game_about (game_id, position, text) VALUES (5, 1, 'Baldur’s Gate 3 — покрокова рольова гра за мотивами Dungeons & Dragons. Загін із чотирьох героїв шукає ліки від паразита й розплутує змову в місті.');
INSERT INTO game_about (game_id, position, text) VALUES (5, 2, 'Майже кожна ситуація має кілька рішень: переконання, бій, непомітність або магія. Гра підтримує кооператив до чотирьох гравців і повну українську локалізацію.');
INSERT INTO game_features (game_id, position, text) VALUES (5, 1, 'Покрокові бої');
INSERT INTO game_features (game_id, position, text) VALUES (5, 2, 'Понад 170 годин контенту');
INSERT INTO game_features (game_id, position, text) VALUES (5, 3, 'Кооператив на 4 гравці');
INSERT INTO game_features (game_id, position, text) VALUES (5, 4, 'Розгалужені діалоги');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (5, 'min', 1, 'Windows 10 64-bit');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (5, 'min', 2, 'Core i5-4690 / Ryzen 3 1200');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (5, 'min', 3, '8 ГБ RAM');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (5, 'min', 4, 'GTX 970');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (5, 'min', 5, '150 ГБ SSD');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (5, 'rec', 1, 'Windows 11 64-bit');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (5, 'rec', 2, 'Core i7-8700K / Ryzen 5 3600');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (5, 'rec', 3, '16 ГБ RAM');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (5, 'rec', 4, 'RTX 2060 Super');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (5, 'rec', 5, '150 ГБ SSD');

-- 6. Starfield
INSERT INTO games (id, slug, title, genre_id, platform_id, price, old_price, rating, reviews_count, cover, popularity, release_date, description, platform_detail, developer, age_rating, language) VALUES (6, 'starfield', 'Starfield', 5, 2, 1199, 1500, 0.0, 0, 6, 80, '2026-09-06', 'Starfield — космічна рольова гра про дослідження галактики. Ви збираєте екіпаж, будуєте корабель і шукаєте артефакти невідомої цивілізації.', 'Xbox Series X|S', 'Bethesda', '16+', 'Українська');
INSERT INTO game_tags (game_id, tag) VALUES (6, 'sale');
INSERT INTO game_about (game_id, position, text) VALUES (6, 1, 'Starfield — космічна рольова гра про дослідження галактики. Ви збираєте екіпаж, будуєте корабель і шукаєте артефакти невідомої цивілізації.');
INSERT INTO game_about (game_id, position, text) VALUES (6, 2, 'Понад тисяча планет, власні аванпости та модульна зброя дають свободу в бою й дослідженні. Основна кампанія триває близько 40 годин.');
INSERT INTO game_features (game_id, position, text) VALUES (6, 1, '1000+ планет');
INSERT INTO game_features (game_id, position, text) VALUES (6, 2, 'Конструктор кораблів');
INSERT INTO game_features (game_id, position, text) VALUES (6, 3, 'Аванпости');
INSERT INTO game_features (game_id, position, text) VALUES (6, 4, 'Модифікація зброї');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (6, 'min', 1, 'Xbox Series S');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (6, 'min', 2, 'SSD 125 ГБ');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (6, 'min', 3, 'Підключення до мережі');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (6, 'rec', 1, 'Xbox Series X');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (6, 'rec', 2, 'SSD 125 ГБ');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (6, 'rec', 3, '4K-дисплей');

-- 7. Dark Souls III
INSERT INTO games (id, slug, title, genre_id, platform_id, price, old_price, rating, reviews_count, cover, popularity, release_date, description, platform_detail, developer, age_rating, language) VALUES (7, 'dark-souls-3', 'Dark Souls III', 1, 1, 799, NULL, 0.0, 0, 7, 85, '2026-05-12', 'Dark Souls III — похмурий екшн-RPG, фінальна частина трилогії. Світ Лотріка згасає, а герой збирає попіл володарів, щоб продовжити епоху вогню.', 'PC (Steam)', 'FromSoftware', '16+', 'Українська');
INSERT INTO game_tags (game_id, tag) VALUES (7, 'top');
INSERT INTO game_about (game_id, position, text) VALUES (7, 1, 'Dark Souls III — похмурий екшн-RPG, фінальна частина трилогії. Світ Лотріка згасає, а герой збирає попіл володарів, щоб продовжити епоху вогню.');
INSERT INTO game_about (game_id, position, text) VALUES (7, 2, 'Бойова система вимагає точних ударів, витривалості й вивчення супротивників. Кожна локація поєднана з іншими, утворюючи цілісний лабіринт.');
INSERT INTO game_features (game_id, position, text) VALUES (7, 1, 'Складна бойова система');
INSERT INTO game_features (game_id, position, text) VALUES (7, 2, 'Взаємопов’язані локації');
INSERT INTO game_features (game_id, position, text) VALUES (7, 3, 'PvP-арени');
INSERT INTO game_features (game_id, position, text) VALUES (7, 4, 'DLC-кампанії');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (7, 'min', 1, 'Windows 10 64-bit');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (7, 'min', 2, 'Core i5-2500K');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (7, 'min', 3, '8 ГБ RAM');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (7, 'min', 4, 'GTX 750 Ti');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (7, 'min', 5, '25 ГБ');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (7, 'rec', 1, 'Windows 11 64-bit');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (7, 'rec', 2, 'Core i7-4770');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (7, 'rec', 3, '16 ГБ RAM');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (7, 'rec', 4, 'GTX 1060');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (7, 'rec', 5, '25 ГБ SSD');

-- 8. Sekiro
INSERT INTO games (id, slug, title, genre_id, platform_id, price, old_price, rating, reviews_count, cover, popularity, release_date, description, platform_detail, developer, age_rating, language) VALUES (8, 'sekiro', 'Sekiro', 1, 3, 999, 1250, 0.0, 0, 8, 83, '2026-03-22', 'Sekiro: Shadows Die Twice — екшн про шинобі в Японії періоду Сенґоку. Герой шукає викраденого пана й мстить клану, що його зрадив.', 'PlayStation 5', 'FromSoftware', '18+', 'Українська');
INSERT INTO game_tags (game_id, tag) VALUES (8, 'sale');
INSERT INTO game_about (game_id, position, text) VALUES (8, 1, 'Sekiro: Shadows Die Twice — екшн про шинобі в Японії періоду Сенґоку. Герой шукає викраденого пана й мстить клану, що його зрадив.');
INSERT INTO game_about (game_id, position, text) VALUES (8, 2, 'Основа бою — парирування та постава супротивника. Протез із гаджетами дозволяє змінювати тактику під кожного боса.');
INSERT INTO game_features (game_id, position, text) VALUES (8, 1, 'Парирування й постава');
INSERT INTO game_features (game_id, position, text) VALUES (8, 2, 'Протез із гаджетами');
INSERT INTO game_features (game_id, position, text) VALUES (8, 3, 'Вертикальні локації');
INSERT INTO game_features (game_id, position, text) VALUES (8, 4, 'Сюжетні вибори');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (8, 'min', 1, 'PlayStation 5');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (8, 'min', 2, 'SSD 25 ГБ');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (8, 'min', 3, 'Контролер DualSense');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (8, 'rec', 1, 'PlayStation 5');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (8, 'rec', 2, 'SSD 25 ГБ');
INSERT INTO game_requirements (game_id, kind, position, text) VALUES (8, 'rec', 3, '4K-дисплей');

-- Промокоди (адмін створює в панелі)
INSERT INTO promos (code, percent, active) VALUES
  ('GV10', 10, 1),
  ('GV20', 20, 0);

-- Заходи (акції); активний захід дає автоматичну знижку
INSERT INTO events (title, percent, starts_on, ends_on, active) VALUES
  ('Зимовий розпродаж 2026', 15, '2026-12-01', '2026-12-31', 1),
  ('Чорна пʼятниця', 25, '2026-11-23', '2026-11-30', 1);

