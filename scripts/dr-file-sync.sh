#!/bin/bash

set -Eeuo pipefail

source /opt/wordpress-sync/file-sync-common.sh

exec >> "$LOG_DIR/dr-file-sync.log" 2>&1

trap 'log "ERROR: Synchronization failed at line $LINENO"' ERR

# Ensure this script runs only on DR
if [[ "$SERVER_ROLE" != "dr" ]]; then
    log "ERROR: This script is restricted to DR"
    exit 1
fi

# Prevent overlapping executions
exec 9>"$LOCK_DIR/file-sync.lock"

if ! flock -n 9; then
    log "Previous synchronization still running"
    exit 0
fi

check_ready

EXTRA_ARGS=()
DRY_RUN=false

case "${1:-}" in
    --dryrun)
        EXTRA_ARGS+=(--dryrun)
        DRY_RUN=true
        ;;
    "")
        ;;
    *)
        log "ERROR: Unsupported argument"
        exit 1
        ;;
esac

log "DR file synchronization started"

# Download WordPress application files
log "Downloading WordPress application files"

"$AWS" s3 sync \
    "s3://$BACKUP_BUCKET/code/" \
    "$WP_ROOT/" \
    "${CODE_FILTERS[@]}" \
    "${EXTRA_ARGS[@]}" \
    --no-progress

# Prepare the media directory
if [[ "$DRY_RUN" == "false" ]]; then
    mkdir -p "$UPLOAD_DIR"
fi

# Download WordPress media files
log "Downloading WordPress media files"

"$AWS" s3 sync \
    "s3://$MEDIA_BUCKET/uploads/" \
    "$UPLOAD_DIR/" \
    "${MEDIA_FILTERS[@]}" \
    "${EXTRA_ARGS[@]}" \
    --no-progress



# Normalize WordPress ownership and permissions
if [[ "$DRY_RUN" == "false" ]]; then

    log "Correcting WordPress application permissions"

    find "$WP_ROOT" \
        -path "$UPLOAD_DIR" -prune -o \
        -type d \
        -exec chown root:apache {} + \
        -exec chmod 0755 {} +

    find "$WP_ROOT" \
        -path "$UPLOAD_DIR" -prune -o \
        -type f \
        ! -name 'wp-config.php*' \
        ! -name '.env*' \
        ! -name '*.pem' \
        ! -name '*.key' \
        ! -name '*.sql' \
        ! -name '*.sql.gz' \
        ! -name '*.bak' \
        ! -name '*.log' \
        -exec chown root:apache {} + \
        -exec chmod 0644 {} +

    # Preserve DR database configuration
    chown root:apache "$WP_ROOT/wp-config.php"
    chmod 0640 "$WP_ROOT/wp-config.php"

    # Correct media directory permissions
    find "$UPLOAD_DIR" -type d \
        -exec chown apache:apache {} + \
        -exec chmod 0755 {} +

    # Correct media file permissions
    find "$UPLOAD_DIR" -type f \
        -exec chown apache:apache {} + \
        -exec chmod 0644 {} +

    # Restore SELinux labels
    if command -v restorecon >/dev/null 2>&1; then
        restorecon -RF "$WP_ROOT"
    fi

    log "WordPress file permissions corrected"

else

    log "Dry run: Permission changes skipped"

fi

log "DR file synchronization completed successfully"
