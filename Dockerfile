FROM alpine:3.20

RUN apk add --no-cache \
    rsync=3.3.0-r0 \
    openssh-client=9.8_p1-r1 \
    util-linux=2.40.2-r2 \
    dcron=4.5-r7

COPY entrypoint.sh /entrypoint.sh
COPY sync-backups.sh /usr/local/bin/sync-backups.sh

RUN chmod +x /entrypoint.sh /usr/local/bin/sync-backups.sh && \
    mkdir -p /root/.ssh && \
    chmod 700 /root/.ssh

HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD pgrep crond > /dev/null || exit 1

ENTRYPOINT ["/entrypoint.sh"]