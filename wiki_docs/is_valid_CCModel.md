# Utility function to verify location

## Description

Utility function to verify location

## Usage

```r
is_valid_CCModel(CCModel, stopOnError = TRUE)
```

## Arguments

* `CCModel`: must be one of the following: Hadley, RCM4 or GCM4. RCM4 by default.
* `stopOnError`: stop the script if an error occured

## Value

NULL if valid, error message list otherwise.

## Examples

```r
is_valid_CCModel( "Hadley" );#valid CCModel
is_valid_CCModel( "Stop", FALSE );#invalid CCModel
```

