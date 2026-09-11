---
title: S3 Method
---

# S3 Method

R's single-dispatch OOP system: a generic (e.g. `all.equal`, `print`) dispatches to a class-specific method named `generic.class` (e.g. `all.equal.numeric`, `print.data.frame`).

## Why it matters here

`hsearch_db` lists *every* method alias under the generic's topic, so one topic fans out to many aliases. `dverse` collapses them so the reference row shows the generic, not the method explosion. See [S3 Class Stripping flow](../flows/s3-class-stripping.md).

## Detection

`is_s3_method(x)` in [`R/s3_strip_class.R`](../../R/s3_strip_class.R):

```r
is_s3_method <- function(x) ifelse(startsWith(x, "."), FALSE, isS3method(x))
```

Leading-dot names (`.DollarNames`) are never methods. Otherwise `utils::isS3method` decides.

## Stripping

`s3_strip_class()` (`R/s3_strip_class.R`) splits on `.`, tests every split point with `isS3method(f = prefix, class = suffix)`, and returns the generic(s). Multi-dot generics like `as.tibble` + class `data.frame` (`"as_tibble.data.frame"` → 3 parts) require the loop over `j = 2..nfc` to disambiguate.

Two-part `generic.class` (e.g. `summary.lm`) takes the fast path `return f_c[[1]]`.

## Related

- Code: [`R/s3_strip_class.R`](../../R/s3_strip_class.R), [`R/document_universe.R`](../../R/document_universe.R) — `collapse_alias()`
- Flow: [S3 Stripping](../flows/s3-class-stripping.md)
- Concept: [Documentation Metadata](./documentation-metadata.md)
