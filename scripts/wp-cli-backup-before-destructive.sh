#!/usr/bin/env bash
#
# Backup Before Destructive Operation
#
# Creates a timestamped database export and a note of the current WordPress
# and plugin versions before any bulk or destructive WP-CLI operation runs.
# This script performs no destructive action itself; it only prepares a
# recovery point.
#
# Usage:
#   ./wp-cli-backup-before-destructive.sh --path=/path/to/wordpress --output=/path/to/backups

set -euo pipefail

WP_PATH=""
OUTPUT_DIR=""

for arg in "$@"; do
  case "$arg" in
    --path=*)
      WP_PATH="${arg#*=}"
      ;;
    --output=*)
      OUTPUT_DIR="${arg#*=}"
      ;;
  esac
done

if [ -z "$WP_PATH" ] || [ -z "$OUTPUT_DIR" ]; then
  echo "Error: --path=/path/to/wordpress and --output=/path/to/backups are required." >&2
  exit 1
fi

mkdir -p "$OUTPUT_DIR"

TIMESTAMP=$(date +"%Y%m%d-%H%M%S")
DB_EXPORT_FILE="$OUTPUT_DIR/db-backup-$TIMESTAMP.sql"
VERSIONS_FILE="$OUTPUT_DIR/versions-$TIMESTAMP.txt"

echo "Exporting database to: $DB_EXPORT_FILE"
wp db export "$DB_EXPORT_FILE" --path="$WP_PATH"

echo "Recording WordPress core and plugin versions to: $VERSIONS_FILE"
{
  echo "Backup Timestamp: $TIMESTAMP"
  echo ""
  echo "WordPress Core Version:"
  wp core version --path="$WP_PATH"
  echo ""
  echo "Active Plugins:"
  wp plugin list --status=active --path="$WP_PATH"
} > "$VERSIONS_FILE"

echo "----------------------------------------"
echo "Backup complete."
echo "Database Export: $DB_EXPORT_FILE"
echo "Version Snapshot: $VERSIONS_FILE"
echo "----------------------------------------"
echo "Verify the backup files above before running any destructive operation."
