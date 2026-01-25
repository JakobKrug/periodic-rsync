FROM alpine:latest
RUN apk add --no-cache rsync openssh-client util-linux

COPY entrypoint.sh /entrypoint.sh
COPY sync-backups.sh /usr/local/bin/sync-backups.sh

RUN chmod +x /entrypoint.sh /usr/local/bin/sync-backups.sh

ENTRYPOINT ["/entrypoint.sh"]