# Resolve stable identifiers first; display names are accepted when unique.
# Do not use partial matching, which can silently select the wrong palette.
normalize_name <- function(x) {
  # ASCII IDs work in any locale. Normalize common Spanish accents explicitly.
  x <- enc2utf8(x)
  x <- chartr("\u00e1\u00e9\u00ed\u00f3\u00fa\u00fc\u00f1\u00c1\u00c9\u00cd\u00d3\u00da\u00dc\u00d1",
              "aeiouunAEIOUUN", x)
  tolower(trimws(x))
}

select_type <- function(type) {
  if (is.null(type)) return(peru_catalog)
  if (!is.character(type) || length(type) != 1L || is.na(type) ||
      !type %in% palette_types) {
    stop("type must be one of: ", paste(palette_types, collapse = ", "),
         call. = FALSE)
  }
  Filter(function(p) identical(p$type, type), peru_catalog)
}

resolve_palette <- function(name, type = NULL) {
  if (!is.character(name) || length(name) != 1L || is.na(name) ||
      !nzchar(trimws(name))) {
    stop("Supply a single palette name or ID.", call. = FALSE)
  }
  catalog <- select_type(type)
  query <- normalize_name(name)
  # Preserve the pre-release identifier in existing scripts.
  if (query == "quinua-de-ayacucho") query <- "quinua-de-apurimac"
  ids <- vapply(catalog, function(p) p$id, character(1))
  labels <- vapply(catalog, function(p) p$name, character(1))
  match_id <- which(normalize_name(ids) == query)
  if (length(match_id) == 1L) return(catalog[[match_id]])
  hits <- which(normalize_name(labels) == query)
  if (length(hits) == 1L) return(catalog[[hits]])
  if (length(hits) > 1L) {
    stop("Ambiguous palette name. Choose an ID: ",
         paste(ids[hits], collapse = ", "), call. = FALSE)
  }
  stop("Unknown palette: ", name, ". Use peru_palettes() to list available IDs.",
       call. = FALSE)
}

check_flag <- function(value, argument) {
  if (!is.logical(value) || length(value) != 1L || is.na(value))
    stop(argument, " must be TRUE or FALSE.", call. = FALSE)
}

# Use the same Lab interpolation for the gradient preview and ggplot2 scales.
peru_gradient <- function(colours, n, interval = c(0, 1)) {
  toupper(scales::pal_gradient_n(colours, space = "Lab")(
    seq(interval[1], interval[2], length.out = n)))
}

palette_codes <- function(colours) {
  rgb <- t(grDevices::col2rgb(colours))
  unit <- rgb / 255
  hi <- apply(unit, 1L, max)
  lo <- apply(unit, 1L, min)
  delta <- hi - lo
  lightness <- (hi + lo) / 2
  saturation <- hue <- numeric(length(colours))
  active <- delta > 0
  saturation[active] <- delta[active] / (1 - abs(2 * lightness[active] - 1))
  red <- active & hi == unit[, 1L]
  green <- active & !red & hi == unit[, 2L]
  blue <- active & !red & !green
  hue[red] <- ((unit[red, 2L] - unit[red, 3L]) / delta[red]) %% 6
  hue[green] <- (unit[green, 3L] - unit[green, 1L]) / delta[green] + 2
  hue[blue] <- (unit[blue, 1L] - unit[blue, 2L]) / delta[blue] + 4
  data.frame(HEX = toupper(colours),
    RGB = sprintf("rgb(%d, %d, %d)", rgb[, 1L], rgb[, 2L], rgb[, 3L]),
    HSL = sprintf("hsl(%.0f, %.1f%%, %.1f%%)", hue * 60,
                  saturation * 100, lightness * 100),
    stringsAsFactors = FALSE)
}

draw_palette <- function(p) {
  colours <- p$colours
  gradient <- p$type %in% c("sequential", "diverging")
  swatches <- if (gradient) peru_gradient(colours, 256L) else colours
  n <- length(swatches)
  # Restore the settings changed on the active device.
  old <- graphics::par(mar = c(2.5, 0.7, 2.5, 0.7))
  on.exit(graphics::par(old), add = TRUE)
  graphics::plot.new()
  graphics::plot.window(xlim = c(0, 1), ylim = c(0, 1),
                        xaxs = "i", yaxs = "i")
  graphics::rect((seq_len(n) - 1) / n, 0.25, seq_len(n) / n, 0.85,
                 col = swatches, border = NA)
  positions <- if (gradient) seq(0.05, 0.95, length.out = length(colours))
               else (seq_along(colours) - 0.5) / length(colours)
  label_y <- if (!gradient && length(colours) > 7L)
    rep(c(0.17, 0.06), length.out = length(colours)) else 0.12
  graphics::text(positions, label_y, labels = colours, cex = 0.65)
  graphics::title(main = p$name, cex.main = 1)
  invisible(NULL)
}

peru_palettes <- function(name = NULL, type = NULL, preview = interactive(),
                          quiet = FALSE) {
  check_flag(preview, "preview")
  check_flag(quiet, "quiet")
  if (is.null(name)) {
    catalog <- select_type(type)
    out <- data.frame(
      id = vapply(catalog, function(p) p$id, character(1)),
      name = vapply(catalog, function(p) p$name, character(1)),
      type = vapply(catalog, function(p) p$type, character(1)),
      colors = vapply(catalog, function(p) length(p$colours), integer(1)),
      stringsAsFactors = FALSE)
    if (!quiet) print(out, row.names = FALSE)
    return(invisible(out))
  }
  p <- resolve_palette(name, type)
  if (!quiet) {
    cat(p$name, " (", p$type, ")\n", p$inspiration, "\n", sep = "")
    print(palette_codes(p$colours), row.names = FALSE)
  }
  if (preview) {
    # par() opens the default device on its own, which can create Rplots.pdf.
    # Open a default device only when it is a recognized interactive device.
    if (grDevices::dev.cur() == 1L && interactive() &&
        (identical(getOption("device"), "RStudioGD") ||
         isTRUE(grDevices::dev.interactive(orNone = TRUE)))) {
      grDevices::dev.new()
    }
    if (grDevices::dev.cur() != 1L) draw_palette(p)
  }
  invisible(p$colours)
}
