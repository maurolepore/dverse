---
title: Help Database (hsearch_db)
---

# Help Database (hsearch_db)

R's built-in search database: `utils::hsearch_db()` returns a list of per-package data frames summarizing every `Rd` topic (help page + vignette) for each installed package.

## Why it matters

It is the *only* supported way to enumerate documentation metadata across installed packages without parsing `man/*.Rd` by hand. `dverse` wraps it in one place so the rest of the pipeline works with a single tibble.

## Wrapper

`search_documentation()` in [`R/search_documentation.R`](../../R/search_documentation.R):

```r
search_documentation <- function() {
  docs <- suppressMessages(Reduce(full_join, hsearch_db()))
  out <- set_names(docs, tolower)
  as_tibble(out)
}
```

- `hsearch_db()` → `list(data.frame)` (one entry per installed package, not yet filtered to universe).
- `Reduce(full_join, …)` merges them column-wise; `full_join` tolerates differing columns across packages.
- `set_names(tolower)` lowercases `Topic`→`topic`, `Package`→`package`, etc., so downstream `filter(package %in% x)` is case-stable.
- `suppressMessages` silences `hsearch_db` messages about missing `hsearch` indices.

## Fields

Raw fields include `topic`, `alias`, `title`, `concept`, `type` (`help`/`vignette`), `keyword`, `package`, plus `libpath`, `id`, `encoding`, `name` which `pick_doc()` in [`R/document_universe.R`](../../R/document_universe.R) drops immediately.

## Related

- Used by: [Document-Universe Pipeline](../flows/document-universe-pipeline.md), [dverse Core](../modules/dverse-core.md)
- Produces: [Documentation Metadata](./documentation-metadata.md)
- Concepts: [Universe](./universe.md)
