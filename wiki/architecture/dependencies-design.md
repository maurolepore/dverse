---
title: Dependencies & Design Decisions
---

# Dependencies & Design Decisions

Why the package pulls what it pulls, and what it deliberately does not do.

## Dependency map

```mermaid
flowchart TD
  dverse --> dplyr
  dverse --> glue
  dverse --> tibble
  dverse --> cli
  dverse --> curl
  dverse --> rlang
  dverse --> utils
  dplyr --> tibble
  glue --> base
  cli --> base
  curl --> base
  rlang --> base
  utils --> base
```

## Imports (from [`DESCRIPTION`](../../DESCRIPTION) / [`NAMESPACE`](../../NAMESPACE))

| Dep | Used for | Why this one |
|---|---|---|
| `dplyr` (`arrange`, `case_when`, `filter`, `full_join`, `mutate`, `select`) | `search_documentation()` joins `hsearch_db` list + `document_universe_impl` filtering/tidying | Idiomatic tidy pipelines; keeps `tidy_reference`/`pick_doc` readable. Cost: pulls `vctrs`, `tidyselect` transitively, but package is small and pkgdown sites already depend on tidyverse. Alternative `data.table` or base would be faster but less consistent with universe's tidy audience. |
| `glue` (`glue()`) | Interpolates `url_template` (`"https://{package}.tidyverse.org/reference/{topic}.html"`) | Mustache-style `{var}` is exactly the `url_template` contract. `sprintf` would require positional args; `glue` keeps templates human-writable. |
| `tibble` (`as_tibble()`) | Returns `document_universe()` as tibble | Users pipe into `dplyr`/`DT`; tibble printing is nicer than data.frame. |
| `cli` (`cli_abort`, `cli_warn`) | Error on bad `url_template` length, unavailable package, unattached warning | Structured, colored diagnostics with inline `{var}` interpolation. Could use `stop`/`warning` but `cli` matches tidyverse style. |
| `curl` (`curl_fetch_memory`, `new_handle`) | `is_online()` HTTP 200 probe | Lower-level than `httr`; no extra deps. Uses `new_handle()` per call, no connection pooling. |
| `rlang` (`.data`, `is_attached`, `set_names`, `warn`) | `.data` pronoun for `dplyr`, `is_attached` for `attached()`, `tolower` renaming via `set_names` | `is_attached` avoids `search()` string matching; `.data` silences `R CMD check` notes. |
| `utils` (`hsearch_db`, `isS3method`) | Core discovery (`hsearch_db()`) and S3 detection (`isS3method`) | Base R; no alternative. `hsearch_db` is the only public API that aggregates Rd metadata across installed packages. |

## Suggests (optional)

`DT`, `knitr`, `testthat`, `withr` — only for vignette/test rendering; not required at runtime. `_pkgdown.yml` and `vignettes/articles/dverse.Rmd` exercise them but `document_universe()` itself never imports them.

## Design decisions & trade-offs

- **Single tibble schema** (`topic`, `alias`, `title`, `concept`, `type`, `keyword`, `package`) — fixed, narrow, pkgdown-friendly. No `libpath`/`id`/`encoding` leaked (dropped in `pick_doc()` via `select(-libpath, -id, -encoding, -name)`). Keeps downstream `arrange(alias)` stable.
- **`full_join` over `hsearch_db()` list** — `Reduce(full_join, hsearch_db())` merges per-package lists into one flat table. Could `rbind` but fields vary; `full_join` tolerates missing columns. Cost: O(n²) join vs `dplyr::bind_rows`; fine for < few thousand rows.
- **`strip_s3class = TRUE` hardcoded** — `document_universe_impl()` always calls `tidy_reference(pick, strip_s3class = TRUE)`. No public toggle; S3 stripping is considered a normalization, not an option (see [S3 Class Stripping](../flows/s3-class-stripping.md)).
- **No caching / memoization** — `search_documentation()` re-scans `hsearch_db()` each call. Universe rarely changes within a session; caching would require invalidation on `install.packages()`. Simplicity wins.
- **Warn on unattached, don't auto-attach** — `warn_unnattached()` via `cli_warn` + `is_attached("package:x")`. Auto-attaching would pollute `search()`. Caller decides.
- **`url_template` length 1 or 2, else `cli_abort`** — length 1 auto-derives vignette template via `gsub("/reference/", "/articles/")`; length 2 requires explicit manual+vignette. Length >2 is user error (see [URL Template](../concepts/url-template.md)).

## Cross-links

- System: [System Overview](./system-overview.md), [Package Structure](./package-structure.md)
- Module: [dverse Core](../modules/dverse-core.md)
- Flows: [URL Templating](../flows/url-templating.md), [S3 Stripping](../flows/s3-class-stripping.md)
- Concepts: [Universe](../concepts/universe.md), [Help Database](../concepts/help-database.md)
