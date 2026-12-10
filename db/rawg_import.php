<?php
/**
 * ПР18 — імпорт популярних ігор RAWG у MySQL.
 *     php db/rawg_import.php [кількість]
 */
declare(strict_types=1);

if (PHP_SAPI !== 'cli') {
    http_response_code(403);
    exit("Цей скрипт запускається лише з консолі: php db/rawg_import.php\n");
}

require __DIR__ . '/../api/lib/db.php';
require __DIR__ . '/../api/lib/rawg.php';

$wanted = isset($argv[1]) ? max(1, min(30, (int)$argv[1])) : 24;
echo "Імпорт до {$wanted} популярних ігор RAWG...\n";
try {
    $result = rawg_import_games($wanted);
} catch (Throwable $e) {
    fwrite(STDERR, "Помилка: {$e->getMessage()}\n");
    exit(1);
}
echo "Додано: {$result['inserted']}, усього ігор: {$result['total']}, "
    . "синхронізовано: {$result['synced']}, помилок: {$result['failed']}\n";
foreach ($result['errors'] as $error) {
    echo "  ! {$error}\n";
}
