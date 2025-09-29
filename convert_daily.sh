#!/bin/bash
# this temporary script converts james txt files to joes CSV files for the (dying) wl obs page

dir_in=/mnt/projects/hydroforge/dashboard_react/data/dailyObservations
dir_out=/mnt/projects/hydroforge/current_wlev/wlWebPageData

for lk in superior miHuron clair erie ontario; do
	#awk 'BEGIN{OFS=","}; NR>1{print $1, $8, $9, $10, $5, $6, $7, $2, $3, $4}' $dir_in/${lk}_daily.txt  > $dir_out/${lk}WLWebPage.csv
	awk 'BEGIN{OFS=","}; NR>1{print $1, $6, $7, $8, $4, $5, NA, $2, $3, NA}' $dir_in/${lk}_daily.txt  > $dir_out/${lk}WLWebPage.csv
	sed -ri 's,^([0-9]{2})-([0-9]{2}),\1/\2/2023,g' $dir_out/${lk}WLWebPage.csv 
	cat $dir_out/head.txt $dir_out/${lk}WLWebPage.csv  | sponge $dir_out/${lk}WLWebPage.csv 
done


rsync -e 'ssh -q -p7722' -av --no-g --no-t $dir_out/ husky.dmz:/hump/wlevels/data
# now draw the static plots and push them
/usr/bin/Rscript /mnt/projects/hydroforge/current_wlev/wlWebPageData/rPlotter.r
rsync -e 'ssh -q -p7722' /mnt/projects/hydroforge/current_wlev/wlWebPageData/*.png kessler@husky.dmz:/hump/wlevels/data/


