# AGENTS.md

This is `oe2i/groy-package`, an opinionated Laravel 13 package starter kit (PHP 8.5+).

## Project Structure
- `src/` — Package source code (PSR-4 namespace `Groy\Package\`).
- `tests/` — Pest 5 test suite using Orchestra Testbench (`Groy\Package\Tests\`).
- `config/` — Publishable package configuration.
- `scripts/` — Helper scripts (`configure.php`, `release.php`).

## Coding Standards & Verification
- **PHP:** 8.5+, `declare(strict_types=1);`, full type declarations.
- **Formatting:** Laravel Pint (`pint.json` uses `laravel` preset). `.githooks/pre-commit` formats staged PHP files automatically.
- **Static Analysis:** PHPStan / Larastan at `level: max` (`phpstan.neon`).
- **Refactoring:** Rector (`rector.php`) with Laravel 13 & PHP 8.5 sets.
- **Typo Checking:** Peck (`peck.json`).

Run checks via Composer scripts:
```bash
composer oe:test       # Profanity, type coverage (min 90%), Pest + coverage, Pint, PHPStan
composer oe:ci         # Full CI check
composer oe:dirty      # Run Pest on uncommitted changes
composer oe:mutate     # Run Pest mutation testing
composer oe:pint       # Format code with Pint
composer oe:stan       # Run PHPStan
composer oe:rector-dry # Dry-run Rector
```

## Git & Releases
- **Default branch:** `main` (active development).
- **Release branch:** `spartan` (`composer oe:push-spartan` runs `oe:ci` before pushing).
- **Releases:** `composer release -- <major|minor|patch> [--alpha|--beta|--rc]` from `spartan`, or merge a PR to `main` with `[release:major|minor|patch]` in the title/body.
