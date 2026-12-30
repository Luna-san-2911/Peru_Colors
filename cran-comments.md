## First submission of perucolors 0.1.0

The package provides 41 Peruvian color palettes, ggplot2 scales, and a
scientific figure theme. The source tarball includes generated swatches and
plotting examples. The photographs, gallery application, and proprietary
fonts are excluded from the source tarball.

## Package name

The case-insensitive name check passed against active and archived CRAN
packages and current Bioconductor package indices.

## Checks on the upload tarball

* Linux (Ubuntu 26.04, x86_64), R-devel (2026-12-28, r91183),
  `R CMD check --as-cran` with remote incoming checks and both manuals:
  0 errors, 0 warnings, 1 note (`New submission`).
* Linux (Ubuntu 26.04, x86_64), R 4.6.2, `R CMD check --no-manual`:
  0 errors, 0 warnings, 0 notes.
* The package regression tests also passed on R 4.6.2 with the declared
  minimum versions of ggplot2 (3.5.0) and scales (1.3.0).

The tarball was built with `R CMD build` on R 4.6.2. The SHA-256 for
`perucolors_0.1.0.tar.gz` is
`8e3478a32b306a674cc3dd9b2ea61095257c856ca67695b531d5b5e23d2cfd58`.
