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

After enabling GitHub Pages (Settings > Pages > GitHub Actions), run Publish explorer from main. PR checks render the demo galleries, report accessibility metrics, test the native Shiny server, and verify palette switching in Chromium.

See [Design and curation guidelines](DESIGN.md) for figure standards and curation.

The README is a compact catalog: name, swatch, ggplot2 scale and individually copyable HEX/RGB/HSL blocks. Required source credits are retained where applicable. Composite scientific figures are rendered offline and displayed only in the Shiny explorer, not embedded in the README. Source and inspiration metadata remain in the catalog and explorer.
