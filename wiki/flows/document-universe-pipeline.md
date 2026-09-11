---
title: Document-Universe Pipeline
---

# Document-Universe Pipeline

End-to-end of `document_universe(x, url_template)` — from a character vector of package names to a tibble ready for `DT`/`kable`/pkgdown.

## Diagram

```mermaid
sequenceDiagram
  participant U as User
  participant DU as document_universe
  participant IMPL as impl
  participant WA as warn_unnattached
  participant PD as pick_doc
  participant SD as search_documentation
  participant HDB as hsearch_db
  participant TR as tidy_reference
  participant CA as collapse_alias
  participant S3 as s3_strip_class
  participant HR as to_href
  U->>DU: x and url_template
  DU->>IMPL: x url_template
  IMPL->>WA: warn_unnattached
  WA-->>IMPL: cli_warn if not attached
  IMPL->>PD: pick_doc
  PD->>SD: search_documentation
  SD->>HDB: hsearch_db
  HDB-->>SD: list of data frames
  SD-->>PD: full_join plus tolower plus tibble
  PD->>PD: select unique filter abort if none
  PD-->>IMPL: filtered docs
  IMPL->>TR: tidy_reference strip true
  TR->>CA: collapse_alias
  CA->>S3: may_strip_s3class grouped by topic
  S3-->>CA: paste unique alias
  CA-->>TR: unique rows
  TR-->>IMPL: select 7 cols arrange alias
  alt url_template not null
    IMPL->>HR: mutate topic case_when glue
    HR-->>IMPL: href topic
  end
  IMPL-->>DU: tibble
  DU-->>U: as_tibble
```

## Narrative

1. **Entry** — `document_universe()` in [`R/document_universe.R`](../../R/document_universe.R) is a one-line wrapper: `as_tibble(document_universe_impl(...))`. All logic lives in `document_universe_impl()`.
2. **Attachment warning** — `warn_unnattached(x)` checks `attached(x)` via `is_attached("package:{x}")` from `rlang`. If any package is installed but not `library()`-ed, `cli::cli_warn` emits `"Not attached: …"`. This is non-fatal; the function continues (see test `warns if a package isn't attached` in `tests/testthat/test-document_universe.R`).
3. **Discovery** — `pick_doc(x)` calls `search_documentation()` (see [Help Database](../concepts/help-database.md)). That function does `Reduce(full_join, hsearch_db())` — `hsearch_db()` returns a list of per-package `data.frame`s; `full_join` merges them column-wise (tolerating missing fields), then `set_names(tolower)` normalizes column names.
4. **Filtering** — `pick_doc` drops `libpath`/`id`/`encoding`/`name`, `unique()`, then `filter(package %in% x)`. If no rows survive, `abort_unavailable_package()` `cli_abort`s `"No package matches '{x}'"`.
5. **Tidying** — `tidy_reference()` → `collapse_alias()` groups by `topic` and collapses `alias` via `may_strip_s3class`. With `strip_s3class=TRUE` (always), each alias is run through `s3_strip_class()` (see [S3 Class Stripping](./s3-class-stripping.md)). Result is `unique()`, then `select` 7 columns and `arrange(alias)`.
6. **Hyperlinking (optional)** — if `url_template` is not `NULL`, validate length (1 or 2, else `cli_abort`), derive `vignettes` template, then `mutate(topic = case_when(type=="help" ~ to_href(glue(manual)), type=="vignette" ~ to_href(glue(vignettes_template())), .default = topic))`. `to_href` is `paste0("<a href=", template, ">", topic, "</a>")`; `vignettes_template` is `gsub("/reference/", "/articles/", template)` when length 1 (see [URL Templating](./url-templating.md)).
7. **Return** — `as_tibble(out)` ensures tibble class even if `hsearch_db` returned a data.frame.

## Error / warning surfaces

- `x` contains unknown package → `cli_abort("No package matches …")`
- `x` contains unattached but installed package → `cli_warn("Not attached: …")` (continues)
- `url_template` length >2 → `cli_abort("must be of length 1 or 2, not {n}")`
- `url_template` with invalid `glue` vars (e.g. `{bad}`) → `glue` error bubbled up, caught in test `"with bad url_template errors gracefully"` via `expect_error(..., "not found")`

## Cross-links

- Module: [dverse Core](../modules/dverse-core.md)
- Architecture: [System Overview](../architecture/system-overview.md)
- Companion flows: [URL Templating](./url-templating.md), [S3 Stripping](./s3-class-stripping.md)
- Concepts: [Documentation Metadata](../concepts/documentation-metadata.md), [Help Database](../concepts/help-database.md), [Universe](../concepts/universe.md)
