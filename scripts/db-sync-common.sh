#!/bin/bash

set -Eeuo pipefail
umask 077

# Load existing file synchronization configuration
source /opt/wordpress-sync/file-sync-common.sh
umask 077
# Load database-specific configuration
DB_CONFIG="/etc/wordpress-sync/database.env"

if [[ ! -r "$DB_CONFIG" ]]; then
    log "ERROR: Database configuration missing"
    exit 1
fi

source "$DB_CONFIG"

# Validate required variables
: "${DB_HOST:?Database host required}"
: "${DB_PORT:?Database port required}"
: "${DB_NAME:?Database name required}"
: "${DB_SECRET_ARN:?Database secret ARN required}"

DB_STATE_DIR="/var/lib/wordpress-sync/database"
DB_LOG_DIR="/var/log/wordpress-sync"
DB_LOCK_FILE="$LOCK_DIR/database-sync.lock"

DB_READY_FILE="/etc/wordpress-sync/db-ready"
DB_PAUSE_FILE="/etc/wordpress-sync/db-paused"

RDS_CA="/etc/wordpress/rds-ca-bundle.pem"

MANIFEST_KEY="database/latest.json"

MYSQL="$(command -v mysql || command -v mariadb || true)"

MYSQLDUMP="$(command -v mysqldump || command -v mariadb-dump || true)"

mkdir -p "$DB_STATE_DIR" "$DB_LOG_DIR" "$LOCK_DIR"

chmod 700 "$DB_STATE_DIR"

# Database synchronization prerequisites
check_db_ready() {

    if [[ -f "$PAUSE_FILE" || -f "$DB_PAUSE_FILE" ]]; then
        log "Database synchronization paused"
        exit 0
    fi

    if [[ ! -f "$DB_READY_FILE" ]]; then
        log "Database synchronization not enabled"
        exit 0
    fi

    if [[ ! -f /var/log/wordpress-install-complete ]]; then
        log "WordPress bootstrap not completed"
        exit 1
    fi

    if [[ -z "$MYSQL" || -z "$MYSQLDUMP" ]]; then
        log "ERROR: MySQL client tools missing"
        exit 1
    fi

    if [[ ! -r "$RDS_CA" ]]; then
        log "ERROR: RDS CA certificate missing"
        exit 1
    fi

    case "$SERVER_ROLE:$DB_NAME" in
        prod:proddb|dr:drdb)
            ;;
        *)
            log "ERROR: Unexpected role/database combination"
            exit 1
            ;;
    esac
}

# Escape values for a MySQL option file
escape_mysql_option() {

    printf '%s' "$1" |
        sed 's/\\/\\\\/g; s/"/\\"/g'
}

# Retrieve current credentials from Secrets Manager
create_mysql_config() {

    local config_file="$1"
    local secret_json
    local db_username
    local db_password

    secret_json="$(
        "$AWS" secretsmanager get-secret-value \
            --secret-id "$DB_SECRET_ARN" \
            --query SecretString \
            --output text
    )"

    db_username="$(
        jq -er '.username | strings | select(length > 0)' \
            <<< "$secret_json"
    )"

    db_password="$(
        jq -er '.password | strings | select(length > 0)' \
            <<< "$secret_json"
    )"

    # Prevent multiline values in the option file
    if [[ "$db_username$db_password" == *$'\n'* ||
          "$db_username$db_password" == *$'\r'* ]]; then
        log "ERROR: Unsupported multiline database credential"
        return 1
    fi

    cat > "$config_file" <<EOF
[client]
host=$DB_HOST
port=$DB_PORT
user="$(escape_mysql_option "$db_username")"
password="$(escape_mysql_option "$db_password")"
protocol=TCP
ssl-ca=$RDS_CA
ssl-verify-server-cert
EOF

    chmod 600 "$config_file"

    unset secret_json db_username db_password
}

# Verify database connectivity
check_database_connection() {

    local config_file="$1"

    "$MYSQL" \
        --defaults-extra-file="$config_file" \
        --database="$DB_NAME" \
        --batch \
        --skip-column-names \
        -e "SELECT 1;" >/dev/null
}

# Create temporary protected working directory
create_work_directory() {

    mktemp -d /run/wordpress-db-sync.XXXXXX
}
