library(perucolors)
library(ggplot2)

stopifnot(setequal(getNamespaceExports("perucolors"),
  c("peru_palettes","scale_color_peru","scale_fill_peru",
    "theme_nature")))
expect_error <- function(expr, pattern) {
  e <- tryCatch({force(expr); NULL}, error = identity)
  stopifnot(inherits(e, "error"),
    grepl(pattern, conditionMessage(e), fixed = TRUE))
}
cat <- peru_palettes(quiet = TRUE)
stopifnot(nrow(cat) == 41L, !anyDuplicated(cat$id),
  identical(as.integer(table(factor(cat$type,
    levels = c("categorical","sequential","diverging","binary")))),
    c(25L,6L,4L,6L)),
  !any(c("maiz-morado","amazonia","helena","retablo-ayacuchano",
    "retablo-ayacuchano-8","retablo-floral") %in% cat$id))
stopifnot(nrow(peru_palettes(type = "binary", quiet = TRUE)) == 6L)
getcols <- function(name, type = NULL) {
  peru_palettes(name, type = type, preview = FALSE, quiet = TRUE)
}
stopifnot(identical(getcols("Mantos Paracas"),
  c("#792F38","#B38529","#286C78")))
stopifnot(identical(getcols("POLLeras"), getcols("polleras")),
  identical(getcols("Vinicunca", "categorical"), getcols("vinicunca-estratos")),
  identical(getcols("Vinicunca", "diverging"), getcols("vinicunca-divergente")))
expect_error(getcols("Vinicunca"), "Ambiguous palette")
expect_error(getcols("not-a-palette"), "Unknown palette")
expect_error(peru_palettes(type = "wrong", quiet = TRUE), "type must be")
expect_error(getcols("Helena"), "Unknown palette")
codes <- capture.output(peru_palettes("Polleras", preview = FALSE))
stopifnot(any(grepl("HEX", codes)), any(grepl("RGB", codes)),
  any(grepl("HSL", codes)), any(grepl("#C32C77", codes, fixed = TRUE)))
for (id in cat$id) {
  c <- getcols(id)
  stopifnot(all(grepl("^#[0-9A-F]{6}$", c)), !anyDuplicated(c))
}
# Explicit preview works noninteractively; only write to a temporary device.
pdf_file <- tempfile(fileext = ".pdf")
grDevices::pdf(pdf_file)
old <- graphics::par("mar")
invisible(peru_palettes("Chinancocha", preview = TRUE, quiet = TRUE))
stopifnot(identical(graphics::par("mar"), old))
grDevices::dev.off()
stopifnot(file.info(pdf_file)$size > 0)
unlink(pdf_file)

d <- data.frame(x = 1:3, y = 1:3, group = factor(LETTERS[1:3]))
p <- ggplot(d, aes(x,y,color=group)) + geom_point()
cols <- getcols("mantos-paracas")
stopifnot(identical(ggplot_build(p+scale_color_peru("mantos-paracas"))$data[[1]]$colour,cols),
  identical(ggplot_build(p+scale_color_peru("mantos-paracas",reverse=TRUE))$data[[1]]$colour,rev(cols)))
fill <- ggplot(d,aes(x,y,fill=group))+geom_col()
stopifnot(identical(ggplot_build(fill+scale_fill_peru("mantos-paracas"))$data[[1]]$fill,cols))
expect_error(ggplot_build(p+scale_color_peru("cantuta")), "contains only 2")
expect_error(scale_fill_peru("mantos-paracas",discrete=FALSE), "require a discrete scale")
expect_error(scale_fill_peru("vinicunca-divergente",discrete=TRUE), "require a continuous scale")
expect_error(scale_fill_peru("vinicunca-divergente",midpoint=NA), "midpoint must")
# Explicit factor limits preserve biological identity across subsets.
small <- ggplot(d[-1,],aes(x,y,color=group))+geom_point()+
  scale_color_peru("mantos-paracas",limits=LETTERS[1:3])
stopifnot(identical(ggplot_build(small)$data[[1]]$colour,cols[2:3]))

z <- data.frame(x=1:3,y=1,value=c(-1,0,4))
hp <- ggplot(z,aes(x,y,fill=value))+geom_tile()
for (id in cat$id[cat$type == "diverging"]) {
  stops <- getcols(id)
  center <- stops[(length(stops) + 1L) / 2L]
  default <- ggplot_build(hp + scale_fill_peru(id))$data[[1]]$fill
  shifted <- ggplot_build(hp + scale_fill_peru(id, midpoint = -1))$data[[1]]$fill
  stopifnot(toupper(default[2]) == center, toupper(shifted[1]) == center)
}

id <- "vinicunca-divergente"
stops <- getcols(id)
diverging_fill <- function(values, ...) {
  tiles <- data.frame(x = seq_along(values), y = 1, value = values)
  plot <- ggplot(tiles, aes(x, y, fill = value)) + geom_tile() +
    scale_fill_peru(id, ...)
  toupper(ggplot_build(plot)$data[[1]]$fill)
}
left <- stops[1L]
center <- stops[(length(stops) + 1L) / 2L]
right <- tail(stops, 1L)
stopifnot(
  identical(diverging_fill(c(-2, -2, NA)), c(left, left, "#808080")),
  identical(diverging_fill(c(2, 2)), rep(right, 2L)),
  identical(diverging_fill(c(0, 0)), rep(center, 2L)),
  identical(diverging_fill(2, midpoint = 3, reverse = TRUE), right),
  identical(diverging_fill(10, transform = "log10", midpoint = 2), left),
  identical(diverging_fill(rep(NA_real_, 2L)), rep("#808080", 2L)),
  identical(diverging_fill(1, midpoint = 1 + .Machine$double.eps), left),
  identical(diverging_fill(.Machine$double.xmax,
                           midpoint = -.Machine$double.xmax), right),
  identical(diverging_fill(-2, limits = c(-4, 4)),
            diverging_fill(c(-4, -2, 4))[2L]),
  identical(diverging_fill(c(-5, 0, 5), limits = c(-4, 4)),
            c("#808080", center, "#808080")),
  identical(diverging_fill(c(-5, 0, 5), limits = c(-4, 4),
                           oob = scales::squish), c(left, center, right))
)
sp <- ggplot(data.frame(x=1:4,y=1,value=factor(1:4)),aes(x,y,fill=value))+geom_tile()
for (id in cat$id[cat$type == "sequential"]) {
  a <- ggplot_build(sp + scale_fill_peru(id, discrete = TRUE))$data[[1]]$fill
  b <- ggplot_build(sp + scale_fill_peru(id, discrete = TRUE, reverse = TRUE))$data[[1]]$fill
  stopifnot(identical(a, rev(b)), length(unique(a)) == 4L)
}
for (id in cat$id[cat$type == "binary"]) {
  pair <- ggplot(d[1:2, ], aes(x, y, colour = group)) + geom_point()
  mapped <- ggplot_build(pair + scale_color_peru(id))$data[[1]]$colour
  stopifnot(identical(mapped, getcols(id)))
}
too_many <- ggplot(data.frame(x=1:5,y=1,value=factor(1:5)),aes(x,y,fill=value))+geom_tile()
expect_error(ggplot_build(too_many+scale_fill_peru("chinancocha",discrete=TRUE)), "at most four")

# Verify the exact requested default without requiring proprietary fonts.
t <- theme_nature()
stopifnot(inherits(t,"theme"),inherits(t$panel.grid,"element_blank"),
  identical(t$text$family,"Arial"),
  t$axis.title$size==7, t$axis.text$size==6,
  t$legend.title$size==6, t$legend.text$size==6,
  t$plot.title$size==7, t$plot.tag$size==8,
  t$plot.tag$face=="bold", t$axis.text$colour=="black",
  isTRUE(all.equal(t$axis.line$linewidth,0.5*25.4/(72*0.75))),
  isTRUE(all.equal(t$axis.ticks$linewidth,0.5*25.4/(72*0.75))),
  t$plot.background$fill=="white",
  theme_nature(base_family="sans")$text$family=="sans")
expect_error(theme_nature(line_width=0),"must be positive")
expect_error(theme_nature(base_size=1),"base_size is too small")

# Base PDF has a portable generic font family, unlike the Arial default.
# Test actual drawing on PDF and, where available, the Cairo device that
# resolves system fonts. Cairo may substitute a compatible installed font.
render_test <- function(device, plot) {
  path <- tempfile(fileext=".pdf")
  on.exit(unlink(path),add=TRUE)
  device(path,width=89/25.4,height=65/25.4)
  tryCatch(print(plot),finally=grDevices::dev.off())
  stopifnot(file.info(path)$size>0)
}
render_test(grDevices::pdf,p+theme_nature(base_family="sans")+labs(tag="a"))
# capabilities("cairo") reports build support, but the shared libraries
# may be missing at runtime (e.g. macOS without XQuartz). Probe the
# runtime version before testing the optional device. Only suppress
# warnings from the availability probe, not from actual rendering.
cairo_version <- if (isTRUE(capabilities("cairo"))) {
  suppressWarnings(grDevices::grSoftVersion()[["cairo"]])
} else {
  ""
}
if (isTRUE(nzchar(cairo_version, keepNA = TRUE))) {
  render_test(grDevices::cairo_pdf,p+theme_nature(base_family="sans")+labs(tag="a"))
} else {
  message("Skipping optional Cairo PDF test: runtime library unavailable.")
}
stopifnot(nzchar(system.file("examples","publication-figures.R",package="perucolors")))

# Every released categorical palette preserves its reviewed order at full capacity.
for (id in cat$id[cat$type == "categorical"]) {
  colours <- getcols(id)
  n <- length(colours)
  df <- data.frame(x = seq_len(n), group = factor(seq_len(n)))
  plot <- ggplot(df, aes(x, x, colour = group)) + geom_point() + scale_color_peru(id)
  stopifnot(identical(ggplot_build(plot)$data[[1]]$colour, colours))
}
stopifnot(identical(getcols("Ping\u00fcino de Humboldt"), getcols("pinguino-de-humboldt")))

stopifnot(identical(peru_palettes("quinua-de-ayacucho"),
                    peru_palettes("quinua-de-apurimac")))
