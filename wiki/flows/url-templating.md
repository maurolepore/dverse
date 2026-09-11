---
title: URL Templating
---

# URL Templating

How a `url_template` string becomes a clickable `<a href=…>` in the `topic` column.

## Diagram

```mermaid
flowchart TD
  A[Caller: document_universe x url_template] --> B{url_template is NULL?}
  B -->|yes| Out1[topic stays plain text]
  B -->|no| C{length url_template}
  C -->|1| D[manual = url_template 1<br/>vignettes = same]
  C -->|2| E[manual = 1<br/>vignettes = 2]
  C -->|>2| ERR[cli_abort length must be 1 or 2]
  D --> F[vignettes_template: gsub /reference/ to /articles/]
  E --> G[no rewrite]
  F --> H[mutate case_when]
  G --> H
  H --> I{type}
  I -->|help| J[to_href glue manual]
  I -->|vignette| K[to_href glue vignettes]
  I -->|other| L[topic unchanged]
  J --> Out2[topic = href]
  K --> Out2
  L --> Out2
```

## Narrative

Triggered inside `document_universe_impl()` in [`R/document_universe.R`](../../R/document_universe.R) only when `url_template` is supplied.

1. **Length dispatch** —
   ```r
   if (identical(length(url_template), 1L)) vignettes <- url_template[[1]]
   if (identical(length(url_template), 2L)) vignettes <- url_template[[2]]
   if (length(url_template) > 2L) cli_abort(...)
   ```
   Length 1 is the common case for pkgdown sites where manual and vignettes share a host (e.g. `https://{package}.tidyverse.org/reference/{topic}.html`). Length 2 is for split hosts like r-universe (`https://tidyverse.r-universe.dev/{package}/doc/manual.html#{topic}` + `https://tidyverse.r-universe.dev/articles/{package}/{topic}.html`).

2. **Vignette derivation** — `vignettes_template()` in the same file is `gsub("/reference/", "/articles/", template)`. This is a naive string replace; if the manual template does not contain `/reference/` the vignette URL will be wrong. The docstring warns: *if this is invalid, provide length 2*.

3. **Interpolation** — `glue(manual)` / `glue(vignettes)` interpolates `{package}` and `{topic}` from the row's columns. `glue` is vectorized over the tibble column, so each row gets its own URL. If a template references an unknown variable (e.g. `{bad}`), `glue` throws `"object 'bad' not found"` which bubbles as the error tested in `test-document_universe.R` (`"with bad url_template errors gracefully"`).

4. **Wrapping** — `to_href(topic, template)` is `paste0("<a href=", template, ">", topic, "</a>")`. Note the href is *unquoted* (`href=https://…` not `href="https://…"`). This matches `DT::datatable`/`knitr::kable` expectations but is technically non-standard HTML; browsers accept it. The `type == "vignette"` branch uses the vignette template, `type == "help"` uses the manual template, other types (rare) leave `topic` unchanged.

## Examples

- **Single template (pkgdown):**
  ```r
  "https://{package}.tidyverse.org/reference/{topic}.html"
  # help    → https://tibble.tidyverse.org/reference/tribble.html
  # vignette → https://tibble.tidyverse.org/articles/types.html  (via gsub)
  ```
- **Dual template (r-universe):**
  ```r
  c("https://tidyverse.r-universe.dev/{package}/doc/manual.html#{topic}",
    "https://tidyverse.r-universe.dev/articles/{package}/{topic}.html")
  ```

## Cross-links

- Main flow: [Document-Universe Pipeline](./document-universe-pipeline.md)
- Companion: [S3 Stripping](./s3-class-stripping.md)
- Concepts: [URL Template](../concepts/url-template.md), [Documentation Metadata](../concepts/documentation-metadata.md)
- Module: [dverse Core](../modules/dverse-core.md)
