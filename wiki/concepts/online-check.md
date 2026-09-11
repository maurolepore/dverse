---
title: Online Check
---

# Online Check

A lightweight HTTP 200 probe for the hyperlinks `document_universe()` generates.

## Why it matters

URL templates are free-form `glue` — typos or drift between `/reference/` and `/articles/` produce plausible but 404 links. `is_online()` lets tests and vignette builds verify reachability without scraping content.

## Code

Exported `is_online(x)` in [`R/is_online.R`](../../R/is_online.R):

```r
is_online <- function(x) {
  url <- extract_url(x)
  unlist(lapply(url, is_online_once))
}
is_online_once <- function(url) {
  tryCatch(error = function(e) FALSE, {
    response <- curl_fetch_memory(url, handle = new_handle())
    identical(response$status_code, 200L)
  })
}
extract_url <- function(x) gsub(".*href=([^ '>]+).*", "\\1", x)
```

- `extract_url` unwraps both bare URLs and `<a href=…>` anchors (the `href` is unquoted, so the regex stops at space or `>`).
- `is_online_once` uses `curl::curl_fetch_memory` + `new_handle()` per URL; any error (DNS, timeout, bad scheme) is caught and returns `FALSE`.
- Only `200` counts as online; `301`/`302` redirects are *not* considered online (no `followlocation`).

## Usage

```r
is_online(c("https://example.com",
            "<a href=https://example.com>example</a>",
            "bad"))
# TRUE TRUE FALSE
```

Test usage (`tests/testthat/test-document_universe.R`): `all(is_online(topic))` over vignette hrefs with `skip_if_offline()`.

## Related

- Generates links: [URL Template](./url-template.md), [URL Templating](../flows/url-templating.md)
- Module: [dverse Core](../modules/dverse-core.md)
