source("scripts/load.R")
source("scripts/build.R")
# Measure text with the same font resolver used for the exported SVG.
options(device = function(...) svglite::svgstring(...))
stopifnot(length(commandArgs(trailingOnly=TRUE))==0L)
validate_catalog(peru_catalog)
catalog <- peru_catalog
root <- gallery_root
unlink(root,recursive=TRUE,force=TRUE)
dir.create(root,recursive=TRUE,showWarnings=FALSE)
rasterize <- function(layer) ggrastr::rasterise(layer,dpi=450,dev="ragg")
for(p in catalog) {
  paths <- file.path(root,figure_paths(p)); dir.create(dirname(paths[1]),recursive=TRUE,showWarnings=FALSE)
  dim <- gallery_dimensions(p$type)
  fig <- make_gallery(p$type,p$colours,n_coverage=100000L,rasterize=rasterize)
  ggsave(paths[1],fig,device=svglite::svglite,
    width=dim["width"],height=dim["height"],units="mm",bg="white")
  set_svg_font_stack(paths[1])
  cols <- if(p$type %in% c("sequential","diverging")) gradient_sample(p$colours,256) else p$colours
  strip <- ggplot(data.frame(x=seq_along(cols),hex=cols),aes(x,1,fill=hex))+
    geom_tile()+scale_fill_identity()+scale_x_continuous(expand=c(0,0))+
    scale_y_continuous(expand=c(0,0))+theme_void()+
    theme(plot.margin=margin(0,0,0,0),plot.background=element_rect(fill="white",colour=NA))
  ggsave(paths[2],strip,device=svglite::svglite,width=183,height=8,units="mm",bg="white")
}
manifest <- build_manifest()
cat("Pre-rendered",length(catalog),"palettes in",root,"\n")
