# Peru Colors

**Peruvian color palettes & scientific figure themes for R**

[![R package checks](https://github.com/Luna-san-2911/Peru_Colors/actions/workflows/R-CMD-check.yml/badge.svg)](https://github.com/Luna-san-2911/Peru_Colors/actions/workflows/R-CMD-check.yml)
[![MIT license](https://img.shields.io/badge/license-MIT-lightgrey.svg)](LICENSE.md)

An R package inspired by the colors of Peru's landscapes, biodiversity and
cultural heritage. Use the palettes independently of the four journal-specific
`ggplot2` themes.

**[Explore every palette in the interactive gallery](https://luna-san-2911.github.io/Peru_Colors/)** ·
[Report an issue](https://github.com/Luna-san-2911/Peru_Colors/issues)

## Installation

The package is being prepared for its first CRAN submission. Install the
development version from GitHub:

```r
# install.packages("remotes")
remotes::install_github("Luna-san-2911/Peru_Colors")
```

## Quick start

```r
library(ggplot2)
library(perucolors)

ggplot(iris, aes(Sepal.Length, Petal.Length, color = Species)) +
  geom_point(size = 1.5) +
  scale_color_peru("Mantos Paracas") +
  theme_nature() +
  labs(x = "Sepal length (cm)", y = "Petal length (cm)", color = "Species")
```

## Palettes

```r
peru_palettes()                        # Browse the catalog
peru_palettes(type = "sequential")     # Filter by category
peru_palettes("Polleras")              # HEX, RGB, HSL and interactive swatch
hex <- peru_palettes("Polleras", preview = FALSE, quiet = TRUE)
```

### Categorical

| Palette | Colors | Palette ID |
|:--|:--|:--|
| **Mantos Paracas** | ![Mantos Paracas](man/figures/mantos-paracas.svg) | `mantos-paracas` |
| **Textil de Chinchero** | ![Textil de Chinchero](man/figures/textil-de-chinchero.svg) | `textil-de-chinchero` |
| **Vinicunca** | ![Vinicunca](man/figures/vinicunca-estratos.svg) | `vinicunca-estratos` |
| **Retablo Ayacuchano** | ![Retablo Ayacuchano](man/figures/retablo-ayacuchano.svg) | `retablo-ayacuchano` |
| **Arte Chicha** | ![Arte Chicha](man/figures/arte-chicha.svg) | `arte-chicha` |
| **Polleras** | ![Polleras](man/figures/polleras.svg) | `polleras` |
| **Shipibo-Konibo** | ![Shipibo-Konibo](man/figures/shipibo-konibo.svg) | `shipibo-konibo` |

### Sequential

| Palette | Colors | Palette ID |
|:--|:--|:--|
| **Chinancocha** | ![Chinancocha](man/figures/chinancocha.svg) | `chinancocha` |
| **Orconcocha** | ![Orconcocha](man/figures/orconcocha.svg) | `orconcocha` |
| **Papa Morada** | ![Papa Morada](man/figures/papa-morada.svg) | `papa-morada` |

### Diverging

| Palette | Colors | Palette ID |
|:--|:--|:--|
| **Vinicunca** | ![Vinicunca](man/figures/vinicunca-divergente.svg) | `vinicunca-divergente` |

### Binary

| Palette | Colors | Palette ID |
|:--|:--|:--|
| **Gallito de las Rocas** | ![Gallito de las Rocas](man/figures/gallito-de-las-rocas.svg) | `gallito-de-las-rocas` |
| **Cantuta** | ![Cantuta](man/figures/cantuta.svg) | `cantuta` |
| **Playa Roja** | ![Playa Roja](man/figures/playa-roja.svg) | `playa-roja` |

Palettes retain their original curated HEX values. The 14 available palettes
pass a project-defined numerical screen covering normal vision and three
simulated color vision deficiencies at four severities. This is **not** a
universal accessibility guarantee. Background, transparency, mark size and
adjacency affect readability; consider redundant shapes or labels in the final
figure. Three additional designs are retained in the repository for refinement,
but are not part of the installed catalog.

### Using the scales

Choose a palette by name or stable ID. The two Vinicunca palettes share a display
name, so use their IDs (`vinicunca-estratos` and `vinicunca-divergente`)
or specify the type.

```r
# Categorical or binary: exact, non-recycled colors
scale_color_peru("Polleras")
scale_fill_peru("Gallito de las Rocas")

# Sequential and diverging: continuous Lab gradients
scale_fill_peru("Chinancocha")
scale_fill_peru("vinicunca-divergente", midpoint = 0)

# Sequential palette applied to up to four ordered levels
scale_fill_peru("Chinancocha", discrete = TRUE)
```

Use `reverse = TRUE` to reverse a palette. Standard ggplot2 scale arguments
such as `limits`, `breaks`, `labels` and `na.value` are supported.
For stable group assignments, explicitly set the discrete scale limits.

## Journal-specific figure themes

All themes are independent of the color scales. Choose the theme according to
the journal receiving the figure, not the palette.

| Function | Default text | Panel tag | Axis/tick stroke | Figure width (mm) |
|:--|:--|:--|:--|:--|
| `theme_nature()` | 7 pt titles, 6 pt labels | 8 pt bold, a/b/c | 0.5 pt | 89 / 183 |
| `theme_science()` | 7 pt | 10 pt bold, A/B/C | 0.5 pt | 57 / 121 / 184 |
| `theme_cell()` | 7 pt | 8 pt bold, A/B/C | 0.75 pt | 85 / 114 / 174* |
| `theme_pnas()` | 8 pt | 10 pt bold, A/B/C | 0.5 pt | approx. 90 / 110 / 180 |

*Cell preset is provisional: the live Cell Press figure guide could not be
retrieved during verification. Check the target journal's current requirements.

Themes use the device's portable sans-serif family by default. Specify
`base_family = "Arial"` or `"Helvetica"` when the font is installed.
The stroke and tick-length defaults are package choices within (or informed by)
the published recommendations, not claims that every journal mandates them.
Panel letters are supplied by the user, for example `labs(tag = "a")` for
Nature or `labs(tag = "A")` for Science.

```r
p <- ggplot(iris, aes(Sepal.Length, Petal.Length, color = Species)) +
  geom_point(size = 1.5) +
  scale_color_peru("Mantos Paracas") +
  labs(x = "Sepal length (cm)", y = "Petal length (cm)", tag = "a") +
  theme_nature()

# Export at the final physical figure size (example: Nature single column).
# Choose Arial/Helvetica if installed and inspect the embedded fonts.
ggsave("figure.pdf", p, device = grDevices::cairo_pdf,
       width = 89, height = 65, units = "mm")
```

A theme does not set geometry sizes, axis ranges, panel composition, font
embedding or raster resolution. Always inspect the exported figure at its
final size. The installed plotting template can be found with
`system.file("examples", "publication-figures.R", package = "perucolors")`.
See `?theme_nature` for journal guidance, links and export recommendations.

## Citation

```r
citation("perucolors")
```

The package is distributed under the MIT license. A CRAN DOI will be linked
after acceptance; no journal publication or endorsement is implied.
