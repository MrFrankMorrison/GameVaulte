<?php
declare(strict_types=1);

/** ПР18 — друзі за унікальним кодом та чат між друзями. */

function friend_public(array $row): array
{
    return [
        'id' => (int)$row['id'],
        'displayName' => $row['display_name'] ?: default_display_name((string)($row['friend_code'] ?? '')),
        'friendCode' => $row['friend_code'],
    ];
}

function display_name_for(int $userId): string
{
    $row = one('SELECT display_name, friend_code FROM users WHERE id = ?', [$userId]);
    if ($row === null) return 'Гравець';
    return $row['display_name'] ?: default_display_name((string)$row['friend_code']);
}

function friends_state(int $userId): array
{
    $me = one('SELECT id, email, display_name, friend_code FROM users WHERE id = ?', [$userId]);
    if ($me === null) {
        throw new ApiError('Користувача не знайдено', 404);
    }

    $friends = many(
        'SELECT u.id, u.display_name, u.friend_code, f.id AS friendship_id
           FROM friendships f
           JOIN users u ON u.id = IF(f.requester_id = ?, f.addressee_id, f.requester_id)
          WHERE f.status = "accepted"
            AND (f.requester_id = ? OR f.addressee_id = ?)
          ORDER BY u.display_name',
        [$userId, $userId, $userId]
    );

    $unread = [];
    foreach (many(
        'SELECT sender_id, COUNT(*) AS c FROM messages
          WHERE recipient_id = ? AND is_read = 0 GROUP BY sender_id',
        [$userId]
    ) as $row) {
        $unread[(int)$row['sender_id']] = (int)$row['c'];
    }

    $outFriends = [];
    foreach ($friends as $f) {
        $last = one(
            'SELECT body, created_at FROM messages
              WHERE (sender_id = ? AND recipient_id = ?) OR (sender_id = ? AND recipient_id = ?)
              ORDER BY id DESC LIMIT 1',
            [$userId, (int)$f['id'], (int)$f['id'], $userId]
        );
        $item = friend_public($f);
        $item['friendshipId'] = (int)$f['friendship_id'];
        $item['unread'] = $unread[(int)$f['id']] ?? 0;
        $item['lastMessage'] = $last ? $last['body'] : '';
        $item['lastAt'] = $last ? $last['created_at'] : null;
        $outFriends[] = $item;
    }

    $incoming = [];
    foreach (many(
        'SELECT f.id AS friendship_id, u.id, u.display_name, u.friend_code, f.created_at
           FROM friendships f JOIN users u ON u.id = f.requester_id
          WHERE f.addressee_id = ? AND f.status = "pending"
          ORDER BY f.id DESC',
        [$userId]
    ) as $row) {
        $item = friend_public($row);
        $item['friendshipId'] = (int)$row['friendship_id'];
        $item['createdAt'] = $row['created_at'];
        $incoming[] = $item;
    }

    $outgoing = [];
    foreach (many(
        'SELECT f.id AS friendship_id, u.id, u.display_name, u.friend_code, f.created_at
           FROM friendships f JOIN users u ON u.id = f.addressee_id
          WHERE f.requester_id = ? AND f.status = "pending"
          ORDER BY f.id DESC',
        [$userId]
    ) as $row) {
        $item = friend_public($row);
        $item['friendshipId'] = (int)$row['friendship_id'];
        $item['createdAt'] = $row['created_at'];
        $outgoing[] = $item;
    }

    return [
        'me' => [
            'displayName' => $me['display_name'] ?: default_display_name((string)$me['friend_code']),
            'friendCode' => $me['friend_code'],
        ],
        'friends' => $outFriends,
        'incoming' => $incoming,
        'outgoing' => $outgoing,
    ];
}

function api_friends(): void
{
    require_method('GET');
    $user = require_user();
    json_out(['ok' => true, 'data' => friends_state((int)$user['id'])]);
}

function friend_request(): void
{
    require_method('POST');
    $user = require_user();
    $code = str_field('code');
    if ($code === '') {
        throw new ApiError('Вкажіть код друга');
    }
    $target = one('SELECT id, email, friend_code FROM users WHERE friend_code = ?', [$code]);
    if ($target === null) {
        throw new ApiError('Користувача з таким кодом не знайдено', 404);
    }
    if ((int)$target['id'] === (int)$user['id']) {
        throw new ApiError('Не можна додати самого себе');
    }

    $existing = one(
        'SELECT id, status FROM friendships
          WHERE (requester_id = ? AND addressee_id = ?) OR (requester_id = ? AND addressee_id = ?)',
        [(int)$user['id'], (int)$target['id'], (int)$target['id'], (int)$user['id']]
    );
    if ($existing !== null) {
        if ($existing['status'] === 'accepted') {
            throw new ApiError('Цей користувач уже у ваших друзях', 409);
        }
        if ($existing['status'] === 'pending') {
            throw new ApiError('Запит уже надіслано', 409);
        }
        q('UPDATE friendships SET requester_id = ?, addressee_id = ?, status = "pending" WHERE id = ?',
            [(int)$user['id'], (int)$target['id'], (int)$existing['id']]);
    } else {
        q('INSERT INTO friendships (requester_id, addressee_id, status) VALUES (?, ?, "pending")',
            [(int)$user['id'], (int)$target['id']]);
    }

    notify_user(
        (int)$target['id'],
        'friend',
        'Новий запит у друзі',
        display_name_for((int)$user['id']) . ' хоче додати вас у друзі. Код: ' . ensure_friend_code((int)$user['id']) . '.',
        'account/friends.html'
    );
    json_out(['ok' => true, 'data' => friends_state((int)$user['id'])]);
}

function friend_respond(): void
{
    require_method('POST');
    $user = require_user();
    $id = int_field('id', 0);
    $action = str_field('action');
    if (!in_array($action, ['accept', 'decline'], true)) {
        throw new ApiError('Некоректна дія');
    }
    $row = one(
        'SELECT f.id, f.requester_id, u.email
           FROM friendships f JOIN users u ON u.id = f.requester_id
          WHERE f.id = ? AND f.addressee_id = ? AND f.status = "pending"',
        [$id, (int)$user['id']]
    );
    if ($row === null) {
        throw new ApiError('Запит не знайдено', 404);
    }
    q('UPDATE friendships SET status = ? WHERE id = ?', [$action === 'accept' ? 'accepted' : 'declined', $id]);
    notify_user(
        (int)$row['requester_id'],
        'friend',
        $action === 'accept' ? 'Запит у друзі прийнято' : 'Запит у друзі відхилено',
        display_name_for((int)$user['id']) . ($action === 'accept' ? ' додав вас у друзі.' : ' відхилив запит у друзі.'),
        'account/friends.html'
    );
    json_out(['ok' => true, 'data' => friends_state((int)$user['id'])]);
}

function friend_remove(): void
{
    require_method('POST');
    $user = require_user();
    $id = int_field('id', 0);
    $row = one(
        'SELECT id FROM friendships
          WHERE id = ? AND (requester_id = ? OR addressee_id = ?)',
        [$id, (int)$user['id'], (int)$user['id']]
    );
    if ($row === null) {
        throw new ApiError('Друга не знайдено', 404);
    }
    q('DELETE FROM friendships WHERE id = ?', [$id]);
    json_out(['ok' => true, 'data' => friends_state((int)$user['id'])]);
}

function friend_by_code(int $userId, string $code): ?array
{
    return one(
        'SELECT u.id, u.display_name, u.friend_code
           FROM users u
          WHERE u.friend_code = ?
            AND EXISTS (
              SELECT 1 FROM friendships f
               WHERE f.status = "accepted"
                 AND ((f.requester_id = ? AND f.addressee_id = u.id)
                   OR (f.addressee_id = ? AND f.requester_id = u.id))
            )',
        [$code, $userId, $userId]
    );
}

function messages_list(): void
{
    require_method('POST');
    $user = require_user();
    $code = str_field('with');
    $friend = friend_by_code((int)$user['id'], $code);
    if ($friend === null) {
        throw new ApiError('Діалог доступний лише з другом', 403);
    }
    q('UPDATE messages SET is_read = 1 WHERE sender_id = ? AND recipient_id = ? AND is_read = 0',
        [(int)$friend['id'], (int)$user['id']]);

    $rows = many(
        'SELECT id, sender_id, body, is_read, created_at FROM messages
          WHERE (sender_id = ? AND recipient_id = ?) OR (sender_id = ? AND recipient_id = ?)
          ORDER BY id DESC LIMIT 60',
        [(int)$user['id'], (int)$friend['id'], (int)$friend['id'], (int)$user['id']]
    );
    $messages = [];
    foreach (array_reverse($rows) as $row) {
        $messages[] = [
            'id' => (int)$row['id'],
            'mine' => (int)$row['sender_id'] === (int)$user['id'],
            'body' => $row['body'],
            'read' => (bool)$row['is_read'],
            'createdAt' => $row['created_at'],
        ];
    }
    json_out(['ok' => true, 'data' => [
        'friend' => friend_public($friend),
        'messages' => $messages,
        'state' => friends_state((int)$user['id']),
    ]]);
}

function messages_send(): void
{
    require_method('POST');
    $user = require_user();
    $code = str_field('to');
    $body = trim((string)field('body', ''));
    if ($body === '' || mb_strlen($body) > 1000) {
        throw new ApiError('Повідомлення має містити від 1 до 1000 символів');
    }
    $friend = friend_by_code((int)$user['id'], $code);
    if ($friend === null) {
        throw new ApiError('Писати можна лише друзям', 403);
    }
    q('INSERT INTO messages (sender_id, recipient_id, body) VALUES (?, ?, ?)',
        [(int)$user['id'], (int)$friend['id'], $body]);
    notify_user(
        (int)$friend['id'],
        'message',
        'Нове повідомлення від ' . display_name_for((int)$user['id']),
        mb_substr($body, 0, 180),
        'account/friends.html?chat=' . rawurlencode(ensure_friend_code((int)$user['id']))
    );
    json_out(['ok' => true, 'data' => friends_state((int)$user['id'])]);
}
