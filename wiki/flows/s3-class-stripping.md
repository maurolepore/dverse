---
title: S3 Class Stripping
---

# S3 Class Stripping

Why `alias` values like `all.equal.numeric` collapse to `all.equal`, and how the code decides.

## Diagram

```mermaid
flowchart TD
  A[tidy_reference] --> B[collapse_alias: mutate alias grouped by topic]
  B --> C[may_strip_s3class alias s3_strip_class]
  C --> D[s3_strip_class: lapply s3_strip_class_impl]
  D --> E{s3_strip_class_impl x}
  E -->|not S3 method| F[return x unchanged]
  E -->|is S3 method| G[split x by dot]
  G --> H{nfc == 2?}
  H -->|yes| I[return f_c 1 - first part]
  H -->|no >2| J[loop j 2..nfc: isS3method f=prefix class=suffix]
  J --> K[collect ok TRUE positions]
  K --> L[return f for ok positions]
  L --> M[paste unique stripped alias collapse comma]
  F --> M
  I --> M
  M --> N[unique rows + arrange]
```

## Narrative

Context: R's help system lists every S3 method alias under its generic's topic. For `base::all.equal`, `hsearch_db` returns aliases `all.equal`, `all.equal.character`, `all.equal.numeric`, `all.equal.list`, … all sharing `topic = "all.equal"`. Without stripping, the `alias` column would be noisy and per-topic `unique` would not collapse.

All logic in [`R/s3_strip_class.R`](../../R/s3_strip_class.R), called from [`R/document_universe.R`](../../R/document_universe.R) via `collapse_alias()` with `strip_s3class = TRUE` (hard-coded).

1. **Grouping** — `collapse_alias()` does `mutate(alias = case_when(...), .by = "topic")` then `unique()`. The `.by = "topic"` ensures `may_strip_s3class(paste(unique(f(x)), collapse=", "))` operates per-topic.

2. **Leading-dot guard** — `is_s3_method(x)` returns `FALSE` if `startsWith(x, ".")` (e.g. `.DollarNames`) or `isS3method(x)` is `FALSE`. Only true S3 methods proceed to stripping.

3. **Split** — `strsplit(x, ".", fixed=TRUE)[[1]]` → `f_c`. Example: `"as_tibble.data.frame"` → `["as_tibble","data","frame"]` (3 parts). `"print.data.frame"` → `["print","data","frame"]`.

4. **Two-part fast path** — if `nfc == 2`, return `f_c[[1]]` directly (e.g. `as_tibble.data.frame` → `as_tibble` when 2 parts? Actually 2 parts like `print.data.frame` is also 2? Wait — `print` + `data.frame` is 2 with fixed split? No: `strsplit("print.data.frame", ".")` gives 3 parts [`print`,`data`,`frame`] because `data.frame` contains a dot. So the fast path only triggers for simple `generic.class` like `all.equal.numeric` → `["all","equal","numeric"]` is 3, not 2 — so fast path rarely triggers for generics with dots. The code still handles it.)

5. **Multi-dot disambiguation** — for `nfc > 2`, loop `j = 2..nfc` testing `isS3method(f = paste(f_c[1:(j-1)], collapse="."), class = paste(f_c[j:nfc], collapse="."))`. This asks R: *is `generic` an S3 method for `class`?* Example for `"as_tibble.data.frame"`: j=2 → f=`as_tibble`, class=`data.frame` → TRUE → emit `as_tibble`; j=3 → f=`as_tibble.data`, class=`frame` → FALSE → skip. For `"print.data.frame"`: similar. For ambiguous `"a.b.c.d"` it may emit multiple generics that are true methods.

6. **Collapse** — surviving generics are `paste(unique(...), collapse=", ")`, so per-topic the final alias is a comma-joined deduped list (e.g. `all.equal` not `all.equal, all.equal.numeric, …`).

## Test anchor

`tests/testthat/test-document_universe.R` — `"strips the class of S3 methods"` checks `document_universe("base")` for `all.equal` and asserts `alias` does not contain `"numeric"`.

## Cross-links

- Main flow: [Document-Universe Pipeline](./document-universe-pipeline.md)
- Concepts: [S3 Method](../concepts/s3-method.md), [Documentation Metadata](../concepts/documentation-metadata.md)
- Code: [`R/s3_strip_class.R`](../../R/s3_strip_class.R), [`R/document_universe.R`](../../R/document_universe.R) — `collapse_alias()`
