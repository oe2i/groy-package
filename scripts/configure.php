<?php

declare(strict_types=1);

use function Laravel\Prompts\text;

$root = dirname(__DIR__);
$autoload = "{$root}/vendor/autoload.php";

if (file_exists($autoload)) {
    require $autoload;
}

$options = getopt('', ['package:', 'namespace:', 'description:', 'keep']);
$options = is_array($options) ? $options : [];

if (! stream_isatty(STDIN) && ! isset($options['package'])) {
    echo "Non-interactive shell detected. Run 'composer oe:init' to configure your package.\n";
    exit(0);
}

$ask = static function (string $key, string $label, string $default) use ($options): string {
    if (isset($options[$key]) && is_string($options[$key]) && $options[$key] !== '') {
        return $options[$key];
    }

    if (function_exists('Laravel\\Prompts\\text') && stream_isatty(STDIN)) {
        return text(label: $label, default: $default);
    }

    if (! stream_isatty(STDIN)) {
        return $default;
    }

    echo "{$label} [{$default}]: ";
    $input = trim((string) fgets(STDIN));

    return $input !== '' ? $input : $default;
};

$package = $ask('package', 'Package name (vendor/package)', 'oe2i/groy-package');
$namespace = $ask('namespace', 'PSR-4 Namespace', 'Groy\\Package');
$description = $ask('description', 'Description', 'Opinionated Laravel 13 package starter kit.');

$namespaceEscaped = str_replace('\\', '\\\\', $namespace);
$repoUrl = "https://github.com/{$package}";

$composerPath = "{$root}/composer.json";
$composer = file_get_contents($composerPath);
if ($composer !== false) {
    $composer = str_replace(
        ['oe2i/groy-package', 'Groy\\\\Package', 'Opinionated Laravel 13 package starter kit.'],
        [$package, $namespaceEscaped, $description],
        $composer
    );

    $data = json_decode($composer, true);
    if (is_array($data)) {
        unset($data['scripts']['post-create-project-cmd']);
        file_put_contents($composerPath, json_encode($data, JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES).PHP_EOL);
    }
}

$replaceInFile = static function (string $file) use ($package, $namespace, $repoUrl): void {
    if (! is_file($file)) {
        return;
    }

    $content = file_get_contents($file);
    if ($content === false) {
        return;
    }

    $updated = str_replace(
        ['oe2i/groy-package', 'Groy\\Package', 'https://github.com/oe2i/groy-package'],
        [$package, $namespace, $repoUrl],
        $content
    );

    if ($updated !== $content) {
        file_put_contents($file, $updated);
    }
};

$rootFiles = [
    "{$root}/README.md",
    "{$root}/AGENTS.md",
    "{$root}/GEMINI.md",
    "{$root}/CHANGELOG.md",
];

foreach ($rootFiles as $file) {
    $replaceInFile($file);
}

$directories = [
    "{$root}/src",
    "{$root}/tests",
    "{$root}/config",
    "{$root}/docs",
];

foreach ($directories as $directory) {
    if (! is_dir($directory)) {
        continue;
    }

    $iterator = new RecursiveIteratorIterator(
        new RecursiveDirectoryIterator($directory, FilesystemIterator::SKIP_DOTS)
    );

    foreach ($iterator as $fileInfo) {
        if ($fileInfo instanceof SplFileInfo && $fileInfo->isFile()) {
            $replaceInFile($fileInfo->getPathname());
        }
    }
}

if (! array_key_exists('keep', $options)) {
    @unlink(__FILE__);
}

echo PHP_EOL."Configured {$package} ({$namespace}).".PHP_EOL;
