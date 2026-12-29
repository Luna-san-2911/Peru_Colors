## R CMD check results

First submission of `perucolors` (0.1.0) to CRAN.

### Local environment
* Windows 11 x64, R 4.4.1 (ucrt)
* `R CMD check --as-cran --no-manual` (remote incoming checks enabled):
  0 errors | 0 warnings | 2 notes
  * New submission.
  * The system could not verify the current time during the future file
    timestamps check. Pandoc was available. The PDF manual was not checked.

### GitHub Actions (merged PR #5, commit `39b8a0c`)
`R CMD check --as-cran --no-manual` (remote incoming checks disabled, with
`pandoc` installed via `r-lib/actions/setup-pandoc@v2`) passed with
0 errors | 0 warnings | 0 notes on:
* `ubuntu-24.04` (R release 4.6.2 and R devel 4.7.0)
* `windows-latest` (R release 4.6.2)
* `macos-latest` (R release 4.6.2)

The case-insensitive package name check against active and archived CRAN
packages and current Bioconductor packages passed.

## Submission notes
* License: `MIT + file LICENSE`.
* Contains 44 numerically screened color palettes; no external images,
  website assets, or proprietary font files are bundled in the source tarball.
* No CRAN badge or DOI appears in `README.md` prior to acceptance.
