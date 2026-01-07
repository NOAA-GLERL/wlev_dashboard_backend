#!/bin/bash

if [[ "$1" == "-n" ]]; then
	rsync -nav /mnt/projects/hydroforge/dashboard_react/data/ husky:/hump/wlevels/dashboard/data
elif [[ "$1" == "-d" ]]; then
	rsync -av --delete /mnt/projects/hydroforge/dashboard_react/data/ husky:/hump/wlevels/dashboard/data
else
	rsync -av -e 'ssh -q'  /mnt/projects/hydroforge/dashboard_react/data/ husky:/hump/wlevels/dashboard/data
fi
