#####################################################################
# Install and load packages

#library(BioSIM.API)

#' @title plot a graphic of spruce budwrom phenology model
#' @description call the BioSIM API with the spruce budwrom phenology model and create a graphic of some stages
#' @param Loc data.frame with columns: Name, Latitude (decimal °), Longitude (decimal °) and optionnally Elevation (meters). If elevation is abscent, relies on a digital elevation model SRTM30. Lac Epaule (QC) by default.
#' @param Year year of the simulation. Last year by default.
#' 
#' @examples
#' PlotSpruceBudworm()
#' 
#' @importFrom grDevices adjustcolor rainbow
#' @importFrom graphics axis grid legend lines mtext par polygon
#' @importFrom stats aggregate quantile
#' @importFrom utils read.csv
#' @export
PlotSpruceBudworm <- function(Loc=NULL, Year=NULL)
{
	today = Sys.Date();
	curYear = as.numeric( as.numeric(format(today, "%Y")) );

	if(is.null(Loc))
	{
		loc_str="KeyID,Name,Latitude,Longitude,Elevation
			1,Lac Epaule,47.2997,-71.1939,789"
		Loc <- read.csv(text=loc_str);
	}

	
	if(is.null(Year))
		Year <- curYear-1;
	

	Rep = 10;
	if(Year < curYear)
		Rep = 1;


	VARIABLES <- c("L2","L3","L4","L5","L6","Pupae","Adults","MaleFlight","FemaleFlight");
	 

	#####################################################################

	Params = BioSIMModelDefaultParameters("Spruce_Budworm_Biology");
	Params$AdultLongevity = 12
#	Params$ApplyMortality = 0
#	Params$ApplyAdultMortality = 0


	SBW = BioSIMExecute(Loc, Year, Year, "Spruce_Budworm_Biology", Params, Rep=Rep);



	SBW$Date = as.Date(sprintf("%d-%02d-%02d",SBW$Year,SBW$Month,SBW$Day))

	#compute xlim for all variables
	test1 <- SBW[,VARIABLES]>0.01
	test2 <- apply(test1, 1, function(x) {any(x)})
	xLim = range(SBW[test2,]$Date)
	SBW = SBW[SBW$Date>xLim[1]&SBW$Date<xLim[2],];
	#compute ylim for all variables
	yLim = range(SBW[,VARIABLES])
	yLim[2] = yLim[2]*1.1


	#define color
	color1 <- c(rainbow(length(VARIABLES)-2, start=0.25, end=0.2),'blue','red');#Generate color
	color2 <- adjustcolor(color1, 0.15);


	# Save only settable parameters (recommended)
	old_par <- par(no.readonly = TRUE);

	par(mfrow=c(1,1), mar=c(2.5, 2.5, 0.5, 0.5), oma = c(0.5, 2.5, 3.5, 0.5), cex=1.0, cex.main = 1.0, cex.lab=1.0, cex.axis=1.0, lend=1)

	#draw frame
	plot(NA, xlim=xLim, ylim=yLim, xlab="", ylab="", xaxt = "n", yaxt = "n", frame=FALSE );
	dates_pos <- seq(min(xLim), max(xLim), by="weeks");
	axis(1, dates_pos, format(dates_pos, "%b %d"));
	axis(2, at = pretty(yLim), las=1);
	grid()
	mtext(side=2, text='Stage density (%)', outer=TRUE, line=0.5, cex = par()$cex.lab)
	mtext(side=3, text=paste0('Spruce budworm phenology at ', Loc$Name,' for ',Year,'\non date of ', today), outer=TRUE, line=0.5, cex = par()$cex.lab)

	#add [10%-90%] variability
	for(v in c(1:(length(VARIABLES)-2)))
	{
		Lo <- aggregate(SBW[,VARIABLES[v]]~SBW$Date,FUN=function(x)quantile(x, 0.1));
		Hi <- aggregate(SBW[,VARIABLES[v]]~SBW$Date,FUN=function(x)quantile(x, 0.9));
		#plot(Lo[,1], Lo[,2])
		#plot(Hi[,1], Hi[,2])
		polygon(c(Hi[,1], rev(Lo[,1])), c(Hi[,2], rev(Lo[,2])), col=color2[v], border=NA, lwd=1, lty = 1);
	}

	#Add mean	
	for(v in c(1:(length(VARIABLES)-2)))
	{
		M <- aggregate(SBW[,VARIABLES[v]]~SBW$Date,FUN=mean);
		lines(M[,1],M[,2], col=color1[v],lwd=2, lty = (v-1)%%2+1);
	}

	lines( {MaleFlight*5}~Date,SBW, type='h', lwd=4, col=color2[length(VARIABLES)-1]);#adjustcolor('blue',0.4))
	lines( {FemaleFlight*5}~Date,SBW, type='h', lwd=4, col=color2[length(VARIABLES)]);#adjustcolor('red',0.4))
	  
	#Add Legend
	legend('topright', legend=VARIABLES, lty=1, lwd=10, col=color2, bty = "n", seg.len=3, cex = par()$cex.lab) 
	legend('topright', legend=VARIABLES, lty=c((1:(length(VARIABLES)-2))%%2+1,NA,NA), lwd=2, col=color1, bty = "n", seg.len=3, cex = par()$cex.lab) 


	par(old_par);
}
