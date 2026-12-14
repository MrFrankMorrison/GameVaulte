<?php
declare(strict_types=1);

/** Зменшена копія обкладинки RAWG для карток каталогу. */
function rawg_resize_url(?string $url, int $width = 640): ?string
{
    if (!$url) {
        return null;
    }
    $parts = parse_url($url);
    if (($parts['host'] ?? '') !== 'media.rawg.io') {
        return $url;
    }
    $path = $parts['path'] ?? '';
    if (strpos($path, '/media/') !== 0) {
        return $url;
    }
    return 'https://media.rawg.io/media/resize/' . $width . '/-' . substr($path, strlen('/media'));
}

/** Каталог із БД у форматі, який очікує клієнт. */
function catalog_games(): array
{
    $rows = many(
        'SELECT g.id, g.slug, g.title, ge.name AS genre, p.name AS platform,
                g.price, g.old_price, g.rating, g.reviews_count, g.cover,
                g.popularity, g.release_date, g.description, g.platform_detail,
                g.developer, g.age_rating, g.language,
                g.rawg_id, g.rawg_slug, g.rawg_url, g.metacritic,
                g.background_image, g.rawg_added, g.rawg_updated_at
           FROM games g
           JOIN genres ge   ON ge.id = g.genre_id
           JOIN platforms p ON p.id  = g.platform_id
          ORDER BY g.id'
    );

    $about = [];
    foreach (many('SELECT game_id, text FROM game_about ORDER BY game_id, position') as $r) {
        $about[(int)$r['game_id']][] = $r['text'];
    }
    $features = [];
    foreach (many('SELECT game_id, text FROM game_features ORDER BY game_id, position') as $r) {
        $features[(int)$r['game_id']][] = $r['text'];
    }
    $reqs = [];
    foreach (many('SELECT game_id, kind, text FROM game_requirements ORDER BY game_id, kind, position') as $r) {
        $reqs[(int)$r['game_id']][$r['kind']][] = $r['text'];
    }
    $tags = [];
    foreach (many('SELECT game_id, tag FROM game_tags ORDER BY game_id, tag') as $r) {
        $tags[(int)$r['game_id']][] = $r['tag'];
    }

    $screenshots = [];
    foreach (many('SELECT game_id, image_url FROM game_screenshots ORDER BY game_id, position') as $r) {
        $screenshots[(int)$r['game_id']][] = $r['image_url'];
    }

    $games = [];
    foreach ($rows as $g) {
        $id = (int)$g['id'];
        $release = '';
        if (!empty($g['release_date'])) {
            $ts = strtotime($g['release_date']);
            if ($ts !== false) {
                $release = date('d.m.Y', $ts);
            }
        }
        $games[] = [
            'id'         => $g['slug'],
            'title'      => $g['title'],
            'genre'      => $g['genre'],
            'platform'   => $g['platform'],
            'price'      => money($g['price']),
            'oldPrice'   => $g['old_price'] === null ? null : money($g['old_price']),
            'rating'     => (float)$g['rating'],
            'reviews'    => (int)$g['reviews_count'],
            'cover'      => (int)$g['cover'],
            'tags'       => $tags[$id] ?? [],
            'popularity' => (int)$g['popularity'],
            'date'       => $g['release_date'],
            'rawgId'     => $g['rawg_id'] === null ? null : (int)$g['rawg_id'],
            'rawgSlug'   => $g['rawg_slug'],
            'rawgUrl'    => $g['rawg_url'],
            'metacritic' => $g['metacritic'] === null ? null : (int)$g['metacritic'],
            'backgroundImage' => $g['background_image'],
            'coverImage' => rawg_resize_url($g['background_image'], 640),
            'rawgAdded'  => (int)$g['rawg_added'],
            'rawgUpdatedAt' => $g['rawg_updated_at'],
            'screenshots' => $screenshots[$id] ?? [],
            'description' => $g['description'] ?? '',
            'about'      => $about[$id] ?? [],
            'features'   => $features[$id] ?? [],
            'specs'      => [
                'platform'  => $g['platform_detail'],
                'language'  => $g['language'],
                'age'       => $g['age_rating'],
                'developer' => $g['developer'],
                'release'   => $release,
            ],
            'requirements' => [
                'min' => $reqs[$id]['min'] ?? [],
                'rec' => $reqs[$id]['rec'] ?? [],
            ],
        ];
    }
    return $games;
}

function catalog_payload(): array
{
    return [
        'games'     => catalog_games(),
        'genres'    => array_values(array_map(fn($r) => $r['name'], many('SELECT name FROM genres ORDER BY name'))),
        'platforms' => array_values(array_map(fn($r) => $r['name'], many('SELECT name FROM platforms ORDER BY name'))),
    ];
}
