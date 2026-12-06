# ggplot2's historical linewidth unit is approximately 0.75 mm.
# Check the exported vector at final physical size before publication.
lw <- function(pt) pt*25.4/72/.75
nature_theme <- function() {
  ggplot2::theme_classic(base_size=7,base_family="sans")+
    ggplot2::theme(
      text=ggplot2::element_text(colour="black"),
      axis.title=ggplot2::element_text(size=7),
      axis.text=ggplot2::element_text(size=6,colour="black"),
      axis.line=ggplot2::element_line(colour="black",linewidth=lw(.5)),
      axis.ticks=ggplot2::element_line(colour="black",linewidth=lw(.5)),
      axis.ticks.length=grid::unit(.8,"mm"),
      legend.title=ggplot2::element_text(size=6),
      legend.text=ggplot2::element_text(size=6),
      legend.key.size=grid::unit(2.5,"mm"),legend.position="none",
      plot.title=ggplot2::element_text(size=7,face="plain",hjust=.5),
      plot.tag=ggplot2::element_text(size=8,face="bold"),
      plot.margin=ggplot2::margin(2,2,2,2,unit="mm"),
      panel.grid=ggplot2::element_blank(),
      panel.background=ggplot2::element_rect(fill="white",colour=NA),
      plot.background=ggplot2::element_rect(fill="white",colour=NA))
}
diagram_theme <- function() nature_theme()+ggplot2::theme(
  axis.title=ggplot2::element_blank(),axis.text=ggplot2::element_blank(),
  axis.line=ggplot2::element_blank(),axis.ticks=ggplot2::element_blank())
