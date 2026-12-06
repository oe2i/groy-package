<?php

declare(strict_types=1);

namespace Oe2i\Package\Providers;

use Illuminate\Support\ServiceProvider;

class PackageServiceProvider extends ServiceProvider
{
    public function register(): void
    {
        $this->mergeConfigFrom(__DIR__.'/../../config/package.php', 'package');
    }

    public function boot(): void
    {
        if ($this->app->runningInConsole()) {
            $this->publishes([
                __DIR__.'/../../config/package.php' => config_path('package.php'),
            ], 'package-config');
        }
    }
}
