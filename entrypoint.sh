#!/bin/sh
set -e

log_info() {
    printf '%s INFO: %s\n' "$(date -u +"%Y-%m-%dT%H:%M:%SZ")" "$*"
}

log_error() {
    printf '%s ERROR: %s\n' "$(date -u +"%Y-%m-%dT%H:%M:%SZ")" "$*" >&2
}

# Save env vars for cron
printenv | grep -v "no_proxy" > /etc/environment

mkdir -p /root/.ssh
if [ -f /tmp/private_key ]; then
    log_info "Found /tmp/private_key — validating"
    if ssh-keygen -y -f /tmp/private_key >/dev/null 2>&1; then
        cp /tmp/private_key /root/.ssh/id_rsa
        chmod 600 /root/.ssh/id_rsa
        rm -f /tmp/private_key_invalid
        log_info "Private key validated and installed to /root/.ssh/id_rsa"
    else
        log_error "/tmp/private_key is not a valid private key"
        if [ "${FAIL_ON_INVALID_KEY:-0}" = "1" ]; then
            log_error "FAIL_ON_INVALID_KEY=1, exiting container"
            exit 1
        else
            touch /tmp/private_key_invalid
            log_error "Marked container unhealthy via /tmp/private_key_invalid"
        fi
    fi
else
    log_info "No /tmp/private_key provided"
fi

log_info "Setting CRON Timer to: ${CRON_TIMER:-<not-set>}"
# Setup Cron (default to every minute if not set)
echo "${CRON_TIMER:-* * * * *} . /etc/environment; /sync-backups.sh" > /etc/crontabs/root

# Start crond in the background with logging
log_info "Starting crond..."
crond -l 2 &

log_info "Container started"
exec tail -f /dev/null
