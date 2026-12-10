<?php
declare(strict_types=1);

/** ПР18 — публічний профіль користувача та редагування аватара/рамки/опису. */

function profile_avatar_list(): array
{
    return ['q', 'a1', 'a2', 'a3', 'a4', 'a5', 'a6', 'a7', 'a8'];
}

function profile_frame_list(): array
{
    return ['none', 'gold', 'cyan', 'red'];
}

/** Зберігає завантажений аватар (data URL) у img/avatars. */
function save_avatar_data(int $userId, string $dataUrl): string
{
    if (!preg_match('#^data:image/(jpeg|png|webp);base64,(.+)$#s', $dataUrl, $m)) {
        throw new ApiError('Аватар має бути JPEG, PNG або WebP');
    }
    $bytes = base64_decode($m[2], true);
    if ($bytes === false || strlen($bytes) === 0 || strlen($bytes) > 400000) {
        throw new ApiError('Розмір аватара не має перевищувати 400 КБ');
    }
    if (getimagesizefromstring($bytes) === false) {
        throw new ApiError('Файл не є зображенням');
    }
    $ext = $m[1] === 'jpeg' ? 'jpg' : $m[1];
    $dir = realpath(__DIR__ . '/../../img/avatars');
    if ($dir === false || !is_dir($dir)) {
        throw new ApiError('Каталог аватарів недоступний', 500);
    }
    foreach (glob($dir . '/custom-' . $userId . '.*') ?: [] as $old) {
        @unlink($old);
    }
    $file = 'custom-' . $userId . '.' . $ext;
    if (file_put_contents($dir . '/' . $file, $bytes) === false) {
        throw new ApiError('Не вдалося зберегти аватар', 500);
    }
    return 'img/avatars/' . $file . '?v=' . time();
}

function profile_library(int $userId): array
{
    $out = [];
    foreach (many(
        'SELECT g.slug, g.title, ge.name AS genre, p.name AS platform,
                g.cover, g.background_image, l.status, l.user_rating, l.activated_at
           FROM library l
           JOIN games g ON g.id = l.game_id
           JOIN genres ge ON ge.id = g.genre_id
           JOIN platforms p ON p.id = g.platform_id
          WHERE l.user_id = ?
          ORDER BY l.activated_at DESC, g.title',
        [$userId]
    ) as $r) {
        $out[] = [
            'id' => $r['slug'],
            'title' => $r['title'],
            'genre' => $r['genre'],
            'platform' => $r['platform'],
            'cover' => (int)$r['cover'],
            'backgroundImage' => $r['background_image'],
            'status' => $r['status'] ?: 'new',
            'userRating' => $r['user_rating'] === null ? null : (int)$r['user_rating'],
            'activatedAt' => date('d.m.Y', strtotime($r['activated_at'])),
        ];
    }
    return $out;
}

function profile_view(): void
{
    $me = current_user();
    $code = str_field('code');
    if ($code === '') {
        if ($me === null) {
            throw new ApiError('Потрібна авторизація', 401);
        }
        $userId = (int)$me['id'];
    } else {
        $target = one('SELECT id FROM users WHERE friend_code = ?', [$code]);
        if ($target === null) {
            throw new ApiError('Профіль не знайдено', 404);
        }
        $userId = (int)$target['id'];
    }

    $u = one(
        'SELECT id, email, role, friend_code, display_name, avatar, avatar_path, avatar_updated_at,
                profile_frame, profile_bio, created_at
           FROM users WHERE id = ?',
        [$userId]
    );
    if ($u === null) {
        throw new ApiError('Профіль не знайдено', 404);
    }

    $library = profile_library($userId);
    $completed = 0;
    $ratings = [];
    foreach ($library as $row) {
        if ($row['status'] === 'completed') $completed++;
        if ($row['userRating']) $ratings[] = (int)$row['userRating'];
    }

    $relation = null;
    if ($me !== null && (int)$me['id'] !== $userId) {
        $relation = one(
            'SELECT id, requester_id, addressee_id, status FROM friendships
              WHERE (requester_id = ? AND addressee_id = ?)
                 OR (requester_id = ? AND addressee_id = ?)',
            [(int)$me['id'], $userId, $userId, (int)$me['id']]
        );
    }

    $relationState = 'none';
    if ($relation !== null) {
        if ($relation['status'] === 'accepted') {
            $relationState = 'friend';
        } elseif ($relation['status'] === 'pending') {
            $relationState = (int)$relation['requester_id'] === (int)$me['id'] ? 'outgoing' : 'incoming';
        }
    }

    json_out(['ok' => true, 'data' => [
        'displayName' => $u['display_name'] ?: default_display_name((string)$u['friend_code']),
        'role' => $u['role'],
        'friendCode' => $u['friend_code'],
        'avatar' => $u['avatar'] ?: 'q',
        'avatarUrl' => !empty($u['avatar_path']) ? $u['avatar_path'] : null,
        'frame' => $u['profile_frame'] ?: 'none',
        'bio' => $u['profile_bio'] ?: '',
        'createdAt' => $u['created_at'],
        'isSelf' => $me !== null && (int)$me['id'] === $userId,
        'relation' => $relationState,
        'friendshipId' => $relation ? (int)$relation['id'] : null,
        'library' => $library,
        'stats' => [
            'games' => count($library),
            'completed' => $completed,
            'averageRating' => $ratings ? round(array_sum($ratings) / count($ratings), 1) : 0,
        ],
    ]]);
}

function profile_update(): void
{
    require_method('POST');
    $user = require_user();
    $avatar = str_field('avatar', 'q');
    $frame = str_field('frame', 'none');
    $bio = mb_substr(trim((string)field('bio', '')), 0, 500);
    $displayName = normalize_display_name(str_field('display_name'), ensure_friend_code((int)$user['id']));
    $image = (string)field('avatar_image', '');
    $existing = one('SELECT avatar, avatar_path FROM users WHERE id = ?', [(int)$user['id']]);

    if ($image !== '') {
        $avatarPath = save_avatar_data((int)$user['id'], $image);
        $avatar = 'custom';
    } elseif ($avatar === 'custom') {
        $avatarPath = $existing['avatar_path'] ?? null;
        if (empty($avatarPath)) {
            throw new ApiError('Спочатку завантажте зображення');
        }
    } else {
        if (!in_array($avatar, profile_avatar_list(), true)) {
            throw new ApiError('Некоректний аватар');
        }
        $avatarPath = null;
    }
    if (!in_array($frame, profile_frame_list(), true)) {
        throw new ApiError('Некоректна рамка');
    }

    q(
        'UPDATE users SET display_name = ?, avatar = ?, avatar_path = ?, profile_frame = ?, profile_bio = ?
          WHERE id = ?',
        [$displayName, $avatar, $avatarPath, $frame, $bio !== '' ? $bio : null, (int)$user['id']]
    );
    json_out(['ok' => true]);
}
