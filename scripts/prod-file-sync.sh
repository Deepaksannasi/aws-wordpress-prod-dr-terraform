#!/bin/bash

set -Eeuo pipefail

source /opt/wordpress-sync/file-sync-common.sh

exec >> "$LOG_DIR/prod-file-sync.log" 2>&1

trap 'log "ERROR: Synchronization failed at line $LINENO"' ERR

# Ensure this script runs only on Production
if [[ "$SERVER_ROLE" != "prod" ]]; then
    log "ERROR: This script is restricted to Production"
    exit 1
fi

# Prevent overlapping executions
exec 9>"$LOCK_DIR/file-sync.lock"

if ! flock -n 9; then
    log "Previous synchronization still running"
    exit 0
fi

check_ready

# Optional dry-run mode
EXTRA_ARGS=()

case "${1:-}" in
    --dryrun)
        EXTRA_ARGS+=(--dryrun)
        ;;
    "")
        ;;
    *)
        log "ERROR: Unsupported argument"
        exit 1
        ;;
esac

log "Production file synchronization started"

# Synchronize WordPress media files
if [[ -d "$UPLOAD_DIR" ]]; then

    log "Uploading WordPress media files"

    "$AWS" s3 sync \
        "$UPLOAD_DIR/" \
        "s3://$MEDIA_BUCKET/uploads/" \
        --no-follow-symlinks \
        "${MEDIA_FILTERS[@]}" \
        "${EXTRA_ARGS[@]}" \
        --no-progress

else

    log "Uploads directory does not exist; skipping media"

fi

# Synchronize WordPress application files
log "Uploading WordPress application files"

"$AWS" s3 sync \
    "$WP_ROOT/" \
    "s3://$BACKUP_BUCKET/code/" \
    --no-follow-symlinks \
    "${CODE_FILTERS[@]}" \
    "${EXTRA_ARGS[@]}" \
    --no-progress

log "Production file synchronization completed successfully"
