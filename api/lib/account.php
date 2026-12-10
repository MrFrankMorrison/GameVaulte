<?php
declare(strict_types=1);

require_once __DIR__ . '/catalog.php';

/* ----------------------------- довідники ----------------------------- */

function promos_list(): array
{
    $out = [];
    foreach (many('SELECT code, percent, active, created_at FROM promos ORDER BY code') as $p) {
        $out[] = [
            'code'      => $p['code'],
            'percent'   => (int)$p['percent'],
            'active'    => (bool)$p['active'],
            'createdAt' => $p['created_at'],
        ];
    }
    return $out;
}

function events_list(): array
{
    $out = [];
    foreach (many('SELECT id, title, percent, starts_on, ends_on, active, created_at FROM events ORDER BY id DESC') as $e) {
        $out[] = [
            'id'        => (string)$e['id'],
            'title'     => $e['title'],
            'percent'   => (int)$e['percent'],
            'start'     => $e['starts_on'] ?? '',
            'end'       => $e['ends_on'] ?? '',
            'active'    => (bool)$e['active'],
            'createdAt' => $e['created_at'],
        ];
    }
    return $out;
}

/** Активний захід, що триває сьогодні (найбільша знижка). */
function live_event_percent(): int
{
    $row = one(
        'SELECT MAX(percent) AS percent
           FROM events
          WHERE active = 1
            AND (starts_on IS NULL OR starts_on <= CURDATE())
            AND (ends_on   IS NULL OR ends_on   >= CURDATE())'
    );
    return (int)($row['percent'] ?? 0);
}

function active_promo_percent(string $code): int
{
    if ($code === '') {
        return 0;
    }
    $row = one('SELECT percent FROM promos WHERE code = ? AND active = 1', [strtoupper($code)]);
    return $row ? (int)$row['percent'] : 0;
}

/* --------------------------- подання даних --------------------------- */

function user_library(int $userId): array
{
    $out = [];
    foreach (many(
        'SELECT g.slug, g.title, l.activated_at, l.status, l.user_rating, l.note, l.updated_at
           FROM library l
           JOIN games g ON g.id = l.game_id
          WHERE l.user_id = ?
          ORDER BY l.activated_at DESC, g.title',
        [$userId]
    ) as $r) {
        $out[] = [
            'id'          => $r['slug'],
            'title'       => $r['title'],
            'activatedAt' => date('d.m.Y', strtotime($r['activated_at'])),
            'status'      => $r['status'] ?: 'new',
            'userRating'  => $r['user_rating'] === null ? null : (int)$r['user_rating'],
            'note'        => $r['note'] ?: '',
            'updatedAt'   => $r['updated_at'],
        ];
    }
    return $out;
}

function order_items(int $orderId): array
{
    $out = [];
    foreach (many(
        'SELECT g.slug, g.title, oi.qty, oi.price
           FROM order_items oi
           JOIN games g ON g.id = oi.game_id
          WHERE oi.order_id = ?
          ORDER BY oi.id',
        [$orderId]
    ) as $r) {
        $out[] = [
            'id'    => $r['slug'],
            'title' => $r['title'],
            'qty'   => (int)$r['qty'],
            'price' => (int)round((float)$r['price']),
        ];
    }
    return $out;
}

function orders_for_user(int $userId): array
{
    $out = [];
    foreach (many('SELECT id, number, total, status, created_at FROM orders WHERE user_id = ? ORDER BY id DESC', [$userId]) as $o) {
        $out[] = [
            'id'        => $o['number'],
            'email'     => '',
            'items'     => order_items((int)$o['id']),
            'total'     => money($o['total']),
            'createdAt' => $o['created_at'],
            'status'    => $o['status'],
        ];
    }
    return $out;
}

function user_state(int $userId): ?array
{
    $u = one('SELECT id, email, role, balance, friend_code, display_name, avatar, avatar_path, avatar_updated_at, profile_frame, profile_bio, created_at FROM users WHERE id = ?', [$userId]);
    if ($u === null) {
        return null;
    }
    $state = public_user($u);
    $state['library'] = user_library($userId);
    $state['orders']  = orders_for_user($userId);
    return $state;
}

/* ------------------------------ дії ---------------------------------- */

function auth_register(): void
{
    require_method('POST');
    $email = strtolower(str_field('email'));
    $password = (string)field('password', '');

    if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
        throw new ApiError('Некоректний e-mail');
    }
    if (strlen($password) < 6) {
        throw new ApiError('Пароль має містити щонайменше 6 символів');
    }
    if (one('SELECT id FROM users WHERE email = ?', [$email]) !== null) {
        throw new ApiError('Користувач з таким e-mail уже існує', 409);
    }

    $code = generate_friend_code();
    q(
        'INSERT INTO users (email, password_hash, role, balance, friend_code, display_name) VALUES (?, ?, ?, ?, ?, ?)',
        [$email, password_hash($password, PASSWORD_DEFAULT), 'user', 0, $code, default_display_name($code)]
    );
    $id = (int)db()->lastInsertId();
    issue_token($id);
    notify_user(
        $id,
        'welcome',
        'Вітаємо в GameVault',
        'Акаунт створено. Поповніть баланс гаманця в адміністратора та оберіть першу гру в каталозі.',
        'account/library.html'
    );
    json_out(['ok' => true, 'user' => user_state($id)]);
}

function auth_login(): void
{
    require_method('POST');
    $email = strtolower(str_field('email'));
    $password = (string)field('password', '');

    $u = one('SELECT id, password_hash FROM users WHERE email = ?', [$email]);
    if ($u === null || !password_verify($password, $u['password_hash'])) {
        throw new ApiError('Невірний e-mail або пароль', 401);
    }
    ensure_friend_code((int)$u['id']);
    issue_token((int)$u['id']);
    json_out(['ok' => true, 'user' => user_state((int)$u['id'])]);
}

function auth_logout(): void
{
    revoke_token();
    json_out(['ok' => true]);
}

function bootstrap(): void
{
    $user = current_user();
    $payload = [
        'catalog' => catalog_payload(),
        'promos'  => promos_list(),
        'events'  => events_list(),
        'user'    => $user ? user_state($user['id']) : null,
    ];
    if ($user !== null && $user['role'] === 'admin') {
        $payload['users']  = admin_users_list();
        $payload['orders'] = admin_orders_list();
        $payload['support'] = support_list(50);
        $payload['rawg']   = rawg_status();
    }
    if ($user !== null) {
        $notifications = notifications_state((int)$user['id']);
        $payload['notifications'] = $notifications['items'];
        $payload['notificationsUnread'] = $notifications['unread'];
    }
    json_out(['ok' => true, 'data' => $payload]);
}

function account_library_update(): void
{
    require_method('POST');
    $user = require_user();
    $slug = str_field('game');
    $status = str_field('status', 'new');
    $rating = int_field('rating', 0);
    $note = mb_substr(str_field('note'), 0, 500);

    if (!in_array($status, ['new', 'playing', 'completed'], true)) {
        throw new ApiError('Некоректний статус гри');
    }
    if ($rating < 0 || $rating > 5) {
        throw new ApiError('Оцінка має бути від 1 до 5');
    }
    $row = one(
        'SELECT l.game_id FROM library l JOIN games g ON g.id = l.game_id
          WHERE l.user_id = ? AND g.slug = ?',
        [(int)$user['id'], $slug]
    );
    if ($row === null) {
        throw new ApiError('Гри немає у вашій бібліотеці', 404);
    }
    q(
        'UPDATE library SET status = ?, user_rating = ?, note = ? WHERE user_id = ? AND game_id = ?',
        [$status, $rating > 0 ? $rating : null, $note !== '' ? $note : null, (int)$user['id'], (int)$row['game_id']]
    );
    json_out(['ok' => true, 'user' => user_state((int)$user['id'])]);
}

function account_purchase(): void
{    require_method('POST');
    $user = require_user();
    $items = field('items', []);
    if (!is_array($items) || !count($items)) {
        throw new ApiError('Кошик порожній');
    }

    // 1. Нормалізуємо позиції: slug → кількість.
    $qty = [];
    foreach ($items as $it) {
        $slug = isset($it['id']) ? (string)$it['id'] : '';
        $n = isset($it['qty']) ? (int)$it['qty'] : 1;
        if ($slug === '' || $n < 1) {
            continue;
        }
        $qty[$slug] = min(10, ($qty[$slug] ?? 0) + $n);
    }
    if (!$qty) {
        throw new ApiError('Некоректний вміст кошика');
    }

    // 2. Ціни беремо лише з БД — клієнт не може їх підмінити.
    $placeholders = implode(',', array_fill(0, count($qty), '?'));
    $rows = many(
        "SELECT id, slug, title, price FROM games WHERE slug IN ($placeholders)",
        array_keys($qty)
    );
    if (count($rows) !== count($qty)) {
        throw new ApiError('Деякі ігри відсутні в каталозі');
    }

    $owned = many(
        "SELECT g.slug FROM library l
           JOIN games g ON g.id = l.game_id
          WHERE l.user_id = ? AND g.slug IN ($placeholders)",
        array_merge([$user['id']], array_keys($qty))
    );
    if ($owned) {
        throw new ApiError('Деякі ігри вже є у вашій бібліотеці', 409);
    }

    $subtotal = 0.0;
    $games = [];
    foreach ($rows as $g) {
        $n = $qty[$g['slug']];
        $subtotal += (float)$g['price'] * $n;
        $games[] = ['id' => (int)$g['id'], 'price' => money($g['price']), 'qty' => $n];
    }
    $subtotal = money($subtotal);

    // 3. Знижка: краща з промокоду та активного заходу.
    $promoPercent = active_promo_percent(str_field('promo'));
    $eventPercent = live_event_percent();
    $percent = max($promoPercent, $eventPercent);
    $discount = money($subtotal * $percent / 100);
    $total = money($subtotal - $discount);

    $pdo = db();
    $pdo->beginTransaction();
    try {
        $balance = money(scalar('SELECT balance FROM users WHERE id = ? FOR UPDATE', [$user['id']]));
        if ($balance < $total) {
            throw new ApiError('Недостатньо коштів на балансі гаманця', 409);
        }

        $number = '';
        for ($try = 0; $try < 5; $try++) {
            $candidate = 'GV-' . random_int(100000, 999999);
            if (one('SELECT id FROM orders WHERE number = ?', [$candidate]) === null) {
                $number = $candidate;
                break;
            }
        }
        if ($number === '') {
            throw new ApiError('Не вдалося створити номер замовлення', 500);
        }

        q('UPDATE users SET balance = balance - ? WHERE id = ?', [$total, $user['id']]);
        q('INSERT INTO orders (number, user_id, total, status) VALUES (?, ?, ?, ?)', [$number, $user['id'], $total, 'paid']);
        $orderId = (int)$pdo->lastInsertId();
        foreach ($games as $g) {
            q('INSERT INTO order_items (order_id, game_id, qty, price) VALUES (?, ?, ?, ?)', [$orderId, $g['id'], $g['qty'], $g['price']]);
            q('INSERT IGNORE INTO library (user_id, game_id) VALUES (?, ?)', [$user['id'], $g['id']]);
        }

        $pdo->commit();
    } catch (Throwable $e) {
        if ($pdo->inTransaction()) {
            $pdo->rollBack();
        }
        throw $e;
    }

    $titles = implode(', ', array_map(static fn(array $r): string => (string)$r['title'], $rows));
    notify_user(
        (int)$user['id'],
        'order',
        'Замовлення ' . $number . ' оплачено',
        'Ігри: ' . $titles . '. Сума: ' . number_format($total, 2, ',', ' ') . ' ₴. Ігри доступні в бібліотеці.',
        'account/library.html'
    );

    json_out([
        'ok'       => true,
        'number'   => $number,
        'subtotal' => $subtotal,
        'discount' => $discount,
        'percent'  => $percent,
        'total'    => $total,
        'balance'  => money(scalar('SELECT balance FROM users WHERE id = ?', [$user['id']])),
        'user'     => user_state($user['id']),
    ]);
}
