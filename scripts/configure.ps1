param(
    [string]$Package = '',
    [string]$Namespace = '',
    [string]$Description = '',
    [switch]$Keep
)

$ErrorActionPreference = 'Stop'

$Root = Split-Path -Parent $PSScriptRoot

function Ask-Value {
    param(
        [string]$Current,
        [string]$Label,
        [string]$Default
    )

    if (-not [string]::IsNullOrWhiteSpace($Current)) {
        return $Current
    }

    $inputValue = Read-Host "$Label [$Default]"
    if ([string]::IsNullOrWhiteSpace($inputValue)) {
        return $Default
    }

    return $inputValue.Trim()
}

function Ask-Confirm {
    param(
        [string]$Label,
        [bool]$Default = $true
    )

    if ($Keep) {
        return $false
    }

    $hint = if ($Default) { 'Y/n' } else { 'y/N' }
    $raw = Read-Host "$Label [$hint]"

    if ([string]::IsNullOrWhiteSpace($raw)) {
        return $Default
    }

    $inputValue = $raw.Trim().ToLowerInvariant()

    return $inputValue -in @('y', 'yes')
}

$Package = Ask-Value -Current $Package -Label 'Package name (vendor/package)' -Default 'oe2i/packager'
$Namespace = Ask-Value -Current $Namespace -Label 'PSR-4 Namespace' -Default 'Oe2i\Packager'
$Namespace = $Namespace -replace '\\+', '\'
$Description = Ask-Value -Current $Description -Label 'Description' -Default 'Opinionated Laravel 13 package starter kit.'
$RemovePostCreate = Ask-Confirm -Label 'Remove post-create-project-cmd from composer.json?' -Default $true

$PackageSlug = if ($Package.Contains('/')) { $Package.Split('/', 2)[1] } else { $Package }
$Words = ($PackageSlug -replace '[-_]', ' ').Split(' ', [System.StringSplitOptions]::RemoveEmptyEntries)
$StudlyPackage = ($Words | ForEach-Object {
    if ($_.Length -gt 0) { $_.Substring(0, 1).ToUpperInvariant() + $_.Substring(1) }
}) -join ''
$ProviderName = "${StudlyPackage}ServiceProvider"

$NamespaceEscaped = $Namespace -replace '\\', '\\'
$RepoUrl = "https://github.com/$Package"

$ComposerPath = Join-Path $Root 'composer.json'
if (Test-Path $ComposerPath) {
    $composerContent = Get-Content -Path $ComposerPath -Raw -Encoding UTF8
    $composerContent = $composerContent.Replace('oe2i/packager', $Package)
    $composerContent = $composerContent.Replace('Oe2i\\Packager', $NamespaceEscaped)
    $composerContent = $composerContent.Replace('PackagerServiceProvider', $ProviderName)
    $composerContent = $composerContent.Replace('Opinionated Laravel 13 package starter kit.', $Description)

    $data = $composerContent | ConvertFrom-Json
    if ($RemovePostCreate -and $null -ne $data.scripts -and $null -ne $data.scripts.'post-create-project-cmd') {
        $data.scripts.PSObject.Properties.Remove('post-create-project-cmd')
    }

    $json = $data | ConvertTo-Json -Depth 100
    [System.IO.File]::WriteAllText($ComposerPath, $json + [Environment]::NewLine, [System.Text.UTF8Encoding]::new($false))
}

function Update-FilePlaceholders {
    param([string]$FilePath)

    if (-not (Test-Path $FilePath -PathType Leaf)) {
        return
    }

    $content = [System.IO.File]::ReadAllText($FilePath, [System.Text.UTF8Encoding]::new($false))
    $updated = $content.Replace('oe2i/packager', $Package)
    $updated = $updated.Replace('Oe2i\Packager', $Namespace)
    $updated = $updated.Replace('https://github.com/oe2i/packager', $RepoUrl)
    $updated = $updated.Replace('PackagerServiceProvider', $ProviderName)
    $updated = $updated.Replace('config/packager.php', "config/$PackageSlug.php")
    $updated = $updated.Replace("config_path('packager.php')", "config_path('$PackageSlug.php')")
    $updated = $updated.Replace("'packager-config'", "'$PackageSlug-config'")
    $updated = $updated.Replace(", 'packager')", ", '$PackageSlug')")

    if ($updated -ne $content) {
        [System.IO.File]::WriteAllText($FilePath, $updated, [System.Text.UTF8Encoding]::new($false))
    }
}

foreach ($name in @('README.md', 'AGENTS.md', 'GEMINI.md', 'CHANGELOG.md')) {
    Update-FilePlaceholders -FilePath (Join-Path $Root $name)
}

foreach ($dirName in @('src', 'tests', 'config', 'docs')) {
    $dirPath = Join-Path $Root $dirName
    if (Test-Path $dirPath -PathType Container) {
        Get-ChildItem -Path $dirPath -File -Recurse | ForEach-Object {
            Update-FilePlaceholders -FilePath $_.FullName
        }
    }
}

$ConfigSource = Join-Path $Root 'config\packager.php'
$ConfigTarget = Join-Path $Root "config\$PackageSlug.php"
if ($PackageSlug -ne 'packager' -and (Test-Path $ConfigSource -PathType Leaf)) {
    Move-Item -Path $ConfigSource -Destination $ConfigTarget -Force
}

$ProviderSource = Join-Path $Root 'src\Providers\PackagerServiceProvider.php'
$ProviderTarget = Join-Path $Root "src\Providers\$ProviderName.php"
if ($ProviderName -ne 'PackagerServiceProvider' -and (Test-Path $ProviderSource -PathType Leaf)) {
    Move-Item -Path $ProviderSource -Destination $ProviderTarget -Force
}

Write-Host ""
Write-Host "Configured $Package ($Namespace)."
