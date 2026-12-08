library(perucolors)
library(ggplot2)

stopifnot(setequal(getNamespaceExports("perucolors"),
  c("peru_palettes","scale_color_peru","scale_fill_peru",
    "theme_nature","theme_science","theme_cell","theme_pnas")))
expect_error <- function(expr, pattern) {
  e <- tryCatch({force(expr); NULL}, error = identity)
  stopifnot(inherits(e, "error"),
    grepl(pattern, conditionMessage(e), fixed = TRUE))
}
cat <- peru_palettes(quiet = TRUE)
stopifnot(nrow(cat) == 14L, !anyDuplicated(cat$id),
  identical(as.integer(table(factor(cat$type,
    levels = c("categorical","sequential","diverging","binary")))),
    c(7L,3L,1L,3L)),
  !any(c("maiz-morado","amazonia","helena") %in% cat$id))
stopifnot(nrow(peru_palettes(type = "binary", quiet = TRUE)) == 3L)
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
built <- ggplot_build(hp+scale_fill_peru("vinicunca-divergente"))
stopifnot(toupper(built$data[[1]]$fill[2])==getcols("vinicunca-divergente")[4])
stopifnot(toupper(ggplot_build(hp+scale_fill_peru("vinicunca-divergente",midpoint=-1))$data[[1]]$fill[1])==
  getcols("vinicunca-divergente")[4])
sp <- ggplot(data.frame(x=1:4,y=1,value=factor(1:4)),aes(x,y,fill=value))+geom_tile()
a <- ggplot_build(sp+scale_fill_peru("chinancocha",discrete=TRUE))$data[[1]]$fill
b <- ggplot_build(sp+scale_fill_peru("chinancocha",discrete=TRUE,reverse=TRUE))$data[[1]]$fill
stopifnot(identical(a,rev(b)),length(unique(a))==4L)
too_many <- ggplot(data.frame(x=1:5,y=1,value=factor(1:5)),aes(x,y,fill=value))+geom_tile()
expect_error(ggplot_build(too_many+scale_fill_peru("chinancocha",discrete=TRUE)), "at most four")

themes <- list(theme_nature(),theme_science(),theme_cell(),theme_pnas())
for (i in seq_along(themes)) {
  t <- themes[[i]]
  stopifnot(inherits(t,"theme"),inherits(t$panel.grid,"element_blank"),
    t$plot.tag$face=="bold", t$axis.text$colour=="black",
    t$axis.line$linewidth > 0, t$axis.ticks$linewidth > 0,
    t$plot.background$fill=="white",
    t$plot.tag$size==c(8,10,8,10)[i])
  ggplotGrob(p+t+labs(tag=if(i==1L) "a" else "A"))
}
stopifnot(themes[[1]]$axis.text$size==6,
  themes[[2]]$axis.text$size==7,
  inherits(themes[[2]]$plot.title,"element_blank"),
  themes[[3]]$axis.line$linewidth>themes[[1]]$axis.line$linewidth,
  themes[[4]]$axis.text$size==8,
  theme_nature(base_family="mono")$text$family=="mono")
expect_error(theme_nature(line_width=0),"must be positive")
stopifnot(nzchar(system.file("examples","publication-figures.R",package="perucolors")))
