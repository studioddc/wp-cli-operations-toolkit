#!/usr/bin/env bash
#
# Featured Image Batch Assignment
#
# Assigns featured images to posts from a CSV mapping of post_id to an
# already-imported attachment ID. It does not download or import media;
# import media first with `wp media import`, then map attachment IDs here.
# Runs in dry-run mode by default; requires --confirm to write changes.
#
# CSV format: post_id,attachment_id
#
# Usage:
#   ./wp-cli-featured-image-batch.sh --path=/path/to/wordpress \
#       --csv=/path/to/featured-images-map.csv [--confirm]

set -euo pipefail

WP_PATH=""
CSV_FILE=""
CONFIRM=false

for arg in "$@"; do
  case "$arg" in
    --path=*)
      WP_PATH="${arg#*=}"
      ;;
    --csv=*)
      CSV_FILE="${arg#*=}"
      ;;
    --confirm)
      CONFIRM=true
      ;;
  esac
done

if [ -z "$WP_PATH" ] || [ -z "$CSV_FILE" ]; then
  echo "Error: --path and --csv are required." >&2
  exit 1
fi

if [ ! -f "$CSV_FILE" ]; then
  echo "Error: CSV file not found: $CSV_FILE" >&2
  exit 1
fi

echo "Mode: $([ "$CONFIRM" = true ] && echo "APPLY" || echo "DRY RUN")"
echo "----------------------------------------"

tail -n +2 "$CSV_FILE" | while IFS=',' read -r POST_ID ATTACHMENT_ID; do
  [ -z "$POST_ID" ] && continue

  if ! wp post get "$ATTACHMENT_ID" --path="$WP_PATH" >/dev/null 2>&1; then
    echo "Post $POST_ID: skipped, attachment $ATTACHMENT_ID does not exist."
    continue
  fi

  echo "Post $POST_ID: set featured image to attachment $ATTACHMENT_ID"

  if [ "$CONFIRM" = true ]; then
    wp post meta update "$POST_ID" "_thumbnail_id" "$ATTACHMENT_ID" --path="$WP_PATH"
  fi
done

echo "----------------------------------------"
if [ "$CONFIRM" != true ]; then
  echo "Dry run only. No changes were made. Re-run with --confirm to apply."
else
  echo "Featured image assignment complete."
fi
