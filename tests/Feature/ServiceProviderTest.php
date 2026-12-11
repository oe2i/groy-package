<?php

declare(strict_types=1);

use Oe2i\Packager\Providers\PackagerServiceProvider;

it('boots the package service provider', function (): void {
    expect(app()->getProvider(PackagerServiceProvider::class))
        ->toBeInstanceOf(PackagerServiceProvider::class);
});
