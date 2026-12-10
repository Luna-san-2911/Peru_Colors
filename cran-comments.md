# Initial CRAN submission checklist

This file is excluded from the package tarball. Complete before submission;
do not represent pending checks as passed.

## Maintainer and license

- Confirm the public maintainer name and email in DESCRIPTION are the desired
  CRAN contact, that the inbox can receive and confirm CRAN messages, and that
  the owner agrees to MIT licensing and has rights to distribute all material.
- Verify the package name is unused, case-insensitively, in active and archived
  CRAN packages and current Bioconductor packages. See the package-check job.
- Only the 14 numerically screened palettes are installed. The three unreleased
  candidates are outside the source package. No images from external sources
  or proprietary font files are bundled.

## Required tests

GitHub Actions builds the source tarball and checks it on Linux (release and
devel), Windows and macOS. It also tests the website separately. Before
submission, inspect all logs and any notes. Run the current R release or
R-patched to create the final tarball and R-devel to check it if possible:

```sh
R CMD build .
R CMD check --as-cran perucolors_0.1.0.tar.gz
```

The workflow runs with --no-manual and remote incoming checks disabled for
CI reliability; perform the full check locally or using Winbuilder, review
the manual and run incoming checks before submission.

- Confirm no errors, warnings or unexplained notes.
- Review `R CMD check --as-cran` results and Winbuilder:
  https://win-builder.r-project.org/
- Check all URLs, including the current Nature figure guide.
- Verify final artwork uses the installed Arial font; no fonts are bundled.
  Package checks exercise a portable preview and Cairo export when available.
- Ensure the tarball contains only the package, help, small swatches and tests,
  not the website or its generated assets. No CRAN badge or DOI before acceptance.
- Upload the source tarball via https://cran.r-project.org/submit.html
  and confirm the subsequent email. Initial submission has not been made.

Official guidance: https://cran.r-project.org/web/packages/policies.html
and https://cran.r-project.org/web/packages/submission_checklist.html.
