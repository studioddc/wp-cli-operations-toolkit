#!/usr/bin/env bash
#
# SEO Metadata Audit
#
# Reports posts missing an SEO title or meta description, based on Yoast
# SEO meta keys, to support Technical SEO and Metadata Optimization review.
# Read-only, no changes are made.
#
# Usage:
#   ./wp-cli-seo-metadata-audit.sh --path=/path/to/wordpress --post-type=post

set -euo pipefail

WP_PATH=""
POST_TYPE="post"

for arg in "$@"; do
  case "$arg" in
    --path=*)
      WP_PATH="${arg#*=}"
      ;;
    --post-type=*)
      POST_TYPE="${arg#*=}"
      ;;
  esac
done

if [ -z "$WP_PATH" ]; then
  echo "Error: --path=/path/to/wordpress is required." >&2
  exit 1
fi

echo "Auditing SEO Metadata For Post Type: $POST_TYPE"
echo "----------------------------------------"

POST_IDS=$(wp post list --path="$WP_PATH" --post_type="$POST_TYPE" --post_status=publish --field=ID)

MISSING_TITLE=0
MISSING_DESCRIPTION=0
TOTAL=0

for ID in $POST_IDS; do
  TOTAL=$((TOTAL + 1))
  TITLE=$(wp post meta get "$ID" "_yoast_wpseo_title" --path="$WP_PATH" 2>/dev/null || echo "")
  DESCRIPTION=$(wp post meta get "$ID" "_yoast_wpseo_metadesc" --path="$WP_PATH" 2>/dev/null || echo "")

  if [ -z "$TITLE" ]; then
    echo "Post $ID: missing SEO title"
    MISSING_TITLE=$((MISSING_TITLE + 1))
  fi

  if [ -z "$DESCRIPTION" ]; then
    echo "Post $ID: missing meta description"
    MISSING_DESCRIPTION=$((MISSING_DESCRIPTION + 1))
  fi
done

echo "----------------------------------------"
echo "Total Posts Checked: $TOTAL"
echo "Missing SEO Title: $MISSING_TITLE"
echo "Missing Meta Description: $MISSING_DESCRIPTION"
echo ""
echo "Note: This checks explicit Yoast overrides only. Posts relying on Yoast's"
echo "default title or description templates will not appear as missing here."
