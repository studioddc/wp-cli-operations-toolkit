# WP-CLI Safety Guidelines

These guidelines apply to every script and example in this repository, and to
any WP-CLI-based administration work performed against a production site.

## Dry-Run First

Every script that modifies content, metadata, or the database defaults to a
dry-run mode. A dry-run reports what would change without writing anything.
Only re-run with the documented confirm flag once the dry-run output has been
reviewed and matches expectations.

## Backups Before Destructive Operations

Run `scripts/wp-cli-backup-before-destructive.sh` before any bulk update,
search-and-replace, or deletion. It exports the database and records the
current WordPress core and plugin versions so a recovery point exists.

A dry-run does not remove the need for a backup: a backup protects against
mistakes in the confirmed run, not against errors in the dry-run report
itself.

## Capability and Environment Checks

`scripts/wp-cli-environment-check.sh` confirms WP-CLI is available, that the
target path is a valid WordPress installation, and that the database is
reachable, before any content operation is attempted.

Admin-triggered variants of batch operations (see
`examples/mu-plugin-safe-batch-helpers.php`) must verify a nonce and check
`current_user_can()` before processing any submitted data.

## Working With Production Data

- Never run search-and-replace directly against a production database
  without first testing on a staging copy.
- Always scope bulk operations with `--post-type`, `--post-status`, or
  equivalent filters rather than operating against every post on the site.
- Review dry-run output line by line on sites with a small number of posts;
  spot-check a representative sample on larger sites.

## Scope of This Repository

These scripts are examples intended to be adapted to a specific site and
workflow. They are not a general-purpose plugin and are not intended to be
installed as-is on a production WordPress site without review.
