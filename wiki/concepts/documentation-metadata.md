---
title: Documentation Metadata
---

# Documentation Metadata

The row-level data `dverse` produces: one row per documented topic (help page or vignette) in the universe, with 7 normalized columns.

## Schema

| Column | Meaning | Example |
|---|---|---|
| `topic` | Rd topic name (or `<a href=…>topic</a>` if templated) | `tribble`, `types` |
| `alias` | Comma-joined aliases for the topic, S3-stripped | `tribble`, `add_row` |
| `title` | Rd title | `Row-wise tibble creation` |
| `concept` | Rd concept | `addition` or `NA` |
| `type` | `"help"` or `"vignette"` | `help` |
| `keyword` | Rd keyword | `internal` or `NA` |
| `package` | Owning package | `tibble` |

Only these 7 survive `tidy_reference()` in [`R/document_universe.R`](../../R/document_universe.R) (`select(topic, alias, title, concept, type, keyword, package)` + `arrange(alias)`). The raw `hsearch_db` fields `libpath`, `id`, `encoding`, `name` are dropped in `pick_doc()`.

## Why it matters

This is the contract downstream consumers (pkgdown index, `DT::datatable`, `knitr::kable`) depend on. 7 `character` columns, sorted by `alias`, no list-columns — trivial to `arrange`/`filter` with `dplyr`.

## Where it lives

- **Produced by** — `tidy_reference()` → `collapse_alias()` → `select/arrange` in `R/document_universe.R`
- **Sourced from** — `search_documentation()` in [`R/search_documentation.R`](../../R/search_documentation.R) via `hsearch_db` (see [Help Database](./help-database.md))
- **Typed by** — `type` drives the `case_when` in URL templating (see [URL Template](./url-template.md) + [URL Templating](../flows/url-templating.md))

## Related

- [Universe](./universe.md), [S3 Method](./s3-method.md), [Help Database](./help-database.md)
- Flow: [Document-Universe Pipeline](../flows/document-universe-pipeline.md)
