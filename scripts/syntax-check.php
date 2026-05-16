<?php

$root = dirname(__DIR__);
$files = new RecursiveIteratorIterator(new RecursiveDirectoryIterator($root));
$failed = false;

foreach ($files as $file) {
    if (!$file->isFile() || $file->getExtension() !== 'php' || str_contains($file->getPathname(), DIRECTORY_SEPARATOR . 'vendor' . DIRECTORY_SEPARATOR)) {
        continue;
    }
    $cmd = 'php -l ' . escapeshellarg($file->getPathname());
    exec($cmd, $output, $code);
    echo implode(PHP_EOL, $output) . PHP_EOL;
    $output = [];
    if ($code !== 0) {
        $failed = true;
    }
}

exit($failed ? 1 : 0);
