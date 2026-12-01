# Utility function to verify location

## Description

Utility function to verify location

## Usage

```r
is_valid_location(Loc, stopOnError = TRUE)
```

## Arguments

* `Loc`: data.frame with columns: Name, Latitude (decimal °), Longitude (decimal °) and optionnally Elevation (meters). 
If elevation is abscent, relies on a digital elevation model SRTM30.
* `stopOnError`: stop the script if an error occured

## Value

NULL if valid, error message list otherwise.

## Examples

```r
loc_str="KeyID,Name,Latitude,Longitude,Elevation
1,Ithaca,-125,-76.4733,260
2,Albany,42.6512,250,NA
3,Test,42.6512,-75,-450
"

is_valid_location( read.csv(text=loc_str), stopOnError=FALSE );
```

