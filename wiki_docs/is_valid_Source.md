# Utility function to verify location

## Description

Utility function to verify location

## Usage

```r
is_valid_Source(Source, stopOnError = TRUE)
```

## Arguments

* `Source`: either FromObservation or FromNormals.
* `stopOnError`: stop the script if an error occured

## Value

NULL if valid, error message list otherwise.

## Examples

```r
is_valid_Source( "FromObservation" );#valid Source
is_valid_Source( "FromSky", FALSE );#invalid Source
```

