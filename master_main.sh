#!/bin/bash

echo ================== $(date) ====================
# pull lwm files from cwweb
rsync -a --exclude='plots' -e 'ssh -q'  husky:/hump/cwdata/p/s/lwm/ /mnt/projects/hydroforge/dashboard_react/aux_data/cwdata/ -v

# read in the new lwm files and update the intermediate files 
echo updating the intermediate files...
/mnt/projects/hydroforge/dashboard_react/backend/master_update.R

# update master monthly files for dashboard
echo updating the monthly files...
/mnt/projects/hydroforge/dashboard_react/backend/master_monthly.R

# update master daily files for dashboard
echo updating the daily files...
/mnt/projects/hydroforge/dashboard_react/backend/master_daily.R


#  sync to webserver
echo pushing to webserver
/mnt/projects/hydroforge/dashboard_react/backend/utils/push2husky.sh
