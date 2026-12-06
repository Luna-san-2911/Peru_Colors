# Design and curation guidelines

## Scope
This is a palette collection, not a data analysis app. No file uploads, user accounts, backend data store, plot selector or R package. One composite per palette. Categorical palettes have any curated number of colors (at least three); binary palettes have exactly two. Each categorical gallery uses its palette's actual number of groups, without recycling or interpolation.

## Figure inventory (26 category-specific panels)
- Categorical (11): overlapping PCA, grouped factorial bars, overlapping densities, intersecting and joining lines, boxplot with jitter, diverging lollipop, Circos-style genome tracks, radial phylogenetic clades, community network (genes or chromosomes), ancestry proportions, and linear synteny.
- Sequential (5): Hi-C contact map, ordered-dose factorial barplot (four sampled shades), regional GWAS with LD r-squared, GO enrichment, and density-colored coverage scatterplot.
- Diverging (5): expression heatmap, volcano, MA, correlation matrix, and relative coverage cloud (large black points behind smaller gradient-colored points; no envelope).
- Binary (5): overlapping PCA, density, boxplot with jitter, gene presence-absence matrix, alternating-chromosome Manhattan.
- No UpSet or violin plots.

## Figure standards
Use [Nature figure preparation guidance](https://research-figure-guide.nature.com/figures/preparing-figures-our-specifications/) and [Nature sizing guidance](https://research-figure-guide.nature.com/figures/building-and-exporting-figure-panels/), with [PaperVizAgent](https://github.com/google-research/papervizagent) as a complementary aesthetic reference. Target 183 mm width and at most 170 mm height. Use a standard sans-serif font (Arial/Helvetica or a compatible sans fallback), 6-7 pt text, bold 8 pt lowercase panel labels, 0.25-1 pt strokes, black axis lines/ticks and labels, no background grid, white background. Keep scientific figures white in the dark application. The native SVG uses rasterized dense point layers at 300 dpi to avoid enormous files; browser previews use fewer observations for responsiveness. Always inspect final size, especially crowded categorical panels. The example plots intentionally use identical shapes/line styles and overlapping trajectories to stress-test color. Actual scientific figures should use redundant encodings when needed.

## Curation
Curate colors manually from a specific Peruvian source. Record its name, description, and source/attribution in the palette record as appropriate. Keep all demo fixtures separate from the approved catalog.
Every curated palette must pass the numerical screen and a human review of its plots. The screen uses colorspace CVD simulations at severities .25/.5/.75/1, and farver CIEDE2000. Binary/categorical: minimum pairwise delta E00 >= 15 and contrast against white >= 3:1 under all tested conditions. Sequential: monotonic lightness, lightness span >= 40, coarse step-distance ratio <= 3, and four ordered shades separated by delta E00 >= 15. Diverging: monotonic arms toward a lighter center, arm span >= 35, arm imbalance <= 20 L*, coarse step-distance ratio <= 3, contrasting endpoints and opposite arms. These are conservative project heuristics, not guarantees or a universal accessibility certification. Test at publication size and consider overlapping marks, grayscale, and redundant encodings in real use. The colorblind preview shows all three full-severity swatches and the gallery for the least-separated simulation. Exported codes always refer to the original palette. For gradients the preview uses densely sampled Lab interpolation followed by simulation.

## App
The interface is inspired by [Reflect Notes on Refero](https://styles.refero.design/style/e7f92774-3c08-402b-917d-020ba1f3d489): near-black indigo #030014, midnight surfaces #060317, focus #9382ff, muted lavender text, inset rim lighting, medium-weight headings, 5 px controls and 16 px panels. Use system sans/Inter fallbacks instead of distributing proprietary fonts. Use a restrained pink-violet-blue accent only in the heading. Scientific figures stay white.
