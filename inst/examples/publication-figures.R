# Source this file to create two plots. Export calls are opt-in.
library(ggplot2)
library(perucolors)

# Simulated log2 expression changes relative to time-matched controls.
genes <- c("HSPA1A", "HSP90AA1", "DNAJB1", "DDIT3", "ATF4", "HMOX1")
changes <- expand.grid(
  gene = genes, time = c("2 h", "8 h", "24 h"),
  stress = c("Heat shock", "ER stress"), stringsAsFactors = FALSE
)
changes$gene <- factor(changes$gene, levels = rev(genes))
changes$time <- factor(changes$time, levels = c("2 h", "8 h", "24 h"))
changes$stress <- factor(changes$stress, levels = c("Heat shock", "ER stress"))
changes$log2_fc <- c(
  2.8, 1.2, 1.9,  0.1, 0.3,  0.6,
  1.5, 0.9, 1.3,  0.3, 0.4,  0.8,
  0.2, 0.1, 0.4, -0.5,  NA, -0.7,
  0.1, 0.2, 0.2,  1.4, 1.0,  0.3,
  0.3, 0.4, 0.6,  3.1, 1.8,  0.7,
 -2.4, 0.1, 0.3,  1.2, 0.8,  0.5
)

# Both facets share the same symmetric scale. Squish extremes to the
# endpoints, and mark missing measurements with a cross over a grey tile.
heatmap_plot <- ggplot(changes, aes(time, gene)) +
  geom_tile(aes(fill = log2_fc), colour = "white", linewidth = 0.2) +
  geom_point(data = subset(changes, is.na(log2_fc)), shape = 4, size = 1.5) +
  facet_wrap(vars(stress)) +
  scale_fill_peru("vinicunca-divergente", midpoint = 0, limits = c(-2, 2),
                 oob = scales::oob_squish, na.value = "grey80",
                 breaks = c(-2, 0, 2), labels = c("\u2264\u22122", "0", "\u22652")) +
  labs(x = "Time after exposure", y = NULL, fill = "Log2 fold change",
       caption = "Cross = missing estimate.", tag = "a") +
  theme_nature(base_family = "sans") +
  theme(axis.line = element_blank(), axis.ticks = element_blank(),
        legend.position = "bottom")

# Validate labels before factoring. Keep both scale limits in this order
# so species retain their colours and shapes when plotting a subset.
species_levels <- c("setosa", "versicolor", "virginica")
species <- as.character(iris$Species)
stopifnot(!anyNA(species), all(species %in% species_levels))

# Fit on all samples before selecting any subset of scores for plotting.
fit <- prcomp(iris[, 1:4], scale. = TRUE)
variance <- 100 * fit$sdev^2 / sum(fit$sdev^2)
scores <- data.frame(fit$x[, c("PC1", "PC2")],
                     species = factor(species, levels = species_levels))

pca_plot <- ggplot(scores, aes(PC1, PC2, colour = species, shape = species)) +
  geom_point(size = 1.5) +
  scale_color_peru("mantos-paracas", limits = species_levels) +
  scale_shape_manual(values = c(16, 17, 15), limits = species_levels) +
  labs(x = sprintf("PC1 (%.1f%%)", variance[1]),
       y = sprintf("PC2 (%.1f%%)", variance[2]),
       colour = "Species", shape = "Species", tag = "b") +
  theme_nature(base_family = "sans") +
  theme(legend.position = "bottom")

# Export at final print size using a Cairo-capable R installation.
# ggsave("heatmap.pdf", heatmap_plot, device = grDevices::cairo_pdf,
#        width = 89, height = 65, units = "mm")
# ggsave("pca.pdf", pca_plot, device = grDevices::cairo_pdf,
#        width = 89, height = 65, units = "mm")
# The theme defaults to Arial; these plots use generic sans for portability.
# Cairo resolves installed fonts. Check the actual font and its embedding
# in the exported PDF, especially if the publication requires Arial.
