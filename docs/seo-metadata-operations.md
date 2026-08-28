# SEO Metadata Operations

Practical notes on managing SEO metadata at scale through WP-CLI.

## What the Audit Checks

`scripts/wp-cli-seo-metadata-audit.sh` reads the `_yoast_wpseo_title` and
`_yoast_wpseo_metadesc` post meta keys directly. It reports only explicit
overrides that are missing. Posts relying on a Yoast SEO title or
description template will not appear as missing, since no override exists
to check; template coverage should be verified separately in the Yoast SEO
settings.

## Bulk Metadata Updates

`scripts/wp-cli-bulk-post-meta-update.sh` can update any post meta key,
including SEO metadata keys, from a CSV file. When using it for SEO
metadata:

- Keep title values within a reasonable length for search result display.
- Keep description values within a reasonable length for search result
  display.
- Avoid duplicate values across posts; duplicate titles and descriptions
  undermine differentiation in search results and can contribute to
  duplicate content signals.

## Verification After Bulk Changes

After applying a bulk metadata update, spot-check a sample of updated posts
directly in the WordPress admin editor to confirm the SEO plugin is reading
the updated values correctly, and re-submit affected URLs through Search
Console if the change is significant.
