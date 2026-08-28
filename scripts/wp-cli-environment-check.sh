#!/usr/bin/env bash
#
# WP-CLI Environment Check
#
# Verifies that WP-CLI is available, that the target directory is a valid
# WordPress installation, and that the current environment is safe to run
# further operations against, before any content or database script executes.
#
# Usage:
#   ./wp-cli-environment-check.sh --path=/path/to/wordpress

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

echo "Checking WP-CLI availability..."
if ! command -v wp >/dev/null 2>&1; then
  echo "Error: WP-CLI is not installed or not on PATH." >&2
  exit 1
fi

echo "Checking WordPress installation at: $WP_PATH"
if ! wp core is-installed --path="$WP_PATH" >/dev/null 2>&1; then
  echo "Error: No installed WordPress site found at the given path." >&2
  exit 1
fi

WP_VERSION=$(wp core version --path="$WP_PATH")
DB_CHECK=$(wp db check --path="$WP_PATH" >/dev/null 2>&1 && echo "OK" || echo "FAILED")
CURRENT_USER=$(whoami)

echo "----------------------------------------"
echo "WordPress Version: $WP_VERSION"
echo "Database Connectivity: $DB_CHECK"
echo "Executing System User: $CURRENT_USER"
echo "----------------------------------------"

if [ "$DB_CHECK" != "OK" ]; then
  echo "Error: Database connectivity check failed. Resolve this before running further operations." >&2
  exit 1
fi

echo "Environment check passed. It is safe to proceed with further WP-CLI operations."
