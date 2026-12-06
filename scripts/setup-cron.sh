#!/bin/bash

set -Eeuo pipefail

source /opt/wordpress-sync/file-sync-common.sh

FILE_CRON="/etc/cron.d/wordpress-file-sync"

DB_CRON="/etc/cron.d/wordpress-db-sync"

case "$SERVER_ROLE" in

    prod)

        FILE_SCRIPT="/opt/wordpress-sync/prod-file-sync.sh"

        DB_SCRIPT="/opt/wordpress-sync/db-backup.sh"

        DB_SCHEDULE="*/2 * * * *"

        ;;

    dr)

        FILE_SCRIPT="/opt/wordpress-sync/dr-file-sync.sh"

        DB_SCRIPT="/opt/wordpress-sync/db-restore.sh"

        DB_SCHEDULE="1-59/2 * * * *"

        ;;

    *)

        echo "ERROR: Invalid server role"

        exit 1

        ;;

esac

# Configure file synchronization
cat > "$FILE_CRON" <<EOF
SHELL=/bin/bash
PATH=/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin
MAILTO=""

*/2 * * * * root $FILE_SCRIPT
EOF

# Configure database synchronization
cat > "$DB_CRON" <<EOF
SHELL=/bin/bash
PATH=/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin
MAILTO=""

$DB_SCHEDULE root $DB_SCRIPT
EOF

# Configure permissions
chown root:root "$FILE_CRON" "$DB_CRON"

chmod 644 "$FILE_CRON" "$DB_CRON"

# Configure log rotation
cat > /etc/logrotate.d/wordpress-sync <<'EOF'
/var/log/wordpress-sync/*.log {
    daily
    rotate 7
    compress
    delaycompress
    missingok
    notifempty
    create 0640 root root
}
EOF

chmod 644 /etc/logrotate.d/wordpress-sync

# Start and enable cron
systemctl enable --now crond

log "File synchronization cron configured"

log "Database synchronization cron configured"
