#!/bin/sh
printenv | grep -v "no_proxy" > /etc/environment

mkdir -p /root/.ssh
if [ -f /tmp/private_key ]; then 
    cp /tmp/private_key /root/.ssh/id_rsa
    chmod 600 /root/.ssh/id_rsa
fi

echo "$CRON_TIMER . /etc/environment; /usr/local/bin/sync-backups.sh" > /etc/crontabs/root

exec crond -f -l 2