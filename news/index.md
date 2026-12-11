# Changelog

## dverse 0.2.0.9001

- `url_template` in
  [`document_universe()`](https://maurolepore.github.io/dverse/reference/document_universe.md)
  can now take different templates for topics in the manual versus
  vignettes, i.e. for what you access with `?packagename::topicname`
  versus `vignette("topicname", "packagename")`.

## dverse 0.2.0.9000

- Same as previous version.

## dverse 0.2.0

CRAN release: 2024-12-07

- Vignettes now also have links to their counterpart online
  ([\#27](https://github.com/maurolepore/dverse/issues/27)).
- New
  [`is_online()`](https://maurolepore.github.io/dverse/reference/is_online.md)
  helps pick topics that do exist online
  ([\#28](https://github.com/maurolepore/dverse/issues/28)). This helps
  drop topics that appear in the output of
  [`document_universe()`](https://maurolepore.github.io/dverse/reference/document_universe.md)
  but likely should not be exposed to users, such as reexported
  operators.

## dverse 0.1.0

CRAN release: 2024-11-22

- New CRAN release.
- [`document_universe()`](https://maurolepore.github.io/dverse/reference/document_universe.md)
  now outputs the new column `keyword` and new rows where `keyword` is
  “internal” ([\#20](https://github.com/maurolepore/dverse/issues/20)).
- [`document_universe()`](https://maurolepore.github.io/dverse/reference/document_universe.md)
  now outputs the new column `type`
  ([\#18](https://github.com/maurolepore/dverse/issues/18)). This allows
  differentiating help files from vignettes.
- [`document_universe()`](https://maurolepore.github.io/dverse/reference/document_universe.md)
  with older versions of R no longer errors when handling strings
  prefixed with “.”
  ([\#10](https://github.com/maurolepore/dverse/issues/10)). This
  expands the compatible versions of R to \>= 3.6.

## dverse v0.0.1

CRAN release: 2024-11-05

- Initial CRAN release.
