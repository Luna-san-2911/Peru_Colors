# Minimal Nature plotting template. Source interactively and export at
# final physical dimensions. No files are written automatically.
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

# Arial is the default. Install Arial and use a compatible graphics device
# for final artwork; no font files are distributed with perucolors.
nature <- p + theme_nature() + theme(legend.position = "none") + labs(tag = "a")

# Export manually after inspecting the plot, for example:
# ggsave("figure.pdf", nature, device = grDevices::cairo_pdf,
#        width = 89, height = 70, units = "mm")
# Use 183 mm for double-column figures; maximum height is 170 mm.
# Check font embedding, editable text, line widths, at least 450 dpi for
# raster images, overlapping marks and figure captions.
# For a preview on a device without Arial support:
# nature + theme_nature(base_family = "sans") + theme(legend.position = "none")
