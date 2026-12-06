#!/bin/bash

set -Eeuo pipefail
umask 027

# Load environment-specific configuration
CONFIG_FILE="/etc/wordpress-sync/sync.env"

if [[ ! -r "$CONFIG_FILE" ]]; then
    echo "ERROR: Synchronization configuration not found"
    exit 1
fi

source "$CONFIG_FILE"

# Validate required configuration
: "${AWS_REGION:?AWS region is required}"
: "${MEDIA_BUCKET:?Media bucket is required}"
: "${BACKUP_BUCKET:?Backup bucket is required}"
: "${SERVER_ROLE:?Server role is required}"

export AWS_REGION
export AWS_DEFAULT_REGION="$AWS_REGION"
export AWS_PAGER=""
export AWS_RETRY_MODE="standard"
export AWS_MAX_ATTEMPTS="5"

# Directory configuration
WP_ROOT="/var/www/html"
UPLOAD_DIR="$WP_ROOT/wp-content/uploads"

SYNC_HOME="/opt/wordpress-sync"
LOG_DIR="/var/log/wordpress-sync"
LOCK_DIR="/run/lock/wordpress-sync"

PAUSE_FILE="/etc/wordpress-sync/paused"
READY_FILE="/etc/wordpress-sync/ready"

AWS="/usr/bin/aws"

mkdir -p "$LOG_DIR" "$LOCK_DIR"

# Timestamp-based logging
log() {
    printf '[%s] [%s] %s\n' \
        "$(date '+%Y-%m-%d %H:%M:%S %Z')" \
        "$SERVER_ROLE" "$*"
}

# Common synchronization filters
CODE_FILTERS=(
    --exclude "*"
    --include "*.php"
    --include "wp-admin/*"
    --include "wp-includes/*"
    --include "wp-content/plugins/*"
    --include "wp-content/themes/*"
    --include "wp-content/languages/*"
    --exclude "wp-config.php"
    --exclude "*/wp-config.php"
    --exclude "wp-config*.php"
    --exclude "*/wp-config*.php"
    --exclude "wp-content/uploads/*"
    --exclude "wp-content/cache/*"
    --exclude "wp-content/upgrade/*"
    --exclude "wp-content/backup*"
    --exclude "wp-content/debug.log"
    --exclude ".env*"
    --exclude "*/.env*"
    --exclude ".git/*"
    --exclude "*/.git/*"
    --exclude "*.sql"
    --exclude "*.sql.gz"
    --exclude "*.log"
    --exclude "*.pem"
    --exclude "*.key"
    --exclude "*.ppk"
    --exclude "*.zip"
    --exclude "*.tar.gz"
    --exclude "*.bak"
    --exclude "*.old"
)

MEDIA_FILTERS=(
    --exclude "*.php"
    --exclude "*.php*"
    --exclude "*.phtml"
    --exclude "*.phar"
    --exclude "*.cgi"
    --exclude "*.pl"
    --exclude "*.sh"
    --exclude "*.htaccess"
    --exclude "*.user.ini"
    --exclude ".env*"
    --exclude "*/.env*"
    --exclude "*.sql"
    --exclude "*.sql.gz"
    --exclude "*.pem"
    --exclude "*.key"
    --exclude "*.log"
)

# Validate synchronization prerequisites
check_ready() {

    if [[ -f "$PAUSE_FILE" ]]; then
        log "Synchronization paused"
        exit 0
    fi

    if [[ ! -f "$READY_FILE" ]]; then
        log "Synchronization not enabled"
        exit 0
    fi

    if [[ ! -f "$WP_ROOT/wp-config.php" ]]; then
        log "ERROR: WordPress configuration missing"
        exit 1
    fi

    if [[ ! -d "$WP_ROOT/wp-includes" ]]; then
        log "ERROR: WordPress installation missing"
        exit 1
    fi

    if [[ ! -x "$AWS" ]]; then
        log "ERROR: AWS CLI not installed"
        exit 1
    fi
}
