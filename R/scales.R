# Discrete data retain the exact curated colors. Continuous data use Lab
# interpolation; diverging scales place the light center at midpoint.
peru_scale <- function(aesthetics, name, type, discrete, reverse, midpoint,
                       na.value, ...) {
  p <- resolve_palette(name, type)
  check_flag(reverse, "reverse")
  if (is.null(discrete))
    discrete <- p$type %in% c("categorical", "binary")
  check_flag(discrete, "discrete")
  cols <- p$colours
  if (reverse) cols <- rev(cols)
  if (discrete) {
    pal <- function(n) {
      if (n == 0L) return(character())
      if (p$type %in% c("categorical", "binary")) {
        if (n > length(cols))
          stop("Palette ", p$id, " contains only ", length(cols),
               " colors; choose a larger palette.", call. = FALSE)
        return(cols[seq_len(n)])
      }
      if (p$type == "sequential") {
        if (n > 4L)
          stop("Sequential discrete scales support at most four ordered levels.",
               call. = FALSE)
        # Keep the same sampled set when the direction is reversed.
        sampled <- if (n == 1L) p$colours[length(p$colours)]
                   else peru_gradient(p$colours, n, c(0.18, 1))
        if (reverse) sampled <- rev(sampled)
        return(sampled)
      }
      stop("Diverging palettes require a continuous scale.", call. = FALSE)
    }
    if (p$type == "diverging")
      stop("Diverging palettes require a continuous scale.", call. = FALSE)
    return(ggplot2::discrete_scale(
      aesthetics = aesthetics, palette = pal, na.value = na.value, ...))
  }
  if (p$type %in% c("categorical", "binary"))
    stop("Categorical and binary palettes require a discrete scale.",
         call. = FALSE)
  if (p$type == "diverging") {
    if (!is.numeric(midpoint) || length(midpoint) != 1L || !is.finite(midpoint))
      stop("midpoint must be a finite number.", call. = FALSE)
    rescale <- function(x, to = c(0, 1), from = range(x, na.rm = TRUE,
                                                     finite = TRUE)) {
      if (all(is.finite(from)) && from[1L] == from[2L] &&
          from[1L] != midpoint) {
        # With the midpoint included, the constant is one half-range away.
        # Use the half-range directly to avoid tolerance-based zero detection.
        mid <- midpoint
        half_range <- abs(from[1L] - mid)
        if (is.infinite(half_range)) {
          x <- x / 2
          mid <- mid / 2
          half_range <- abs(from[1L] / 2 - mid)
        }
        return((x - mid) / half_range * (diff(to) / 2) + mean(to))
      }
      scales::rescale_mid(x, to = to, from = from, mid = midpoint)
    }
  } else rescale <- scales::rescale
  ggplot2::scale_colour_gradientn(
    colours = cols, aesthetics = aesthetics, space = "Lab",
    rescaler = rescale, na.value = na.value, ...)
}

scale_color_peru <- function(name, type = NULL, discrete = NULL,
                             reverse = FALSE, midpoint = 0,
                             na.value = "#808080", ...) {
  peru_scale("colour", name, type, discrete, reverse, midpoint, na.value, ...)
}

scale_fill_peru <- function(name, type = NULL, discrete = NULL,
                            reverse = FALSE, midpoint = 0,
                            na.value = "#808080", ...) {
  peru_scale("fill", name, type, discrete, reverse, midpoint, na.value, ...)
}
