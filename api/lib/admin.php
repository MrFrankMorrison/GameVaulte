<?php
declare(strict_types=1);

require_once __DIR__ . '/account.php';

/* --------------------------- перегляд -------------------------------- */

function admin_users_list(): array
{
    $out = [];
    foreach (many('SELECT id, email, role, balance, friend_code, created_at FROM users ORDER BY role, email') as $u) {
        $out[] = [
            'email'     => $u['email'],
            'role'      => $u['role'],
            'balance'   => money($u['balance']),
            'friendCode' => $u['friend_code'],
            'library'   => array_map(fn($g) => $g['id'], user_library((int)$u['id'])),
            'createdAt' => $u['created_at'],
        ];
    }
    return $out;
}

function admin_orders_list(): array
{
    $out = [];
    foreach (many(
        'SELECT o.id, o.number, o.total, o.status, o.created_at, u.email
           FROM orders o
           JOIN users u ON u.id = o.user_id
          ORDER BY o.id DESC'
    ) as $o) {
        $out[] = [
            'id'        => $o['number'],
            'email'     => $o['email'],
            'items'     => order_items((int)$o['id']),
            'total'     => money($o['total']),
            'createdAt' => $o['created_at'],
            'status'    => $o['status'],
        ];
    }
    return $out;
}

/* --------------------------- користувачі ------------------------------ */

function admin_user_create(): void
{
    require_method('POST');
    require_admin();
    $email = strtolower(str_field('email'));
    $password = (string)field('password', '');
    $balance = max(0, num_field('balance', 0));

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
        [$email, password_hash($password, PASSWORD_DEFAULT), 'user', money($balance), $code, default_display_name($code)]
    );
    json_out(['ok' => true, 'users' => admin_users_list()]);
}

function admin_set_balance(): void
{
    require_method('POST');
    require_admin();
    $email = strtolower(str_field('email'));
    $balance = max(0, num_field('balance', 0));

    $u = one('SELECT id, balance FROM users WHERE email = ?', [$email]);
    if ($u === null) {
        throw new ApiError('Користувача не знайдено', 404);
    }
    $old = money($u['balance']);
    $new = money($balance);
    q('UPDATE users SET balance = ? WHERE id = ?', [$new, (int)$u['id']]);
    if (abs($new - $old) >= 0.01) {
        $delta = $new - $old;
        notify_user(
            (int)$u['id'],
            'balance',
            $delta > 0 ? 'Баланс гаманця поповнено' : 'Баланс гаманця змінено',
            $delta > 0 ? 'Поповнення: +' . number_format(abs($delta), 2, ',', ' ') . ' ₴.'
                : 'Баланс зменшено на ' . number_format(abs($delta), 2, ',', ' ') . ' ₴.',
            'account/library.html'
        );
    }
    json_out(['ok' => true, 'users' => admin_users_list()]);
}

function admin_library_add(): void
{
    require_method('POST');
    require_admin();
    $email = strtolower(str_field('email'));
    $slug = str_field('game');

    $u = one('SELECT id FROM users WHERE email = ?', [$email]);
    $g = one('SELECT id FROM games WHERE slug = ?', [$slug]);
    if ($u === null || $g === null) {
        throw new ApiError('Користувача або гру не знайдено', 404);
    }
    q('INSERT IGNORE INTO library (user_id, game_id) VALUES (?, ?)', [(int)$u['id'], (int)$g['id']]);
    $gameTitle = (string)(scalar('SELECT title FROM games WHERE id = ?', [(int)$g['id']]) ?: $slug);
    notify_user((int)$u['id'], 'library', 'Гру додано в бібліотеку',
        'Адміністратор додав «' . $gameTitle . '» до вашої бібліотеки.', 'account/library.html');
    json_out(['ok' => true, 'users' => admin_users_list()]);
}

function admin_library_clear(): void
{
    require_method('POST');
    require_admin();
    $email = strtolower(str_field('email'));
    $u = one('SELECT id FROM users WHERE email = ?', [$email]);
    if ($u === null) {
        throw new ApiError('Користувача не знайдено', 404);
    }
    q('DELETE FROM library WHERE user_id = ?', [(int)$u['id']]);
    notify_user((int)$u['id'], 'library', 'Бібліотеку очищено',
        'Адміністратор очистив список ігор у вашій бібліотеці.', 'account/library.html');
    json_out(['ok' => true, 'users' => admin_users_list()]);
}

/* --------------------------- промокоди -------------------------------- */

function admin_promo_save(): void
{
    require_method('POST');
    require_admin();
    $code = strtoupper(str_field('code'));
    $percent = int_field('percent', 0);

    if (!preg_match('/^[A-Z0-9-]{2,32}$/', $code)) {
        throw new ApiError('Код має містити 2–32 символи (A–Z, 0–9, дефіс)');
    }
    if ($percent < 1 || $percent > 90) {
        throw new ApiError('Знижка має бути від 1 до 90 %');
    }
    q(
        'INSERT INTO promos (code, percent, active) VALUES (?, ?, 1)
         ON DUPLICATE KEY UPDATE percent = VALUES(percent)',
        [$code, $percent]
    );
    json_out(['ok' => true, 'promos' => promos_list()]);
}

function admin_promo_toggle(): void
{
    require_method('POST');
    require_admin();
    $code = strtoupper(str_field('code'));
    q('UPDATE promos SET active = 1 - active WHERE code = ?', [$code]);
    json_out(['ok' => true, 'promos' => promos_list()]);
}

function admin_promo_delete(): void
{
    require_method('POST');
    require_admin();
    q('DELETE FROM promos WHERE code = ?', [strtoupper(str_field('code'))]);
    json_out(['ok' => true, 'promos' => promos_list()]);
}

/* ----------------------------- заходи --------------------------------- */

function admin_event_save(): void
{
    require_method('POST');
    require_admin();
    $title = str_field('title');
    $percent = int_field('percent', 0);
    $start = str_field('start');
    $end = str_field('end');

    if ($title === '' || mb_strlen($title) > 120) {
        throw new ApiError('Вкажіть назву заходу (до 120 символів)');
    }
    if ($percent < 1 || $percent > 90) {
        throw new ApiError('Знижка має бути від 1 до 90 %');
    }
    $start = $start !== '' ? substr($start, 0, 10) : null;
    $end = $end !== '' ? substr($end, 0, 10) : null;
    if ($start !== null && $end !== null && $start > $end) {
        throw new ApiError('Дата початку пізніша за дату завершення');
    }
    q(
        'INSERT INTO events (title, percent, starts_on, ends_on, active) VALUES (?, ?, ?, ?, 1)',
        [$title, $percent, $start, $end]
    );
    json_out(['ok' => true, 'events' => events_list()]);
}

function admin_event_toggle(): void
{
    require_method('POST');
    require_admin();
    q('UPDATE events SET active = 1 - active WHERE id = ?', [int_field('id')]);
    json_out(['ok' => true, 'events' => events_list()]);
}

function admin_event_delete(): void
{
    require_method('POST');
    require_admin();
    q('DELETE FROM events WHERE id = ?', [int_field('id')]);
    json_out(['ok' => true, 'events' => events_list()]);
}

/* --------------------------- замовлення ------------------------------- */

function admin_order_create(): void
{
    require_method('POST');
    require_admin();
    $email = strtolower(str_field('email'));
    $slug = str_field('game');
    $n = max(1, min(10, int_field('qty', 1)));

    $u = one('SELECT id FROM users WHERE email = ?', [$email]);
    $g = one('SELECT id, title, price FROM games WHERE slug = ?', [$slug]);
    if ($u === null || $g === null) {
        throw new ApiError('Користувача або гру не знайдено', 404);
    }
    $total = money((float)$g['price'] * $n);
    $number = '';
    for ($try = 0; $try < 5; $try++) {
        $candidate = 'GV-' . random_int(100000, 999999);
        if (one('SELECT id FROM orders WHERE number = ?', [$candidate]) === null) {
            $number = $candidate;
            break;
        }
    }
    q('INSERT INTO orders (number, user_id, total, status) VALUES (?, ?, ?, ?)', [$number, (int)$u['id'], $total, 'paid']);
    $orderId = (int)db()->lastInsertId();
    q('INSERT INTO order_items (order_id, game_id, qty, price) VALUES (?, ?, ?, ?)', [$orderId, (int)$g['id'], $n, money($g['price'])]);
    q('INSERT IGNORE INTO library (user_id, game_id) VALUES (?, ?)', [(int)$u['id'], (int)$g['id']]);
    notify_user((int)$u['id'], 'order', 'Створено замовлення ' . $number,
        'Адміністратор створив замовлення на «' . $g['title'] . '» (кількість: ' . $n . ').',
        'account/orders.html');
    json_out(['ok' => true, 'number' => $number, 'orders' => admin_orders_list(), 'users' => admin_users_list()]);
}

function admin_order_status(): void
{
    require_method('POST');
    require_admin();
    $number = str_field('id');
    $status = str_field('status');
    if (!in_array($status, ['paid', 'refunded'], true)) {
        throw new ApiError('Невідомий статус замовлення');
    }
    $o = one('SELECT id, user_id, total, status FROM orders WHERE number = ?', [$number]);
    if ($o === null) {
        throw new ApiError('Замовлення не знайдено', 404);
    }
    if ($o['status'] === $status) {
        json_out(['ok' => true, 'orders' => admin_orders_list()]);
    }

    $pdo = db();
    $pdo->beginTransaction();
    try {
        // Повернення коштів повертає суму замовлення на баланс гаманця.
        $delta = $status === 'refunded' ? money($o['total']) : money(-$o['total']);
        if ($status === 'paid' && money(scalar('SELECT balance FROM users WHERE id = ?', [(int)$o['user_id']])) < (float)$o['total']) {
            throw new ApiError('Недостатньо коштів для повторної оплати', 409);
        }
        q('UPDATE users SET balance = balance + ? WHERE id = ?', [$delta, (int)$o['user_id']]);
        q('UPDATE orders SET status = ? WHERE id = ?', [$status, (int)$o['id']]);
        if ($status === 'refunded') {
            q(
                'DELETE l FROM library l
                   JOIN order_items oi ON oi.game_id = l.game_id
                   JOIN orders o ON o.id = oi.order_id
                  WHERE o.id = ? AND l.user_id = ?',
                [(int)$o['id'], (int)$o['user_id']]
            );
        }
        $pdo->commit();
    } catch (Throwable $e) {
        if ($pdo->inTransaction()) {
            $pdo->rollBack();
        }
        throw $e;
    }
    notify_user(
        (int)$o['user_id'],
        'order',
        $status === 'refunded' ? 'Кошти за замовлення ' . $number . ' повернено' : 'Замовлення ' . $number . ' оплачено',
        $status === 'refunded'
            ? 'На баланс повернено ' . number_format((float)$o['total'], 2, ',', ' ') . ' ₴, ігри вилучено з бібліотеки.'
            : 'Замовлення позначено як оплачене.',
        $status === 'refunded' ? 'account/library.html' : 'account/orders.html'
    );

    json_out(['ok' => true, 'orders' => admin_orders_list(), 'users' => admin_users_list()]);
}

/* ----------------------------- RAWG API -------------------------------- */

function admin_rawg_sync(): void
{
    require_method('POST');
    require_admin();
    try {
        $result = rawg_sync_all();
    } catch (ApiError $e) {
        throw $e;
    } catch (Throwable $e) {
        throw new ApiError('Синхронізація RAWG не вдалася: ' . $e->getMessage(), 502);
    }
    json_out([
        'ok' => true,
        'synced' => $result['synced'],
        'failed' => $result['failed'],
        'errors' => $result['errors'],
        'rawg' => rawg_status(),
    ]);
}

function admin_rawg_import(): void
{
    require_method('POST');
    require_admin();
    try {
        $result = rawg_import_games(24);
    } catch (ApiError $e) {
        throw $e;
    } catch (Throwable $e) {
        throw new ApiError('Імпорт RAWG не вдався: ' . $e->getMessage(), 502);
    }
    json_out([
        'ok' => true,
        'inserted' => $result['inserted'],
        'total' => $result['total'],
        'synced' => $result['synced'],
        'failed' => $result['failed'],
        'errors' => $result['errors'],
        'rawg' => rawg_status(),
    ]);
}
