# Peru Colors

*Colorblind-friendly scientific palettes inspired by the natural and cultural diversity of Peru.*

A collection of curated colors for scientific figures, particularly genomics and biology. Each palette will include one composite ggplot2 gallery, HEX codes and a copy-ready ggplot2 scale. No R package or user data upload is required.

**Status:** foundation in development. The curated catalog is intentionally empty. The explorer contains clearly labeled test fixtures only until we approve the first palettes.

## Explorer

The browser-based Shiny explorer will be available after GitHub Pages is enabled and the Publish explorer workflow is run from main. It uses built-in simulated data only. Select a category, the number of colors (categorical only), and a palette. Every plot for that category is shown together; the matching scale and HEX/RGB/HSL codes are below it. Each curated palette has exactly one colorblind-friendly version. Accessibility simulations are used internally during curation, not displayed as alternate palettes.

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

## Reproduce the gallery

From the repository root, run:

    Rscript scripts/install.R
    Rscript tests/smoke.R
    Rscript scripts/generate_gallery.R --demo
    Rscript -e 'shiny::runApp("app")'

The test galleries are written to build/demo. To generate the real README gallery after adding and approving palettes in app/lib/palettes.R:

    Rscript scripts/generate_gallery.R

Commit the generated SVGs and README. The gallery and explorer share the R plotting functions and simulations. Export the browser app locally using:

    Rscript scripts/export_app.R
    Rscript -e 'httpuv::runStaticServer("build/site")'

For GitHub hosting, set Settings > Pages > Build and deployment > Source to GitHub Actions, then run Publish explorer from main. The workflow is deliberately manual during curation. The separate check workflow builds and tests every fixture and exports a browser artifact on pull requests; a successful export does not itself prove browser runtime compatibility.

See [Design and curation guidelines](DESIGN.md) for the figure inventory, typography, accessibility screen, and app style.
