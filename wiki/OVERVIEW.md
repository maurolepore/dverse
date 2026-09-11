---
description: Home page and navigation hub for the dverse codebase wiki. What it is, architecture diagram, and map to every section.
profile: internal/standard
source_commit: df32b35c2bbffb64730b1625157d0dcb1c812dd8
tags:
  - wiki
  - overview
title: Codebase Wiki — Overview
---
# Overview

**dverse** is a small, focused R package that turns a *universe* — any set of R packages (tidyverse, tidymodels, a company stack, a personal toolkit) — into a single searchable documentation data frame. It answers the gap meta-packages leave: `library(tidyverse)` centralizes functions, but [tidyverse.tidyverse.org](https://tidyverse.tidyverse.org/reference/index.html) does not centralize docs. `dverse` does, by harvesting each package's help database and vignette index and optionally weaving in `glue`-templated URLs to the online reference.

The primary surface is one exported function — `document_universe()` — plus a small URL-reachability helper `is_online()`. The package is intentionally thin: under 300 lines of R, no compiled code, no persistent state, and a handful of tidy dependencies. It is designed to run at pkgdown-build time to produce the universe-wide reference table for a meta-package site, but works interactively for any ad-hoc set of installed packages.

## Architecture at a glance

```mermaid
flowchart TD
  User[User / pkgdown site] --> DU[document_universe in R/document_universe.R]
  DU --> WA[warn_unattached]
  DU --> PD[pick_doc]
  PD --> SD[search_documentation in R/search_documentation.R]
  SD --> HDB[(hsearch_db help DB)]
  PD --> TR[tidy_reference / collapse_alias]
  TR --> SC[s3_strip_class in R/s3_strip_class.R]
  DU --> UT{url_template?}
  UT -->|yes| GH[to_href + glue + vignettes_template]
  UT -->|no| OUT[(tibble: topic, alias, title, concept, type, keyword, package)]
  GH --> OUT
  OUT --> Site[pkgdown reference index / DT / kable]
  OUT -.-> CHK[is_online in R/is_online.R — curl check]

  subgraph Deps [Key dependencies]
    dplyr
    glue
    tibble
    cli
    curl
    utils
  end
  TR -. uses .-> Deps
  GH -. uses .-> Deps
```

## Navigation

Every page is reachable from here. Sections scale to `internal/standard` (this run: `df32b35`).

### Architecture — system boundaries, layers, subsystems

- [System Overview](./architecture/system-overview.md) — overall shape, entry points, component map
- [Package Structure](./architecture/package-structure.md) — R package layout, exports, build/test/docs plumbing
- [Dependencies & Design Decisions](./architecture/dependencies-design.md) — why dplyr/glue/tibble/cli/curl, trade-offs, alternatives rejected

### Modules — one page per logical area

- [dverse Core Module](./modules/dverse-core.md) — the single R package as a module: purpose, API, key files, deps, flows

### Flows — end-to-end sequences

- [Document-Universe Pipeline](./flows/document-universe-pipeline.md) — `document_universe()` from call to tibble
- [URL Templating](./flows/url-templating.md) — `url_template` → `to_href` / `glue` / `vignettes_template` → clickable topics
- [S3 Class Stripping](./flows/s3-class-stripping.md) — how `collapse_alias` + `s3_strip_class` normalizes S3 method aliases

### Concepts — glossary (atomic, densely linked)

- [Universe](./concepts/universe.md)
- [Documentation Metadata](./concepts/documentation-metadata.md)
- [URL Template](./concepts/url-template.md)
- [S3 Method](./concepts/s3-method.md)
- [Help Database (hsearch_db)](./concepts/help-database.md)
- [Online Check](./concepts/online-check.md)

### Guides — how / where do I change X

- [Creating a Universe Reference](./guides/creating-universe-reference.md) — end-to-end: from `document_universe()` to a pkgdown reference index
- [Custom URL Templates](./guides/custom-url-templates.md) — single vs dual templates, r-universe, manual diagnostics
