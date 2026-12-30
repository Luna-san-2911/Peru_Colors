<p align="center"><img src="man/figures/peru-mark.svg" width="56" alt="Map of Peru"></p>
<h1 align="center">Peru Colors</h1>
<p align="center">Color blind friendly palettes for scientific figures in R, inspired by Peru’s landscapes, wildlife and cultural traditions.</p>
<p align="center"><a href="https://luna-san-2911.github.io/Peru_Colors/">Explore the collection</a> · <a href="#quick-start">Quick start</a> · <a href="#citation">Cite</a></p>

Use `perucolors` to map groups, gradients and deviations from a midpoint in
**ggplot2**, or extract hex codes for other tools.

Each palette is screened under normal vision and 12 simulated color vision
conditions. Discrete colors must reach a pairwise CIEDE2000 distance of at
least 15 and a contrast ratio of at least 3:1 against white. Gradients use
separate tests. Check the final figure at print size and use labels or shapes
where groups overlap.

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

Swatches use the active graphics device. If no device is open, preview draws
only in interactive sessions with a recognized default device, including
RStudio's. Otherwise, it returns the colors without drawing. In scripts,
open a device such as `grDevices::pdf("swatch.pdf")` before calling
`peru_palettes("Polleras", preview = TRUE)`, then close it with
`grDevices::dev.off()`.

### Categorical

| Palette | Colors | Palette ID |
|:--|:--|:--|
| **Mantos Paracas** (3) | ![Mantos Paracas](man/figures/mantos-paracas.svg) | `mantos-paracas` |
| **Textil de Chinchero** (4) | ![Textil de Chinchero](man/figures/textil-de-chinchero.svg) | `textil-de-chinchero` |
| **Vinicunca** (4) | ![Vinicunca](man/figures/vinicunca-estratos.svg) | `vinicunca-estratos` |
| **Arte Chicha** (8) | ![Arte Chicha](man/figures/arte-chicha.svg) | `arte-chicha` |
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
| **Quinua de Apurímac** (4) | ![Quinua de Apurímac](man/figures/quinua-de-apurimac.svg) | `quinua-de-apurimac` |
| **Panacea prola** (3) | ![Panacea prola](man/figures/mariposas-de-manu.svg) | `mariposas-de-manu` |
| **Máscaras de Paucartambo** (5) | ![Máscaras de Paucartambo](man/figures/mascaras-de-paucartambo.svg) | `mascaras-de-paucartambo` |
| **Atardecer en Huacachina** (7) | ![Atardecer en Huacachina](man/figures/atardecer-en-huacachina.svg) | `atardecer-en-huacachina` |
| **Fiesta de la Candelaria** (9) | ![Fiesta de la Candelaria](man/figures/fiesta-de-la-candelaria.svg) | `fiesta-de-la-candelaria` |
| **Andenes de Moray** (3) | ![Andenes de Moray](man/figures/andenes-de-moray.svg) | `andenes-de-moray` |
| **Máscaras de San Pedro, Cusco** (10) | ![Máscaras de San Pedro, Cusco](man/figures/mascara-saqra.svg) | `mascara-saqra` |
| **Diablada de Puno** (12) | ![Diablada de Puno](man/figures/pedreria-de-la-diablada.svg) | `pedreria-de-la-diablada` |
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

For 6 to 13 groups, choose the design for your group count. For example,
`scale_color_peru("collpa-de-tambopata")` supports 13 groups. Use opaque marks
on white and add direct labels or shapes for dense figures.

Use sequential gradients for ordered values and diverging gradients for
deviations around a meaningful reference. Outline pale fills on white.

```r
scale_color_peru("amancaes")
scale_fill_peru("lucuma")
scale_fill_peru("colibri-maravilloso", midpoint = 0)
```

### Native species

The plant designs draw on achiote (*Bixa orellana*), *Puya raimondii*,
tumbo (*Passiflora tripartita*) and tarwi (*Lupinus mutabilis*).
For taxonomy, see Royal Botanic Gardens, Kew, *Plants of the World Online*,
under each scientific name.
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
*Nature Research Figure Guide*, “Preparing figures: our specifications”.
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

The installed example builds a heatmap with shared symmetric limits,
endpoint colors for values beyond those limits, and crosses for missing
estimates. It also builds an iris PCA with validated species labels and
fixed color and shape assignments across subsets.

```r
source(system.file("examples", "publication-figures.R", package = "perucolors"))
ggsave("heatmap.pdf", heatmap_plot, device = grDevices::cairo_pdf,
       width = 89, height = 65, units = "mm")
```

The example uses `theme_nature(base_family = "sans")` for portability.
Arial remains the theme default and is installed separately. PDF export
here requires Cairo support. Cairo may substitute an installed font, so
verify the font name and embedding in the exported PDF.

Nature's main-figure sizes are 89 mm (single column) or 183 mm (double
column), with a maximum height of 170 mm. Keep text and lines editable in
vector PDF/EPS artwork and use at least 450 dpi for raster images included
in the final export. A theme cannot control geometry sizes, axis ranges,
panel composition, file dimensions, font embedding or raster resolution.
Inspect the exported figure at its final size.

See `?theme_nature` for details.

## Citation

For a reference matching your installed version, run the following in R.

```r
citation("perucolors")
```

The R package is MIT licensed. Website photographs retain their individual
credits and licenses, listed alongside each photograph.
