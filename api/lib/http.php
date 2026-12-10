<?php
declare(strict_types=1);

/** Віддає JSON-відповідь і завершує запит. */
function json_out($data, int $status = 200): void
{
    http_response_code($status);
    echo json_encode($data, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
    exit;
}

/** Тіло запиту у вигляді масиву (JSON або form-data). */
function body(): array
{
    static $data = null;
    if (is_array($data)) {
        return $data;
    }
    $raw = file_get_contents('php://input');
    $decoded = $raw !== '' ? json_decode($raw, true) : null;
    if (is_array($decoded)) {
        $data = $decoded;
    } elseif (!empty($_POST)) {
        $data = $_POST;
    } else {
        $data = [];
    }
    return $data;
}

function field(string $name, $default = null)
{
    $b = body();
    return array_key_exists($name, $b) ? $b[$name] : $default;
}

function str_field(string $name, string $default = ''): string
{
    return trim((string)field($name, $default));
}

function int_field(string $name, int $default = 0): int
{
    return (int)field($name, $default);
}

function num_field(string $name, float $default = 0): float
{
    return (float)field($name, $default);
}

/** Перевіряє метод запиту. */
function require_method(string ...$allowed): void
{
    $method = $_SERVER['REQUEST_METHOD'] ?? 'GET';
    if (!in_array($method, $allowed, true)) {
        json_out(['ok' => false, 'error' => 'Метод не підтримується'], 405);
    }
}

function money($value): float
{
    return round((float)$value, 2);
}
