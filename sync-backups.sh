#!/bin/sh
TASK_ID="${1:-default}"
TASK_SOURCE="${2:-$SOURCE}"
TASK_DEST="${3:-/data/}"

# Sanitize TASK_ID to alphanumeric and underscores only to prevent path traversal
TASK_ID=$(printf '%s' "$TASK_ID" | tr -cd 'a-zA-Z0-9_')
TASK_ID="${TASK_ID:-default}"

echo "--- Sync Started [${TASK_ID}]: $(date) ---"
flock -n "/tmp/rsync_${TASK_ID}.lock" rsync -avz -e "ssh -o StrictHostKeyChecking=no" "${TASK_SOURCE}" "${TASK_DEST}"
echo "--- Sync Finished [${TASK_ID}]: $(date) ---"