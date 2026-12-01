# plot a graphic of spruce budwrom phenology model

## Description

call the BioSIM API with the spruce budwrom phenology model and create a graphic of some stages

## Usage

```r
PlotSpruceBudworm(Loc = NULL, Year = NULL)
```

## Arguments

* `Loc`: data.frame with columns: Name, Latitude (decimal °), Longitude (decimal °) and optionnally Elevation (meters). If elevation is abscent, relies on a digital elevation model SRTM30. Lac Epaule (QC) by default.
* `Year`: year of the simulation. Last year by default.

## Examples

```r
PlotSpruceBudworm()
```

