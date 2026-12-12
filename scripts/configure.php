<?php

declare(strict_types=1);

use function Laravel\Prompts\confirm;
use function Laravel\Prompts\text;

$root = dirname(__DIR__);
$autoload = "{$root}/vendor/autoload.php";

if (file_exists($autoload)) {
    require $autoload;
}

$options = getopt('', ['package:', 'namespace:', 'description:', 'keep', 'os:']);
$options = is_array($options) ? $options : [];

$hasDirectFlags = isset($options['package']) || isset($options['namespace']) || isset($options['description']) || isset($options['keep']);

if (! $hasDirectFlags) {
    $defaultOs = PHP_OS_FAMILY === 'Windows' ? '1' : '2';
    $osChoice = isset($options['os']) && is_string($options['os']) ? strtolower($options['os']) : '';

    if ($osChoice === '') {
        echo 'Select OS environment:'.PHP_EOL;
        echo '  [1] Windows (PowerShell)'.PHP_EOL;
        echo '  [2] macOS / Linux (Bash)'.PHP_EOL;
        echo "Choice [{$defaultOs}]: ";
        $input = strtolower(trim((string) fgets(STDIN)));
        $osChoice = $input !== '' ? $input : $defaultOs;
    }

    if (in_array($osChoice, ['1', 'win', 'windows', 'ps1', 'powershell'], true)) {
        $psScript = "{$root}/scripts/configure.ps1";
        $shell = trim((string) shell_exec('where pwsh 2>nul')) !== '' ? 'pwsh' : 'powershell';
        passthru("{$shell} -NoProfile -ExecutionPolicy Bypass -File ".escapeshellarg($psScript), $exitCode);
        exit($exitCode);
    }

    if (in_array($osChoice, ['2', 'unix', 'linux', 'mac', 'macos', 'bash', 'sh'], true)) {
        $shScript = "{$root}/scripts/configure.sh";
        passthru('bash '.escapeshellarg($shScript), $exitCode);
        exit($exitCode);
    }
}

$ask = static function (string $key, string $label, string $default) use ($options): string {
    if (isset($options[$key]) && is_string($options[$key]) && $options[$key] !== '') {
        return $options[$key];
    }

    if (function_exists('Laravel\\Prompts\\text') && stream_isatty(STDIN) && PHP_OS_FAMILY !== 'Windows') {
        return text(label: $label, default: $default);
    }

    echo "{$label} [{$default}]: ";
    $input = trim((string) fgets(STDIN));

    return $input !== '' ? $input : $default;
};

$confirm = static function (string $label, bool $default = true) use ($options): bool {
    if (isset($options['keep'])) {
        return false;
    }

    if (function_exists('Laravel\\Prompts\\confirm') && stream_isatty(STDIN) && PHP_OS_FAMILY !== 'Windows') {
        return confirm(label: $label, default: $default);
    }

    $hint = $default ? 'Y/n' : 'y/N';
    echo "{$label} [{$hint}]: ";
    $input = strtolower(trim((string) fgets(STDIN)));

    if ($input === '') {
        return $default;
    }

    return in_array($input, ['y', 'yes'], true);
};

$package = $ask('package', 'Package name (vendor/package)', 'oe2i/package');
$namespace = $ask('namespace', 'PSR-4 Namespace', 'Oe2i\\Package');
$namespace = preg_replace('/\\\\+/', '\\', $namespace) ?? $namespace;
$description = $ask('description', 'Description', 'Opinionated Laravel 13 package starter kit.');
$removePostCreate = $confirm('Remove post-create-project-cmd from composer.json?', true);

$packageSlug = str_contains($package, '/') ? explode('/', $package, 2)[1] : $package;
$studlyPackage = str_replace(' ', '', ucwords(str_replace(['-', '_'], ' ', $packageSlug)));
$providerName = "{$studlyPackage}ServiceProvider";

$namespaceEscaped = str_replace('\\', '\\\\', $namespace);
$repoUrl = "https://github.com/{$package}";

$composerPath = "{$root}/composer.json";
$composer = file_get_contents($composerPath);
if ($composer !== false) {
    $composer = str_replace(
        ['oe2i/packager', 'Oe2i\\\\Packager', 'PackagerServiceProvider', 'Opinionated Laravel 13 package starter kit.'],
        [$package, $namespaceEscaped, $providerName, $description],
        $composer
    );

    $data = json_decode($composer, true);
    if (is_array($data)) {
        if ($removePostCreate) {
            unset($data['scripts']['post-create-project-cmd']);
        }
        file_put_contents($composerPath, json_encode($data, JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES).PHP_EOL);
    }
}

$replaceInFile = static function (string $file) use ($package, $namespace, $repoUrl, $packageSlug, $providerName): void {
    if (! is_file($file)) {
        return;
    }

    $content = file_get_contents($file);
    if ($content === false) {
        return;
    }

    $updated = str_replace(
        [
            'oe2i/packager',
            'Oe2i\\Packager',
            'https://github.com/oe2i/packager',
            'PackagerServiceProvider',
            'config/packager.php',
            "config_path('packager.php')",
            "'packager-config'",
            ", 'packager')",
        ],
        [
            $package,
            $namespace,
            $repoUrl,
            $providerName,
            "config/{$packageSlug}.php",
            "config_path('{$packageSlug}.php')",
            "'{$packageSlug}-config'",
            ", '{$packageSlug}')",
        ],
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

$configSource = "{$root}/config/packager.php";
$configTarget = "{$root}/config/{$packageSlug}.php";
if ($packageSlug !== 'packager' && is_file($configSource)) {
    rename($configSource, $configTarget);
}

$providerSource = "{$root}/src/Providers/PackagerServiceProvider.php";
$providerTarget = "{$root}/src/Providers/{$providerName}.php";
if ($providerName !== 'PackagerServiceProvider' && is_file($providerSource)) {
    rename($providerSource, $providerTarget);
}

echo PHP_EOL."Configured {$package} ({$namespace}).".PHP_EOL;
