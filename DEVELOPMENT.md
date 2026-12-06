# Developing Peru Colors

## Development

Run from the repository root:

    Rscript scripts/install.R
    Rscript scripts/accessibility_report.R
    Rscript scripts/generate_gallery.R --demo
    Rscript tests/smoke.R
    Rscript scripts/prepare_app.R --demo
    Rscript -e 'shiny::runApp("build/explorer")'

The six fixtures and internal accessibility reports are generated under build/. Export a local browser-based demo using:

    Rscript scripts/export_app.R --demo
    python3 -m http.server 8765 --directory build/site

Open http://localhost:8765 in a modern browser. The staged app loads only Shiny; all plotting, color conversion and validation run before export.

## Adding approved palettes

Add records to app/lib/palettes.R with provenance and human approval, then run:

    Rscript scripts/generate_gallery.R

Commit the generated figures/catalog.R, SVGs and README. The build manifest records source fingerprints, asset checksums and package versions. Regenerate after changing a palette or plotting code. The public export rejects an empty, unapproved or stale catalog and never includes demo fixtures.

To publish the labeled review preview, enable GitHub Pages under **Settings > Pages > Build and deployment > Source: GitHub Actions**. Pushes to main then build and deploy the preview automatically. The workflow also supports manual dispatch. No unapproved palette is published as a validated or approved collection. PR checks render the demo galleries, report accessibility metrics, test the native Shiny server, and verify palette switching in Chromium.

See [Design and curation guidelines](DESIGN.md) for figure standards and curation.

The README is a compact catalog: name, swatch and ggplot2 scale are immediately visible, with individually copyable HEX/RGB/HSL blocks in a native collapsible Color codes section. Its final section links to the Shiny explorer for all scientific plot examples. Required source credits are retained where applicable. Composite scientific figures are rendered offline and displayed only in the Shiny explorer, not embedded in the README. Source and inspiration metadata remain in the catalog and explorer.

## Roadmap

- **PR #1 — Software foundation:** complete and verify the shared palette catalog, accessibility screening, publication-style ggplot2 templates, pre-rendered assets, concise README and lightweight Shinylive explorer.
- **PR #2 — Artistic curation:** curate and validate original Peruvian-inspired palettes, record provenance, review their composite figures, and publish the first approved collection.
- **PR #3 — R package:** add a lightweight installable package (working name `perucolors`, subject to availability) with palette retrieval and ggplot2 discrete and continuous scale helpers. Use the same canonical approved catalog; keep Shiny, simulations and figure-generation dependencies outside the package runtime. Do not interpolate or recycle categorical colors. CRAN publication can follow after package checks and licensing review.

Keep these stages separate; PR #1 does not publish unapproved fixtures or introduce package code.

### Browser verification

Shinylive displays its Shiny UI in `iframe.app-frame`; browser assertions must target that frame rather than the outer viewer. CI serves the export at `/Peru_Colors/` to match GitHub Pages and verifies all six demo fixtures, dependent selector changes, loaded SVGs and matching R/color codes. On failure it retains a screenshot, frame text and HTTP logs. Do not disable this check to work around startup errors.

### Future CRAN release

After PR #3, prepare package metadata, license and author/maintainer information, documentation, examples, tests and a changelog; verify name availability and perform `R CMD check --as-cran` on supported platforms. Review the [CRAN repository policies](https://cran.r-project.org/web/packages/policies.html) and [submission instructions](https://cran.r-project.org/submit.html) before a maintainer-approved submission. The CRAN package should exclude the Shinylive site and development-only figure assets and dependencies. CRAN submission and acceptance are separate from PR #3.

## PR #2 palette review

See [CURATION.md](CURATION.md) for all 17 named candidate swatches, source URLs and color codes. The approved collection remains deliberately separate until numerical screening and publication-size visual inspection are complete.

    Rscript scripts/accessibility_report.R
    Rscript scripts/candidate_swatches.R --check
    Rscript scripts/generate_gallery.R --preview
    Rscript tests/curation.R
    Rscript scripts/export_app.R --preview

The full 17-palette review gallery is in `build/preview` and the Shinylive preview in `build/site`. CI uploads both as artifacts. The README and Pages display these **explicitly labeled review candidates**, never as validated or approved palettes. Verify or regenerate the review README with `Rscript scripts/readme_preview.R --check` or `Rscript scripts/readme_preview.R`. When approved, move the selected records to `curated_palettes` and regenerate the production gallery and README. The production build continues to fail closed until then.

## Publishing the Shiny review website

The live review gallery is built via `.github/workflows/pages.yml` on each push to `main` and can be opened at https://luna-san-2911.github.io/Peru_Colors/ after deployment. GitHub Pages requires repository-owner setup once: **Settings > Pages > Build and deployment > Source: GitHub Actions**. The connected GitHub App cannot change that setting. Confirm success in the [Publish Shiny palette review](https://github.com/Luna-san-2911/Peru_Colors/actions/workflows/pages.yml) workflow. The release-only builder (`Rscript scripts/export_app.R` with neither flag) is still gated by accessibility results and explicit human approval.
