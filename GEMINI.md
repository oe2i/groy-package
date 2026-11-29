# GEMINI.md

Follow the project conventions in `AGENTS.md`:
- Target PHP 8.5+ and Laravel 13+ with Orchestra Testbench for package tests.
- Keep `src/` and `tests/` compliant with PHPStan (`level: max`), Pint (`laravel` preset), Rector, and Pest type coverage (`>= 90%`).
- Verify changes with `composer oe:test` (or `composer oe:dirty` for quick iteration) before finishing.
