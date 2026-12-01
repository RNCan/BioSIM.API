# Utility function to verify location

## Description

Utility function to verify location

## Usage

```r
is_valid_period(Period, stopOnError = TRUE)
```

## Arguments

* `Period`: one of the following: 1951_1980, 1961_1990, 1971_2000, 1981_2010, 1991_2020, 2001_2030, 2011_2040, 2021_2050, 2031_2060, 2041_2070, 2051_2080, 2061_2090, 2071_2100. 1991_2020 by default.
* `stopOnError`: stop the script if an error occured

## Value

NULL if valid, error message list otherwise.

## Examples

```r
is_valid_period( "1961_1990" );#valid period
is_valid_period( "1961-1990", FALSE );#invalid period
```

