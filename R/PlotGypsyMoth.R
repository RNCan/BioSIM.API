#####################################################################
# Install and load packages

#library(BioSIM.API)

#' @title plot a graphic of gypsy moth phenology model
#' @description call the BioSIM API with the gypsy moth phenology model and create a graphic of some stages
#' @param Loc data.frame with columns: Name, Latitude (decimal °), Longitude (decimal °) and optionally Elevation (meters). If elevation is absent, relies on a digital elevation model SRTM30. Lac Epaule (QC) by default.
#' @param Year year of the simulation. Last year by default.
#' 
#' @examples
#' PlotGypsyMoth()
#' 
#' @importFrom grDevices adjustcolor rainbow
#' @importFrom graphics axis grid legend lines mtext par polygon
#' @importFrom stats aggregate quantile
#' @importFrom utils read.csv
#' @export
PlotGypsyMoth <- function(Loc=NULL, Year=NULL)
{
	today = Sys.Date();
	curYear = as.numeric( as.numeric(format(today, "%Y")) );

	if(is.null(Loc))
	{
		Loc <- data.frame(KeyID=1,Name="Ithaca",Latitude=42.452,Longitude=-76.473,Elevation=260);
	}

	if(is.null(Year))
		Year <- curYear-1;

	Rep = 10;
	if(Year < curYear)
		Rep = 1;

	#####################################################################
	#example running GM model

	Data = BioSIMExecute(Loc, Year, Year, "Gypsy_Moth_Seasonality", Rep=Rep);
	Data$Date = as.Date(sprintf("%d-%02d-%02d",Data$Year,Data$Month,Data$Day))
	range(Data$Date)
	summary(Data)

	VARIABLES <- c("Eggs","L3","L5","Pupae","Adult");


	test1 <- Data[,VARIABLES]>0.01 & Data[,VARIABLES]<0.99
	test2 <- apply(test1, 1, function(x) {any(x)})
	xLim = range(Data[test2,]$Date)
	Data = Data[Data$Date>xLim[1]&Data$Date<xLim[2],];
	#compute ylim for all variables
	yLim = range(Data[,VARIABLES])
	yLim[2] = yLim[2]*1.1

	Data = Data[Data$Name == "Ithaca",]

	#define color
	color1 <- rainbow(length(VARIABLES)+1, start=0.25, end=0.2);#Generate color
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
	mtext(side=3, text=paste0('Gypsy Moth phenology at ', unique(Data$Name),' for ',Year,'\non date of ', today), outer=TRUE, line=0.5, cex = par()$cex.lab)

	#add [10%-90%] variability
	for(v in c(1:length(VARIABLES)))
	{
		Lo <- aggregate(Data[,VARIABLES[v]]~Data$Date,FUN=function(x)quantile(x, 0.1));
		Hi <- aggregate(Data[,VARIABLES[v]]~Data$Date,FUN=function(x)quantile(x, 0.9));
		polygon(c(Hi[,1], rev(Lo[,1])), c(Hi[,2], rev(Lo[,2])), col=color2[v], border=NA, lwd=1, lty = 1);
	}

	#Add mean
	for(v in c(1:length(VARIABLES)))
	{
		M <- aggregate(Data[,VARIABLES[v]]~Data$Date,FUN=mean);
		lines(M[,1],M[,2], col=color1[v],lwd=2, lty = (v-1)%%2+1);
	}

	#Add Legend
	legend('topleft', legend=VARIABLES, lty=1, lwd=10, col=color2, bty = "n", seg.len=3, cex = par()$cex.lab)
	legend('topleft', legend=VARIABLES, lty=(c(1:length(VARIABLES))-1)%%2+1, lwd=2, col=color1, bty = "n", seg.len=3, cex = par()$cex.lab)


	par(old_par);
}
