<?php
/** ПР18 — перерахунок реалістичних цін каталогу. php db/reprice.php */
declare(strict_types=1);

if (PHP_SAPI !== 'cli') {
    http_response_code(403);
    exit("Лише з консолі: php db/reprice.php\n");
}

require __DIR__ . '/../api/lib/db.php';
require __DIR__ . '/../api/lib/rawg.php';

$count = rawg_reprice_all();
echo "Оновлено цін: {$count}\n";
