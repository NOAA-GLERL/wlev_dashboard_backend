#!/bin/Rscript

dir_in <- '/mnt/projects/hydroforge/dashboard_react/aux_data/master_out' # TODO for now
dir_out <- '/mnt/projects/hydroforge/dashboard_react/data/dailyObservations/'

record_fn <- '/mnt/projects/hydroforge/dashboard_react/data/dailyObservations/records.txt'

this_yr <- as.numeric(format(Sys.Date(), '%Y'))
last_yr <- this_yr - 1

print(this_yr)
mondays <- c(31, 28, 30, 31, 31, 30, 31, 30, 31, 31, 30, 31) # days in month ;)
mm_dd = data.frame(date=format(seq.Date('2001-01-01','2001-12-31'),'%m-%d')) # use for forcing a full data.frame


prec <- 3

lks <- c('superior', 'miHuron', 'clair', 'erie', 'ontario')
#lks <- c('miHuron', 'clair', 'erie', 'ontario')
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

	# 0. READ IN ALL THE DATA IN VECTOR FORMAT
	#dat$daily <- dat$daily/1e3
	dat$mon <- format(dat$date, '%m')
	dat$year <- format(dat$date, '%Y')
	last <- dat[dat$year == last_yr,c('date','daily','mon')] 
	this <- dat[dat$year == this_yr,c('date','daily','mon')] 
	
	# 1. EXTRACT/PROCESS **LAST** YEAR 
	mon <- aggregate(last$daily, by=list(last$mon), mean, na.rm=T)
	last$daily <- round(last$daily, digits=prec)
	last$date <- format(last$date, '%m-%d')
	last = merge(last, mm_dd, by='date', all=T) # JAK jan26; force full year in case of missing days
	last$mon <- round(rep(mon$x, times=mondays), digits=prec)

	# 2. EXTRACT/PROCESS **THIS** YEAR  (more complicated b/c it's always partial)
	mon <- aggregate(this$daily, by=list(this$mon), mean, na.rm=T)
	this$daily <- round(this$daily, digits=prec)
	#this$mon <- round(rep(mon$x, times=rep_days), digits=prec)
	this$date <- format(this$date, '%m-%d')
	this = this[c('date','daily')]
	#this = merge(this, mm_dd, by='date', all=T) # JAK jan26; force full year
	# generate monthly avg values (repeated 28-31 times) for each month up until the present
	this_mon = data.frame(mon=round(rep(mon$x, times=mondays[1:max(as.numeric(mon[,1]))]), digits=prec))
	this_mon$date = mm_dd[1:nrow(this_mon),'date']
	this = merge(this, this_mon, by='date', all=T) # JAK jan26; force full year

	# combine stats for last and this year to write out 
    #out <- merge(last, this, by='date', all=T, suffix=c('_prior','_current'))
    out <- merge(last, this, by='date', all=T, suffix=c('_prior','_current'))
	#return(out) # for debug
	out <- out[out$date!='02-29',] # remove leap year

	#print(out)
	# read in records from text file and append to out
	rec <- read.table(record_fn, head=T)
	rec <- rec[,c(1,grep(lk3,names(rec)))] # subset for lake
	names(rec) <- gsub(paste(lk3,'_',sep=''),'', names(rec))
	out$record_max <-  round(rep(rec$max, times=mondays), digits=prec)
	out$record_mean <- round(rep(rec$mean, times=mondays), digits=prec)
	out$record_min <-  round(rep(rec$min, times=mondays), digits=prec)
	
	# write file out
	fout <- sprintf('%s/%s_daily.txt', dir_out, lk)
	fout <- '' # dbg write to stdout instead
	write.table(format(out, digits=prec+3, nsmall=prec), quote=F, row.names=F, file=fout, sep='\t')
}

#sup <- process_lk('superior')
for (lk in lks) process_lk(lk)
