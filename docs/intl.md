# Intl

This package includes [`symfony/intl`](https://symfony.com/doc/current/components/intl.html) (`^8.2`) for locale-aware ICU data (countries, currencies, languages, scripts, and timezones).

## Basic Usage

```php
<?php

declare(strict_types=1);

use Symfony\Component\Intl\Countries;
use Symfony\Component\Intl\Currencies;
use Symfony\Component\Intl\Languages;
use Symfony\Component\Intl\Timezones;

// Country names & codes
$countryName = Countries::getName('NG');        // "Nigeria"
$frenchName = Countries::getName('NG', 'fr');   // "Nigéria"
$allCountries = Countries::getNames();          // ['AF' => 'Afghanistan', ...]

// Currency names & symbols
$currencyName = Currencies::getName('USD');     // "US Dollar"
$symbol = Currencies::getSymbol('EUR');         // "€"

// Languages & timezones
$language = Languages::getName('en');           // "English"
$timezone = Timezones::getName('Africa/Lagos'); // "West Africa Time (Lagos)"
```

## Validation

You can check whether a code exists before looking it up:

```php
Countries::exists('NG');   // true
Currencies::exists('NGN'); // true
Languages::exists('en');   // true
```
