#!/bin/bash

BACKUP_SRC="/home/ec2-user/data"
BACKUP_DEST="/home/ec2-user/backup"
LOGFILE="/home/ec2-user/backup/backup.log"

# Check if source directory exists
if [ ! -d "$BACKUP_SRC" ]; then
  echo "ERROR: Source directory does not exist: $BACKUP_SRC" >> $LOGFILE
  exit 1
fi

mkdir -p $BACKUP_DEST

tar -czf $BACKUP_DEST/data_$(date +%F).tar.gz $BACKUP_SRC

DISK_USAGE=$(df / | awk 'NR==2 {print $5}' | sed 's/%//')

if [ $DISK_USAGE -gt 80 ]; then
  echo "WARNING: Disk usage is above 80% on $(date)" >> $LOGFILE
else
  echo "Disk usage is normal on $(date)" >> $LOGFILE
fi

