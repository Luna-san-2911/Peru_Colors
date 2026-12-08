# Gallery uses the package's Nature preset, with gallery-specific legends
# and exact SVG font declaration. All dimensions refer to final print size.
figure_font <- "Arial"
lw <- point_linewidth
nature_theme <- function() theme_nature(base_family=figure_font)+
  ggplot2::theme(legend.position="none")
diagram_theme <- function() nature_theme()+ggplot2::theme(
  axis.title=ggplot2::element_blank(),
  axis.title.x=ggplot2::element_blank(),axis.title.y=ggplot2::element_blank(),
  axis.text=ggplot2::element_blank(),
  axis.text.x=ggplot2::element_blank(),axis.text.y=ggplot2::element_blank(),
  axis.line=ggplot2::element_blank(),axis.ticks=ggplot2::element_blank(),
  axis.ticks.length=grid::unit(0,"mm"),
  plot.margin=ggplot2::margin(.45,.45,.45,.45,unit="mm"))
# svglite measures Arial using the installed font or fontconfig's compatible
# fallback (Liberation Sans on CI). Explicitly declare the portable CSS stack
# in the editable SVG; no proprietary font files are copied or embedded.
set_svg_font_stack <- function(path) {
  x <- readLines(path,warn=FALSE,encoding="UTF-8")
  x <- gsub('font-family: "[^"]+";',
    'font-family: Arial, Helvetica, "Liberation Sans", sans-serif;',x)
  writeLines(x,path,useBytes=TRUE)
  invisible(path)
}
