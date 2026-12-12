#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(dirname "$SCRIPT_DIR")"

PACKAGE=""
NAMESPACE=""
DESCRIPTION=""
KEEP=false

while [[ $# -gt 0 ]]; do
    case "$1" in
        --package)
            PACKAGE="${2:-}"
            shift 2
            ;;
        --namespace)
            NAMESPACE="${2:-}"
            shift 2
            ;;
        --description)
            DESCRIPTION="${2:-}"
            shift 2
            ;;
        --keep)
            KEEP=true
            shift
            ;;
        *)
            echo "Unknown option: $1" >&2
            exit 1
            ;;
    esac
done

ask_value() {
    local current="$1"
    local label="$2"
    local default="$3"

    if [[ -n "$current" ]]; then
        printf '%s' "$current"
        return
    fi

    local input=""
    read -r -p "${label} [${default}]: " input
    if [[ -z "$input" ]]; then
        printf '%s' "$default"
    else
        printf '%s' "$input"
    fi
}

ask_confirm() {
    local label="$1"
    local default="${2:-true}"

    if [[ "$KEEP" == true ]]; then
        return 1
    fi

    local hint="Y/n"
    if [[ "$default" != "true" ]]; then
        hint="y/N"
    fi

    local input=""
    read -r -p "${label} [${hint}]: " input
    input="$(printf '%s' "$input" | tr '[:upper:]' '[:lower:]')"

    if [[ -z "$input" ]]; then
        [[ "$default" == "true" ]]
        return
    fi

    [[ "$input" == "y" || "$input" == "yes" ]]
}

PACKAGE="$(ask_value "$PACKAGE" "Package name (vendor/package)" "oe2i/packager")"
NAMESPACE="$(ask_value "$NAMESPACE" "PSR-4 Namespace" "Oe2i\\Packager")"
NAMESPACE="$(printf '%s' "$NAMESPACE" | sed -E 's/\\+/\\/g')"
DESCRIPTION="$(ask_value "$DESCRIPTION" "Description" "Opinionated Laravel 13 package starter kit.")"

REMOVE_POST_CREATE=false
if ask_confirm "Remove post-create-project-cmd from composer.json?" "true"; then
    REMOVE_POST_CREATE=true
fi

if [[ "$PACKAGE" == *"/"* ]]; then
    PACKAGE_SLUG="${PACKAGE#*/}"
else
    PACKAGE_SLUG="$PACKAGE"
fi

STUDLY_PACKAGE="$(printf '%s' "$PACKAGE_SLUG" | tr '-_' ' ' | awk '{for(i=1;i<=NF;i++){printf "%s%s", toupper(substr($i,1,1)), substr($i,2)}}')"
PROVIDER_NAME="${STUDLY_PACKAGE}ServiceProvider"
REPO_URL="https://github.com/${PACKAGE}"

export PACKAGE NAMESPACE DESCRIPTION PACKAGE_SLUG PROVIDER_NAME REPO_URL REMOVE_POST_CREATE ROOT

php -r '
$root = getenv("ROOT");
$package = getenv("PACKAGE");
$namespace = getenv("NAMESPACE");
$description = getenv("DESCRIPTION");
$packageSlug = getenv("PACKAGE_SLUG");
$providerName = getenv("PROVIDER_NAME");
$repoUrl = getenv("REPO_URL");
$removePostCreate = getenv("REMOVE_POST_CREATE") === "true";

$namespaceEscaped = str_replace("\\", "\\\\", $namespace);

$composerPath = "{$root}/composer.json";
$composer = file_get_contents($composerPath);
if ($composer !== false) {
    $composer = str_replace(
        ["oe2i/packager", "Oe2i\\\\Packager", "PackagerServiceProvider", "Opinionated Laravel 13 package starter kit."],
        [$package, $namespaceEscaped, $providerName, $description],
        $composer
    );

    $data = json_decode($composer, true);
    if (is_array($data)) {
        if ($removePostCreate) {
            unset($data["scripts"]["post-create-project-cmd"]);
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
            "oe2i/packager",
            "Oe2i\\Packager",
            "https://github.com/oe2i/packager",
            "PackagerServiceProvider",
            "config/packager.php",
            "config_path(\x27packager.php\x27)",
            "\x27packager-config\x27",
            ", \x27packager\x27)",
        ],
        [
            $package,
            $namespace,
            $repoUrl,
            $providerName,
            "config/{$packageSlug}.php",
            "config_path(\x27{$packageSlug}.php\x27)",
            "\x27{$packageSlug}-config\x27",
            ", \x27{$packageSlug}\x27)",
        ],
        $content
    );

    if ($updated !== $content) {
        file_put_contents($file, $updated);
    }
};

foreach (["README.md", "AGENTS.md", "GEMINI.md", "CHANGELOG.md"] as $name) {
    $replaceInFile("{$root}/{$name}");
}

foreach (["src", "tests", "config", "docs"] as $dir) {
    $directory = "{$root}/{$dir}";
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
'

CONFIG_SOURCE="${ROOT}/config/packager.php"
CONFIG_TARGET="${ROOT}/config/${PACKAGE_SLUG}.php"
if [[ "$PACKAGE_SLUG" != "packager" && -f "$CONFIG_SOURCE" ]]; then
    mv "$CONFIG_SOURCE" "$CONFIG_TARGET"
fi

PROVIDER_SOURCE="${ROOT}/src/Providers/PackagerServiceProvider.php"
PROVIDER_TARGET="${ROOT}/src/Providers/${PROVIDER_NAME}.php"
if [[ "$PROVIDER_NAME" != "PackagerServiceProvider" && -f "$PROVIDER_SOURCE" ]]; then
    mv "$PROVIDER_SOURCE" "$PROVIDER_TARGET"
fi

printf '\nConfigured %s (%s).\n' "$PACKAGE" "$NAMESPACE"
