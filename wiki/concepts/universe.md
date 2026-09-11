---
title: Universe
---

# Universe

A *universe* is the set of R packages whose documentation you want to centralize. It generalizes the tidyverse/tidymodels *meta-package* pattern but works for any collection — CRAN or not, large or tiny, company-internal or personal.

## Why it matters

Meta-packages (`library(tidyverse)`) centralize *functions* but not *docs*. The [tidyverse site](https://tidyverse.tidyverse.org/reference/index.html) shows only its own `man/`; [dplyr's docs](https://dplyr.tidyverse.org/reference/index.html) live elsewhere. A universe-wide reference table fixes this by harvesting each package's help database into one tibble, then rendering it as a pkgdown reference index or searchable `DT` table.

In code: the universe is just `x` — `character` vector of package names passed to `document_universe(x)` in [`R/document_universe.R`](../../R/document_universe.R). Example from the README:

```r
packages <- c("glue", "tibble")
document_universe(packages)
```

## Where it lives

- **Input** — `pick_doc()` filters `search_documentation()` output via `filter(package %in% x)`.
- **Error surface** — `abort_unavailable_package()` aborts if any `x` not in `hsearch_db`.
- **Warning surface** — `warn_unnattached(x)` warns if a universe member is installed but not `is_attached("package:{x}")`.

## Related

- [Documentation Metadata](./documentation-metadata.md) — what the universe's docs look like as rows
- [Help Database](./help-database.md) — where those rows come from
- [URL Template](./url-template.md) — how each row's `topic` becomes a hyperlink
- Flow: [Document-Universe Pipeline](../flows/document-universe-pipeline.md)
- Module: [dverse Core](../modules/dverse-core.md)
