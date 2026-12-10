<?php
/**
 * GameVault — конфігурація підключення до бази даних.
 * Значення за замовчуванням відповідають XAMPP/OpenServer (MySQL, localhost:3306).
 * Локальні відмінності (пароль, порт) задаються у config.local.php.
 */
return [
    'dsn'  => 'mysql:host=127.0.0.1;port=3306;dbname=gamevault;charset=utf8mb4',
    'user' => 'root',
    'pass' => '',
    'admin_email' => 'admin@gamevault.ua',
    // Ключ RAWG задається у config.local.php або через змінну середовища.
    'rawg_key' => getenv('RAWG_API_KEY') ?: '',
    'rawg_base' => 'https://api.rawg.io/api',
    'rawg_user_agent' => 'GameVault/1.0 (PR18 educational project)',
];
