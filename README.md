<div align="center">

<h1>📦Oe2i™ Packager</h1>
<p><strong>Opinionated Laravel 13 Package Starter Kit</strong></p>

[![CI](https://github.com/oe2i/packager/actions/workflows/ci.yml/badge.svg)](https://github.com/oe2i/packager/actions/workflows/ci.yml)
[![Tests](https://img.shields.io/github/actions/workflow/status/oe2i/packager/tests.yml?style=flat-square&label=Tests)](https://github.com/oe2i/packager/actions/workflows/tests.yml)
[![Latest Release](https://img.shields.io/github/v/release/oe2i/packager?style=flat-square&include_prereleases&label=Latest%20Release)](https://github.com/oe2i/packager/releases)
[![Total Downloads](https://img.shields.io/packagist/dt/oe2i/packager?style=flat-square&label=Downloads)](https://packagist.org/packages/oe2i/packager)
[![License](https://img.shields.io/github/license/oe2i/packager?style=flat-square&label=License)](LICENSE)

[![PHP](https://img.shields.io/badge/PHP-8.5%2B-777BB4?style=flat-square&logo=php&logoColor=white)](https://www.php.net/)
[![Laravel](https://img.shields.io/badge/Laravel-13.x-FF2D20?style=flat-square&logo=laravel&logoColor=white)](https://laravel.com/)
[![PHPStan](https://img.shields.io/badge/PHPStan-level%20max-brightgreen?style=flat-square)](phpstan.neon)
[![Pint](https://img.shields.io/badge/Code%20Style-Pint-orange?style=flat-square)](pint.json)
[![Rector](https://img.shields.io/badge/Rector-Laravel%2013-green?style=flat-square)](rector.php)
[![Creator](https://img.shields.io/badge/Creator-AO%E2%84%A2-blue?style=flat-square)](https://osawere.com)
[![© 2026 Oe2i™](https://img.shields.io/badge/%C2%A9%202026-Oe2i%E2%84%A2-black?style=flat-square)](https://oe2i.com)

</div>

**Packager** (`oe2i/packager`) is an opinionated Laravel 13 package starter kit by **Oe2i**, pre-configured with PHP 8.5, Orchestra Testbench, Pest 5, PHPStan (`level: max`), Laravel Pint, Rector, and Peck.

<details>
<summary>Table of Contents</summary>

- [Requirements](#requirements)
- [Included Packages](#included-packages)
- [Building a Package (Using This Starter Kit)](#building-a-package-using-this-starter-kit)
- [Documentation](#documentation)
- [Contributing to This Starter Kit](#contributing-to-this-starter-kit)
  - [Local Development & Verification](#local-development--verification)
  - [Releases](#releases)
  - [CI, Commits & Push Workflow](#ci-commits--push-workflow)
- [Changelog](#changelog)
- [Maintainer](#maintainer)
- [Support](#support)

</details>

---

## Requirements

- **PHP** `^8.5`
- **Laravel** `^13.0`
- **Composer** `^2.x`

---

## Included Packages

**Runtime (`require`):**
- [`laravel/framework`](https://laravel.com/docs/13.x) (`^13.0`) — Core Laravel framework.
- [`laravel/prompts`](https://laravel.com/docs/13.x/prompts) (`^0.3.27`) — Interactive CLI prompts used by [`scripts/configure.php`](scripts/configure.php) on POSIX terminals.
- [`symfony/intl`](https://symfony.com/doc/current/components/intl.html) (`^8.2`) — Locale, country, currency, and language data ([setup & usage](docs/intl.md)).
- [`symfony/stopwatch`](https://symfony.com/doc/current/components/stopwatch.html) (`^8.2`) — Performance profiling and execution timing ([setup & usage](docs/stopwatch.md)).

**Development (`require-dev`):**
- [`pestphp/pest`](https://pestphp.com/docs) (`^5.3`) — Testing framework, with `agent`, `arch`, `browser`, `evals`, `faker`, `laravel`, `livewire`, `phpstan`, `profanity`, `rector`, `stressless`, and `type-coverage` plugins ([testing docs](docs/testing.md)).
- [`orchestra/testbench`](https://packages.tools/testbench) (`^11.0`) — Laravel package testing harness ([testing docs](docs/testing.md)).
- [`phpstan/phpstan`](https://phpstan.org/user-guide/getting-started) (`^2.2`) & [`larastan/larastan`](https://github.com/larastan/larastan) (`^3.15`) — Static analysis at `level: max` (configured in [`phpstan.neon`](phpstan.neon)).
- [`laravel/pint`](https://laravel.com/docs/13.x/pint) (`^1.27`) — Opinionated PHP code style fixer (configured in [`pint.json`](pint.json)).
- [`rector/rector`](https://getrector.com/documentation) (`^2.8`) & [`driftingly/rector-laravel`](https://github.com/driftingly/rector-laravel) (`^2.7`) — Automated refactoring for PHP 8.5 & Laravel 13 (configured in [`rector.php`](rector.php)).
- [`peckphp/peck`](https://github.com/peckphp/peck) (`^0.3.0`) — Spell and typo checker (configured in [`peck.json`](peck.json)).
- [`roave/security-advisories`](https://github.com/Roave/SecurityAdvisories) — Prevents installing dependencies with known security vulnerabilities.

---

## Building a Package (Using This Starter Kit)

Create a new Laravel 13 package from this starter kit:

```bash
composer create-project oe2i/packager my-package
cd my-package
```

The `post-create-project-cmd` script ([`scripts/configure.php`](scripts/configure.php)) will prompt you to select your OS environment and delegate to the native interactive script—[`scripts/configure.ps1`](scripts/configure.ps1) on Windows (PowerShell) or [`scripts/configure.sh`](scripts/configure.sh) on macOS/Linux (Bash)—to prompt for your new package name (`vendor/package`), PSR-4 namespace, and description, update all references, and remove itself automatically. If you cloned the repository instead of using `create-project` (or want to re-run setup), run:

```bash
composer oe:init
# Or specify the OS directly:
composer oe:init -- --os=windows
composer oe:init -- --os=unix
# Or pass values directly via flags (non-interactive):
composer oe:init -- --package="vendor/my-package" --namespace="Vendor\MyPackage" --description="My package description"
```

You can also run the native scripts directly (`./scripts/configure.ps1` on Windows or `bash scripts/configure.sh` on macOS/Linux).

Then initialize Git (`main` + `spartan` branches, initial commit, and hooks):

```bash
composer oe:init-git
```

Next, add your GitHub repository as the `origin` remote:

```bash
git remote add origin git@github.com:<vendor>/<package>.git
git push -u origin main
git switch -c spartan
```

See [docs/starter-kit.md](docs/starter-kit.md) for details.

---

## Documentation

- [Installation & Setup](docs/installation.md)
- [Configuration](docs/configuration.md)
- [Testing with Orchestra Testbench](docs/testing.md)
- [Using as a Package Starter Kit](docs/starter-kit.md)
- [Stopwatch](docs/stopwatch.md)
- [Intl](docs/intl.md)
- [Contributing & Releases](docs/contributing.md)

---

## Contributing to This Starter Kit

The sections below are for maintaining and contributing to `oe2i/packager` itself.

### Local Development & Verification

1. **Install dependencies** (also installs [`.githooks/pre-commit`](.githooks/pre-commit) for automatic Pint formatting):
   ```bash
   composer install
   ```
2. **Verify Orchestra Testbench & Pest**:
   - Ensure `tests/TestCase.php` extends `Orchestra\Testbench\TestCase` and registers `Oe2i\Packager\Providers\PackagerServiceProvider` in `getPackageProviders()`.
   - Run the test suite:
     ```bash
     composer oe:pest
     ```
3. **Run full quality & CI checks**:
   ```bash
   composer oe:test
   ```

### Available Scripts

```bash
composer oe:pest        # Run Pest tests
composer oe:dirty       # Run Pest tests on uncommitted changes
composer oe:coverage    # Run Pest with coverage
composer oe:parallel    # Run Pest in parallel
composer oe:tia         # Run Pest with Test Impact Analysis
composer oe:mutate      # Run Pest mutation testing
composer oe:type        # Type coverage check (min 90%)
composer oe:stan        # PHPStan / Larastan analysis
composer oe:pint        # Format code with Pint
composer oe:pint-check  # Check code style without modifying
composer oe:rector      # Run Rector
composer oe:rector-dry  # Dry-run Rector
composer oe:peck        # Run Peck spell/typo checker
composer oe:profanity   # Profanity check
composer oe:check       # Validate composer.json, platform reqs, audit, outdated
composer oe:health      # Diagnose composer setup, outdated packages, dependency tree
composer oe:test        # Run profanity, type coverage, coverage, Pint, Rector dry-run, Peck, PHPStan
composer oe:ci          # Full CI check
composer lint           # Apply Rector and Pint formatting fixes
composer lint:check     # Check Pint formatting and Rector rules
composer types:check    # Run PHPStan / Larastan static analysis
composer test:type-coverage # Enforce minimum 90% Pest type coverage
composer ci:check       # Alias for oe:ci
composer oe:init        # Initialize package name, namespace, and description
composer oe:init-git    # Initialize git (main + spartan), initial commit, and hooks
composer oe:push-spartan # Run full CI checks and push to spartan
composer oe:sync-spartan-main # Sync spartan dev branch with origin/main and push
composer oe:release      # Run CI, push spartan, merge to main, and release
composer release         # Merge spartan to main and create a tag / GitHub release
```

---

## Releases

**Workflow:**
1. Develop and commit changes on `spartan` (your permanent dev branch; `.githooks/pre-commit` automatically formats staged PHP files with Pint).
2. Run `composer oe:push-spartan` to run `oe:ci` before pushing to `spartan`.
3. Run `composer oe:release` (or `composer release`) from `spartan`—this runs CI, pushes `spartan`, merges `spartan` into `main` (your release branch), creates the tag/GitHub release on `main`, and switches back to `spartan` (or include `[release:major|minor|patch]` in a PR merged to `main` to trigger [`.github/workflows/release.yml`](.github/workflows/release.yml) after `CI` succeeds on `main`).
4. Publishing a GitHub Release automatically triggers [`.github/workflows/sync-spartan.yml`](.github/workflows/sync-spartan.yml) to rebase `spartan` onto `main` (or run `composer oe:sync-spartan-main` locally).

```bash
composer oe:release -- <major|minor|patch> [--alpha|--beta|--rc]
```

**When to use each bump:**
- **`patch`** (`v1.0.1`): Backwards-compatible bug fixes. Creates a git tag only (Composer installs it automatically).
- **`minor`** (`v1.1.0`): Backwards-compatible new features. Creates a git tag and a GitHub Release.
- **`major`** (`v2.0.0`): Breaking changes. Creates a git tag and a GitHub Release.

**Pre-release flags (optional with `major`, `minor`, or `patch`):**
- **`--alpha`** (`v1.1.0-alpha.1`): Early internal/experimental testing; unstable.
- **`--beta`** (`v1.1.0-beta.1`): Feature-complete, undergoing broader testing.
- **`--rc`** (`v1.1.0-rc.1`): Release Candidate—ready for final verification before stable release.

Pre-releases create a GitHub Release flagged as **Pre-release** (never **Latest**).

---

## CI, Commits & Push Workflow

- Run `composer oe:push-spartan` to execute `composer oe:ci` locally before pushing to `spartan`.
- Follow the commit format defined in [.gitmessage](.gitmessage).

---

## Changelog

See [CHANGELOG.md](CHANGELOG.md) for a history of notable changes.

---

## Maintainer

- **Anthony Osawere, AO™**
  <br/>🌐 [osawere.com](https://osawere.com)
  <br/>✉️ `anthony@osawere.com`
  <br/><a href="https://dev-null.sh/@osawereao" title="dev-null.sh" aria-label="dev-null.sh"><img src=".github/assets/dev-null.svg" height="20" alt="dev-null.sh" /></a>&nbsp;&nbsp;<a href="https://www.linkedin.com/in/osawereao" title="LinkedIn" aria-label="LinkedIn"><img src="https://img.icons8.com/ios-filled/50/6B7280/linkedin.png" height="20" alt="LinkedIn" /></a>&nbsp;&nbsp;<a href="https://x.com/osawereao" title="X" aria-label="X"><img src="https://cdn.simpleicons.org/x/6B7280" height="20" alt="X" /></a>&nbsp;&nbsp;<a href="https://www.instagram.com/osawereao" title="Instagram" aria-label="Instagram"><img src="https://cdn.simpleicons.org/instagram/6B7280" height="20" alt="Instagram" /></a>&nbsp;&nbsp;<a href="https://www.tiktok.com/@osawereao" title="TikTok" aria-label="TikTok"><img src="https://cdn.simpleicons.org/tiktok/6B7280" height="20" alt="TikTok" /></a>&nbsp;&nbsp;<a href="https://www.youtube.com/@osawereao" title="YouTube" aria-label="YouTube"><img src="https://cdn.simpleicons.org/youtube/6B7280" height="20" alt="YouTube" /></a>

## Support

- 🐛 [Issues](https://github.com/oe2i/packagerr/issues)

---

Copyright © 2026 [Oe2i™](https://oe2i.com).
