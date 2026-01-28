FROM alpine:3.20

RUN apk add --no-cache \
    rsync \
    openssh-client \
    util-linux \
    dcron

COPY entrypoint.sh /entrypoint.sh
COPY sync-backups.sh /sync-backups.sh

RUN chmod +x /entrypoint.sh /sync-backups.sh && \
    mkdir /root/.ssh && \
    chmod 700 /root/.ssh

HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD sh -c 'pgrep crond >/dev/null && [ ! -f /tmp/private_key_invalid ] || exit 1'

ENTRYPOINT ["/entrypoint.sh"]