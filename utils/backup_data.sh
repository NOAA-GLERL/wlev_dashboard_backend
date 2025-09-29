#!/bin/Rscript


cd /mnt/projects/hydroforge/dashboard_react/data/
rsync -av --backup --suffix=.`date +%b%d` . ../.data_backup
