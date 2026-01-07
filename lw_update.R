#!/bin/Rscript
# contact: james.kessler@noaa.gov
# this script:
# 1. pulls CSV data from USACE (saves it to an archive for future reference)
# 2. extracts the current and previous month lake-wide mean wlevs
# 3. writes said means to monthly table files which are pushed to web server for dashboard

print(format(Sys.time(),'========================== %c ======================='))


dir_archive <- '/mnt/projects/hydroforge/dashboard_react/aux_data/lw_USACE/' 
dir_data <- '/mnt/projects/hydroforge/dashboard_react/data/lakewide/'

options(download.file.method='curl', download.file.extra='-k -L') # required to avoid certs issues
base_url <-'https://lre-wm.usace.army.mil/reports/greatLakes'

lks <- c('superior','miHuron','clair','erie','ontario')
temp_fn <- 'temp.csv'

get_new_data <- function(thisORlast='This'){ 
# function to pull data from USACE
	fname <- sprintf('%s/greatLakesLevels%sMonth/data10.csv', base_url, thisORlast)
	print(fname)
	download.file(fname, dest=temp_fn, quiet=T)
	newdat <- read.table(textConnection(grep('MEAN',readLines(temp_fn),value=T)),sep=',')[-1]
	names(newdat) <- lks
	dt <- as.Date(substr(grep('[0-9]',readLines(temp_fn),value=T)[1][1], 1,10))
	monstr <- tolower(format(dt,'%b'))
	yrstr <- format(dt,'%Y')
	dir.create(sprintf('%s/%s', dir_archive, yrstr), showWarn=F) 
	file.copy(temp_fn, sprintf('%s/%s/%s.csv', dir_archive, yrstr, monstr))
	return(list(newdat=newdat, mon=monstr, yr=yrstr))
}
	
last_mon <- get_new_data('Last')
this_mon <- get_new_data('This')

update_lk <- function(lk, annual=F){
	#cat(sprintf('%s \t ',lk))
	fn <- sprintf('%s/%s.txt', dir_data, lk)

	# 1. read in large table (from local dashboard file)
	hdr <- readLines(fn, n=2)
	dat <- read.table(fn, skip=2, row.names=1, head=T)

	# 2. update/modify table with last and this months data
	dat[last_mon$yr, last_mon$mon] <- last_mon$newdat[lk]
	dat[this_mon$yr, this_mon$mon] <- this_mon$newdat[lk]

	print(lk)
	ann_avg <- apply(dat, 1, mean) # save annual average in case it's used later
	dat <- format(dat, nsmall=2) # format the data (no rounding!) into non-numeric
	print(dat[nrow(dat),]) # print the last line (current year)

	# 3. write table back out 
	#fn = '' # for dbg just print to screen
	cat(sprintf('%s\n',hdr), file=fn, sep='\t', append=F) # write header to file
	cat(c('year', names(dat)), file=fn, sep='\t',append=T) # write colnames here to avoid warn
	cat('\n', file=fn, append=T) # add newline
	write.table(dat, file=fn, quote=F, append=T, col.names=F, sep='\t') # add data
	

	if (annual){
		print('updating ANNUAL averages...')
		fn_ann <- sprintf('%s/%s_ann.txt', dir_data, lk)
		#fn_ann = '' # for dbg just print to screen
	
	    #the below (now above) agreed less with the existing data... doing a straight avg instead
		#monDays <- c(31, 28, 30, 31, 31, 30, 31, 30, 31, 31, 30, 31) # days in month ;)
		#ann_avg <- apply(dat, 1, function(x) sum(x*monDays)/sum(monDays))
		
		ann_avg <- round(na.omit(ann_avg), digits=2)
	 	write.table(format(ann_avg, nsmall=2), file=fn_ann, quote=F, append=F, col.names=F, sep='\t')
	}
		
}
for (lk in lks) update_lk(lk)

# if first week of the year, process annual data too
jday <- as.numeric(format(Sys.Date(),'%j'))
if (jday < 7){ 
	for (lk in lks) update_lk(lk, annual=T)
#sup <- update_lk('superior')
}



system('/mnt/projects/hydroforge/dashboard_react/backend/utils/push2husky.sh')

