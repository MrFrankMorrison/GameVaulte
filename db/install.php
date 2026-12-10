<?php
/**
 * GameVault — встановлення бази даних (запуск із консолі):
 *     php db/install.php
 *
 * Скрипт створює базу gamevault, виконує db/schema.sql і db/seed.sql
 * та додає обліковий запис адміністратора. Покупці реєструються на сайті.
 */
declare(strict_types=1);

if (PHP_SAPI !== 'cli') {
    http_response_code(403);
    exit("Цей скрипт запускається лише з консолі: php db/install.php\n");
}

$cfg = require __DIR__ . '/../api/config.php';
if (is_file(__DIR__ . '/../api/config.local.php')) {
    $cfg = array_merge($cfg, require __DIR__ . '/../api/config.local.php');
}

// Підключення без вибору бази — базу створює schema.sql.
$dsn = preg_replace('/dbname=[^;]+;?/', '', $cfg['dsn']);
try {
    $pdo = new PDO($dsn, $cfg['user'], $cfg['pass'], [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_EMULATE_PREPARES => false,
    ]);
} catch (PDOException $e) {
    fwrite(STDERR, "Помилка підключення: {$e->getMessage()}\n");
    exit(1);
}

echo "1. Схема бази даних...\n";
$pdo->exec(file_get_contents(__DIR__ . '/schema.sql'));

echo "2. Початкові дані каталогу...\n";
$pdo->exec("USE gamevault");
$pdo->exec(file_get_contents(__DIR__ . '/seed.sql'));

echo "3. Обліковий запис адміністратора...\n";
do {
    $friendCode = (string)random_int(10000000, 99999999);
    $check = $pdo->prepare('SELECT id FROM users WHERE friend_code = ?');
    $check->execute([$friendCode]);
} while ($check->fetchColumn() !== false);
$stmt = $pdo->prepare('INSERT INTO users (email, password_hash, role, balance, friend_code, display_name) VALUES (?, ?, ?, ?, ?, ?)');
$stmt->execute([
    'admin@gamevault.ua',
    password_hash('admin123', PASSWORD_DEFAULT),
    'admin',
    0.00,
    $friendCode,
    'Адміністратор',
]);

$skipRawg = in_array('--skip-rawg', $argv ?? [], true) || getenv('GAMEVAULT_SKIP_RAWG') === '1';
if (!$skipRawg) {
    echo "4. Інформаційне наповнення з RAWG API...\n";
    require_once __DIR__ . '/../api/lib/db.php';
    require_once __DIR__ . '/../api/lib/rawg.php';
    try {
        $rawg = rawg_import_games(24);
        echo "   Додано нових ігор: {$rawg['inserted']}, усього: {$rawg['total']}, "
            . "синхронізовано: {$rawg['synced']}\n";
        foreach ($rawg['errors'] as $error) {
            echo "   ! {$error}\n";
        }
    } catch (Throwable $e) {
        fwrite(STDERR, "   RAWG пропущено: {$e->getMessage()}\n");
        echo "   Можна повторити окремо: php db/rawg_sync.php\n";
    }
} else {
    echo "4. RAWG пропущено (--skip-rawg).\n";
}

echo "Готово. Ігор: " . $pdo->query('SELECT COUNT(*) FROM games')->fetchColumn()
    . ", користувачів: " . $pdo->query('SELECT COUNT(*) FROM users')->fetchColumn()
    . ", замовлень: " . $pdo->query('SELECT COUNT(*) FROM orders')->fetchColumn() . "\n";
echo "Адміністратор: admin@gamevault.ua / admin123\n";
echo "Покупці реєструються самостійно на сторінці account/login.html.\n";
