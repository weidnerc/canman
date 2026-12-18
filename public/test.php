<?php
header('Content-Type: text/plain; charset=utf-8');
echo "PHP läuft: " . PHP_VERSION . "\n";
echo "Host: " . ($_SERVER['HTTP_HOST'] ?? '-') . "\n";
echo "Skript: " . __FILE__ . "\n";
echo "HTTPS: " . (!empty($_SERVER['HTTPS']) ? 'ja' : 'nein') . "\n";
