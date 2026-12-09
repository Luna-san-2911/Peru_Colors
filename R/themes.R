# Default to Arial as recommended by the Nature research figure guide.
# Font resolution and embedding are handled by the graphics device; the
# package never installs fonts or changes global device/font settings.
point_linewidth <- function(pt) pt * 25.4 / (72 * 0.75)

theme_nature <- function(base_size = 7, base_family = "Arial",
                         line_width = 0.5, tick_length = 0.65) {
  positive <- function(x) is.numeric(x) && length(x) == 1L &&
    is.finite(x) && x > 0
  if (!all(vapply(list(base_size, line_width, tick_length),
                  positive, logical(1))))
    stop("base_size, line_width and tick_length must be positive numbers.",
         call. = FALSE)
  label_size <- base_size - 1
  tag_size <- base_size + 1
  if (label_size <= 0 || tag_size <= 0)
    stop("base_size is too small for the theme.", call. = FALSE)
  if (!is.character(base_family) || length(base_family) != 1L ||
      is.na(base_family))
    stop("base_family must be a single font-family string.", call. = FALSE)
  line <- ggplot2::element_line(colour = "black",
                               linewidth = point_linewidth(line_width))
  ggplot2::theme_classic(base_size = base_size, base_family = base_family) +
    ggplot2::theme(
      text = ggplot2::element_text(colour = "black", family = base_family,
                                   face = "plain"),
      axis.title = ggplot2::element_text(size = base_size),
      axis.title.x = ggplot2::element_text(margin = ggplot2::margin(t = 1.5)),
      axis.title.y = ggplot2::element_text(margin = ggplot2::margin(r = 2)),
      axis.text = ggplot2::element_text(size = label_size, colour = "black"),
      axis.text.x = ggplot2::element_text(margin = ggplot2::margin(t = 1)),
      axis.text.y = ggplot2::element_text(margin = ggplot2::margin(r = 1)),
      axis.line = line, axis.ticks = line,
      axis.ticks.length = grid::unit(tick_length, "mm"),
      legend.title = ggplot2::element_text(size = label_size),
      legend.text = ggplot2::element_text(size = label_size),
      legend.key.size = grid::unit(2.5, "mm"),
      legend.margin = ggplot2::margin(0, 0, 0, 0),
      legend.box.margin = ggplot2::margin(0, 0, 0, 0),
      legend.spacing.x = grid::unit(0.7, "mm"),
      legend.spacing.y = grid::unit(0.5, "mm"),
      strip.text = ggplot2::element_text(size = label_size, colour = "black"),
      strip.background = ggplot2::element_blank(),
      plot.title = ggplot2::element_text(size = base_size, hjust = 0.5,
                                         margin = ggplot2::margin(b = 1.5)),
      plot.subtitle = ggplot2::element_text(size = label_size),
      plot.caption = ggplot2::element_text(size = label_size),
      plot.tag = ggplot2::element_text(size = tag_size, face = "bold"),
      plot.tag.position = "topleft",
      plot.margin = ggplot2::margin(0.65, 0.85, 0.65, 0.85, unit = "mm"),
      panel.spacing = grid::unit(1.5, "mm"),
      panel.grid = ggplot2::element_blank(),
      panel.background = ggplot2::element_rect(fill = "white", colour = NA),
      plot.background = ggplot2::element_rect(fill = "white", colour = NA)
    )
}
