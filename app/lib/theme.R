# All sizes are set for the final physical 183-mm composite.
# ggplot2's historical linewidth unit is approximately 0.75 mm.
figure_font <- "Arial"
lw <- function(pt) pt*25.4/72/.75
nature_theme <- function() {
  ggplot2::theme_classic(base_size=7,base_family=figure_font)+
    ggplot2::theme(
      text=ggplot2::element_text(family=figure_font,colour="black"),
      axis.title=ggplot2::element_text(size=7,margin=ggplot2::margin(t=1.3,r=1.3)),
      axis.title.y=ggplot2::element_text(margin=ggplot2::margin(r=2)),
      axis.text=ggplot2::element_text(size=6,colour="black"),
      axis.text.x=ggplot2::element_text(margin=ggplot2::margin(t=1)),
      axis.text.y=ggplot2::element_text(margin=ggplot2::margin(r=1)),
      axis.line=ggplot2::element_line(colour="black",linewidth=lw(.5)),
      axis.ticks=ggplot2::element_line(colour="black",linewidth=lw(.5)),
      axis.ticks.length=grid::unit(.65,"mm"),
      legend.title=ggplot2::element_text(size=6),
      legend.text=ggplot2::element_text(size=6),
      legend.key.size=grid::unit(2.5,"mm"),
      legend.margin=ggplot2::margin(0,0,0,0),
      legend.box.margin=ggplot2::margin(0,0,0,0),
      legend.spacing.x=grid::unit(.7,"mm"),
      legend.spacing.y=grid::unit(.5,"mm"),
      legend.position="none",
      plot.title=ggplot2::element_text(size=7,face="plain",hjust=.5,
        margin=ggplot2::margin(b=1.5)),
      plot.tag=ggplot2::element_text(size=8,face="bold"),
      plot.tag.position="topleft",
      plot.margin=ggplot2::margin(.65,.85,.65,.85,unit="mm"),
      panel.grid=ggplot2::element_blank(),
      panel.background=ggplot2::element_rect(fill="white",colour=NA),
      plot.background=ggplot2::element_rect(fill="white",colour=NA))
}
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
