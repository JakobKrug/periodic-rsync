#!/bin/sh
set -e

# Save env vars for cron
printenv | grep -v "no_proxy" > /etc/environment

mkdir -p /root/.ssh
if [ -f /tmp/private_key ]; then 
    cp /tmp/private_key /root/.ssh/id_rsa
    chmod 600 /root/.ssh/id_rsa
fi

echo "Settings CRON Timer to: $CRON_TIMER"
# Setup Cron
echo "$CRON_TIMER . /etc/environment; /sync-backups.sh" > /etc/crontabs/root

# Start crond in the foreground. 
# 'exec' makes crond PID 1, so it receives SIGTERM directly.
echo "Starting Cron..."
crond -l 2 &

echo "Container Started"
exec tail -f /dev/null