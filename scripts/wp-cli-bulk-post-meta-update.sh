#!/usr/bin/env bash
#
# Bulk Post Meta Update
#
# Updates a single post meta key across all posts of a given post type,
# reading values from a two-column CSV file (post_id,value). Runs in
# dry-run mode by default; requires --confirm to write changes.
#
# CSV format (see examples/featured-images-map.csv for a similar pattern):
#   post_id,value
#   101,Custom Value One
#   102,Custom Value Two
#
# Usage:
#   ./wp-cli-bulk-post-meta-update.sh --path=/path/to/wordpress \
#       --meta-key=_custom_field --csv=/path/to/values.csv [--confirm]

set -euo pipefail

WP_PATH=""
META_KEY=""
CSV_FILE=""
CONFIRM=false

for arg in "$@"; do
  case "$arg" in
    --path=*)
      WP_PATH="${arg#*=}"
      ;;
    --meta-key=*)
      META_KEY="${arg#*=}"
      ;;
    --csv=*)
      CSV_FILE="${arg#*=}"
      ;;
    --confirm)
      CONFIRM=true
      ;;
  esac
done

if [ -z "$WP_PATH" ] || [ -z "$META_KEY" ] || [ -z "$CSV_FILE" ]; then
  echo "Error: --path, --meta-key, and --csv are required." >&2
  exit 1
fi

if [ ! -f "$CSV_FILE" ]; then
  echo "Error: CSV file not found: $CSV_FILE" >&2
  exit 1
fi

echo "Meta Key: $META_KEY"
echo "Mode: $([ "$CONFIRM" = true ] && echo "APPLY" || echo "DRY RUN")"
echo "----------------------------------------"

# Skip the header row and process each post_id/value pair.
tail -n +2 "$CSV_FILE" | while IFS=',' read -r POST_ID VALUE; do
  [ -z "$POST_ID" ] && continue

  CURRENT_VALUE=$(wp post meta get "$POST_ID" "$META_KEY" --path="$WP_PATH" 2>/dev/null || echo "(none)")
  echo "Post $POST_ID: current='$CURRENT_VALUE' -> new='$VALUE'"

  if [ "$CONFIRM" = true ]; then
    wp post meta update "$POST_ID" "$META_KEY" "$VALUE" --path="$WP_PATH"
  fi
done

echo "----------------------------------------"
if [ "$CONFIRM" != true ]; then
  echo "Dry run only. No changes were made. Re-run with --confirm to apply."
else
  echo "Bulk update complete."
fi
