FROM alpine:3.20

RUN apk add --no-cache \
    rsync \
    openssh-client \
    util-linux \
    dcron

COPY entrypoint.sh /entrypoint.sh
COPY sync-backups.sh /usr/local/bin/sync-backups.sh

RUN chmod +x /entrypoint.sh /usr/local/bin/sync-backups.sh && \
    mkdir -p /root/.ssh && \
    chmod 700 /root/.ssh

HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD pgrep crond > /dev/null || exit 1

ENTRYPOINT ["/entrypoint.sh"]