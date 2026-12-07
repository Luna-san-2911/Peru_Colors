source("scripts/load.R")
source("scripts/build.R")
demo <- "--demo" %in% commandArgs(trailingOnly=TRUE)
preview <- "--preview" %in% commandArgs(trailingOnly=TRUE)
stopifnot(!(demo && preview))
catalog <- selected_catalog(demo,preview)
root <- catalog_root(demo,preview)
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
manifest <- build_manifest(demo,preview)
if(!demo && !preview) writeLines(readme_content(manifest$palettes),"README.md")
cat("Pre-rendered",length(catalog),"palettes in",root,"\n")
