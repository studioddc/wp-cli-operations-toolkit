#!/usr/bin/env bash
#
# Safe Search and Replace
#
# Wraps `wp search-replace` in a mandatory dry-run step. The script always
# runs in dry-run mode first and only performs the real replacement when
# --confirm is explicitly passed. It does not create a backup itself; run
# wp-cli-backup-before-destructive.sh first.
#
# Usage:
#   ./wp-cli-safe-search-replace.sh --path=/path/to/wordpress \
#       --search="http://old.example.com" --replace="https://new.example.com" [--confirm]

set -euo pipefail

WP_PATH=""
SEARCH=""
REPLACE=""
CONFIRM=false

for arg in "$@"; do
  case "$arg" in
    --path=*)
      WP_PATH="${arg#*=}"
      ;;
    --search=*)
      SEARCH="${arg#*=}"
      ;;
    --replace=*)
      REPLACE="${arg#*=}"
      ;;
    --confirm)
      CONFIRM=true
      ;;
  esac
done

if [ -z "$WP_PATH" ] || [ -z "$SEARCH" ] || [ -z "$REPLACE" ]; then
  echo "Error: --path, --search, and --replace are required." >&2
  exit 1
fi

echo "Running dry-run search-replace: '$SEARCH' -> '$REPLACE'"
wp search-replace "$SEARCH" "$REPLACE" \
  --path="$WP_PATH" \
  --all-tables-with-prefix \
  --dry-run \
  --report-changed-only

if [ "$CONFIRM" != true ]; then
  echo "----------------------------------------"
  echo "Dry run only. No changes were made."
  echo "Confirm a backup exists, then re-run with --confirm to apply the replacement."
  exit 0
fi

echo "----------------------------------------"
echo "Confirm flag detected. Applying search-replace."
wp search-replace "$SEARCH" "$REPLACE" \
  --path="$WP_PATH" \
  --all-tables-with-prefix \
  --report-changed-only

echo "Search-replace complete. Verify affected pages and flush any caches."
