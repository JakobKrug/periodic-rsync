#!/bin/sh
echo "--- Sync Started: $(date) ---"
flock -n /tmp/sync.lock rsync -avz -e "ssh -o StrictHostKeyChecking=no" $SOURCE /data/
echo "--- Sync Finished: $(date) ---"