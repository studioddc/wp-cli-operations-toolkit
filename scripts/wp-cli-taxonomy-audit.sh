#!/usr/bin/env bash
#
# Taxonomy Audit
#
# Reports registered taxonomies, term counts, and terms with zero attached
# posts, to support taxonomy architecture cleanup and Technical SEO review
# of category and tag structures. Read-only, no changes are made.
#
# Usage:
#   ./wp-cli-taxonomy-audit.sh --path=/path/to/wordpress

set -euo pipefail

WP_PATH=""

for arg in "$@"; do
  case "$arg" in
    --path=*)
      WP_PATH="${arg#*=}"
      ;;
  esac
done

if [ -z "$WP_PATH" ]; then
  echo "Error: --path=/path/to/wordpress is required." >&2
  exit 1
fi

echo "Registered Taxonomies"
echo "----------------------------------------"
wp taxonomy list --path="$WP_PATH" --fields=name,label,object_type

echo ""
echo "Terms With Zero Posts (Per Taxonomy)"
echo "----------------------------------------"

TAXONOMIES=$(wp taxonomy list --path="$WP_PATH" --field=name)

for TAX in $TAXONOMIES; do
  EMPTY_TERMS=$(wp term list "$TAX" --path="$WP_PATH" --fields=term_id,name,count --format=csv \
    | awk -F',' 'NR==1{next} $3==0 {print}')

  if [ -n "$EMPTY_TERMS" ]; then
    echo "Taxonomy: $TAX"
    echo "$EMPTY_TERMS"
    echo ""
  fi
done

echo "Audit complete. Review empty terms for consolidation or removal to keep taxonomy architecture clean."
