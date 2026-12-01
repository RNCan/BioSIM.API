# Utility function to verify location

## Description

Utility function to verify location

## Usage

```r
is_valid_RCP(RCP, stopOnError = TRUE)
```

## Arguments

* `RCP`: an representative concentration pathway. Must be one of the following: 4_5 or 8_5. 4_5 by default.
* `stopOnError`: stop the script if an error occured

## Value

NULL if valid, error message list otherwise.

## Examples

```r
is_valid_RCP( "8_5" );#valid RCP
is_valid_RCP( "2_1", FALSE );#invalid RCP
```

