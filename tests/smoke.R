source("scripts/load.R")
source("scripts/build.R")
validate_catalog(curated_palettes)
counts <- c(categorical=11L,sequential=4L,diverging=5L,binary=5L)
stopifnot(sum(counts)==25L,identical(figure_font,"Arial"))
expected_titles <- list(
  categorical=c("Scatterplot","Grouped barplot","Density plot","Line plot","Boxplot",
    "Lollipop plot","Circos plot","Phylogenetic tree","Community network","Stacked barplot","Riparian plot"),
  sequential=c("Heatmap","Grouped barplot","Regional scatterplot","Bubble plot"),
  diverging=c("Heatmap","Volcano plot","MA plot","Correlation heatmap","Coverage scatterplot"),
  binary=c("Scatterplot","Density plot","Boxplot","Presence–absence heatmap","Manhattan plot"))
bad <- fixture("duplicate","binary",c("#FFFFFF","#FFFFFF"))
bad$approved <- TRUE
stopifnot(inherits(try(validate_catalog(list(bad)),silent=TRUE),"try-error"))
bad <- fixture("inaccessible","binary",c("#FFFFFF","#EEEEEE"))
bad$approved <- TRUE
stopifnot(!assess_palette(bad)$pass,
  inherits(try(validate_catalog(list(bad)),silent=TRUE),"try-error"))
positive <- fixture("positive","binary",c("#AD4338","#28637D"))
stopifnot(assess_palette(positive)$pass)
stopifnot(identical(format_colours("#FF0000")$RGB,"rgb(255, 0, 0)"))
for(p in c(demo_palettes,curated_palettes)) {
  check_structure(p)
  a <- assess_palette(p)
  stopifnot(nrow(a$details)==13L,all(is.finite(a$details$score)))
  f <- format_colours(p$colours); stopifnot(nrow(f)==length(p$colours))
  sc <- eval(parse(text=scale_code(p)))
  if(p$type %in% c("sequential","diverging"))
    stopifnot(identical(toupper(sc$palette(seq(0,1,length.out=101))),
      gradient_sample(p$colours,101)))
  if(p$type=="sequential") eval(parse(text=ordered_code(p)))
  plots <- make_plots(p$type,p$colours,n_coverage=2500L)
  stopifnot(length(plots)==counts[p$type],
    identical(unname(vapply(plots,function(x)x$labels$title,character(1))),expected_titles[[p$type]]),
    gallery_dimensions(p$type)[["width"]]==183,
    gallery_dimensions(p$type)[["height"]]<=170)
  lapply(plots,ggplot_build)
}
d <- group_data(4)
stopifnot(identical(d,group_data(4)),
  length(unique(d$lines$value[d$lines$time==5]))==1)
m <- read_manifest(TRUE); stopifnot(length(m$palettes)==length(demo_palettes))
# Verify populated README output without publishing any development fixtures.
preview <- readme_content(m$palettes)
for(p in m$palettes) {
  stopifnot(any(grepl(p$swatch_path,preview,fixed=TRUE)),
    !any(grepl(p$figure_path,preview,fixed=TRUE)),
    all(p$codes$HEX %in% preview),all(p$codes$RGB %in% preview),
    all(p$codes$HSL %in% preview),
    all(strsplit(p$r_code,"\n",fixed=TRUE)[[1]] %in% preview))
}
stopifnot(sum(preview=="**HEX**")==length(m$palettes),
  sum(preview=="**RGB**")==length(m$palettes),
  sum(preview=="**HSL**")==length(m$palettes),
  sum(preview=="<details>")==length(m$palettes),
  sum(preview=="</details>")==length(m$palettes),
  sum(preview=="<summary>Color codes (HEX, RGB, HSL)</summary>")==length(m$palettes))
# The explorer invitation is a footer, not an introduction or a palette plot.
end_marker <- match("<!-- END GENERATED PALETTES -->",preview)
links <- grep("https://luna-san-2911.github.io/Peru_Colors/",preview,fixed=TRUE)
stopifnot(length(links)==1L,links>end_marker,links==length(preview),
  match("## See the colors in action",preview)>end_marker)
prepare_explorer(TRUE)
if(length(curated_palettes)) {
  release <- read_manifest(FALSE)
  stopifnot(identical(readLines("README.md",warn=FALSE),readme_content(release$palettes)))
} else stopifnot(inherits(try(prepare_explorer(FALSE),silent=TRUE),"try-error"))
# Exercise the staged, lightweight application.
old <- setwd("build/explorer")
source("app.R",local=TRUE)
html <- as.character(ui)
stopifnot(!grepl('id="vision"',html,fixed=TRUE),
  !grepl("Colorblind preview",html,fixed=TRUE),grepl("demo_notice",html,fixed=TRUE))
stopifnot(!file.exists("lib/plots.R"))
shiny::testServer(server,{
  for(p in catalog) {
    session$setInputs(type=p$type,count=as.character(length(p$colours)),palette=p$id)
    stopifnot(identical(selected()$id,p$id),identical(output$r_code,p$r_code),
      file.exists(file.path("www",p$figure_path)),
      grepl(p$figure_path,output$gallery$html,fixed=TRUE))
  }
})
setwd(old)
cat("All accessibility, plot, asset integrity and server checks passed.\n")
