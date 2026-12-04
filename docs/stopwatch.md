# Stopwatch

This package includes [`symfony/stopwatch`](https://symfony.com/doc/current/components/stopwatch.html) (`^8.2`) for lightweight code timing and profiling.

## Basic Usage

```php
<?php

declare(strict_types=1);

use Symfony\Component\Stopwatch\Stopwatch;

$stopwatch = new Stopwatch();

$stopwatch->start('import');
// ... code to measure ...
$event = $stopwatch->stop('import');

$durationMs = $event->getDuration(); // in milliseconds
$memoryBytes = $event->getMemory();  // peak memory in bytes
```

## Laps & Sections

Use `lap()` to record intermediate timings within an active event, or `openSection()` / `stopSection()` to group related events:

```php
$stopwatch->start('batch');

// Phase 1
$stopwatch->lap('batch');

// Phase 2
$event = $stopwatch->stop('batch');

foreach ($event->getPeriods() as $period) {
    // $period->getDuration()
}
```
