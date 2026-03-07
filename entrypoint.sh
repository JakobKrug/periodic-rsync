#!/bin/sh
set -e

# Save env vars for cron
printenv | grep -v "no_proxy" > /etc/environment

mkdir -p /root/.ssh
if [ -f /tmp/private_key ]; then 
    cp /tmp/private_key /root/.ssh/id_rsa
    chmod 600 /root/.ssh/id_rsa
fi

# Clear crontab
> /etc/crontabs/root

TASK_COUNT=0

# Check for numbered tasks (TASK_1_SOURCE, TASK_2_SOURCE, ...)
i=1
while true; do
    eval "TASK_SOURCE=\"\${TASK_${i}_SOURCE}\""
    [ -z "$TASK_SOURCE" ] && break

    eval "TASK_DEST=\"\${TASK_${i}_DEST:-/data/task_${i}/}\""
    eval "TASK_CRON=\"\${TASK_${i}_CRON_TIMER}\""

    # Validate cron expression: must have exactly 5 space-separated fields
    # Each field contains only digits, *, /, -, or ,
    if ! printf '%s' "$TASK_CRON" | grep -qE '^[0-9*/,\-]+ [0-9*/,\-]+ [0-9*/,\-]+ [0-9*/,\-]+ [0-9*/,\-]+$'; then
        echo "ERROR: Task ${i} has an invalid TASK_${i}_CRON_TIMER value: '${TASK_CRON}'. Skipping."
        i=$((i + 1))
        continue
    fi

    mkdir -p "$TASK_DEST"

    echo "Setting up task ${i}: ${TASK_SOURCE} -> ${TASK_DEST} at ${TASK_CRON}"
    echo "${TASK_CRON} . /etc/environment; /sync-backups.sh ${i} '${TASK_SOURCE}' '${TASK_DEST}'" >> /etc/crontabs/root

    TASK_COUNT=$((TASK_COUNT + 1))
    i=$((i + 1))
done

# Legacy single-task support via SOURCE + CRON_TIMER
if [ "$TASK_COUNT" -eq 0 ] && [ -n "$SOURCE" ]; then
    if ! printf '%s' "$CRON_TIMER" | grep -qE '^[0-9*/,\-]+ [0-9*/,\-]+ [0-9*/,\-]+ [0-9*/,\-]+ [0-9*/,\-]+$'; then
        echo "ERROR: Invalid CRON_TIMER value: '${CRON_TIMER}'. No tasks configured."
    else
        echo "Setting CRON Timer to: $CRON_TIMER"
        echo "$CRON_TIMER . /etc/environment; /sync-backups.sh default '${SOURCE}' /data/" >> /etc/crontabs/root
        TASK_COUNT=1
    fi
fi

if [ "$TASK_COUNT" -eq 0 ]; then
    echo "WARNING: No tasks configured. Set SOURCE or TASK_1_SOURCE environment variables."
fi

# Start crond in the foreground. 
# 'exec' makes crond PID 1, so it receives SIGTERM directly.
echo "Starting Cron..."
crond -l 2 &

echo "Container Started"
exec tail -f /dev/null