# Return the monthly normals for a period

## Description

Return the monthly normals for a period

## Usage

```r
BioSIMNormals(
  Loc,
  Period = "1991_2020",
  NbNN = 4,
  CCModel = "RCM4",
  RCP = "4_5"
)
```

## Arguments

* `Loc`: data.frame with columns: Name, Latitude (decimal °), Longitude (decimal °) and optionnally Elevation (meters). If elevation is abscent, relies on a digital elevation model SRTM30.
* `Period`: one of the following: 1951_1980, 1961_1990, 1971_2000, 1981_2010, 1991_2020, 2001_2030, 2011_2040, 2021_2050, 2031_2060, 2041_2070, 2051_2080, 2061_2090, 2071_2100. 1991_2020 by default.
* `NbNN`: an integer between 1 and 35. This parameter sets the number of nearest neighbor (NN) climate stations to be used
* `CCModel`: must be one of the following: Hadley, RCM4 or GCM4. RCM4 by default.
* `RCP`: an representative concentration pathway. Must be one of the following: 4_5 or 8_5. 4_5 by default.Note: RCP and CCModel parameters are only used if the period is later than the current period (1991_2020).

## Value

a data.frame object

## Examples

```r
Loc <- data.frame( KeyID=1, Name="Reservoir Gouin", Latitude=48.5, Longitude=-74.5);

BioSIMNormals(Loc, "1981_2010")
```

