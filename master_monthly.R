#!/bin/Rscript
dir_in <- '/mnt/projects/hydroforge/dashboard_react/aux_data/master_out'
dir_data <- '/mnt/projects/hydroforge/dashboard_react/data/mGauge'

lks <- c('superior','miHuron','clair','erie','ontario')
#lks <- c('miHuron','clair','erie','ontario')

#lk <- 'erie'
#for (lk in lks){

lookback <- 3 * 365 # days
prec <- 3 # how many figs right of decimal point

#lk<-lks[1]; mon=T; ann=F

process_lk <- function(lk, mon=T, ann=F){
	gage_id <- switch(lk, superior='9099018', miHuron='9075014', clair='9034052', erie='9063053', ontario='9052030')
	print(lk)

	# read in new master data
	fin <- sprintf('%s/%s.txt',dir_in, gage_id)
	newdat <- read.table(fin, colClasses=c('Date','numeric'), head=T)
	newdat <- tail(newdat, n=lookback)

	if(mon){ # process/merge new monthly data
		newmon <- aggregate(newdat$wlev, by=list(format(newdat$dts, '%Y-%m')), mean, na.rm=T)
		names(newmon) <- c('dts','wlev')
		newmon$dts <- as.Date(paste(newmon$dts,'01',sep='-'))

		# read in existing monthly data
		fin <- sprintf('%s/%s_master.txt',dir_data,lk)
		hdr <- readLines(fin, n=3)
		mon <- read.table(fin, colClasses=c('Date','numeric'), col.names=c('dts','wlev'), skip=3)

		# merge the new data into the old (prefer new for overlap)
		mrg <- merge(mon,newmon, by='dts', all=T, suffix=c('','_new'))
		repl <- !is.na(mrg$wlev_new)
		mrg$wlev[repl] <- mrg$wlev_new[repl]
		#print(mrg['dts'])
		#rint(mrg['wlev'])
		mrg <- cbind(mrg['dts'], round(mrg['wlev'], digits=prec))
		print(tail(mrg))
		#mrg <- round(mrg[,c('dts','wlev')], digits=2)
		#fin <- '' # debug write to std
		write(file=fin, hdr)
		write.table(file=fin, format(mrg, digits=prec+3, nsmall=prec), quote=F, row.names=F, append=T, col.names=F, sep='\t')
	}


	if(ann){ # process/merge new monthly data
		newann <- aggregate(newdat$wlev, by=list(format(newdat$dts, '%Y')), mean, na.rm=T)
		names(newann) <- c('dts','wlev')

		# read in existing annual data
		fin <- sprintf('%s/%s_master_ann.txt',dir_data,lk)
		hdr <- readLines(fin, n=3)
		ann <- read.table(fin, col.names=c('dts','wlev'), skip=3)

		# merge the new data into the old (prefer new for overlap)
		mrg <- merge(ann,newann, by='dts', all=T, suffix=c('','_new'))
		repl <- !is.na(mrg$wlev_new)
		mrg$wlev[repl] <- mrg$wlev_new[repl]
		mrg <- cbind(mrg['dts'], round(mrg['wlev'], digits=prec))
		#fin <- '' # debug write to std
		write(file=fin, hdr)
		write.table(file=fin, format(mrg, digits=prec+3, nsmall=prec), quote=F, row.names=F, append=T, col.names=F, sep='\t')
	}
}

#routinely process monthly dat
for (lk in lks) process_lk(lk, ann=F) 

# if first week of the year, process annual data too
jday <- as.numeric(format(Sys.Date(),'%j'))
if (jday < 7){ 
	for (lk in lks) process_lk(lk, ann=T)
}
