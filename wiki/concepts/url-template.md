---
title: URL Template
---

# URL Template

A `glue` string that tells `document_universe()` how to turn a topic into an online hyperlink. Uses `{package}` and `{topic}` placeholders.

## Why it matters

`hsearch_db` knows about local `?` help. A universe reference needs *online* links. The template is the only user-supplied mapping from local topic → remote URL.

## Forms

- **Length 1** — single manual template, vignette derived automatically:
  ```r
  "https://{package}.tidyverse.org/reference/{topic}.html"
  # vignette → gsub("/reference/", "/articles/") → ".../articles/{topic}.html"
  ```
- **Length 2** — explicit manual + vignette:
  ```r
  c("https://{package}.tidyverse.org/reference/{topic}.html",
    "https://{package}.tidyverse.org/articles/{topic}.html")
  # or r-universe:
  c("https://tidyverse.r-universe.dev/{package}/doc/manual.html#{topic}",
    "https://tidyverse.r-universe.dev/articles/{package}/{topic}.html")
  ```

Length >2 → `cli_abort` in [`R/document_universe.R`](../../R/document_universe.R). Length 1 with no `/reference/` substring silently mis-points vignettes — pass length 2 instead (docstring warns).

## Where it lives

- **Parsed** — `document_universe_impl()` branches on `length(url_template)` and `glue(manual)` / `glue(vignettes)`.
- **Built** — `to_href(topic, template)` → `paste0("<a href=", template, ">", topic, "</a>")` (unquoted href).
- **Rewritten** — `vignettes_template()` → `gsub("/reference/", "/articles/", template)`.
- **Validated indirectly** — via `is_online()` in [`R/is_online.R`](../../R/is_online.R) + `extract_url` (see [Online Check](./online-check.md)).

## Related

- Flow: [URL Templating](../flows/url-templating.md)
- Concepts: [Documentation Metadata](./documentation-metadata.md), [Online Check](./online-check.md)
- Module: [dverse Core](../modules/dverse-core.md)
