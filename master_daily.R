#!/bin/Rscript

dir_in <- '/mnt/projects/hydroforge/dashboard_react/aux_data/master_out' # TODO for now
dir_out <- '/mnt/projects/hydroforge/dashboard_react/data/dailyObservations/'

record_fn <- '/mnt/projects/hydroforge/dashboard_react/data/dailyObservations/records.txt'

this_yr <- as.numeric(format(Sys.Date(), '%Y'))
last_yr <- this_yr - 1

mondays <- c(31, 28, 30, 31, 31, 30, 31, 30, 31, 31, 30, 31) # days in month ;)

prec <- 3

lks <- c('superior', 'miHuron', 'clair', 'erie', 'ontario')
#lk <- lks[1]

process_lk <- function(lk){
#lk <- 'superior'
	gage_id <- switch(lk, superior='9099018', miHuron='9075014', clair='9034052', erie='9063053', ontario='9052030')

	print(lk)
	# record file uses 3 character version of lk name
	lk3 <- switch(lk, superior='sup', miHuron='mih', clair='stc', erie='eri', ontario='ont') 

	# read in file and isolate data for this year and last
    fin <- sprintf('%s/%s.txt',dir_in, gage_id) # daily file
    dat <- read.table(fin, colClasses=c('Date','numeric'), col.names=c('date','daily'), skip=1)
	dat <- dat[1:max(which(!is.na(dat$daily))),] # remove trailing missing values

	#dat$daily <- dat$daily/1e3
	dat$mon <- format(dat$date, '%m')
	dat$year <- format(dat$date, '%Y')
	last <- dat[dat$year == last_yr,c('date','daily','mon')] 
	this <- dat[dat$year == this_yr,c('date','daily','mon')] 
	
	# process last year (derive monthly and annual mean and overwrite the mon/year columns)
	mon <- aggregate(last$daily, by=list(last$mon), mean, na.rm=T)
	rep_days <- as.numeric(table(last$mon)) # use this instead of "mondays" above in case days are missing
	last$mon <- round(rep(mon$x, times=rep_days), digits=prec)
	last$daily <- round(last$daily, digits=prec)
	#ann <- mean(last$daily, na.rm=T)
#	last$year <- rep(ann, times=nrow(last))
	last$date <- format(last$date, '%m-%d')


	# process this year (derive monthly and annual mean and overwrite the mon/year columns)
	mon <- aggregate(this$daily, by=list(this$mon), mean, na.rm=T)
	rep_days <- as.numeric(table(this$mon)) # use this instead of "mondays" above in case days are missing
	this$mon <- round(rep(mon$x, times=rep_days), digits=prec)
	this$daily <- round(this$daily, digits=prec)
	#ann <- mean(this$daily, na.rm=T)
#	this$year <- rep(ann, times=nrow(this))
	this$date <- format(this$date, '%m-%d')

	# combine stats for last and this year to write out 
    out <- merge(last, this, by='date', all=T, suffix=c('_prior','_current'))
	#return(out) # for debug
	out <- out[out$date!='02-29',] # remove leap year

	# read in records from text file and append to out
	rec <- read.table(record_fn, head=T)
	rec <- rec[,c(1,grep(lk3,names(rec)))] # subset for lake
	names(rec) <- gsub(paste(lk3,'_',sep=''),'', names(rec))
	out$record_max <-  round(rep(rec$max, times=mondays), digits=prec)
	out$record_mean <- round(rep(rec$mean, times=mondays), digits=prec)
	out$record_min <-  round(rep(rec$min, times=mondays), digits=prec)
	
	# write file out
	fout <- sprintf('%s/%s_daily.txt', dir_out, lk)
#	fout <- '' # dbg write to stdout instead
	write.table(format(out, digits=prec+3, nsmall=prec), quote=F, row.names=F, file=fout, sep='\t')
}

#sup <- process_lk('superior')
for (lk in lks) process_lk(lk)
