---
title: System Overview
---

# System Overview

The `dverse` system is a single-purpose R package that bridges an *installed* set of packages and an *online* documentation site. It has no server, no persistent storage, and no compiled code — just a thin orchestration over R's built-in help database and a `glue` templating step.

## Big picture

```mermaid
flowchart LR
  subgraph UserSpace [User / Build]
    Call["document_universe(x, url_template)"]
    Check[is_online]
  end
  subgraph Package [dverse R/]
    DU[document_universe_impl]
    PICK[pick_doc]
    TIDY[tidy_reference + collapse_alias]
    S3[s3_strip_class]
    HREF[to_href + vignettes_template]
    SEARCH[search_documentation]
  end
  subgraph RSystem [R System]
    HDB[(hsearch_db)]
    PKGS[(installed packages)]
  end
  subgraph Web [Web]
    Site[pkgdown / DT / kable]
    Remote[(remote docs)]
  end
  Call --> DU
  DU --> PICK
  PICK --> SEARCH --> HDB
  HDB --> PKGS
  PICK --> TIDY --> S3
  DU --> HREF --> TIDY
  TIDY --> Site
  Check --> Remote
```

## Components

| Component | File | Responsibility |
|---|---|---|
| Orchestrator | [`document_universe.R`](../../R/document_universe.R) — `document_universe()` / `document_universe_impl()` | Validates attachment, picks docs, tidies, optionally hyperlinks |
| Discovery | [`search_documentation.R`](../../R/search_documentation.R) — `search_documentation()` | Wraps `utils::hsearch_db()` via `Reduce(full_join, …)`, lowercases names, returns tibble |
| S3 normalization | [`s3_strip_class.R`](../../R/s3_strip_class.R) — `s3_strip_class()` | Strips S3 class suffixes from method aliases (e.g. `all.equal.numeric` → `all.equal`) |
| Link builder | [`document_universe.R`](../../R/document_universe.R) — `to_href()` / `vignettes_template()` | `paste0("<a href=", template, ">", topic, "</a>")` and `/reference/` → `/articles/` rewrite |
| Reachability | [`is_online.R`](../../R/is_online.R) — `is_online()` | `curl::curl_fetch_memory` probe, `extract_url` unwraps hrefs |
| Package shell | [`dverse-package.R`](../../R/dverse-package.R) + [`DESCRIPTION`](../../DESCRIPTION) + [`NAMESPACE`](../../NAMESPACE) | Declares imports, exports, metadata |

## Key design choices

- **Use `hsearch_db` rather than parsing `man/` directly.** It already normalizes Rd → data frame (fields `topic`, `alias`, `title`, `concept`, `type`, `keyword`, `package`, `libpath`, `id`, …). See [Help Database](../concepts/help-database.md).
- **Strip S3 classes at the `alias` level, grouped by `topic`.** One Rd topic (e.g. `all.equal`) may list aliases `all.equal`, `all.equal.numeric`, `all.equal.list`; grouping by `topic` and collapsing with `paste(unique(f(x)), collapse=", ")` yields a canonical comma-joined alias string. See [S3 Method](../concepts/s3-method.md) and [S3 Class Stripping](../flows/s3-class-stripping.md).
- **Warn, don't fail, on unattached packages.** `warn_unnattached()` + `cli::cli_warn` lets pkgdown still build a partial reference while surfacing the gap.
- **URL templating is pure string interpolation.** No URL validation beyond `glue()` + `gsub`; wrong templates surface downstream via [Online Check](../concepts/online-check.md) / `is_online()`.

## Cross-links

- Module view: [dverse Core Module](../modules/dverse-core.md)
- Flows: [Document-Universe Pipeline](../flows/document-universe-pipeline.md), [URL Templating](../flows/url-templating.md), [S3 Class Stripping](../flows/s3-class-stripping.md)
- Concepts: [Universe](../concepts/universe.md), [Documentation Metadata](../concepts/documentation-metadata.md), [URL Template](../concepts/url-template.md)
