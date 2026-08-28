#!/usr/bin/env bash
#
# Multilingual Content Audit
#
# Compares post counts per post type across configured Polylang languages
# to identify translation coverage gaps. Requires Polylang to be active.
# Read-only, no changes are made.
#
# Usage:
#   ./wp-cli-multilingual-audit.sh --path=/path/to/wordpress --post-type=post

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

if ! wp plugin is-active polylang --path="$WP_PATH" >/dev/null 2>&1; then
  echo "Error: Polylang is not active on this site. This script targets Polylang-based multilingual setups." >&2
  exit 1
fi

echo "Configured Languages"
echo "----------------------------------------"
wp pll language list --path="$WP_PATH" --fields=slug,name,locale

echo ""
echo "Published '$POST_TYPE' Count Per Language"
echo "----------------------------------------"

LANGUAGES=$(wp pll language list --path="$WP_PATH" --field=slug)

for LANG in $LANGUAGES; do
  COUNT=$(wp post list --path="$WP_PATH" --post_type="$POST_TYPE" --post_status=publish --lang="$LANG" --format=count)
  echo "$LANG: $COUNT published"
done

echo ""
echo "Review any language with a significantly lower count for missing translations."
