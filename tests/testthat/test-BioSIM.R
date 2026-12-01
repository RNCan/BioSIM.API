###################################
# Tests for the BioSIM.API
# Rémi Saint-Amant  2026-11-28
# from
# Mathieu Fortin 	Nov 2019
###################################



test_that("Testing is_valid_location work properly", {
  expect_error(is_valid_location())
  expect_error(is_valid_location(""))
  expect_error(is_valid_location(data.frame(Name="",Latitude=NA,Longitude=0)))
  expect_error(is_valid_location(data.frame(Name="",Latitude=0,Longitude=NA)))
  expect_error(is_valid_location(data.frame(Name="",Latitude=-99,Longitude=0)))
  expect_error(is_valid_location(data.frame(Name="",Latitude=45,Longitude=-360)))
  expect_error(is_valid_location(data.frame(Name="",Latitude=40,Longitude=-179, Elevation=123456)))
  expect_no_error(is_valid_location(data.frame(Name="",Latitude=0,Longitude=0)))
  expect_no_error(is_valid_location(data.frame(Name="",Latitude=0,Longitude=0,Elevation=NA)))
  expect_no_error(is_valid_location(data.frame(Name="",Latitude=45,Longitude=-70, Elevation=0)))
  expect_no_error(is_valid_location(data.frame(Name="",Latitude=45,Longitude=-70, Elevation=-20)))
});



test_that("Testing is_valid_period work properly", {
  expect_error(is_valid_period(""))
  expect_error(is_valid_period("1278"), "Invalid Normals period. Normals period is composed of 2 years separate by underscore. Ex 1991_2020.")
  expect_error(is_valid_period("1234+5678"), "Invalid Normals period. Normals period is composed of 2 years separate by underscore. Ex 1991_2020.")
  expect_error(is_valid_period("1982_1972"), "Invalid Normals period. Normals have must have 30 years. Ex 1991_2020.")
  expect_error(is_valid_period("1962_1991"), "Invalid Normals period. First year - 1 and last year must be divide by 10. Ex 1991_2020.")
  expect_error(is_valid_period("1990_1961"), "Invalid Normals period. Normals have must have 30 years. Ex 1991_2020.")
  expect_error(is_valid_period("1941_1970"), "Invalid Normals period. First year must be greater than 1951 and last year must be lesser than 2100. Ex 1991_2020.")
  expect_no_error(is_valid_period("1951_1980"))
  expect_no_error(is_valid_period("1991_2020"))
  expect_no_error(is_valid_period("2071_2100"))
});



Loc <- data.frame( KeyID=1, Name="Reservoir Gouin", Latitude=48.5, Longitude=-74.5, Elevation=300);
output <- BioSIMExecute(Loc, 1990, 1990, "DegreeDay_Annual" );

test_that("Testing that one elevation with NA are properly processed", {
  expect_equal(output$DD, 2316.40, tolerance = 1E-2)
});


Loc <- data.frame( KeyID=1, Name="Reservoir Gouin", Latitude=48.5, Longitude=-74.5, Elevation=NA);
output <- BioSIMExecute(Loc, 1990, 1990, "DegreeDay_Annual" );

test_that("Testing that elevation=NA are properly processed", {
  expect_equal(output$DD, 2197.75, tolerance = 1E-2)
});


Loc <- data.frame( KeyID=1, Name="Reservoir Gouin", Latitude=48.5, Longitude=-74.5);
output <- BioSIMExecute(Loc, 1990, 1990, "DegreeDay_Annual" );

test_that("Testing that missing elevation column properly processed", {
  expect_equal(output$DD, 2197.75, tolerance = 1E-2)
});



Loc <- data.frame( KeyID=1:3, Name=paste("Reservoir Gouin",1:3), Latitude= c(48.5,49,50), Longitude=c(-74.5,-73,-72), Elevation = c(300,NA,200));
output <- BioSIMExecute(Loc, 1990, 1990, "DegreeDay_Annual" );

  
  
 
test_that("Testing that one elevation among others with NA are properly processed", {
  expect_equal(output[1,"DD"], 2316.40, tolerance = 1E-2)
  expect_equal(output[2,"DD"], 2232.85, tolerance = 1E-2)
  expect_equal(output[3,"DD"], 2214.65, tolerance = 1E-2)
});



 
Loc <- data.frame( KeyID=1:3, Name=paste("Reservoir Gouin",1:3), Latitude= c(48.5,49,50), Longitude=c(-74.5,-73,-72), Elevation = NA);
output <- BioSIMExecute(Loc, 1990, 1990, "DegreeDay_Annual" );
 
 


test_that("Testing that all the elevations with NA are properly processed", {
  expect_equal(output[1,"DD"], 2197.75, tolerance = 1E-2)
  expect_equal(output[2,"DD"], 2232.85, tolerance = 1E-2)
  expect_equal(output[3,"DD"], 1957.85, tolerance = 1E-2)
});


Loc <- data.frame( KeyID=1:3, Name=paste("Reservoir Gouin",1:3), Latitude= c(48.5,49,50), Longitude=c(-74.5,-73,-72));
output <- BioSIMExecute(Loc, 1990, 1990, "DegreeDay_Annual" );

test_that("Testing that many locations with mising elevations column are properly processed", {
  expect_equal(output[1,"DD"], 2197.75, tolerance = 1E-2)
  expect_equal(output[2,"DD"], 2232.85, tolerance = 1E-2)
  expect_equal(output[3,"DD"], 1957.85, tolerance = 1E-2)
});




loc_str <- "KeyID,Name,Latitude,Longitude,Elevation
1,Quebec,46.87,-71.25,114
2,Sorel,46.03,-73.12,15";

Loc <- read.csv(text=loc_str);


normals	<- BioSIMNormals(Loc, "1981_2010")
N <- aggregate(.~Name,normals[,c("Name","TMIN_MN","TMAX_MN","PRCP_TT" )],FUN=mean);


test_that("Testing that 1981-2010 annual normals for Quebec and Sorel can be properly retrieved", {
  expect_equal(N[which(N$Name == "Quebec"),"TMIN_MN"], -0.2083, tolerance = 1E-2)
  expect_equal(N[which(N$Name == "Quebec"),"TMAX_MN"], 9.25833, tolerance = 1E-2)
  expect_equal(N[which(N$Name == "Quebec"),"PRCP_TT"], 109.916, tolerance = 1E-2)
  expect_equal(N[which(N$Name == "Sorel"),"TMIN_MN"], 1.616666, tolerance = 1E-2)
  expect_equal(N[which(N$Name == "Sorel"),"TMAX_MN"], 11.29166, tolerance = 1E-2)
  expect_equal(N[which(N$Name == "Sorel"),"PRCP_TT"], 86.11667, tolerance = 1E-2)
});

normals <- BioSIMNormals(Loc, "1971_2000")
N <- aggregate(.~Name,normals[,c("Name","TMIN_MN","TMAX_MN","PRCP_TT" )],FUN=mean);



test_that("Testing that 1971-2000 annual normals for Quebec and Sorel can be properly retrieved", {
  expect_equal(N[which(N$Name == "Quebec"),"TMIN_MN"],-0.4750, tolerance = 1E-2)
  expect_equal(N[which(N$Name == "Quebec"),"TMAX_MN"],9.07500, tolerance = 1E-2)
  expect_equal(N[which(N$Name == "Quebec"),"PRCP_TT"],107.566, tolerance = 1E-2)
  expect_equal(N[which(N$Name == "Sorel"),"TMIN_MN"], 0.99166, tolerance = 1E-2)
  expect_equal(N[which(N$Name == "Sorel"),"TMAX_MN"], 10.9833, tolerance = 1E-2)
  expect_equal(N[which(N$Name == "Sorel"),"PRCP_TT"], 81.5583, tolerance = 1E-2)
})


normals <- BioSIMNormals(Loc, "1961_1990")
N <- aggregate(.~Name,normals[,c("Name","TMIN_MN","TMAX_MN","PRCP_TT" )],FUN=mean);



test_that("Testing that 1961-1990 annual normals for Quebec and Sorel can be properly retrieved", {
  expect_equal(N[which(N$Name == "Quebec"),"TMIN_MN"],-0.7833, tolerance = 1E-2)
  expect_equal(N[which(N$Name == "Quebec"),"TMAX_MN"],9.05000, tolerance = 1E-2)
  expect_equal(N[which(N$Name == "Quebec"),"PRCP_TT"],103.100, tolerance = 1E-2)
  expect_equal(N[which(N$Name == "Sorel"),"TMIN_MN"], 0.58333, tolerance = 1E-2)
  expect_equal(N[which(N$Name == "Sorel"),"TMAX_MN"], 10.8916, tolerance = 1E-2)
  expect_equal(N[which(N$Name == "Sorel"),"PRCP_TT"], 78.9750, tolerance = 1E-2)
})


normals <- BioSIMNormals(Loc, "1951_1980")
N <- aggregate(.~Name,normals[,c("Name","TMIN_MN","TMAX_MN","PRCP_TT" )],FUN=mean);


test_that("Testing that 1951-1980 annual normals for Quebec and Sorel can be properly retrieved", {
  expect_equal(N[which(N$Name == "Quebec"),"TMIN_MN"],-0.80833, tolerance = 1E-2)
  expect_equal(N[which(N$Name == "Quebec"),"TMAX_MN"],8.958333, tolerance = 1E-2)
  expect_equal(N[which(N$Name == "Quebec"),"PRCP_TT"],99.85000, tolerance = 1E-2)
  expect_equal(N[which(N$Name == "Sorel"),"TMIN_MN"], 0.650000, tolerance = 1E-2)
  expect_equal(N[which(N$Name == "Sorel"),"TMAX_MN"], 10.85833, tolerance = 1E-2)
  expect_equal(N[which(N$Name == "Sorel"),"PRCP_TT"], 79.15833, tolerance = 1E-2)
})


normals <- BioSIMNormals(Loc, "1951_1980", CCModel="Hadley", RCP="8_5")
N <- aggregate(.~Name,normals[,c("Name","TMIN_MN","TMAX_MN","PRCP_TT" )],FUN=mean);


test_that("Testing that 2061-2090 annual normals under RCP 8.5 and climate model Hadley for Quebec and Sorel can be properly retrieved", {
  expect_equal(N[which(N$Name == "Quebec"),"TMIN_MN"],-0.80833, tolerance = 1E-2)
  expect_equal(N[which(N$Name == "Quebec"),"TMAX_MN"],8.958333, tolerance = 1E-2)
  expect_equal(N[which(N$Name == "Quebec"),"PRCP_TT"],99.85000, tolerance = 1E-2)
  expect_equal(N[which(N$Name == "Sorel"),"TMIN_MN"], 0.650000, tolerance = 1E-2)
  expect_equal(N[which(N$Name == "Sorel"),"TMAX_MN"], 10.85833, tolerance = 1E-2)
  expect_equal(N[which(N$Name == "Sorel"),"PRCP_TT"], 79.15833, tolerance = 1E-2)
})


degreeDays <- BioSIMExecute(Loc, 1994, 2002, "DegreeDay_Annual")

test_that("Testing degree-days between 1994 and 2004 for Quebec and Sorel can be properly retrieved", {
  expect_equal(degreeDays[which(degreeDays$Name == "Quebec" & degreeDays$Year == 1994),"DD"], 2821.75, tolerance = 1E-2)
  expect_equal(degreeDays[which(degreeDays$Name == "Quebec" & degreeDays$Year == 1995),"DD"], 2839.20, tolerance = 1E-2)
  expect_equal(degreeDays[which(degreeDays$Name == "Quebec" & degreeDays$Year == 1996),"DD"], 2757.25, tolerance = 1E-2)
  expect_equal(degreeDays[which(degreeDays$Name == "Quebec" & degreeDays$Year == 1997),"DD"], 2544.55, tolerance = 1E-2)
  expect_equal(degreeDays[which(degreeDays$Name == "Quebec" & degreeDays$Year == 1998),"DD"], 2897.65, tolerance = 1E-2)
  expect_equal(degreeDays[which(degreeDays$Name == "Quebec" & degreeDays$Year == 1999),"DD"], 2961.85, tolerance = 1E-2)
  expect_equal(degreeDays[which(degreeDays$Name == "Quebec" & degreeDays$Year == 2000),"DD"], 2700.50, tolerance = 1E-2)
  expect_equal(degreeDays[which(degreeDays$Name == "Quebec" & degreeDays$Year == 2001),"DD"], 2940.70, tolerance = 1E-2)
  expect_equal(degreeDays[which(degreeDays$Name == "Quebec" & degreeDays$Year == 2002),"DD"], 2720.30, tolerance = 1E-2)
  expect_equal(degreeDays[which(degreeDays$Name == "Sorel" & degreeDays$Year == 1994),"DD"], 3312.85, tolerance = 1E-2)
  expect_equal(degreeDays[which(degreeDays$Name == "Sorel" & degreeDays$Year == 1995),"DD"], 3382.15, tolerance = 1E-2)
  expect_equal(degreeDays[which(degreeDays$Name == "Sorel" & degreeDays$Year == 1996),"DD"], 3258.50, tolerance = 1E-2)
  expect_equal(degreeDays[which(degreeDays$Name == "Sorel" & degreeDays$Year == 1997),"DD"], 3064.30, tolerance = 1E-2)
  expect_equal(degreeDays[which(degreeDays$Name == "Sorel" & degreeDays$Year == 1998),"DD"], 3518.65, tolerance = 1E-2)
  expect_equal(degreeDays[which(degreeDays$Name == "Sorel" & degreeDays$Year == 1999),"DD"], 3659.80, tolerance = 1E-2)
  expect_equal(degreeDays[which(degreeDays$Name == "Sorel" & degreeDays$Year == 2000),"DD"], 3197.30, tolerance = 1E-2)
  expect_equal(degreeDays[which(degreeDays$Name == "Sorel" & degreeDays$Year == 2001),"DD"], 3524.25, tolerance = 1E-2)
  expect_equal(degreeDays[which(degreeDays$Name == "Sorel" & degreeDays$Year == 2002),"DD"], 3232.50, tolerance = 1E-2)
})


growingSeason <- BioSIMExecute(Loc, 1994, 2002, "GrowingSeason")

test_that("Testing growing season between 1994 and 2004 for Quebec and Sorel can be properly retrieved", {
  expect_equal(growingSeason[which(growingSeason$Name == "Quebec" & growingSeason$Year == 1994),"Length"], 174, tolerance = 1E-2)
  expect_equal(growingSeason[which(growingSeason$Name == "Quebec" & growingSeason$Year == 1995),"Length"], 187, tolerance = 1E-2)
  expect_equal(growingSeason[which(growingSeason$Name == "Quebec" & growingSeason$Year == 1996),"Length"], 171, tolerance = 1E-2)
  expect_equal(growingSeason[which(growingSeason$Name == "Quebec" & growingSeason$Year == 1997),"Length"], 172, tolerance = 1E-2)
  expect_equal(growingSeason[which(growingSeason$Name == "Quebec" & growingSeason$Year == 1998),"Length"], 179, tolerance = 1E-2)
  expect_equal(growingSeason[which(growingSeason$Name == "Quebec" & growingSeason$Year == 1999),"Length"], 162, tolerance = 1E-2)
  expect_equal(growingSeason[which(growingSeason$Name == "Quebec" & growingSeason$Year == 2000),"Length"], 171, tolerance = 1E-2)
  expect_equal(growingSeason[which(growingSeason$Name == "Quebec" & growingSeason$Year == 2001),"Length"], 189, tolerance = 1E-2)
  expect_equal(growingSeason[which(growingSeason$Name == "Quebec" & growingSeason$Year == 2002),"Length"], 170, tolerance = 1E-2)
  expect_equal(growingSeason[which(growingSeason$Name == "Sorel" & growingSeason$Year == 1994),"Length"], 220, tolerance = 1E-2)
  expect_equal(growingSeason[which(growingSeason$Name == "Sorel" & growingSeason$Year == 1995),"Length"], 205, tolerance = 1E-2)
  expect_equal(growingSeason[which(growingSeason$Name == "Sorel" & growingSeason$Year == 1996),"Length"], 209, tolerance = 1E-2)
  expect_equal(growingSeason[which(growingSeason$Name == "Sorel" & growingSeason$Year == 1997),"Length"], 184, tolerance = 1E-2)
  expect_equal(growingSeason[which(growingSeason$Name == "Sorel" & growingSeason$Year == 1998),"Length"], 234, tolerance = 1E-2)
  expect_equal(growingSeason[which(growingSeason$Name == "Sorel" & growingSeason$Year == 1999),"Length"], 218, tolerance = 1E-2)
  expect_equal(growingSeason[which(growingSeason$Name == "Sorel" & growingSeason$Year == 2000),"Length"], 200, tolerance = 1E-2)
  expect_equal(growingSeason[which(growingSeason$Name == "Sorel" & growingSeason$Year == 2001),"Length"], 216, tolerance = 1E-2)
  expect_equal(growingSeason[which(growingSeason$Name == "Sorel" & growingSeason$Year == 2002),"Length"], 173, tolerance = 1E-2)
})

degreeDays <- BioSIMExecute(Loc, 2017, 2021,"DegreeDay_Annual", CCModel = "GCM4", RCP = "8_5")

test_that("Testing degree-days between 2017 and 2021 under RCP 8.5 and climate model GCM4 for Quebec and Sorel can be properly retrieved", {
  expect_equal(degreeDays[which(degreeDays$Name == "Quebec" & degreeDays$Year == 2017),"DD"], 2847.35, tolerance = 1E-2)
  expect_equal(degreeDays[which(degreeDays$Name == "Quebec" & degreeDays$Year == 2018),"DD"], 2736.05, tolerance = 1E-2)
  expect_equal(degreeDays[which(degreeDays$Name == "Quebec" & degreeDays$Year == 2019),"DD"], 2596.30, tolerance = 1E-2)
  expect_equal(degreeDays[which(degreeDays$Name == "Quebec" & degreeDays$Year == 2020),"DD"], 2789.90, tolerance = 1E-2)
  expect_equal(degreeDays[which(degreeDays$Name == "Quebec" & degreeDays$Year == 2021),"DD"], 3175.35, tolerance = 1E-2)
  expect_equal(degreeDays[which(degreeDays$Name == "Sorel" & degreeDays$Year == 2017),"DD"], 3552.60, tolerance = 1E-2)
  expect_equal(degreeDays[which(degreeDays$Name == "Sorel" & degreeDays$Year == 2018),"DD"], 3454.60, tolerance = 1E-2)
  expect_equal(degreeDays[which(degreeDays$Name == "Sorel" & degreeDays$Year == 2019),"DD"], 3283.70, tolerance = 1E-2)
  expect_equal(degreeDays[which(degreeDays$Name == "Sorel" & degreeDays$Year == 2020),"DD"], 3539.65, tolerance = 1E-2)
  expect_equal(degreeDays[which(degreeDays$Name == "Sorel" & degreeDays$Year == 2021),"DD"], 3803.15, tolerance = 1E-2)
})



Params <- BioSIMModelDefaultParameters("DegreeDay_Annual");
Params$LowerThreshold <- 5;
degreeDays <- BioSIMExecute(Loc, 2017, 2018, "DegreeDay_Annual", Params=Params);

test_that("Testing degree-days above 5C in 2017 and 2018 can be properly retrieved", {
  expect_equal(degreeDays[which(degreeDays$Name == "Quebec" & degreeDays$Year == 2017),"DD"], 1797.35, tolerance = 1E-2)
  expect_equal(degreeDays[which(degreeDays$Name == "Quebec" & degreeDays$Year == 2018),"DD"], 1777.05, tolerance = 1E-2)
  expect_equal(degreeDays[which(degreeDays$Name == "Sorel" & degreeDays$Year == 2017),"DD"], 2396.45, tolerance = 1E-2)
  expect_equal(degreeDays[which(degreeDays$Name == "Sorel" & degreeDays$Year == 2018),"DD"], 2390.85, tolerance = 1E-2)
})


degreeDays <- BioSIMExecute(Loc, 2017, 2018, "DegreeDay_Annual", Params=Params, NbNN=20);

test_that("Testing degree-days above 5C in 2017 and 2018 for 20 nearest neighbours", {
  expect_equal(degreeDays[which(degreeDays$Name == "Quebec" & degreeDays$Year == 2017),"DD"],1817.95, tolerance = 1E-2)
  expect_equal(degreeDays[which(degreeDays$Name == "Quebec" & degreeDays$Year == 2018),"DD"],1794.75, tolerance = 1E-2)
  expect_equal(degreeDays[which(degreeDays$Name == "Sorel" & degreeDays$Year == 2017),"DD"], 2396.45, tolerance = 1E-2)
  expect_equal(degreeDays[which(degreeDays$Name == "Sorel" & degreeDays$Year == 2018),"DD"], 2390.85, tolerance = 1E-2)
})



#BioSIMclient.config(forceClimateGenerationEnabled = T, nbNearestNeighbours = 4)


Climatic_Annual <- BioSIMExecute(Loc, 1981, 2010, "Climatic_Annual", Source = "FromNormals", Rep=30 )

test_that("Testing that we get 120 observations", {
  expect_equal(nrow(Climatic_Annual), 1800)
})

D <- aggregate(.~Name,Climatic_Annual[,c("Name", "MeanTmin", "MeanTmax", "TotalPrcp")],FUN=mean);
#D$TotalPrcp = D$TotalPrcp*12



normals <- BioSIMNormals(Loc, "1981_2010")
N <- aggregate(.~Name,normals[,c("Name","TMIN_MN","TMAX_MN","PRCP_TT" )],FUN=mean);
N$PRCP_TT = N$PRCP_TT*12



test_that("Testing that temperatures do not differ by more than 0.2 °C", {
  expect_lt(max(abs(D[,c("MeanTmin", "MeanTmax")] - N[,c("TMIN_MN", "TMAX_MN")])), 0.2)
})

test_that("Testing that precipitation does not differ by more than 60 mm", {
  expect_lt(max(abs(D$TotalPrcp - N$PRCP_TT)), 60)
})



ClimaticQc_Annual <- BioSIMExecute(Loc, 2020, 2021, "ClimaticQc_Annual", Rep=2, RepModel=2)
nrow(ClimaticQc_Annual)

test_that("Testing that we get 16 observations when simulating 2 locations x 2 years x 2 rep x 2 repModel", {
  expect_equal(nrow(ClimaticQc_Annual), 16)
})


modelList <- BioSIMModelList()

for (model in modelList) 
{
  Params <- BioSIMModelDefaultParameters(model)
  test_that(paste("Testing that default parameters can be retrieved for", model), {
    expect_true(!is.null(Params))
  })
}



Loc = data.frame( KeyID = 1, Name=" Kitimat-Stikine", Latitude = 56.34408, Longitude = -129.1691, Elevation = 1284.474);
FWI <- BioSIMExecute(Loc, 1991, 1991, "FWI_Daily")

test_that("Testing that FWI on July 11th makes sense", {
  expect_equal(FWI[which(FWI$Month == 7 & FWI$Day == 11),"ISI"], 6.49936e-05, tolerance = 1E-05)
})


# From=2005
# To=2006
# ModelName='ClimaticQc_Annual'
# Params=NULL
# Source="FromObservation"
# Rep=2
# RepModel=2
# NbNN=4
# CCModel=NULL
# RCP=NULL 
