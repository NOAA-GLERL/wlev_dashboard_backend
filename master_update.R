#!/bin/Rscript
# this script updates the "intermediate" master gage files 
# (i.e. files that have been post-processed from CW lwm files but not yet ready for dashboard)
# 

dir_cw <- '/mnt/projects/hydroforge/dashboard_react/aux_data/cwdata'
dir_data <- '/mnt/projects/hydroforge/dashboard_react/aux_data/master_out'

lookback <- 9 # days (add 2 to account for cwdata being ~2 days behind)
print(lookback)

dts_proc <- seq(Sys.Date()-lookback, Sys.Date(), by=1) # default (use lookback window)
#dts_proc <- seq(as.Date('2025-11-01'), as.Date('2025-02-01'), by=1)# for retro backfills 
#dts_proc <- seq(as.Date('2025-11-01'), Sys.Date(), by=1)# for retro backfills 

files_proc <- format(dts_proc, 'g%Y%j00.lwm')
#print(files_proc) # useful for retro backfills 
files_proc <- list.files(path=dir_cw, pattern=paste(files_proc, collapse='|'), recur=T, full.name=T) # get full path
#print(files_proc) # useful for retro backfills 

lks <- c('superior','miHuron','clair','erie','ontario')
#lks <- c('miHuron','clair','erie','ontario')

#lk <- 'erie'
process_lk <- function(lk){
	# determine gage id 
	print(lk)
	gage_id <- switch(lk, superior='9099018', miHuron='9075014', clair='9034052', erie='9063053', ontario='9052030')

	# read in new data
	newdat <- data.frame(dts=dts_proc) #IMPORTANT (force ALL dates in file, even if lwm file is missing)
	for (i in 1:length(files_proc)){
		fin <- files_proc[i]
		line <- grep(sprintf('[0-9]{7}%s[0-9]{6}',gage_id), readLines(fin), val=T)
		#print(line)
		if(length(line)==0) next
		#newdat[i,'dts']  <- format(as.Date(substr(line,1,5),format='%y%j'), '%Y-%m-%d')
		newdat[i,'dts']  <- as.Date(substr(line,1,5),format='%y%j')
		newdat[i,'wlev']  <- as.numeric(substr(line,15,20))/1e3
	}

	# read in existing data
	fin <- sprintf('%s/%s.txt', dir_data, gage_id)
	dat <- read.table(fin, head=T, colClasses=c('Date','numeric'))
	# modify existing with new and write out 
	mrg <- merge(dat,newdat, by='dts', all=T, suffix=c('','_new'))
	repl <- !is.na(mrg$wlev_new) # repl = replace (all non-NA values in new dataset)
	mrg$wlev[repl] <- mrg$wlev_new[repl]  
	mrg <- mrg[,c('dts','wlev')] # exclude the additonal "new" column
#	fin <- '' # for dbg just print to screen
	write.table(file=fin, format(mrg, digits=5, nsmall=2), quote=F, row.names=F)
}

for (lk in lks){ process_lk(lk); Sys.sleep(1) }

