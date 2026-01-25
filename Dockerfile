FROM alpine:latest

RUN apk add --no-cache rsync openssh-client util-linux

RUN echo -e '#!/bin/sh\n\
    flock -n /tmp/gtnh_sync.lock rsync -avz -e "ssh -o StrictHostKeyChecking=no" $SOURCE /data/' > /usr/local/bin/sync-backups.sh \
    && chmod +x /usr/local/bin/sync-backups.sh

RUN echo -e '#!/bin/sh\n\
    printenv | grep -v "no_proxy" > /etc/environment\n\
    mkdir -p /root/.ssh\n\
    if [ -f /tmp/private_key ]; then \n\
        cp /tmp/private_key /root/.ssh/id_rsa && chmod 600 /root/.ssh/id_rsa \n\
    fi\n\
    echo "$CRON_TIMER . /etc/environment; /usr/local/bin/sync-backups.sh" > /etc/crontabs/root\n\
    exec crond -f -l 2' > /entrypoint.sh \
    && chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]