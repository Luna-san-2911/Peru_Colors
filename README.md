# Peru Colors

*Colorblind-friendly scientific palettes inspired by the natural and cultural diversity of Peru.*

A curated collection of scientific colors for biology and genomics. Each palette has one composite ggplot2 gallery, color codes and copy-ready ggplot2 scales. No R package or data upload is required.

**Status:** software foundation. The production catalog is intentionally empty. Development fixtures are not published or represented as approved palettes.

## Explorer

[Open the Peru Colors Explorer](https://luna-san-2911.github.io/Peru_Colors/) (available after the first approved collection is published).

Select a category, number of colors (categorical only), and palette. All panels for that category appear in one figure, followed by copy-ready R code and HEX/RGB/HSL values. The explorer displays the exact pre-rendered SVG used in this README. Every curated palette has one colorblind-friendly version; simulations are internal quality control only.

<!-- BEGIN GENERATED PALETTES -->
## Categorical

*Curated palettes coming soon.*

## Gradient - sequential

*Curated palettes coming soon.*

## Gradient - diverging

*Curated palettes coming soon.*

## Binary

*Curated palettes coming soon.*
<!-- END GENERATED PALETTES -->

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

After enabling GitHub Pages (Settings > Pages > GitHub Actions), run Publish explorer from main. PR checks render the demo galleries, report accessibility metrics, test the native Shiny server, and verify palette switching in Chromium.

See [Design and curation guidelines](DESIGN.md) for figure standards and curation.
