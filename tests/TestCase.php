<?php

declare(strict_types=1);

namespace Oe2i\Packager\Tests;

use Oe2i\Packager\Providers\PackagerServiceProvider;
use Orchestra\Testbench\TestCase as Orchestra;

abstract class TestCase extends Orchestra
{
    /**
     * @return array<int, class-string>
     */
    protected function getPackageProviders($app): array
    {
        return [
            PackagerServiceProvider::class,
        ];
    }
}
