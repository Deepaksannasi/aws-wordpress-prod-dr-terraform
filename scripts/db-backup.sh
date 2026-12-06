#!/bin/bash

set -Eeuo pipefail
umask 077

source /opt/wordpress-sync/db-sync-common.sh

exec >> "$DB_LOG_DIR/db-backup.log" 2>&1

trap 'log "ERROR: Database backup failed at line $LINENO"' ERR

# Restrict execution to Production
if [[ "$SERVER_ROLE" != "prod" || "$DB_NAME" != "proddb" ]]; then
    log "ERROR: Backup restricted to Production"
    exit 1
fi

# Prevent overlapping database backups
exec 9>"$DB_LOCK_FILE"

if ! flock -n 9; then
    log "Previous database backup still running"
    exit 0
fi

check_db_ready

# Create temporary working directory
WORK_DIR="$(create_work_directory)"

trap 'rm -rf -- "$WORK_DIR"' EXIT

MYSQL_CONFIG="$WORK_DIR/mysql.cnf"

log "Production database backup started"

# Retrieve current database credentials
create_mysql_config "$MYSQL_CONFIG"

# Verify database connection
check_database_connection "$MYSQL_CONFIG"

# Generate timestamped backup filename
BACKUP_ID="$(date -u '+%Y%m%dT%H%M%SZ')"

BACKUP_NAME="${DB_NAME}-${BACKUP_ID}.sql.gz"

BACKUP_FILE="$WORK_DIR/$BACKUP_NAME"

BACKUP_KEY="database/backups/$BACKUP_NAME"

MANIFEST_FILE="$WORK_DIR/latest.json"

# Verify WordPress tables exist before backing up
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
    log "ERROR: WordPress database is not initialized"
    exit 1
fi

# Generate compressed logical backup
log "Creating compressed database backup"

"$MYSQLDUMP" \
    --defaults-extra-file="$MYSQL_CONFIG" \
    --single-transaction \
    --quick \
    --skip-lock-tables \
    --skip-add-locks \
    --no-tablespaces \
    --skip-triggers \
    --hex-blob \
    --add-drop-table \
    "$DB_NAME" |
    gzip -6 > "$BACKUP_FILE"

# Verify backup file exists
if [[ ! -s "$BACKUP_FILE" ]]; then
    log "ERROR: Database backup is empty"
    exit 1
fi

# Verify gzip integrity
gzip -t "$BACKUP_FILE"

# Calculate checksum and size
CHECKSUM="$(sha256sum "$BACKUP_FILE" | awk '{print $1}')"

SIZE_BYTES="$(stat -c '%s' "$BACKUP_FILE")"

CREATED_AT="$(date -u '+%Y-%m-%dT%H:%M:%SZ')"

log "Backup size: $SIZE_BYTES bytes"
log "SHA-256: $CHECKSUM"

# Create backup manifest
jq -n \
    --arg database "$DB_NAME" \
    --arg backup_id "$BACKUP_ID" \
    --arg backup_key "$BACKUP_KEY" \
    --arg sha256 "$CHECKSUM" \
    --arg created_at "$CREATED_AT" \
    --argjson size_bytes "$SIZE_BYTES" \
    '{
        database: $database,
        backup_id: $backup_id,
        backup_key: $backup_key,
        sha256: $sha256,
        size_bytes: $size_bytes,
        created_at: $created_at
    }' > "$MANIFEST_FILE"

# Upload completed database backup
log "Uploading database backup to S3"

"$AWS" s3 cp \
    "$BACKUP_FILE" \
    "s3://$BACKUP_BUCKET/$BACKUP_KEY" \
    --no-progress \
    --only-show-errors

# Publish manifest only after successful backup upload
log "Publishing latest backup manifest"

"$AWS" s3 cp \
    "$MANIFEST_FILE" \
    "s3://$BACKUP_BUCKET/$MANIFEST_KEY" \
    --content-type application/json \
    --no-progress \
    --only-show-errors

log "Database backup completed successfully"
log "Backup ID: $BACKUP_ID"
