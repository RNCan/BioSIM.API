# plot a graphic of gypsy moth phenology model

## Description

call the BioSIM API with the gypsy moth phenology model and create a graphic of some stages

## Usage

```r
PlotGypsyMoth(Loc = NULL, Year = NULL)
```

## Arguments

* `Loc`: data.frame with columns: Name, Latitude (decimal °), Longitude (decimal °) and optionally Elevation (meters). If elevation is absent, relies on a digital elevation model SRTM30. Lac Epaule (QC) by default.
* `Year`: year of the simulation. Last year by default.

## Examples

```r
PlotGypsyMoth()
```

