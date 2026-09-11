---
title: dverse Core Module
---

# dverse Core Module

Single-package R module that implements the whole product. No sub-packages, no micro-services — one `DESCRIPTION`, one `NAMESPACE`, five R files.

## Purpose

Create a tidy `tibble` of documentation metadata for an arbitrary set of installed R packages (the *universe*), optionally hyperlinking each `topic` to its online reference. Used to build the universe-wide reference index for a meta-package site (pkgdown) or for interactive exploration.

## Responsibilities

- Discover docs via `utils::hsearch_db()`
- Filter to the requested universe, warn on unattached packages, abort on unknown packages
- Normalize S3 method aliases, collapse per-topic, select + arrange columns
- Optionally interpolate `url_template`(s) via `glue` into `<a href=…>` anchors, with automatic `/reference/` → `/articles/` derivation for vignettes
- Probe URL liveness via `curl` (separate helper `is_online()`)

## Public API / Entry points

| Symbol | File | Signature | Notes |
|---|---|---|---|
| `document_universe()` | [`document_universe.R`](../../R/document_universe.R) | `function(x, url_template = NULL)` | Exported. Returns `tibble(topic, alias, title, concept, type, keyword, package)`. |
| `is_online()` | [`is_online.R`](../../R/is_online.R) | `function(x)` | Exported. Vectorized over href strings or bare URLs; returns `logical`. |
| `search_documentation()` | [`search_documentation.R`](../../R/search_documentation.R) | `function()` | Internal (not exported). Wraps `hsearch_db`. |
| `s3_strip_class()` | [`s3_strip_class.R`](../../R/s3_strip_class.R) | `function(x)` | Internal. Used by `collapse_alias`. |

Private helpers (all in `R/document_universe.R`): `document_universe_impl()`, `pick_doc()`, `tidy_reference()`, `collapse_alias()`, `may_strip_s3class()`, `warn_unnattached()`, `attached()`, `abort_unavailable_package()`, `to_href()`, `vignettes_template()`; plus `is_online_once()` / `extract_url()` in `R/is_online.R` and `s3_strip_class_impl()` / `is_s3_method()` in `R/s3_strip_class.R`.

## Key files

- [`R/document_universe.R`](../../R/document_universe.R) — 174 LOC, 90% of product logic
- [`R/search_documentation.R`](../../R/search_documentation.R) — 9 LOC, thinnest file
- [`R/s3_strip_class.R`](../../R/s3_strip_class.R) — 35 LOC, S3 disambiguation
- [`R/is_online.R`](../../R/is_online.R) — 31 LOC, curl probe
- [`R/dverse-package.R`](../../R/dverse-package.R) — 24 LOC, package doc + import declarations
- [`DESCRIPTION`](../../DESCRIPTION), [`NAMESPACE`](../../NAMESPACE), `man/document_universe.Rd` — package shell
- `tests/testthat/test-document_universe.R` — 10 `test_that` blocks covering errors, warnings, href generation, S3 stripping, vignette liveness

## Dependencies

Depends on `R >= 3.6`. Imports `cli`, `curl`, `dplyr`, `glue`, `rlang`, `tibble`, `utils` (see [Dependencies & Design](../architecture/dependencies-design.md)). Suggests `DT`, `knitr`, `testthat`, `withr` for vignette/test only.

## Flows it participates in

- [Document-Universe Pipeline](../flows/document-universe-pipeline.md) — main flow, orchestrated here
- [URL Templating](../flows/url-templating.md) — branching inside `document_universe_impl`
- [S3 Class Stripping](../flows/s3-class-stripping.md) — called via `collapse_alias`

## Concepts it uses

- [Universe](../concepts/universe.md), [Documentation Metadata](../concepts/documentation-metadata.md), [URL Template](../concepts/url-template.md), [S3 Method](../concepts/s3-method.md), [Help Database](../concepts/help-database.md), [Online Check](../concepts/online-check.md)

## Guides

- [Creating a Universe Reference](../guides/creating-universe-reference.md)
- [Custom URL Templates](../guides/custom-url-templates.md)
