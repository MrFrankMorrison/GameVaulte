<?php
declare(strict_types=1);

/** ПР18 — внутрішні сповіщення користувача (MySQL). */

function notify_user(int $userId, string $type, string $title, string $message, ?string $link = null): void
{
    try {
        q(
            'INSERT INTO notifications (user_id, type, title, message, link)
             VALUES (?, ?, ?, ?, ?)',
            [$userId, mb_substr($type, 0, 24), mb_substr($title, 0, 160), mb_substr($message, 0, 500), $link]
        );
    } catch (Throwable $e) {
        // Сповіщення не повинно зривати основну операцію (покупку, зміну балансу).
        error_log('[GameVault notification] ' . $e->getMessage());
    }
}

function notifications_for_user(int $userId, int $limit = 30): array
{
    $rows = many(
        'SELECT id, type, title, message, link, is_read, created_at
           FROM notifications
          WHERE user_id = ?
          ORDER BY created_at DESC, id DESC
          LIMIT ' . max(1, min(100, $limit)),
        [$userId]
    );
    return array_map(static function (array $row): array {
        return [
            'id' => (int)$row['id'],
            'type' => $row['type'],
            'title' => $row['title'],
            'message' => $row['message'],
            'link' => $row['link'],
            'read' => (bool)$row['is_read'],
            'createdAt' => $row['created_at'],
        ];
    }, $rows);
}

function notifications_unread_count(int $userId): int
{
    return (int)scalar('SELECT COUNT(*) FROM notifications WHERE user_id = ? AND is_read = 0', [$userId]);
}

function notifications_mark_read(int $userId, int $id): bool
{
    $stmt = q('UPDATE notifications SET is_read = 1 WHERE id = ? AND user_id = ?', [$id, $userId]);
    return $stmt->rowCount() > 0;
}

function notifications_mark_all_read(int $userId): int
{
    $stmt = q('UPDATE notifications SET is_read = 1 WHERE user_id = ? AND is_read = 0', [$userId]);
    return $stmt->rowCount();
}

/** Повний стан для bootstrap: останні 30 сповіщень і кількість непрочитаних. */
function notifications_state(int $userId): array
{
    return [
        'items' => notifications_for_user($userId, 30),
        'unread' => notifications_unread_count($userId),
    ];
}

/* ------------------------------- API ---------------------------------- */

function api_notifications(): void
{
    require_method('GET');
    $user = require_user();
    json_out(['ok' => true, 'data' => notifications_state((int)$user['id'])]);
}

function notification_read(): void
{
    require_method('POST');
    $user = require_user();
    $id = int_field('id', 0);
    if ($id <= 0) {
        throw new ApiError('Некоректний ідентифікатор сповіщення');
    }
    notifications_mark_read((int)$user['id'], $id);
    json_out(['ok' => true, 'data' => notifications_state((int)$user['id'])]);
}

function notifications_read_all(): void
{
    require_method('POST');
    $user = require_user();
    notifications_mark_all_read((int)$user['id']);
    json_out(['ok' => true, 'data' => notifications_state((int)$user['id'])]);
}
