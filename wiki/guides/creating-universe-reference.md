---
title: Creating a Universe Reference
---

# Creating a Universe Reference

Goal: from a set of installed packages to a searchable universe reference table you can drop into a pkgdown site (or `DT`/`kable`).

## Steps

1. **Install the universe locally.** `document_universe()` reads `hsearch_db`, so every package in `x` must be installed (and ideally `library()`-ed, else you get a `cli_warn`).
   ```r
   pak::pak(c("glue", "tibble"))
   library(glue); library(tibble); library(dverse)
   ```

2. **Call `document_universe()` without URLs** to sanity-check metadata (from [`R/document_universe.R`](../../R/document_universe.R)):
   ```r
   universe <- c("glue", "tibble")
   docs <- document_universe(universe)
   # 7 cols: topic alias title concept type keyword package
   ```

3. **Add online links** via `url_template` (see [URL Template](../concepts/url-template.md) + [URL Templating](../flows/url-templating.md)):
   ```r
   template <- "https://{package}.tidyverse.org/reference/{topic}.html"
   docs <- document_universe(universe, template)
   # topic is now "<a href=...>topic</a>"
   ```
   For pkgdown sites this single template is enough — `dverse` derives the vignette URL via `gsub("/reference/", "/articles/")`.

4. **Render** — the tibble is ready for `DT` or `kable`:
   ```r
   # Interactive site: DT search
   DT::datatable(docs)
   # Static vignette: kable
   knitr::kable(tail(docs))
   ```
   `DT` renders the `<a href=…>` anchors as clickable links and adds a search box.

5. **Wire into pkgdown** — in a meta-package (e.g. `tidyverse`), add a chunk in `vignettes/articles/reference.Rmd` or a pkgdown `reference/index` override that calls `document_universe()` at build time. The article `vignettes/articles/dverse.Rmd` (`toyverse` example) demonstrates this.

6. **Verify links** — optional but recommended for CI:
   ```r
   # spot-check vignette links are 200
   vign_topics <- docs[docs$type == "vignette", "topic"]$topic[1:5]
   is_online(vign_topics)  # from R/is_online.R
   ```

## Gotchas

- **Unattached warning** — `warn_unnattached()` (`R/document_universe.R`) warns `Not attached: …` but still returns data. `library()` each package to silence, or `suppressWarnings`.
- **Missing package** — `No package matches …` aborts. Check `installed.packages()`.
- **Vignette mis-derive** — if your docs are not at `/reference/` + `/articles/` (e.g. r-universe), pass length-2 template (see [Custom URL Templates](./custom-url-templates.md)).
- **Sorting** — output is `arrange(alias)`, not `topic`; alias collation groups S3 generics together (see [S3 Method](../concepts/s3-method.md)).

## Cross-links

- Module: [dverse Core](../modules/dverse-core.md)
- Flows: [Document-Universe Pipeline](../flows/document-universe-pipeline.md)
- Concepts: [Universe](../concepts/universe.md), [Documentation Metadata](../concepts/documentation-metadata.md)
