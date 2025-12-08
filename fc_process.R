#!/bin/Rscript
library(zoo)
# download the file from USACE url
dir_out <- '/mnt/projects/hydroforge/dashboard_react/data/monthlyForecasts'
format(Sys.time(),'========================== %c =======================')

#dat = read.csv('https://lre-wm.usace.army.mil/ForecastData/BulletinGraphics/CoordForecast.csv', skip=3, strip=T)
dat = read.csv('https://water.usace.army.mil/office/lre/docs/mboglwl/CoordForecast.csv', skip=3, strip=T)
dts =  as.Date(as.yearmon(unique(dat$Date)))
print(dts)


# define upper and lower 95% bounds (not upper/lowerCASE!)
lower = dat[dat$Band=='95%',c('SUP','MIH','STC','ERI','ONT')]
upper = dat[dat$Band=='5%',c('SUP','MIH','STC','ERI','ONT')]
rownames(upper) <- dts 
rownames(lower) <- dts
dat <- cbind(lower, upper)


# print a specific lake to the corresponding file
prnt <- function(short,long){
	subdat <- dat[,grep(short,colnames(dat))]
	write.table(format(subdat, digits=5, nsmall=2), quote=F, col.names=F, sep='\t', file=sprintf('%s/%s_fc.txt', dir_out, long))
	# print out for dbg)
	#print(long)
	#write.table(format(subdat, digits=5, nsmall=2), quote=F, col.names=F, sep='\t', file='')
}

# doit
prnt('SUP', 'superior')
prnt('MIH', 'miHuron')
prnt('STC','clair')
prnt('ERI','erie')
prnt('ONT','ontario')

# rm temp file and push fc text files to husky
#file.remove(fc_file)
#system('/mnt/projects/hydroforge/dashboard_react/backend/utils/push2husky.sh')

