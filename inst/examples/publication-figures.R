# Minimal reusable template: source interactively, then choose your target
# journal and export at its final physical dimensions. No files are written
# automatically by this example.
library(ggplot2)
library(perucolors)

d <- data.frame(
  treatment = factor(rep(c("Control", "Treatment 1", "Treatment 2"), each = 5)),
  response = c(10, 12, 11, 10.5, 12.5, 14, 13, 15, 12, 14.5,
               17, 15, 16, 18, 17.5)
)

# Geometry dimensions are separate from the theme. ggplot2 linewidth is
# approximately 0.75 mm per unit; convert a desired 0.5-pt stroke.
stroke <- 0.5 * 25.4 / (72 * 0.75)
p <- ggplot(d, aes(treatment, response, fill = treatment)) +
  geom_boxplot(width = 0.55, outlier.shape = NA, linewidth = stroke) +
  geom_point(position = position_jitter(width = 0.10, seed = 1),
             shape = 21, size = 1.5, stroke = stroke, color = "black") +
  scale_fill_peru("Mantos Paracas") +
  labs(x = "Treatment", y = "Response (units)") +
  theme(legend.position = "none")

# Select a theme independently of the palette. Use an installed Arial or
# Helvetica family for final journal export where required.
nature <- p + theme_nature() + theme(legend.position = "none") + labs(tag = "a")
science <- p + theme_science() + theme(legend.position = "none") + labs(tag = "A")
cell <- p + theme_cell() + theme(legend.position = "none") + labs(tag = "A")
pnas <- p + theme_pnas() + theme(legend.position = "none") + labs(tag = "A")

# Export manually after inspecting the plot, e.g.:
# ggsave("figure.pdf", nature, device = grDevices::cairo_pdf,
#        width = 89, height = 70, units = "mm")
# For Science, check that data symbols are >= 6 pt at final size.
# For PNAS, verify the zero-axis policy and the figure's statistical labels.
# Inspect font embedding, raster DPI, overlapping marks and figure caption.
