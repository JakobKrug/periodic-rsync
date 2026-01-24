FROM alpine:latest

RUN apk add --no-cache rsync openssh-client util-linux

RUN echo 'flock -n /tmp/gtnh_sync.lock rsync -avz -e "ssh -o StrictHostKeyChecking=no" $SOURCE /data/' > /usr/local/bin/sync-backups.sh \
    && chmod +x /usr/local/bin/sync-backups.sh

RUN echo -e '#!/bin/sh\nprintenv | grep -v "no_proxy" > /etc/environment\necho "$CRON_TIMER . /etc/environment; /usr/local/bin/sync-backups.sh" > /etc/crontabs/root\nexec crond -f -l 2' > /entrypoint.sh \
    && chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]