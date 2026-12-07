# Figure and palette specifications

- All examples use deterministic simulated data. The canonical palette catalog
  stores the palette name, colors, inspiration, geographic origin and approval
  status. The public description is retained; no source or reference links are
  displayed.
- Composite figures are 183 mm wide and at most 170 mm tall. Use Arial or
  Helvetica with a metrically compatible fallback, 5–7 pt editable black text,
  and bold lowercase 8 pt panel labels. Use black axes and tick marks when
  appropriate, thin strokes, white backgrounds and minimal inter-panel space.
  Avoid redundant decoration and background grids.
- Categorical: scatterplot, grouped barplot, density plot, line plot, boxplot,
  lollipop plot, Circos plot, phylogenetic tree, community network, stacked
  barplot and riparian plot. The circular/network panels receive the largest
  row; the two ribbon/ancestry examples share a compact bottom row.
- Sequential: heatmap, grouped barplot, regional scatterplot and bubble plot.
  Diverging: heatmap, volcano plot, MA plot, correlation heatmap and coverage
  scatterplot. Binary: scatterplot, density plot, boxplot, presence–absence
  heatmap and Manhattan plot. There are 25 templates in total.
- Dense point layers use 450 dpi rasterization; text and other marks remain
  editable SVG elements. Fonts are resolved at render time and declared with
  an Arial/Helvetica font stack; font files are not distributed.
- Keep the 13-condition numerical accessibility screen and human-review gate.
  Candidate colors remain explicitly labeled as a review preview. Do not
  promote unapproved colors or weaken thresholds to publish them.

The gallery uses independent row and panel viewports to keep each complete
plot within its allocated physical dimensions. Each Pages deployment contains
only one freshly exported commit-versioned Shinylive release, with the stable
root redirecting to that release. The build ID is shown in the site footer.
