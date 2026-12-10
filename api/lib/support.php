<?php
declare(strict_types=1);

/** ПР18 — звернення до адміністратора через чат-бота підтримки. */

function support_ticket_public(array $row): array
{
    return [
        'id' => (int)$row['id'],
        'email' => $row['email'],
        'subject' => $row['subject'],
        'message' => $row['message'],
        'status' => $row['status'],
        'reply' => $row['reply'],
        'repliedAt' => $row['replied_at'],
        'createdAt' => $row['created_at'],
    ];
}

function support_create(): void
{
    require_method('POST');
    $user = require_user();
    $subject = mb_substr(str_field('subject'), 0, 160);
    $message = mb_substr(trim((string)field('message', '')), 0, 2000);
    if ($subject === '') {
        throw new ApiError('Вкажіть тему звернення');
    }
    if ($message === '') {
        throw new ApiError('Напишіть повідомлення');
    }
    q(
        'INSERT INTO support_tickets (user_id, email, subject, message) VALUES (?, ?, ?, ?)',
        [(int)$user['id'], $user['email'], $subject, $message]
    );
    $id = (int)db()->lastInsertId();

    foreach (many('SELECT id FROM users WHERE role = "admin"') as $admin) {
        notify_user(
            (int)$admin['id'],
            'support',
            'Нове звернення: ' . $subject,
            $user['email'] . ': ' . mb_substr($message, 0, 180),
            'admin/#support'
        );
    }

    json_out(['ok' => true, 'data' => [
        'id' => $id,
        'subject' => $subject,
        'message' => $message,
        'status' => 'new',
    ]]);
}

function support_my(): void
{
    require_method('GET');
    $user = require_user();
    $rows = many(
        'SELECT id, email, subject, message, status, reply, replied_at, created_at
           FROM support_tickets WHERE user_id = ? ORDER BY id DESC LIMIT 30',
        [(int)$user['id']]
    );
    json_out(['ok' => true, 'data' => array_map('support_ticket_public', $rows)]);
}

function support_list(int $limit = 80): array
{
    $rows = many(
        'SELECT s.id, s.email, s.subject, s.message, s.status, s.reply, s.replied_at, s.created_at,
                a.email AS replied_by
           FROM support_tickets s
           LEFT JOIN users a ON a.id = s.replied_by
          ORDER BY (s.status = "new") DESC, s.id DESC
          LIMIT ' . max(1, min(200, $limit))
    );
    return array_map(static function (array $row): array {
        $item = support_ticket_public($row);
        $item['repliedBy'] = $row['replied_by'] ?? null;
        return $item;
    }, $rows);
}

function admin_support_list(): void
{
    require_method('GET');
    require_admin();
    json_out(['ok' => true, 'data' => support_list()]);
}

function admin_support_reply(): void
{
    require_method('POST');
    $admin = require_admin();
    $id = int_field('id', 0);
    $reply = mb_substr(trim((string)field('reply', '')), 0, 2000);
    if ($id <= 0 || $reply === '') {
        throw new ApiError('Вкажіть відповідь');
    }
    $ticket = one('SELECT id, user_id FROM support_tickets WHERE id = ?', [$id]);
    if ($ticket === null) {
        throw new ApiError('Звернення не знайдено', 404);
    }
    q(
        'UPDATE support_tickets SET reply = ?, status = "answered", replied_by = ?, replied_at = NOW() WHERE id = ?',
        [$reply, (int)$admin['id'], $id]
    );
    if (!empty($ticket['user_id'])) {
        notify_user(
            (int)$ticket['user_id'],
            'support',
            'Відповідь адміністратора',
            $reply,
            'account/notifications.html'
        );
    }
    json_out(['ok' => true, 'data' => support_list()]);
}
