#!/bin/bash

rsync -av --exclude='plots' husky:/hump/cwdata/p/s/lwm/ /mnt/projects/hydroforge/dashboard_react/aux_data/cwdata
