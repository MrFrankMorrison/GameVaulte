<?php
declare(strict_types=1);

const TOKEN_COOKIE = 'gv_token';
const TOKEN_TTL = 60 * 60 * 24 * 30; // 30 діб

/** Унікальний код друга у форматі Steam (8 цифр). */
function generate_friend_code(): string
{
    for ($i = 0; $i < 25; $i++) {
        $code = (string)random_int(10000000, 99999999);
        if (one('SELECT id FROM users WHERE friend_code = ?', [$code]) === null) {
            return $code;
        }
    }
    throw new ApiError('Не вдалося згенерувати код друга', 500);
}

function ensure_friend_code(int $userId): string
{
    $row = one('SELECT friend_code FROM users WHERE id = ?', [$userId]);
    if ($row === null) {
        throw new ApiError('Користувача не знайдено', 404);
    }
    if (!empty($row['friend_code'])) {
        return (string)$row['friend_code'];
    }
    $code = generate_friend_code();
    q('UPDATE users SET friend_code = ? WHERE id = ?', [$code, $userId]);
    return $code;
}

function default_display_name(string $code): string
{
    return 'Гравець-' . substr($code, -4);
}

function normalize_display_name(string $name, string $code): string
{
    $name = trim(preg_replace('/\s+/u', ' ', $name) ?? '');
    if ($name === '' || mb_strlen($name) < 2) {
        return default_display_name($code);
    }
    return mb_substr($name, 0, 60);
}

/** Поточний користувач за токеном сесії у cookie (або null). */
function current_user(): ?array
{
    static $cached = false;
    static $user = null;
    if ($cached !== false) {
        return $user;
    }
    $cached = true;

    $token = $_COOKIE[TOKEN_COOKIE] ?? '';
    if (!preg_match('/^[a-f0-9]{64}$/', $token)) {
        return $user = null;
    }

    $row = one(
        'SELECT u.id, u.email, u.role, u.balance, u.created_at, s.expires_at
           FROM sessions s
           JOIN users u ON u.id = s.user_id
          WHERE s.token = ? AND s.expires_at > NOW()',
        [$token]
    );
    if ($row === null) {
        return $user = null;
    }

    $row['id'] = (int)$row['id'];
    $row['balance'] = money($row['balance']);
    $user = $row;
    return $user;
}

function require_user(): array
{
    $user = current_user();
    if ($user === null) {
        throw new ApiError('Потрібна авторизація', 401);
    }
    return $user;
}

function require_admin(): array
{
    $user = require_user();
    if ($user['role'] !== 'admin') {
        throw new ApiError('Доступ лише для адміністратора', 403);
    }
    return $user;
}

/** Створює сесію в БД і ставить HttpOnly-cookie. */
function issue_token(int $userId): string
{
    $token = bin2hex(random_bytes(32));
    q(
        'INSERT INTO sessions (token, user_id, expires_at)
         VALUES (?, ?, DATE_ADD(NOW(), INTERVAL ? SECOND))',
        [$token, $userId, TOKEN_TTL]
    );
    setcookie(TOKEN_COOKIE, $token, [
        'expires'  => time() + TOKEN_TTL,
        'path'     => '/',
        'httponly' => true,
        'samesite' => 'Strict',
    ]);
    return $token;
}

function revoke_token(): void
{
    $token = $_COOKIE[TOKEN_COOKIE] ?? '';
    if ($token !== '') {
        q('DELETE FROM sessions WHERE token = ?', [$token]);
    }
    setcookie(TOKEN_COOKIE, '', [
        'expires'  => time() - 3600,
        'path'     => '/',
        'httponly' => true,
        'samesite' => 'Strict',
    ]);
}

/** Публічне подання користувача (без хешу пароля). */
function public_user(array $u): array
{
    return [
        'id'        => (int)$u['id'],
        'email'     => $u['email'],
        'role'      => $u['role'],
        'balance'   => money($u['balance']),
        'friendCode' => $u['friend_code'] ?? null,
        'displayName' => $u['display_name'] ?: default_display_name((string)($u['friend_code'] ?? '')),
        'avatar' => $u['avatar'] ?? 'q',
        'avatarUrl' => !empty($u['avatar_path']) ? $u['avatar_path'] : null,
        'frame' => $u['profile_frame'] ?? 'none',
        'bio' => $u['profile_bio'] ?? '',
        'createdAt' => $u['created_at'],
    ];
}
