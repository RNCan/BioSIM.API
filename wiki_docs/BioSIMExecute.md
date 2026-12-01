# Generate a meteorological time series and apply a model.

## Description

This function generated a meteorological time series for some locations
and applies one model on this series. Default Climate CCModel and RCP 
are RCM4 and RCP45. CCModel and RCP parameters are only used if the period is later than the current period (1991_2020).

## Usage

```r
BioSIMExecute(
  Loc,
  From = NULL,
  To = NULL,
  ModelName = "Climatic_Daily",
  Params = NULL,
  Source = "FromObservation",
  Rep = 1,
  RepModel = 1,
  NbNN = 4,
  CCModel = NULL,
  RCP = NULL
)
```

## Arguments

* `Loc`: data.frame with columns: Name, Latitude (decimal °), Longitude (decimal °) and optionnally Elevation (meters). If elevation is abscent, relies on a digital elevation model SRTM30.
* `From`: the starting year of the period (inclusive). Actual year be default.
* `To`: the ending year of the period (inclusive). Actual year be default.
* `ModelName`: should be one of the character string returned by the BioSIMModelList function
* `Params`: list of parameters specific to the model. The default parameters can be obtained through the function BioSIMModelDefaultParameters.
* `Source`: either FromObservation or FromNormals. The default value is FromObservation until the end of the 
forecast period (usually 16 days after present time) and FromNormals for future time. 
If the user wants to reproduce the variability of past dates, then this parameter should be set to FromNormals.
* `Rep`: number of replicates of generated weather. If the source parameter was set to FromObservation, the series until present time will be similar across the replicates. 1 by default.
* `RepModel`: number of replicates on the model end. 1 by default.
* `NbNN`: an integer between 1 and 35. This parameter sets the number of nearest neighbor (NN) climate stations to be used 
in the Local Gradient Inverse Distance Square (LGIDS) estimation of the climate variables for a particular location. 4 by default.
* `CCModel`: must be one of the following: Hadley, RCM4 or GCM4. RCM4 by default.
* `RCP`: an representative concentration pathway. Must be one of the following: 4_5 or 8_5. 4_5 by default.

## Value

a data.frame objects

## Examples

```r
loc_str="KeyID,Name,Latitude,Longitude,Elevation
1,Ithaca,42.45296466174611,-76.47329438357355,260
2,Albany,42.65127960460768, -73.64414612631872,174
"

Loc <- read.csv(text=loc_str);

Params <- BioSIMModelDefaultParameters("DegreeDay_Annual");
Params$LowerThreshold = 5;
BioSIMExecute(Loc, 2017, 2021, "DegreeDay_Annual", Params)
```

