#!/bin/bash

# Error handling: Kisi bhi maslay par script ruk jayegi
set -e

# --- Variables ---
SOURCE=$1
BACKUP_DIR="/c/backups"
LOG_DIR="/c/var/log"
LOG_FILE="$LOG_DIR/backup.log"
TIMESTAMP=$(date +%Y-%m-%d_%H-%M-%S)
BACKUP_NAME="backup_$TIMESTAMP.tar.gz"

# --- Functions ---
log_msg() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" >> "$LOG_FILE"
}

# --- Main Logic ---

# 1. Check folder paths
mkdir -p "$BACKUP_DIR"
mkdir -p "$LOG_DIR"

# 2. Edge Case: Argument check
if [ -z "$SOURCE" ]; then
    log_msg "ERROR: Source folder argument missing."
    echo "Usage: bash backup.sh /path/to/source"
    exit 1
fi

# 3. Edge Case: Source folder check
if [ ! -d "$SOURCE" ]; then
    log_msg "ERROR: Source $SOURCE not found."
    echo "Error: Source folder nahi mila!"
    exit 1
fi

# 4. Create Compressed Backup (.tar.gz)
log_msg "START: Backing up $SOURCE"

# Disk full handle karne ke liye exit code check
if tar -czf "$BACKUP_DIR/$BACKUP_NAME" -C "$(dirname "$SOURCE")" "$(basename "$SOURCE")" 2>> "$LOG_FILE"; then
    log_msg "SUCCESS: Saved to $BACKUP_DIR/$BACKUP_NAME"
    echo "Zabardast! Backup ban gaya hai."
else
    log_msg "ERROR: Backup failed (Disk full or permissions)."
    exit 1
fi

# 5. Bonus: Delete backups older than 7 days
log_msg "CLEANUP: Checking for old backups..."
find "$BACKUP_DIR" -type f -name "*.tar.gz" -mtime +7 -exec rm {} \;
log_msg "DONE."

exit 0