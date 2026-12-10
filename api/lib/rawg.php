<?php
declare(strict_types=1);

/**
 * ПР18 — інтеграція з RAWG Video Games Database API.
 *
 * Ключ API використовується лише на сервері (config.local.php або змінна
 * середовища RAWG_API_KEY). Клієнтські сторінки отримують уже збережені в
 * MySQL дані через bootstrap/catalog, тому ключ у браузер не потрапляє.
 */

function rawg_config(): array
{
    static $cfg = null;
    if ($cfg === null) {
        $cfg = require __DIR__ . '/../config.php';
        $local = __DIR__ . '/../config.local.php';
        if (is_file($local)) {
            $cfg = array_merge($cfg, require $local);
        }
    }
    return $cfg;
}

function rawg_key(): string
{
    $key = trim((string)(rawg_config()['rawg_key'] ?? ''));
    if ($key === '') {
        throw new ApiError('Ключ RAWG API не налаштований (api/config.local.php або RAWG_API_KEY)', 500);
    }
    return $key;
}

/** HTTP-запит до RAWG із таймаутом і зрозумілою помилкою. */
function rawg_request(string $path, array $query = []): array
{
    $cfg = rawg_config();
    $query['key'] = rawg_key();
    $url = rtrim((string)($cfg['rawg_base'] ?? 'https://api.rawg.io/api'), '/')
        . '/' . ltrim($path, '/') . '?' . http_build_query($query);

    $context = stream_context_create([
        'http' => [
            'method' => 'GET',
            'timeout' => 25,
            'ignore_errors' => true,
            'header' => "User-Agent: " . ($cfg['rawg_user_agent'] ?? 'GameVault/1.0') . "\r\n"
                . "Accept: application/json\r\n",
        ],
        'ssl' => [
            'verify_peer' => true,
            'verify_peer_name' => true,
        ],
    ]);

    $raw = @file_get_contents($url, false, $context);
    $status = 0;
    if (isset($http_response_header[0]) && preg_match('/\s(\d{3})\s/', $http_response_header[0], $m)) {
        $status = (int)$m[1];
    }
    if ($raw === false) {
        throw new ApiError('RAWG API недоступний. Перевірте інтернет-з’єднання.', 502);
    }
    $data = json_decode($raw, true);
    if (!is_array($data)) {
        throw new ApiError('RAWG API повернув некоректну відповідь.', 502);
    }
    if ($status === 401 || $status === 403) {
        throw new ApiError('RAWG API відхилив ключ доступу.', 502);
    }
    if ($status === 429) {
        throw new ApiError('Перевищено ліміт запитів RAWG API. Спробуйте пізніше.', 502);
    }
    if ($status >= 400) {
        throw new ApiError('RAWG API: ' . ($data['detail'] ?? ('HTTP ' . $status)), 502);
    }
    return $data;
}

function rawg_norm(string $text): string
{
    $text = mb_strtolower(trim($text));
    $text = preg_replace('/[^\p{L}\p{N}]+/u', ' ', $text) ?? $text;
    return trim(preg_replace('/\s+/u', ' ', $text) ?? $text);
}

/** Відомі відповідники slug у каталозі та RAWG (для першої синхронізації). */
function rawg_initial_slug(array $game): string
{
    if (!empty($game['rawg_slug'])) {
        return (string)$game['rawg_slug'];
    }
    $map = [
        'elden-ring'      => 'elden-ring',
        'hades-2'         => 'hades-ii',
        'frostpunk-2'     => 'frostpunk-2',
        'cyberpunk-2077'  => 'cyberpunk-2077',
        'baldurs-gate-3'  => 'baldurs-gate-3',
        'starfield'       => 'starfield',
        'dark-souls-3'    => 'dark-souls-iii',
        'sekiro'          => 'shadows-die-twice',
    ];
    return $map[(string)$game['slug']] ?? (string)$game['slug'];
}

/** Деталі гри RAWG: за ID, відомим slug або пошуком за назвою. */
function rawg_game_details(array $game): array
{
    if (!empty($game['rawg_id'])) {
        try {
            return rawg_request('/games/' . (int)$game['rawg_id']);
        } catch (ApiError $e) {
            // Якщо ID застарів — пробуємо slug/пошук нижче.
        }
    }

    $slug = rawg_initial_slug($game);
    try {
        return rawg_request('/games/' . rawurlencode($slug));
    } catch (ApiError $e) {
        // Переходимо до пошуку за назвою.
    }

    $search = rawg_request('/games', [
        'search' => (string)$game['title'],
        'page_size' => 8,
        'search_precise' => 'true',
    ]);
    $wanted = rawg_norm((string)$game['title']);
    $fallback = null;
    foreach ($search['results'] ?? [] as $item) {
        if (rawg_norm((string)($item['name'] ?? '')) === $wanted) {
            return rawg_request('/games/' . (int)$item['id']);
        }
        if ($fallback === null && !empty($item['id'])) {
            $fallback = $item;
        }
    }
    if ($fallback !== null) {
        return rawg_request('/games/' . (int)$fallback['id']);
    }
    throw new ApiError('Гру «' . $game['title'] . '» не знайдено в RAWG.', 404);
}

/* ------------------------- мапінг довідників --------------------------- */

function rawg_genre_name(array $genres): string
{
    $map = [
        'Action' => 'Екшн',
        'RPG' => 'RPG',
        'Strategy' => 'Стратегія',
        'Shooter' => 'Шутер',
        'Adventure' => 'Пригоди',
        'Indie' => 'Інді',
        'Simulation' => 'Симулятор',
        'Platformer' => 'Платформер',
        'Puzzle' => 'Головоломка',
        'Arcade' => 'Аркада',
        'Racing' => 'Перегони',
        'Sports' => 'Спорт',
        'Fighting' => 'Файтинг',
        'Casual' => 'Казуальна',
        'Family' => 'Сімейна',
        'Board Games' => 'Настільні',
        'Card' => 'Картярська',
        'Educational' => 'Освітня',
        'Massively Multiplayer' => 'MMO',
    ];
    $name = (string)($genres[0]['name'] ?? 'Action');
    return $map[$name] ?? $name;
}

function rawg_ensure_genre(string $name): int
{
    $row = one('SELECT id FROM genres WHERE name = ?', [$name]);
    if ($row !== null) {
        return (int)$row['id'];
    }
    q('INSERT INTO genres (name) VALUES (?)', [$name]);
    return (int)db()->lastInsertId();
}

function rawg_platform_category(array $platforms): string
{
    $names = [];
    foreach ($platforms as $p) {
        $names[] = mb_strtolower((string)($p['platform']['name'] ?? ''));
    }
    $joined = implode(' | ', $names);
    if (str_contains($joined, 'pc')) {
        return 'PC';
    }
    if (str_contains($joined, 'playstation')) {
        return 'PlayStation';
    }
    if (str_contains($joined, 'xbox')) {
        return 'Xbox';
    }
    return 'PC';
}

function rawg_ensure_platform(string $name): int
{
    $row = one('SELECT id FROM platforms WHERE name = ?', [$name]);
    if ($row !== null) {
        return (int)$row['id'];
    }
    q('INSERT INTO platforms (name) VALUES (?)', [$name]);
    return (int)db()->lastInsertId();
}

function rawg_platform_detail(array $platforms): string
{
    $names = [];
    foreach ($platforms as $p) {
        $name = trim((string)($p['platform']['name'] ?? ''));
        if ($name !== '' && !in_array($name, $names, true)) {
            $names[] = $name;
        }
    }
    return mb_substr(implode(', ', array_slice($names, 0, 6)), 0, 190);
}

function rawg_developers(array $item): ?string
{
    $names = [];
    foreach ($item['developers'] ?? [] as $dev) {
        $name = trim((string)($dev['name'] ?? ''));
        if ($name !== '') {
            $names[] = $name;
        }
    }
    return $names ? mb_substr(implode(', ', $names), 0, 120) : null;
}

function rawg_age_rating(array $item): ?string
{
    $name = (string)($item['esrb_rating']['name'] ?? '');
    $map = [
        'Adults Only' => '18+',
        'Mature' => '18+',
        'Teen' => '12+',
        'Everyone 10+' => '10+',
        'Everyone' => '6+',
        'Rating Pending' => '—',
    ];
    return $name !== '' ? ($map[$name] ?? $name) : null;
}

function rawg_feature_name(string $name): string
{
    $map = [
        'Singleplayer' => 'Одиночна гра',
        'Multiplayer' => 'Мультиплеєр',
        'Co-op' => 'Кооператив',
        'cooperative' => 'Кооператив',
        'Online Co-Op' => 'Онлайн-кооператив',
        'Online multiplayer' => 'Онлайн-мультиплеєр',
        'Split Screen' => 'Розділений екран',
        'Action RPG' => 'Екшн-RPG',
        'Early Access' => 'Ранній доступ',
        'Post-apocalyptic' => 'Постапокаліпсис',
        'Steam Workshop' => 'Майстерня Steam',
        'Open World' => 'Відкритий світ',
        'Story Rich' => 'Сюжетна гра',
        'Atmospheric' => 'Атмосферна гра',
        'Great Soundtrack' => 'Видатний саундтрек',
        'Fantasy' => 'Фентезі',
        'Dark Fantasy' => 'Темне фентезі',
        'Sci-fi' => 'Наукова фантастика',
        'RPG' => 'Рольова система',
        'Action' => 'Екшн',
        'Difficult' => 'Висока складність',
        'Souls-like' => 'Souls-like',
        'Roguelike' => 'Roguelike',
        'Roguelite' => 'Roguelite',
        'Horror' => 'Хорор',
        'Survival' => 'Виживання',
        'Violent' => 'Насильство',
        'Female Protagonist' => 'Жіночий персонаж',
        'Exploration' => 'Дослідження',
        'Character Customization' => 'Налаштування персонажа',
        'Multiple Endings' => 'Кілька фіналів',
        'Choices Matter' => 'Вибір впливає на сюжет',
        'Turn-Based Combat' => 'Покроковий бій',
        'Real-Time Strategy' => 'Стратегія в реальному часі',
        'City Builder' => 'Містобудування',
        'Space' => 'Космос',
        'Cyberpunk' => 'Кіберпанк',
        'Third Person' => 'Вид від третьої особи',
        'First-Person' => 'Вид від першої особи',
    ];
    return $map[$name] ?? $name;
}

function rawg_features(array $item): array
{
    $skip = [
        'steam achievements', 'steam cloud', 'full controller support',
        'partial controller support', 'steam-trading-cards',
        'steam trading cards', 'remote play on tv', 'remote play together',
    ];
    $out = [];
    foreach ($item['tags'] ?? [] as $tag) {
        $name = trim((string)($tag['name'] ?? ''));
        if ($name === '' || in_array(mb_strtolower($name), $skip, true)) {
            continue;
        }
        $name = rawg_feature_name($name);
        if (!in_array($name, $out, true)) {
            $out[] = mb_substr($name, 0, 190);
        }
        if (count($out) >= 8) {
            break;
        }
    }
    return $out;
}

function rawg_requirements(array $platforms, string $kind): array
{
    foreach ($platforms as $p) {
        $name = mb_strtolower((string)($p['platform']['name'] ?? ''));
        if ($name !== 'pc') {
            continue;
        }
        $text = (string)($p['requirements'][$kind] ?? '');
        if ($text === '') {
            return [];
        }
        $lines = preg_split('/\r?\n/u', $text) ?: [];
        $out = [];
        foreach ($lines as $line) {
            $line = trim(preg_replace('/^[•\-–]\s*/u', '', trim($line)) ?? '');
            if ($line === '' || preg_match('/^(minimum|recommended):?$/i', $line)) {
                continue;
            }
            $out[] = mb_substr($line, 0, 190);
            if (count($out) >= 8) {
                break;
            }
        }
        return $out;
    }
    return [];
}

function rawg_about(array $item): array
{
    $text = trim((string)($item['description_raw'] ?? ''));
    if ($text === '') {
        return [];
    }
    $parts = preg_split('/\n\s*\n/u', $text) ?: [$text];
    $out = [];
    foreach ($parts as $part) {
        $part = trim(preg_replace('/\s+/u', ' ', $part) ?? '');
        if ($part === '') {
            continue;
        }
        $out[] = mb_substr($part, 0, 6000);
        if (count($out) >= 6) {
            break;
        }
    }
    return $out;
}

/* ---------------------------- синхронізація ---------------------------- */

function rawg_tags_for(array $game, array $item): array
{
    $tags = [];
    $released = (string)($item['released'] ?? '');
    if ($released !== '') {
        $ts = strtotime($released);
        if ($ts !== false && $ts >= strtotime('-60 months')) {
            $tags[] = 'new';
        }
    }
    $price = (float)$game['price'];
    $old = $game['old_price'] === null ? null : (float)$game['old_price'];
    if ($old !== null && $old > $price) {
        $tags[] = 'sale';
    }
    $rating = (float)($item['rating'] ?? 0);
    $count = (int)($item['ratings_count'] ?? 0);
    $meta = (int)($item['metacritic'] ?? 0);
    if ($rating >= 4.3 && $count >= 100) {
        $tags[] = 'hit';
    }
    if ($meta >= 85 || $rating >= 4.4) {
        $tags[] = 'top';
    }
    return array_values(array_unique($tags));
}

function rawg_sync_game(array $game): array
{
    $item = rawg_game_details($game);
    if (empty($item['id']) || empty($item['slug'])) {
        throw new ApiError('RAWG не повернув ідентифікатор гри «' . $game['title'] . '».', 502);
    }

    $genre = rawg_genre_name($item['genres'] ?? []);
    $genreId = rawg_ensure_genre($genre);
    $platform = rawg_platform_category($item['platforms'] ?? []);
    $platformId = rawg_ensure_platform($platform);
    $rating = round((float)($item['rating'] ?? 0), 2);
    $ratingsCount = (int)($item['ratings_count'] ?? 0);
    $released = !empty($item['released']) ? (string)$item['released'] : null;
    $description = (string)($item['description_raw'] ?? '');
    $about = rawg_about($item);
    if (!$about && $description !== '') {
        $about[] = mb_substr($description, 0, 6000);
    }
    $features = rawg_features($item);
    $minReq = rawg_requirements($item['platforms'] ?? [], 'minimum');
    $recReq = rawg_requirements($item['platforms'] ?? [], 'recommended');

    $screenshots = [];
    try {
        $shots = rawg_request('/games/' . (int)$item['id'] . '/screenshots', ['page_size' => 6]);
        foreach ($shots['results'] ?? [] as $shot) {
            $url = trim((string)($shot['image'] ?? ''));
            if ($url !== '') {
                $screenshots[] = mb_substr($url, 0, 500);
            }
            if (count($screenshots) >= 6) {
                break;
            }
        }
    } catch (Throwable $e) {
        // Скриншоти не є критичними: картка гри має локальну обкладинку.
        error_log('[GameVault RAWG screenshots] ' . $e->getMessage());
    }

    $pdo = db();
    $pdo->beginTransaction();
    try {
        q(
            'UPDATE games SET
                genre_id = ?, platform_id = ?, rating = ?, reviews_count = ?,
                release_date = ?, description = ?, platform_detail = ?,
                developer = ?, age_rating = ?, language = NULL,
                rawg_id = ?, rawg_slug = ?, rawg_url = ?, metacritic = ?,
                background_image = ?, rawg_added = ?, rawg_updated_at = NOW()
              WHERE id = ?',
            [
                $genreId,
                $platformId,
                $rating,
                $ratingsCount,
                $released,
                $description !== '' ? $description : null,
                rawg_platform_detail($item['platforms'] ?? []),
                rawg_developers($item),
                rawg_age_rating($item),
                (int)$item['id'],
                (string)$item['slug'],
                'https://rawg.io/games/' . rawurlencode((string)$item['slug']),
                isset($item['metacritic']) ? (int)$item['metacritic'] : null,
                (string)($item['background_image'] ?? '') ?: null,
                (int)($item['added'] ?? 0),
                (int)$game['id'],
            ]
        );

        q('DELETE FROM game_about WHERE game_id = ?', [(int)$game['id']]);
        foreach ($about as $i => $text) {
            q('INSERT INTO game_about (game_id, position, text) VALUES (?, ?, ?)',
                [(int)$game['id'], $i + 1, $text]);
        }

        q('DELETE FROM game_features WHERE game_id = ?', [(int)$game['id']]);
        foreach ($features as $i => $text) {
            q('INSERT INTO game_features (game_id, position, text) VALUES (?, ?, ?)',
                [(int)$game['id'], $i + 1, $text]);
        }

        q('DELETE FROM game_requirements WHERE game_id = ?', [(int)$game['id']]);
        foreach ($minReq as $i => $text) {
            q("INSERT INTO game_requirements (game_id, kind, position, text) VALUES (?, 'min', ?, ?)",
                [(int)$game['id'], $i + 1, $text]);
        }
        foreach ($recReq as $i => $text) {
            q("INSERT INTO game_requirements (game_id, kind, position, text) VALUES (?, 'rec', ?, ?)",
                [(int)$game['id'], $i + 1, $text]);
        }

        q('DELETE FROM game_screenshots WHERE game_id = ?', [(int)$game['id']]);
        foreach ($screenshots as $i => $url) {
            q('INSERT INTO game_screenshots (game_id, position, image_url) VALUES (?, ?, ?)',
                [(int)$game['id'], $i + 1, $url]);
        }

        q('DELETE FROM game_tags WHERE game_id = ?', [(int)$game['id']]);
        foreach (rawg_tags_for($game, $item) as $tag) {
            q('INSERT IGNORE INTO game_tags (game_id, tag) VALUES (?, ?)', [(int)$game['id'], $tag]);
        }

        $pdo->commit();
    } catch (Throwable $e) {
        if ($pdo->inTransaction()) {
            $pdo->rollBack();
        }
        throw $e;
    }

    return [
        'id' => (int)$game['id'],
        'title' => (string)$item['name'],
        'rawg_id' => (int)$item['id'],
        'rating' => $rating,
        'ratings_count' => $ratingsCount,
        'released' => $released,
    ];
}

function rawg_sync_all(): array
{
    @set_time_limit(180);
    rawg_key(); // одразу повідомляємо, якщо ключ не налаштований
    $games = many('SELECT id, slug, title, price, old_price, rawg_id, rawg_slug FROM games ORDER BY id');
    $result = ['synced' => 0, 'failed' => 0, 'errors' => [], 'games' => []];

    foreach ($games as $game) {
        try {
            $result['games'][] = rawg_sync_game($game);
            $result['synced']++;
        } catch (Throwable $e) {
            $result['failed']++;
            $result['errors'][] = $game['title'] . ': ' . $e->getMessage();
        }
    }

    // Прибираємо жанри, які більше не використовуються після синхронізації.
    q('DELETE FROM genres WHERE id NOT IN (SELECT DISTINCT genre_id FROM games)');

    return $result;
}

function rawg_status(): array
{
    $row = one(
        'SELECT COUNT(*) AS total,
                COALESCE(SUM(rawg_id IS NOT NULL), 0) AS synced,
                MAX(rawg_updated_at) AS updated_at
           FROM games'
    ) ?: ['total' => 0, 'synced' => 0, 'updated_at' => null];
    return [
        'total' => (int)$row['total'],
        'synced' => (int)$row['synced'],
        'updatedAt' => $row['updated_at'],
    ];
}

/** Орієнтовна ціна магазину для гри RAWG (у гривнях). */
function rawg_store_price(array $item): float
{
    $slug = (string)($item['slug'] ?? '');
    $fixed = [
        'elden-ring' => 1299,
        'hades-2' => 649,
        'hades-ii' => 649,
        'frostpunk-2' => 899,
        'cyberpunk-2077' => 999,
        'baldurs-gate-3' => 1299,
        'starfield' => 1199,
        'dark-souls-3' => 799,
        'dark-souls-iii' => 799,
        'sekiro' => 999,
        'sekiro-shadows-die-twice' => 999,
        'grand-theft-auto-v' => 899,
        'the-witcher-3-wild-hunt' => 499,
        'portal-2' => 199,
        'counter-strike-global-offensive' => 0,
        'portal' => 199,
        'tomb-raider' => 299,
        'left-4-dead-2' => 199,
        'red-dead-redemption-2' => 1299,
        'the-elder-scrolls-v-skyrim' => 799,
        'half-life-2' => 199,
        'bioshock-infinite' => 399,
        'borderlands-2' => 299,
        'life-is-strange' => 249,
        'bioshock' => 299,
        'god-of-war-2018' => 999,
        'destiny-2' => 0,
        'fallout-4' => 599,
        'limbo' => 99,
        'payday-2' => 149,
        'doom-2016' => 499,
        'team-fortress-2' => 0,
        'terraria' => 199,
        'grand-theft-auto-iv' => 499,
        'dota-2' => 0,
    ];
    if (array_key_exists($slug, $fixed)) {
        return (float)$fixed[$slug];
    }

    $year = !empty($item['released']) ? (int)substr((string)$item['released'], 0, 4) : 0;
    $age = $year > 0 ? max(0, 2026 - $year) : 10;
    $meta = (int)($item['metacritic'] ?? 0);
    if ($age <= 3) {
        return $meta >= 85 ? 1499.0 : ($meta >= 75 ? 1199.0 : 999.0);
    }
    if ($age <= 6) {
        return $meta >= 85 ? 999.0 : ($meta >= 75 ? 799.0 : 699.0);
    }
    if ($age <= 10) return 599.0;
    if ($age <= 14) return 499.0;
    return 399.0;
}

/** Оновлює ціни каталогу; знижкові старі ціни перераховуються від поточної. */
function rawg_reprice_all(): int
{
    $updated = 0;
    foreach (many(
        'SELECT g.id, g.slug, g.release_date, g.metacritic, g.rating, g.old_price,
                EXISTS(SELECT 1 FROM game_tags t WHERE t.game_id = g.id AND t.tag = "sale") AS on_sale
           FROM games g'
    ) as $row) {
        $price = rawg_store_price([
            'slug' => $row['slug'],
            'released' => $row['release_date'],
            'metacritic' => $row['metacritic'],
        ]);
        $old = null;
        if ($price > 0 && (int)$row['on_sale'] === 1) {
            $old = round($price * 1.25 / 10) * 10;
        }
        q('UPDATE games SET price = ?, old_price = ? WHERE id = ?', [$price, $old, (int)$row['id']]);
        $updated++;
    }
    return $updated;
}

/**
 * Імпорт популярних ігор RAWG, яких ще немає в каталозі, з наступною
 * детальною синхронізацією. Ціни, обкладинки й теги акцій — дані магазину.
 */
function rawg_import_games(int $wanted = 24, int $pageSize = 40): array
{
    @set_time_limit(240);
    rawg_key();
    $existing = [];
    foreach (many('SELECT rawg_id, slug FROM games') as $row) {
        if ($row['rawg_id'] !== null) {
            $existing[(int)$row['rawg_id']] = true;
        }
        $existing['slug:' . $row['slug']] = true;
    }

    $list = rawg_request('/games', [
        'ordering' => '-added',
        'page_size' => max(20, min(40, $pageSize)),
    ]);
    $inserted = 0;
    foreach ($list['results'] ?? [] as $item) {
        if ($inserted >= $wanted) {
            break;
        }
        $rawgId = (int)($item['id'] ?? 0);
        $slug = trim((string)($item['slug'] ?? ''));
        $title = trim((string)($item['name'] ?? ''));
        if ($rawgId === 0 || $slug === '' || $title === '') {
            continue;
        }
        if (isset($existing[$rawgId]) || isset($existing['slug:' . $slug])) {
            continue;
        }
        $genre = rawg_genre_name($item['genres'] ?? []);
        $genreId = rawg_ensure_genre($genre);
        $platform = rawg_platform_category($item['platforms'] ?? []);
        $platformId = rawg_ensure_platform($platform);
        $price = rawg_store_price($item);
        $released = !empty($item['released']) ? (string)$item['released'] : null;

        q(
            'INSERT INTO games
                (slug, title, genre_id, platform_id, price, old_price, rating, reviews_count,
                 cover, popularity, release_date, description, platform_detail, developer,
                 age_rating, language, rawg_id, rawg_slug, rawg_url, metacritic,
                 background_image, rawg_added, rawg_updated_at)
             VALUES (?, ?, ?, ?, ?, NULL, ?, ?, ?, ?, ?, NULL, ?, NULL, NULL, NULL,
                     ?, ?, ?, ?, ?, ?, NOW())',
            [
                $slug,
                $title,
                $genreId,
                $platformId,
                $price,
                (float)($item['rating'] ?? 0),
                (int)($item['ratings_count'] ?? 0),
                (($inserted % 8) + 1),
                60,
                $released,
                rawg_platform_detail($item['platforms'] ?? []),
                $rawgId,
                $slug,
                'https://rawg.io/games/' . rawurlencode($slug),
                isset($item['metacritic']) ? (int)$item['metacritic'] : null,
                (string)($item['background_image'] ?? '') ?: null,
                (int)($item['added'] ?? 0),
            ]
        );
        $existing[$rawgId] = true;
        $existing['slug:' . $slug] = true;
        $inserted++;
    }

    $sync = rawg_sync_all();
    rawg_reprice_all();
    return [
        'inserted' => $inserted,
        'total' => (int)scalar('SELECT COUNT(*) FROM games'),
        'synced' => $sync['synced'],
        'failed' => $sync['failed'],
        'errors' => $sync['errors'],
    ];
}
