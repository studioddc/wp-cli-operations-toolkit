# Multilingual WordPress Operations

Notes on operating multilingual WordPress installations through WP-CLI,
relevant to Multilingual SEO and International SEO work.

## Translation Coverage

`scripts/wp-cli-multilingual-audit.sh` compares published post counts per
language for a given post type on Polylang-based sites. A significant gap
between languages usually indicates missing translations rather than a
deliberate editorial choice, and is worth confirming with the content owner
before assuming it is an error.

## Search and Replace Across Languages

When running `scripts/wp-cli-safe-search-replace.sh` on a multilingual site,
scope the operation per language where the replacement value differs by
locale (for example, hreflang-specific URLs), rather than assuming a single
global replacement is correct across all languages.

## Metadata Per Language

SEO metadata (title, description, structured data) should be reviewed per
language, not only for the default language. `scripts/wp-cli-seo-metadata-audit.sh`
can be run once per language by combining it with Polylang's language query
parameters at the `wp post list` level if the audit needs to be language-aware.

## Taxonomy Structures

Category and tag structures are frequently duplicated per language in
Polylang. `scripts/wp-cli-taxonomy-audit.sh` reports empty terms across all
registered taxonomies, which is useful for spotting duplicated or unused
per-language taxonomy terms left over from translation setup.
