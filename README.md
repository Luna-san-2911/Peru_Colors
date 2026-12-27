# Peru Colors

**Peruvian color palettes & Nature figure styling for R**

[![R package checks](https://github.com/Luna-san-2911/Peru_Colors/actions/workflows/R-CMD-check.yml/badge.svg)](https://github.com/Luna-san-2911/Peru_Colors/actions/workflows/R-CMD-check.yml)
[![MIT license](https://img.shields.io/badge/license-MIT-lightgrey.svg)](LICENSE.md)

An R package inspired by the colors of Peru's landscapes, biodiversity and
cultural heritage. Use the palettes on their own or combine them with
`theme_nature()` for publication-ready scientific plots.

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
| **Mantos Paracas** (3) | ![Mantos Paracas](man/figures/mantos-paracas.svg) | `mantos-paracas` |
| **Textil de Chinchero** (4) | ![Textil de Chinchero](man/figures/textil-de-chinchero.svg) | `textil-de-chinchero` |
| **Vinicunca** (4) | ![Vinicunca](man/figures/vinicunca-estratos.svg) | `vinicunca-estratos` |
| **Retablo Ayacuchano** (4) | ![Retablo Ayacuchano](man/figures/retablo-ayacuchano.svg) | `retablo-ayacuchano` |
| **Arte Chicha** (3) | ![Arte Chicha](man/figures/arte-chicha.svg) | `arte-chicha` |
| **Polleras** (5) | ![Polleras](man/figures/polleras.svg) | `polleras` |
| **Shipibo-Konibo** (5) | ![Shipibo-Konibo](man/figures/shipibo-konibo.svg) | `shipibo-konibo` |
| **Achiote** (3) | ![Achiote](man/figures/achiote.svg) | `achiote` |
| **Puya Raimondii** (3) | ![Puya Raimondii](man/figures/puya-raimondii.svg) | `puya-raimondii` |
| **Tumbo** (4) | ![Tumbo](man/figures/tumbo.svg) | `tumbo` |
| **Tarwi** (6) | ![Tarwi](man/figures/tarwi.svg) | `tarwi` |
| **Ukumari** (3) | ![Ukumari](man/figures/ukumari.svg) | `ukumari` |
| **Pingüino de Humboldt** (4) | ![Pingüino de Humboldt](man/figures/pinguino-de-humboldt.svg) | `pinguino-de-humboldt` |
| **Rana Fantástica** (4) | ![Rana Fantástica](man/figures/rana-fantastica.svg) | `rana-fantastica` |
| **Tucán de Garganta Blanca** (6) | ![Tucán de Garganta Blanca](man/figures/tucan-de-garganta-blanca.svg) | `tucan-de-garganta-blanca` |
| **Aguaje de Loreto** (5) | ![Aguaje de Loreto](man/figures/aguaje-de-loreto.svg) | `aguaje-de-loreto` |
| **Mar de Paracas** (6) | ![Mar de Paracas](man/figures/mar-de-paracas.svg) | `mar-de-paracas` |
| **Quinua de Apurímac** (4) | ![Quinua de Apurímac](man/figures/quinua-de-ayacucho.svg) | `quinua-de-ayacucho` |
| **Mariposas de Manu** (3) | ![Mariposas de Manu](man/figures/mariposas-de-manu.svg) | `mariposas-de-manu` |
| **Máscaras de Paucartambo** (5) | ![Máscaras de Paucartambo](man/figures/mascaras-de-paucartambo.svg) | `mascaras-de-paucartambo` |
| **Atardecer en Huacachina** (7) | ![Atardecer en Huacachina](man/figures/atardecer-en-huacachina.svg) | `atardecer-en-huacachina` |
| **Fiesta de la Candelaria** (9) | ![Fiesta de la Candelaria](man/figures/fiesta-de-la-candelaria.svg) | `fiesta-de-la-candelaria` |
| **Andenes de Moray** (3) | ![Andenes de Moray](man/figures/andenes-de-moray.svg) | `andenes-de-moray` |
| **Retablo Ayacuchano Festivo** (8) | ![Retablo Ayacuchano Festivo](man/figures/retablo-ayacuchano-8.svg) | `retablo-ayacuchano-8` |
| **Máscara Saqra** (10) | ![Máscara Saqra](man/figures/mascara-saqra.svg) | `mascara-saqra` |
| **Retablo Floral** (11) | ![Retablo Floral](man/figures/retablo-floral.svg) | `retablo-floral` |
| **Pedrería de la Diablada** (12) | ![Pedrería de la Diablada](man/figures/pedreria-de-la-diablada.svg) | `pedreria-de-la-diablada` |
| **Collpa de Tambopata** (13) | ![Collpa de Tambopata](man/figures/collpa-de-tambopata.svg) | `collpa-de-tambopata` |

### Sequential

| Palette | Colors | Palette ID |
|:--|:--|:--|
| **Chinancocha** | ![Chinancocha](man/figures/chinancocha.svg) | `chinancocha` |
| **Orconcocha** | ![Orconcocha](man/figures/orconcocha.svg) | `orconcocha` |
| **Camu Camu** | ![Camu Camu](man/figures/camu-camu.svg) | `camu-camu` |
| **Lúcuma** | ![Lúcuma](man/figures/lucuma.svg) | `lucuma` |
| **Queuña** | ![Queuña](man/figures/queuna.svg) | `queuna` |
| **Papa Morada** | ![Papa Morada](man/figures/papa-morada.svg) | `papa-morada` |

### Diverging

| Palette | Colors | Palette ID |
|:--|:--|:--|
| **Guacamayo Escarlata** | ![Guacamayo Escarlata](man/figures/guacamayo-escarlata.svg) | `guacamayo-escarlata` |
| **Colibrí Maravilloso** | ![Colibrí Maravilloso](man/figures/colibri-maravilloso.svg) | `colibri-maravilloso` |
| **Zorro de Sechura** | ![Zorro de Sechura](man/figures/zorro-de-sechura.svg) | `zorro-de-sechura` |
| **Vinicunca** | ![Vinicunca](man/figures/vinicunca-divergente.svg) | `vinicunca-divergente` |

### Binary

| Palette | Colors | Palette ID |
|:--|:--|:--|
| **Gallito de las Rocas** | ![Gallito de las Rocas](man/figures/gallito-de-las-rocas.svg) | `gallito-de-las-rocas` |
| **Cantuta** | ![Cantuta](man/figures/cantuta.svg) | `cantuta` |
| **Pava Aliblanca** | ![Pava Aliblanca](man/figures/pava-aliblanca.svg) | `pava-aliblanca` |
| **Flor de Amancaes** | ![Flor de Amancaes](man/figures/amancaes.svg) | `amancaes` |
| **Guacamayo Azul y Amarillo** | ![Guacamayo Azul y Amarillo](man/figures/guacamayo-azul.svg) | `guacamayo-azul` |
| **Playa Roja** | ![Playa Roja](man/figures/playa-roja.svg) | `playa-roja` |

The 44 palettes are artistic interpretations of Peruvian subjects. All 44
pass a project-defined numerical screen covering normal vision and three
simulated color vision deficiencies at four severities. This is **not** a
universal accessibility guarantee. Background, transparency, mark size and
adjacency affect readability; consider redundant shapes or labels in the final
figure. Three additional designs are retained in the repository for refinement,
but are not part of the installed catalog.

For 6 to 13 groups, choose the design for your group count. For example,
`scale_color_peru("collpa-de-tambopata")` supports 13 groups. Use opaque marks
on white and add direct labels or shapes for dense figures. The discrete
screen requires a minimum pairwise CIEDE2000 distance of 15 and at least
3:1 contrast against white. These are project thresholds.

Use sequential gradients for ordered values and diverging gradients for
deviations around a meaningful reference. Outline pale fills on white.

```r
scale_color_peru("amancaes")
scale_fill_peru("lucuma")
scale_fill_peru("colibri-maravilloso", midpoint = 0)
```

### Native species

The plant designs draw on [achiote](https://powo.science.kew.org/taxon/33335-2),
[Puya raimondii](https://powo.science.kew.org/taxon/214666-2),
[tumbo](https://powo.science.kew.org/taxon/675547-1) and
[tarwi](https://powo.science.kew.org/taxon/urn%3Alsid%3Aipni.org%3Anames%3A504808-1).
Animal designs feature the Andean bear, Humboldt penguin,
[Ranitomeya fantastica](https://amphibiansoftheworld.amnh.org/Amphibia/Anura/Dendrobatoidea/Dendrobatidae/Dendrobatinae/Ranitomeya/Ranitomeya-fantastica)
and white-throated toucan. Colors combine the species and their surroundings.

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

## Nature figure theme

`theme_nature()` follows the
[Nature research figure guide](https://research-figure-guide.nature.com/figures/preparing-figures-our-specifications/).
It works independently of the Peru Colors palettes, including with standard
ggplot2 color scales.

| Element | Default |
|:--|:--|
| Font | Arial |
| Axis and plot titles | 7 pt |
| Axis labels and legends | 6 pt |
| Panel tags | 8 pt, bold lowercase |
| Axis and tick strokes | 0.5 pt |
| Tick length | 0.65 mm |
| Background and text | White and black, no gridlines |
| Margins | Compact |

The stroke width and tick length are package choices, not mandatory Nature
values. Supply lowercase panel letters yourself, for example `labs(tag = "a")`.
Keep ordinary text within Nature's 5–7 pt range at the final figure size.

```r
p <- ggplot(iris, aes(Sepal.Length, Petal.Length, color = Species)) +
  geom_point(size = 1.5) +
  scale_color_peru("Mantos Paracas") +
  labs(x = "Sepal length (cm)", y = "Petal length (cm)", tag = "a") +
  theme_nature()

# Export at the final physical figure size (Nature single column).
# Use a Cairo-capable R installation and an installed Arial font.
ggsave("figure.pdf", p, device = grDevices::cairo_pdf,
       width = 89, height = 65, units = "mm")
```

Arial is the default family, not a bundled font. Install it separately for
final publication artwork and check the actual embedded font. A graphics
device without Arial support (for example, the standard PDF device's
built-in fonts) can require `theme_nature(base_family = "sans")` for a
portable preview. A device may substitute another font; this is not a
guarantee that the exported font is Arial.

Nature's main-figure sizes are 89 mm (single column) or 183 mm (double
column), with a maximum height of 170 mm. Keep text and lines editable in
vector PDF/EPS artwork and use at least 450 dpi for raster images included
in the final export. A theme cannot control geometry sizes, axis ranges,
panel composition, file dimensions, font embedding or raster resolution.
Inspect the exported figure at its final size.

The installed plotting template can be found with
`system.file("examples", "publication-figures.R", package = "perucolors")`.
See `?theme_nature` for details.

## Citation

```r
citation("perucolors")
```

The package is distributed under the MIT license. A CRAN DOI will be linked
after acceptance; no journal publication or endorsement is implied.
