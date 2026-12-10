<?php
/**
 * ПР18 — синхронізація каталогу з RAWG Video Games Database API.
 *
 * Запуск із консолі:
 *     php db/rawg_sync.php
 *
 * Скрипт оновлює лише інформаційні поля ігор (опис, рейтинг, дата виходу,
 * жанр, платформи, розробник, вимоги, теги). Ціни, обкладинки й теги акцій
 * залишаються даними магазину.
 */
declare(strict_types=1);

if (PHP_SAPI !== 'cli') {
    http_response_code(403);
    exit("Цей скрипт запускається лише з консолі: php db/rawg_sync.php\n");
}

require __DIR__ . '/../api/lib/db.php';
require __DIR__ . '/../api/lib/rawg.php';

echo "Синхронізація з RAWG API...\n";
try {
    $result = rawg_sync_all();
} catch (Throwable $e) {
    fwrite(STDERR, "Помилка: {$e->getMessage()}\n");
    exit(1);
}

echo "Оновлено: {$result['synced']}, помилок: {$result['failed']}\n";
foreach ($result['games'] as $game) {
    echo "  ✓ {$game['title']} — RAWG ID {$game['rawg_id']}, рейтинг {$game['rating']}, оцінок {$game['ratings_count']}\n";
}
foreach ($result['errors'] as $error) {
    echo "  ! {$error}\n";
}
