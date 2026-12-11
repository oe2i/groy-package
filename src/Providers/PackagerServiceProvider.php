<?php

declare(strict_types=1);

namespace Oe2i\Packager\Providers;

use Illuminate\Support\ServiceProvider;

class PackagerServiceProvider extends ServiceProvider
{
    public function register(): void
    {
        $this->mergeConfigFrom(__DIR__.'/../../config/packager.php', 'packager');
    }

    public function boot(): void
    {
        if ($this->app->runningInConsole()) {
            $this->publishes([
                __DIR__.'/../../config/packager.php' => config_path('packager.php'),
            ], 'packager-config');
        }
    }
}
