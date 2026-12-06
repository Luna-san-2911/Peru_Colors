source("scripts/load.R")
validate_catalog(curated_palettes)
counts <- c(categorical=11L,sequential=5L,diverging=5L,binary=5L)
bad <- list(id="duplicate",name="Duplicate",type="binary",
  colours=c("#FFFFFF","#FFFFFF"),approved=TRUE)
stopifnot(inherits(try(validate_catalog(list(bad)),silent=TRUE),"try-error"))
bad <- list(id="inaccessible",name="Inaccessible",type="binary",
  colours=c("#FFFFFF","#EEEEEE"),approved=TRUE)
stopifnot(!assess_palette(bad)$pass)
stopifnot(inherits(try(validate_catalog(list(bad)),silent=TRUE),"try-error"))
for(p in c(demo_palettes,curated_palettes)) {
  check_structure(p)
  a <- assess_palette(p)
  stopifnot(nrow(a$details)==13L,all(is.finite(a$details$score)))
  f <- format_colours(p$colours); stopifnot(nrow(f)==length(p$colours))
  eval(parse(text=scale_code(p)))
  if(p$type=="sequential") eval(parse(text=ordered_code(p)))
  # Accessibility is tested above; public galleries always show the original colors.
  plots <- make_plots(p$type,p$colours,n_coverage=2500L)
  stopifnot(length(plots)==counts[p$type])
  lapply(plots,ggplot_build)
  output <- tempfile(fileext=".svg")
  dims <- gallery_dimensions(p$type)
  ggsave(output,make_gallery(p$type,p$colours,n_coverage=2500L),
    device=svglite::svglite,width=dims["width"],height=dims["height"],units="mm")
  stopifnot(file.info(output)$size>1000)
  unlink(output)
}
d <- group_data(4)
stopifnot(identical(d,group_data(4)))
stopifnot(length(unique(d$lines$value[d$lines$time==5]))==1)
# Exercise selection and verify the public UI has no vision toggle.
old <- setwd("app")
source("app.R",local=TRUE)
html <- as.character(ui)
stopifnot(!grepl('id="vision"',html,fixed=TRUE),
          !grepl('id="vision_note"',html,fixed=TRUE),
          !grepl("Colorblind preview",html,fixed=TRUE))
shiny::testServer(server,{
  for(p in catalog) {
    session$setInputs(type=p$type,count=as.character(length(p$colours)),
      palette=p$id)
    stopifnot(identical(selected()$id,p$id),
              identical(selected()$colours,p$colours),
              identical(output$r_code,scale_code(p)))
  }
})
setwd(old)
cat("All plot, catalog, scale and server smoke checks passed.\n")
