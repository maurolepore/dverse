---
title: Wiki Log
description: Append-only audit trail of wiki generation and refresh runs.
---

# Wiki Log

Append-only audit trail. Add one dated entry per generation or refresh run, recording the profile, the `source_commit` it was anchored to, and the coverage. The codebase-wiki skill describes the entry shape.

## 2026-09-10: generate

- Profile: internal/standard
- source_commit: df32b35 (was empty — fresh generate)
- Coverage: overview + architecture (3) + modules (1) + flows (3) + concepts (6) + guides (2)
- Pages: [Overview](./OVERVIEW.md), [System Overview](./architecture/system-overview.md), [Package Structure](./architecture/package-structure.md), [Dependencies & Design](./architecture/dependencies-design.md), [dverse Core](./modules/dverse-core.md), [Document-Universe Pipeline](./flows/document-universe-pipeline.md), [URL Templating](./flows/url-templating.md), [S3 Class Stripping](./flows/s3-class-stripping.md), [Universe](./concepts/universe.md), [Documentation Metadata](./concepts/documentation-metadata.md), [URL Template](./concepts/url-template.md), [S3 Method](./concepts/s3-method.md), [Help Database](./concepts/help-database.md), [Online Check](./concepts/online-check.md), [Creating a Universe Reference](./guides/creating-universe-reference.md), [Custom URL Templates](./guides/custom-url-templates.md)
