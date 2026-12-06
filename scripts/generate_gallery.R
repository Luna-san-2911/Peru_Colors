source("scripts/load.R")
validate_catalog(curated_palettes)
args <- commandArgs(trailingOnly=TRUE)
demo <- "--demo" %in% args
catalog <- if(demo) demo_palettes else curated_palettes
dir <- if(demo) "build/demo" else "figures"
dir.create(dir,recursive=TRUE,showWarnings=FALSE)
rasterize <- function(layer) ggrastr::rasterise(layer,dpi=300,dev="ragg")
for(p in catalog) {
  out <- file.path(dir,p$type); dir.create(out,recursive=TRUE,showWarnings=FALSE)
  dim <- gallery_dimensions(p$type)
  fig <- make_gallery(p$type,p$colours,n_coverage=100000L,rasterize=rasterize)
  ggsave(file.path(out,paste0(p$id,".svg")),fig,device=svglite::svglite,
    width=dim["width"],height=dim["height"],units="mm",bg="white")
  cols <- if(p$type %in% c("sequential","diverging")) gradient_sample(p$colours,256) else p$colours
  strip <- ggplot(data.frame(x=seq_along(cols),hex=cols),aes(x,1,fill=hex))+
    geom_tile()+scale_fill_identity()+scale_x_continuous(expand=c(0,0))+
    scale_y_continuous(expand=c(0,0))+theme_void()+
    theme(plot.margin=margin(0,0,0,0),plot.background=element_rect(fill="white",colour=NA))
  ggsave(file.path(out,paste0(p$id,"-swatches.svg")),strip,device=svglite::svglite,
    width=183,height=8,units="mm",bg="white")
}
# Replace only the generated README region, leaving surrounding content intact.
if(!demo) {
  start <- "<!-- BEGIN GENERATED PALETTES -->"; end <- "<!-- END GENERATED PALETTES -->"
  old <- readLines("README.md",warn=FALSE)
  a <- match(start,old); b <- match(end,old); stopifnot(!is.na(a),!is.na(b),a<b)
  fence <- strrep(intToUtf8(96),3)
  body <- character()
  for(type in names(type_names)) {
    body <- c(body,paste0("## ",type_names[type]),"")
    entries <- Filter(function(p)p$type==type,catalog)
    if(!length(entries)) body <- c(body,"*Curated palettes coming soon.*","")
    for(p in entries) {
      stem <- paste0("figures/",p$type,"/",p$id)
      body <- c(body,paste0("### ",p$name),"",p$inspiration,"",
        paste0("![",p$name," color swatches](",stem,"-swatches.svg)"),"",
        paste0("**HEX:** ",paste(p$colours,collapse=" | ")),"",
        paste0("![",p$name," scientific plot gallery](",stem,".svg)"),"",
        paste0(fence,"r"),scale_code(p),fence,"")
      if(type=="sequential") body <- c(body,"For four ordered factor levels:","",
        paste0(fence,"r"),ordered_code(p),fence,"")
    }
  }
  writeLines(c(old[seq_len(a)],body,old[seq.int(b,length(old))]),"README.md")
}
