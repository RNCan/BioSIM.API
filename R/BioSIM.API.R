#####################################################################
# 
# Version     Date	      Autor             Notes
# 0.1.3       2026-12-01  Rémi Saint-Amant  Add help and wiki
# 0.1.2       2026-11-28  Rémi Saint-Amant  as R Package
# 0.1.1       2026-09-09  Rémi Saint-Amant  Creation



#'
#' Utility function to convert default parameter list into input parameters string
#' @param Params list of name:value to convert
#'
#' @return formated text for API parameters input
#'
#' @export
convert_param_to_string <- function(Params)
{
	raw_sting <- ""
	for (name in names(Params)) 
	{
			
		value <- Params[[name]]
		if(nchar(value)>0)
		{
			if(nchar(raw_sting)>0)
				raw_sting <- paste0(raw_sting,"+")
		
			raw_sting <- paste0( raw_sting, paste0(name, ":", value))
		}
	}
	
	return (raw_sting)
}

#'
#' Utility function to verify location
#' @param Loc data.frame with columns: Name, Latitude (decimal °), Longitude (decimal °) and optionnally Elevation (meters). 
#'     If elevation is abscent, relies on a digital elevation model SRTM30.
#' @param stopOnError stop the script if an error occured
#'
#' @return NULL if valid, error message list otherwise.
#' @examples
#'
#' loc_str="KeyID,Name,Latitude,Longitude,Elevation
#' 1,Ithaca,-125,-76.4733,260
#' 2,Albany,42.6512,250,NA
#' 3,Test,42.6512,-75,-450
#' "
#'
#' is_valid_location( read.csv(text=loc_str), stopOnError=FALSE );
#'
#' @export
is_valid_location <- function(Loc, stopOnError=TRUE)
{
	msg <- NULL;
	COL_NAMES <- c("Name", "Latitude", "Longitude", "Elevation");
	
	
	for (col_name in COL_NAMES) 
	{
		if (col_name %in% names(Loc))
		{
			if(col_name != "Name")
			{
				if( all(!is.na(Loc[,col_name])) )
				{
					test <- switch(
					col_name,
					"Latitude" = all(Loc$Latitude >= -90 & Loc$Latitude <= 90),
					"Longitude" = all(Loc$Longitude >= -180 & Loc$Longitude <= 180),
					"Elevation" = all(Loc$Elevation >= -200 & Loc$Elevation <= 10000, na.rm=TRUE)
					)
					if(!test)
						msg <- c(msg, paste0("Location ",col_name," is Invalid"));
				}else
				{
					if(col_name == "Elevation")
					{
						if( !all(Loc$Elevation >= -200 & Loc$Elevation <= 10000, na.rm=TRUE) )
							msg <- c(msg, paste0("Location Elevation is Invalid"));
					}else
					{
						msg <- c(msg, paste0("NA is not supported for location ", col_name));
					}
				}
			}		
		}else
		{
			if(col_name != "Elevation")
				msg <- c(msg, paste0("Invalid locations data.frame: ", col_name, " is missing"));
		}
	}	
	
	if(!is.null(msg) & stopOnError)
	{
		stop(paste(msg, collapse = "\n"), call. = FALSE);
	}
		
	return (msg);
}

#'
#' Utility function to verify location
#' @param Period one of the following: 1951_1980, 1961_1990, 1971_2000, 1981_2010, 1991_2020, 2001_2030, 2011_2040, 2021_2050, 2031_2060, 2041_2070, 2051_2080, 2061_2090, 2071_2100. 1991_2020 by default.
#' @param stopOnError stop the script if an error occured
#'
#' @return NULL if valid, error message list otherwise.
#' @examples
#'
#' is_valid_period( "1961_1990" );#valid period
#' is_valid_period( "1961-1990", FALSE );#invalid period
#'
#' @export
is_valid_period <- function(Period, stopOnError=TRUE)
{
	msg <- NULL;

	if( nchar(Period) == 9)
	{
		#Period="1961_1990"
		P = strsplit(Period,"_")[[1]];
		if( length(P) == 2)
		{
			P = as.numeric(P);
			#P[1] must be
			if((P[2] - P[1]+1) == 30)
			{
				if( (P[1]-1) %% 10 == 0 & P[2] %% 10 == 0)
				{
					if(P[1]<1951 | P[2] > 2100)
						msg <- "Invalid Normals period. First year must be greater than 1951 and last year must be lesser than 2100. Ex 1991_2020.";
				}else
				{
					msg <- "Invalid Normals period. First year - 1 and last year must be divide by 10. Ex 1991_2020.";
				}
			}else
			{
				msg <- "Invalid Normals period. Normals have must have 30 years. Ex 1991_2020.";
			}
		}else
		{
			msg <- "Invalid Normals period. Normals period is composed of 2 years separate by underscore. Ex 1991_2020.";
		}
		
	}else
	{
		msg <- "Invalid Normals period. Normals period is composed of 2 years separate by underscore. Ex 1991_2020.";
	}
	
	if(!is.null(msg) & stopOnError)
	{
		stop(paste(msg, collapse = "\n"), call. = FALSE);
	}
		
	return (msg);
}

#'
#' Utility function to verify location
#' @param CCModel must be one of the following: Hadley, RCM4 or GCM4. RCM4 by default.
#' @param stopOnError stop the script if an error occured
#'
#' @return NULL if valid, error message list otherwise.
#' @examples
#'
#' is_valid_CCModel( "Hadley" );#valid CCModel
#' is_valid_CCModel( "Stop", FALSE );#invalid CCModel
#'
#' @export
is_valid_CCModel <- function(CCModel, stopOnError=TRUE)
{
	msg <- NULL;

	CC_MODELS = c("Hadley", "RCM4", "GCM4");
	
	if( !is.null(CCModel) )
	{
		if( !(CCModel %in% CC_MODELS) )
		{
			msg <- paste0( "CCModel must be one of the following: ", paste(CC_MODELS, collapse=", "),".");
		}
		
		if(!is.null(msg) & stopOnError)
		{
			stop(paste(msg, collapse = "\n"), call. = FALSE);
		}
	}			
	
	return (msg);
}



#'
#' Utility function to verify location
#' @param RCP an representative concentration pathway. Must be one of the following: 4_5 or 8_5. 4_5 by default.
#' @param stopOnError stop the script if an error occured
#'
#' @return NULL if valid, error message list otherwise.
#' @examples
#'
#' is_valid_RCP( "8_5" );#valid RCP
#' is_valid_RCP( "2_1", FALSE );#invalid RCP
#'
#' @export
is_valid_RCP <- function(RCP, stopOnError=TRUE)
{
	msg <- NULL;
	
	RCPS = c("4_5","8_5");

	if( !is.null(RCP) )
	{
		if( !(RCP %in% RCPS) )
		{
			msg <- paste0( "RCP must be one of the following: ", paste(RCPS, collapse=", "), ".");
		}
		
		if(!is.null(msg) & stopOnError)
		{
			stop(paste(msg, collapse = "\n"), call. = FALSE);
		}
	}
	
	return (msg);
}

#' Utility function to verify location
#' @param Source either FromObservation or FromNormals. 
#' @param stopOnError stop the script if an error occured
#'
#' @return NULL if valid, error message list otherwise.
#' @examples
#'
#' is_valid_source( "FromObservation" );#valid Source
#' is_valid_source( "FromSky", FALSE );#invalid Source
#'
#' @export
is_valid_source <- function(Source, stopOnError=TRUE)
{
	msg <- NULL;
 
	SOURCES = c("FromObservation","FromNormals");

	if( !is.null(Source) )
	{
		if( !(Source %in% SOURCES) )
		{
			msg <- paste0( "Source must be one of the following: ", paste(SOURCES, collapse=", "), ".");
		}
		
		if(!is.null(msg) & stopOnError)
		{
			stop(paste(msg, collapse = "\n"), call. = FALSE);
		}
	}
	
	return (msg);
}




#####################################################################
#getting model list
#'
#' Return the list of models available in BioSIM
#'
#' Provide the list of model that can be used in BioSIM after generating
#' the climate for some locations.
#'
#' @examples
#' BioSIMModelList()
#'
#' @import httr2
#' @import jsonlite
#' @export
BioSIMModelList <- function()
{
	# 1. Create a GET request
	req <- request("http://repicea.dynu.net/BioSIM/BioSimModelList") |> 
	  req_url_query(format='json');


	# 2. Perform the request
	resp <- req_perform(req);

	# 3. Extract and parse JSON data
	model_list <- resp_body_json(resp, simplifyVector = TRUE);
	
	return(model_list);
}

#####################################################################
#Getting model help
#'
#' Provide help for a particular model
#'
#' @param ModelName should be one of the character string returned by the BioSIMModelList function
#'
#' @examples
#' BioSIMModelHelp("Spruce_Budworm_Biology")
#'
#' @import httr2
#' @import jsonlite
#' @export
BioSIMModelHelp <- function(ModelName) 
{
	# 1. Create a GET request
	req <- request("http://repicea.dynu.net/BioSIM/BioSimModelHelp") |> 
	  req_url_query(model=ModelName,format='json');

	# 2. Perform the request
	resp <- req_perform(req);

	# 3. Extract and parse JSON data
	model_help <- resp_body_json(resp, simplifyVector=TRUE);

	return(cat(model_help[[1]]));
}


#####################################################################
#Getting default parameters
#'
#' Provide default parameters for a particular model
#'
#' @param ModelName should be one of the character string returned by the BioSIMModelList function
#'
#' @examples
#' BioSIMModelDefaultParameters("Spruce_Budworm_Biology")
#'
#' @import httr2
#' @import jsonlite
#' @export
BioSIMModelDefaultParameters <- function(ModelName)
{

	param <- NULL;

	# 1. Create a GET request
	req <- request("http://repicea.dynu.net/BioSIM/BioSimModelDefaultParameters") |> 
	  req_url_query(model=ModelName, format='json');
	
	# 2. Perform the request
	resp <- tryCatch({req_perform(req)}, error=function(e) {})

	# 3. Extract and parse JSON data
	if( !is.null(resp))
	{		
		param <- resp_body_json(resp, simplifyVector=TRUE);
	}else
	{
		param <- list();#set as empty list
	}

	return(param);
}

#####################################################################
#Get Normals 
#'
#' Return the monthly normals for a period
#'
#' @param Loc data.frame with columns: Name, Latitude (decimal °), Longitude (decimal °) and optionnally Elevation (meters). If elevation is abscent, relies on a digital elevation model SRTM30.
#' @param Period one of the following: 1951_1980, 1961_1990, 1971_2000, 1981_2010, 1991_2020, 2001_2030, 2011_2040, 2021_2050, 2031_2060, 2041_2070, 2051_2080, 2061_2090, 2071_2100. 1991_2020 by default.
#' @param NbNN an integer between 1 and 35. This parameter sets the number of nearest neighbor (NN) climate stations to be used 
#' @param CCModel must be one of the following: Hadley, RCM4 or GCM4. RCM4 by default.
#' @param RCP an representative concentration pathway. Must be one of the following: 4_5 or 8_5. 4_5 by default.
#'
#' Note: RCP and CCModel parameters are only used if the period is later than the current period (1991_2020).
#'
#' @return a data.frame object
#'
#' @examples
#'
#' Loc <- data.frame( KeyID=1, Name="Reservoir Gouin", Latitude=48.5, Longitude=-74.5);
#' 
#' BioSIMNormals(Loc, "1981_2010")
#' 
#'
#' @import httr2
#' @import jsonlite
#' @export
BioSIMNormals <- function(Loc, Period='1991_2020', NbNN=4, CCModel='RCM4', RCP='4_5' )
{
	is_valid_location(Loc);
	is_valid_period(Period);
	is_valid_CCModel(CCModel);
	is_valid_RCP(RCP);

	if(NbNN<1|NbNN>35)
		stop("Invalid number of nearest neighbor. Nearest neighbor must be between 1 and 35.")

	
	Normals <- NULL
	for ( i in 1:nrow(Loc) )
	{
		request_params <- list(
			lat=Loc$Latitude[i],
			long=Loc$Longitude[i],
			elev=if("Elevation" %in% names(Loc))Loc$Elevation[i] else NULL,
			nb_nearest_neighbor=NbNN,
			period=Period,
			climMod=CCModel,
			rcp=RCP,
			format='json'
		)

		# 1. Create a GET request
		req <- request("http://repicea.dynu.net/BioSIM/BioSimNormals") |> 
			req_url_query(!!!request_params);
		
		# 2. Perform the request
		resp <- req_perform(req);

		# 3. Extract and parse JSON data
		data <- resp_body_json(resp, simplifyVector=TRUE);
		# Convert all columns to numeric
		D <- data.frame(data[[1]][[1]])
		D[] <- lapply(D, as.numeric)
		Normals <- rbind( Normals, suppressWarnings(cbind(Loc[i,], D)))
	}
	
	return(Normals);
}


#####################################################################
#Execute models with parameters
#'
#' Generate a meteorological time series and apply a model.
#'
#' This function generated a meteorological time series for some locations
#' and applies one model on this series. Default Climate CCModel and RCP 
#' are RCM4 and RCP45. CCModel and RCP parameters are only used if the period is later than the current period (1991_2020).
#'
#'
#' @param Loc data.frame with columns: Name, Latitude (decimal °), Longitude (decimal °) and optionnally Elevation (meters). If elevation is abscent, relies on a digital elevation model SRTM30.
#' @param From the starting year of the period (inclusive). Actual year be default.
#' @param To the ending year of the period (inclusive). Actual year be default.
#' @param ModelName should be one of the character string returned by the BioSIMModelList function
#' @param Params list of parameters specific to the model. The default parameters can be obtained through the function BioSIMModelDefaultParameters.
#' @param Source either FromObservation or FromNormals. The default value is FromObservation until the end of the 
#'				forecast period (usually 16 days after present time) and FromNormals for future time. 
#'				If the user wants to reproduce the variability of past dates, then this parameter should be set to FromNormals.
#' @param Rep number of replicates of generated weather. If the source parameter was set to FromObservation, the series until present time will be similar across the replicates. 1 by default.
#' @param RepModel number of replicates on the model end. 1 by default.
#' @param NbNN an integer between 1 and 35. This parameter sets the number of nearest neighbor (NN) climate stations to be used 
#'				in the Local Gradient Inverse Distance Square (LGIDS) estimation of the climate variables for a particular location. 4 by default.
#' @param CCModel must be one of the following: Hadley, RCM4 or GCM4. RCM4 by default.
#' @param RCP an representative concentration pathway. Must be one of the following: 4_5 or 8_5. 4_5 by default.
#'
#' @return a data.frame objects
#'
#' @examples
#'
#' loc_str="KeyID,Name,Latitude,Longitude,Elevation
#' 1,Ithaca,42.45296466174611,-76.47329438357355,260
#' 2,Albany,42.65127960460768, -73.64414612631872,174
#' "
#'
#' Loc <- read.csv(text=loc_str);
#' 
#' Params <- BioSIMModelDefaultParameters("DegreeDay_Annual");
#' Params$LowerThreshold = 5;
#' BioSIMExecute(Loc, 2017, 2021, "DegreeDay_Annual", Params)
#' 
#'
#' @import httr2
#' @import jsonlite
#' @export
BioSIMExecute <- function(Loc, From=NULL, To=NULL, ModelName='Climatic_Daily', Params=NULL, Source="FromObservation", Rep=1, RepModel=1, NbNN=4, CCModel=NULL, RCP=NULL )
{
	is_valid_location(Loc);
	is_valid_source(Source);
	is_valid_CCModel(CCModel);
	is_valid_RCP(RCP);

	if(Rep<1|Rep>300)
		stop("Invalid number of replications. Replication must be between 1 and 300.")
	
	if(RepModel<1|RepModel>300)
		stop("Invalid number of model replications. Model replication must be between 1 and 300.")

	if(NbNN<1|NbNN>35)
		stop("Invalid number of nearest neighbor. Nearest neighbor must be between 1 and 35.")
	
	
	if( !("Elevation" %in% names(Loc)) )
		Loc$Elevation = NA;#Add NA elevation for simplification
	
	if(is.null(From))
		From <- as.numeric(format(Sys.Date(), "%Y"))
	if(is.null(To))
		To <- as.numeric(format(Sys.Date(), "%Y"))


	param_in <- NULL
	if(!is.null(Params))
		param_in <- convert_param_to_string(Params);#convert the list of params into a formated string



	Results <- NULL
	for ( i in 1:nrow(Loc) )
	{
		request_params <- list(
			lat=Loc$Latitude[i],
			long=Loc$Longitude[i],
			elev=if( !is.na(Loc$Elevation[i]))Loc$Elevation[i] else NULL,
			model=ModelName, 
			Parameters=param_in, 
			from=From,
			to=To,
			rep=Rep,
			repmodel=RepModel,
			nb_nearest_neighbor=NbNN,
			climMod=CCModel,
			rcp=RCP,
			format='json'
		)
		
		# 1. Create a GET request
		req <- request("http://repicea.dynu.net/BioSIM/BioSimWeather") |> 
		req_url_query(!!!request_params)
		
		
		# 2. Perform the request
		resp <- req_perform(req)

		# 3. Extract and parse JSON data
		output <- resp_body_json(resp, simplifyVector = TRUE)
		
		for( x in  1:length(output) )#loop over models
		{
			for( y in  1:length(output[[x]]) )
			{
				for( z in 1:length(output[[x]][[y]]) )#loop over replications
				{
					D <- data.frame(output[[x]][[y]][[z]])
					D[,1:(length(D)-1)] <- lapply(D[,1:(length(D)-1)], as.numeric)
					Results <- rbind( Results, suppressWarnings(cbind(Model=names(output[x]),Loc[i,], D)))
				}
			}
		}
	}
	
	return (Results);
}

