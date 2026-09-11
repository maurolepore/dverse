---
title: Custom URL Templates
---

# Custom URL Templates

Goal: point `document_universe()` at *your* hosting — pkgdown, GitHub Pages, r-universe, or a private site — and debug when links break.

## The two forms (from [`R/document_universe.R`](../../R/document_universe.R))

| Form | When | Example |
|---|---|---|
| Length 1 | Manual and vignettes share host + path convention `/reference/` ↔ `/articles/` | `"https://{package}.tidyverse.org/reference/{topic}.html"` |
| Length 2 | Split hosts or non-pkgdown paths | `c("https://tidyverse.r-universe.dev/{package}/doc/manual.html#{topic}", "https://tidyverse.r-universe.dev/articles/{package}/{topic}.html")` |

Placeholders are `glue` variables: `{package}` and `{topic}` only. `{bad}` → `glue` error `"object 'bad' not found"`.

## Steps

1. **Pick the base URL** that serves your manual (help pages). For a pkgdown site at `https://maurolepore.github.io/{package}/reference/{topic}.html`, length 1 suffices.
   ```r
   document_universe("dverse", "https://maurolepore.github.io/{package}/reference/{topic}.html")
   ```

2. **Decide on vignettes.** If `https://…/articles/{topic}.html` is correct, stop — `vignettes_template()` (`gsub("/reference/", "/articles/")`) derives it. Otherwise supply both:
   ```r
   c("https://site/reference/{topic}.html", "https://site/articles/{topic}.html")
   ```
   The r-universe case in the package examples needs two distinct hosts.

3. **Test with one package first.** Use `is_online()` from [`R/is_online.R`](../../R/is_online.R) over a few rows:
   ```r
   docs <- document_universe("tibble", template)
   head(docs$topic) |> is_online()
   # TRUE TRUE TRUE …
   ```
   `is_online()` unwraps `<a href=…>` and checks `curl::curl_fetch_memory` for `200`. Any error → `FALSE`.

4. **Common failures** —
   - `gsub` mis-derive: vignette links 404 because manual URL lacks `/reference/` — switch to length 2.
   - `glue` var typo: `bad` → error; fix template string.
   - `301/302` redirects: `is_online` returns `FALSE` (only `200` counts); follow manually or update template to canonical URL.
   - Uninstalled package: `No package matches 'foo'` — `pak::pak("foo")` first.

5. **Persist** — in a meta-package, store the template as a constant in `R/utils.R` or `data-raw/`, and call `document_universe(universe, my_template)` in the vignette that builds the reference index.

## Cross-links

- Concept: [URL Template](../concepts/url-template.md) — length rules + derivation
- Flow: [URL Templating](../flows/url-templating.md)
- Check: [Online Check](../concepts/online-check.md), [`R/is_online.R`](../../R/is_online.R)
- Main guide: [Creating a Universe Reference](./creating-universe-reference.md)
