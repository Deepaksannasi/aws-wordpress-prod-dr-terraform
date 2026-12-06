#!/bin/bash

set -Eeuo pipefail
umask 077

source /opt/wordpress-sync/db-sync-common.sh

umask 077

exec >> "$DB_LOG_DIR/db-restore.log" 2>&1

trap 'log "ERROR: Database restoration failed at line $LINENO"' ERR


# ==================================================
# Restrict execution to DR
# ==================================================

if [[ "$SERVER_ROLE" != "dr" || "$DB_NAME" != "drdb" ]]; then

    log "ERROR: Restore restricted to DR"
    exit 1

fi


# ==================================================
# Prevent overlapping database restorations
# ==================================================

exec 9>"$DB_LOCK_FILE"

if ! flock -n 9; then

    log "Previous database restoration still running"
    exit 0

fi

check_db_ready


# ==================================================
# Create temporary working directory
# ==================================================

WORK_DIR="$(create_work_directory)"

trap 'rm -rf -- "$WORK_DIR"' EXIT

MANIFEST_FILE="$WORK_DIR/latest.json"

MYSQL_CONFIG="$WORK_DIR/mysql.cnf"

BACKUP_FILE="$WORK_DIR/backup.sql.gz"

LAST_RESTORED="$DB_STATE_DIR/last-restored-id"

RESTORE_FAILED="$DB_STATE_DIR/restore-in-progress"

STANDBY_CONFIG="/etc/httpd/conf.d/zz-dr-standby.conf"

STANDBY_MARKER="/etc/wordpress-sync/dr-standby"


# ==================================================
# Stop retries after an incomplete restoration
# ==================================================

if [[ -f "$RESTORE_FAILED" ]]; then

    log "ERROR: Previous restore may be incomplete"
    log "Manual investigation required"
    exit 1

fi


# ==================================================
# Verify DR standby protection
# ==================================================

verify_standby() {

    if [[ ! -f "$STANDBY_MARKER" ]]; then

        log "ERROR: DR standby authorization missing"
        return 1

    fi

    if [[ ! -f "$STANDBY_CONFIG" ]]; then

        log "ERROR: DR Apache standby configuration missing"
        return 1

    fi

    httpd -t

    local HTTP_STATUS

    HTTP_STATUS="$(curl \
        --silent \
        --output /dev/null \
        --write-out '%{http_code}' \
        --max-time 10 \
        http://127.0.0.1/)"

    if [[ "$HTTP_STATUS" != "403" ]]; then

        log "ERROR: DR application is not protected"
        log "Unexpected HTTP status: $HTTP_STATUS"

        return 1

    fi

    log "DR standby protection verified"

}

verify_standby

log "DR database synchronization started"


# ==================================================
# Download latest backup manifest
# ==================================================

"$AWS" s3 cp \
    "s3://$BACKUP_BUCKET/$MANIFEST_KEY" \
    "$MANIFEST_FILE" \
    --no-progress \
    --only-show-errors


# ==================================================
# Extract manifest information
# ==================================================

SOURCE_DB="$(jq -er '.database' "$MANIFEST_FILE")"

BACKUP_ID="$(jq -er '.backup_id' "$MANIFEST_FILE")"

BACKUP_KEY="$(jq -er '.backup_key' "$MANIFEST_FILE")"

EXPECTED_SHA="$(jq -er '.sha256' "$MANIFEST_FILE")"

EXPECTED_SIZE="$(jq -er '.size_bytes' "$MANIFEST_FILE")"


# ==================================================
# Validate source database
# ==================================================

if [[ "$SOURCE_DB" != "proddb" ]]; then

    log "ERROR: Unexpected source database"
    exit 1

fi


# ==================================================
# Validate backup ID
# ==================================================

if [[ ! "$BACKUP_ID" =~ ^[0-9]{8}T[0-9]{6}Z$ ]]; then

    log "ERROR: Invalid backup ID"
    exit 1

fi


# ==================================================
# Restrict allowed backup object path
# ==================================================

if [[ "$BACKUP_KEY" != "database/backups/proddb-${BACKUP_ID}.sql.gz" ]]; then

    log "ERROR: Invalid backup object path"
    exit 1

fi


# ==================================================
# Validate checksum format
# ==================================================

if [[ ! "$EXPECTED_SHA" =~ ^[a-f0-9]{64}$ ]]; then

    log "ERROR: Invalid SHA-256 checksum"
    exit 1

fi


# ==================================================
# Validate expected size
# ==================================================

if [[ ! "$EXPECTED_SIZE" =~ ^[1-9][0-9]*$ ]]; then

    log "ERROR: Invalid backup size"
    exit 1

fi


# ==================================================
# Prevent duplicate or older restorations
# ==================================================

if [[ -f "$LAST_RESTORED" ]]; then

    PREVIOUS_ID="$(cat "$LAST_RESTORED")"

    if [[ "$BACKUP_ID" == "$PREVIOUS_ID" ||
          "$BACKUP_ID" < "$PREVIOUS_ID" ]]; then

        log "Backup already restored or older than current state"
        exit 0

    fi

fi


# ==================================================
# Download database backup
# ==================================================

log "Downloading backup: $BACKUP_ID"

"$AWS" s3 cp \
    "s3://$BACKUP_BUCKET/$BACKUP_KEY" \
    "$BACKUP_FILE" \
    --no-progress \
    --only-show-errors


# ==================================================
# Verify backup size
# ==================================================

ACTUAL_SIZE="$(stat -c '%s' "$BACKUP_FILE")"

if [[ "$ACTUAL_SIZE" != "$EXPECTED_SIZE" ]]; then

    log "ERROR: Backup size mismatch"
    exit 1

fi


# ==================================================
# Verify SHA-256 checksum
# ==================================================

ACTUAL_SHA="$(sha256sum "$BACKUP_FILE" | awk '{print $1}')"

if [[ "$ACTUAL_SHA" != "$EXPECTED_SHA" ]]; then

    log "ERROR: Backup checksum mismatch"
    exit 1

fi


# ==================================================
# Verify compressed backup integrity
# ==================================================

gzip -t "$BACKUP_FILE"

log "Backup integrity verification successful"


# ==================================================
# Retrieve current DR database credentials
# ==================================================

create_mysql_config "$MYSQL_CONFIG"


# ==================================================
# Verify DR database connectivity
# ==================================================

check_database_connection "$MYSQL_CONFIG"


# ==================================================
# Recheck pause controls
# ==================================================

if [[ -f "$PAUSE_FILE" || -f "$DB_PAUSE_FILE" ]]; then

    log "Restoration paused before database modification"
    exit 0

fi


# ==================================================
# Recheck DR standby protection
# ==================================================

verify_standby


# ==================================================
# Mark restoration as in progress
# ==================================================

printf '%s\n' "$BACKUP_ID" > "$RESTORE_FAILED"

chmod 600 "$RESTORE_FAILED"


# ==================================================
# Stop application services before restoration
# ==================================================

log "Stopping DR Apache service"

systemctl stop httpd

log "Stopping DR PHP-FPM service"

systemctl stop php-fpm

if systemctl is-active --quiet httpd; then

    log "ERROR: Apache is still running"
    exit 1

fi

if systemctl is-active --quiet php-fpm; then

    log "ERROR: PHP-FPM is still running"
    exit 1

fi

log "DR application services stopped"


# ==================================================
# Restore into DR database
# ==================================================

log "Restoring backup into $DB_NAME"

gzip -dc "$BACKUP_FILE" |
    "$MYSQL" \
        --defaults-extra-file="$MYSQL_CONFIG" \
        --database="$DB_NAME"

log "Database import completed"


# ==================================================
# Verify restored WordPress tables
# ==================================================

TABLE_COUNT="$(
    "$MYSQL" \
        --defaults-extra-file="$MYSQL_CONFIG" \
        --database="$DB_NAME" \
        --batch \
        --skip-column-names \
        -e "
        SELECT COUNT(*)
        FROM information_schema.tables
        WHERE table_schema = DATABASE()
          AND table_name IN (
              'wp_posts',
              'wp_options',
              'wp_users'
          );
        "
)"

if [[ "$TABLE_COUNT" != "3" ]]; then

    log "ERROR: Restored database validation failed"
    exit 1

fi

log "Required WordPress tables verified"


# ==================================================
# Verify standby configuration before restarting
# ==================================================

if [[ ! -f "$STANDBY_CONFIG" ||
      ! -f "$STANDBY_MARKER" ]]; then

    log "ERROR: DR standby protection missing"
    log "Application services will remain stopped"

    exit 1

fi

httpd -t


# ==================================================
# Restart application services
# ==================================================

log "Starting DR PHP-FPM service"

systemctl start php-fpm

log "Starting DR Apache service"

systemctl start httpd

systemctl is-active --quiet php-fpm

systemctl is-active --quiet httpd


# ==================================================
# Verify local application health
# ==================================================

if ! curl \
    --fail \
    --silent \
    --max-time 10 \
    http://127.0.0.1/healthy.html
then

    log "ERROR: DR health check failed"
    systemctl stop httpd php-fpm

    exit 1

fi

log "DR health check successful"


# ==================================================
# Verify DR application remains restricted
# ==================================================

if ! verify_standby; then

    log "ERROR: DR standby verification failed"
    systemctl stop httpd php-fpm

    exit 1

fi


# ==================================================
# Record successful restoration atomically
# ==================================================

printf '%s\n' "$BACKUP_ID" > "$LAST_RESTORED.tmp"

chmod 600 "$LAST_RESTORED.tmp"

mv -f "$LAST_RESTORED.tmp" "$LAST_RESTORED"


# ==================================================
# Clear in-progress marker only after success
# ==================================================

rm -f "$RESTORE_FAILED"


# ==================================================
# Final restoration summary
# ==================================================

log "Database restoration completed successfully"
log "Restored backup ID: $BACKUP_ID"
log "Database: $DB_NAME"
log "Apache: Active"
log "PHP-FPM: Active"
log "Health check: Passed"
log "DR standby protection: Active"
