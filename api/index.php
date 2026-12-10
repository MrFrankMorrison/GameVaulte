<?php
/**
 * GameVault API — єдина точка входу (front controller).
 * Формат: /api/index.php?action=<дія>, тіло запиту — JSON.
 */
declare(strict_types=1);

header('Content-Type: application/json; charset=utf-8');
header('Cache-Control: no-store');
header('X-Content-Type-Options: nosniff');
header('Vary: Accept-Encoding');
if (PHP_SAPI !== 'cli' && extension_loaded('zlib') && !ob_get_level()
    && preg_match('/gzip/i', $_SERVER['HTTP_ACCEPT_ENCODING'] ?? '') === 1) {
    ob_start('ob_gzhandler');
}

require __DIR__ . '/lib/db.php';
require __DIR__ . '/lib/http.php';
require __DIR__ . '/lib/auth.php';
require __DIR__ . '/lib/catalog.php';
require __DIR__ . '/lib/notifications.php';
require __DIR__ . '/lib/rawg.php';
require __DIR__ . '/lib/friends.php';
require __DIR__ . '/lib/support.php';
require __DIR__ . '/lib/profile.php';
require __DIR__ . '/lib/account.php';
require __DIR__ . '/lib/admin.php';

$action = $_GET['action'] ?? '';

$routes = [
    'bootstrap'           => 'bootstrap',
    'catalog'             => fn() => json_out(['ok' => true, 'data' => catalog_payload()]),
    'register'            => 'auth_register',
    'login'               => 'auth_login',
    'logout'              => 'auth_logout',
    'me'                  => fn() => json_out(['ok' => true, 'data' => ['user' => current_user() ? user_state((int)current_user()['id']) : null]]),
    'purchase'            => 'account_purchase',
    'library/update'      => 'account_library_update',
    'notifications'       => 'api_notifications',
    'notifications/read'  => 'notification_read',
    'notifications/read-all' => 'notifications_read_all',
    'friends'             => 'api_friends',
    'friends/request'     => 'friend_request',
    'friends/respond'     => 'friend_respond',
    'friends/remove'      => 'friend_remove',
    'messages'            => 'messages_list',
    'messages/send'       => 'messages_send',
    'support/create'      => 'support_create',
    'support/my'          => 'support_my',
    'profile'             => 'profile_view',
    'profile/update'      => 'profile_update',
    'admin/support/list'  => 'admin_support_list',
    'admin/support/reply' => 'admin_support_reply',
    'admin/rawg/sync'     => 'admin_rawg_sync',
    'admin/rawg/import'   => 'admin_rawg_import',
    'admin/users'         => fn() => json_out(['ok' => true, 'data' => admin_users_list()]),
    'admin/user/create'   => 'admin_user_create',
    'admin/balance'       => 'admin_set_balance',
    'admin/library/add'   => 'admin_library_add',
    'admin/library/clear' => 'admin_library_clear',
    'admin/promo/save'    => 'admin_promo_save',
    'admin/promo/toggle'  => 'admin_promo_toggle',
    'admin/promo/delete'  => 'admin_promo_delete',
    'admin/event/save'    => 'admin_event_save',
    'admin/event/toggle'  => 'admin_event_toggle',
    'admin/event/delete'  => 'admin_event_delete',
    'admin/order/create'  => 'admin_order_create',
    'admin/order/status'  => 'admin_order_status',
];

try {
    if (!isset($routes[$action])) {
        throw new ApiError('Невідома дія: ' . $action, 404);
    }
    $routes[$action]();
} catch (ApiError $e) {
    json_out(['ok' => false, 'error' => $e->getMessage()], $e->status);
} catch (Throwable $e) {
    error_log('[GameVault API] ' . $e->getMessage());
    json_out(['ok' => false, 'error' => 'Внутрішня помилка сервера'], 500);
}
