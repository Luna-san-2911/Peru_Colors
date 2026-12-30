source("scripts/load.R")
source("scripts/build.R")
validate_catalog(peru_catalog)
validate_catalog(pending_palettes,require_screening=FALSE)
stopifnot(length(peru_catalog)==41L,length(pending_palettes)==3L,
  sum(vapply(peru_catalog,function(p)assess_palette(p)$pass,logical(1)))==41L)
counts <- c(categorical=11L,sequential=4L,diverging=5L,binary=5L)
expected_titles <- list(
  categorical=c("Scatterplot","Grouped barplot","Density plot","Line plot","Boxplot",
    "Lollipop plot","Circos plot","Phylogenetic tree","Community network","Stacked barplot","Riparian plot"),
  sequential=c("Heatmap","Grouped barplot","Regional scatterplot","Bubble plot"),
  diverging=c("Heatmap","Volcano plot","MA plot","Correlation heatmap","Coverage scatterplot"),
  binary=c("Scatterplot","Density plot","Boxplot","Presence\u2013absence heatmap","Manhattan plot"))
for(p in peru_catalog) {
  a <- assess_palette(p)
  stopifnot(nrow(a$details)==13L,all(is.finite(a$details$score)),a$pass)
  plots <- make_plots(p$type,p$colours,n_coverage=2500L)
  stopifnot(length(plots)==counts[p$type],
    identical(unname(vapply(plots,function(x)x$labels$title,character(1))),expected_titles[[p$type]]))
  built <- lapply(plots,ggplot_build)
  path <- file.path(gallery_root,figure_paths(p))
  stopifnot(all(file.exists(path)),all(file.info(path)$size>100L))
  svg <- readLines(path[1],warn=FALSE,encoding="UTF-8")
  header <- paste(head(svg,3),collapse=" ")
  dim <- gallery_dimensions(p$type)
  stopifnot(grepl(sprintf("width='%.2fpt'",dim[["width"]]*72/25.4),header,fixed=TRUE),
    grepl(sprintf("height='%.2fpt'",dim[["height"]]*72/25.4),header,fixed=TRUE))
  text_lines <- grep("<text ",svg,value=TRUE,fixed=TRUE)
  stopifnot(length(text_lines)>0L,
    all(grepl('font-family: Arial, Helvetica, "Liberation Sans", sans-serif;',text_lines,fixed=TRUE)))
  sizes <- as.numeric(sub(".*font-size: ([0-9.]+)px;.*","\\1",text_lines))
  stopifnot(all(is.finite(sizes)),all(sizes>=4.99 & (sizes<=7.01 | abs(sizes-8)<.01)))
  if(p$type=="categorical") {
    stopifnot(any(grepl(">Accessions</text>",text_lines,fixed=TRUE)),
      any(grepl(">Genome 3</text>",text_lines,fixed=TRUE)))
  }
  if(p$id=="collpa-de-tambopata") {
    layers <- built$lollipop$data
    stopifnot(nrow(plots$lollipop$data)==26L,nrow(layers[[2]])==26L,nrow(layers[[3]])==26L)
    # Find the right-aligned integer ticks in the third panel of row two.
    ticks <- grep("<text x='[0-9.]+' y='[0-9.]+' text-anchor='end'.*>[0-9]+</text>",text_lines,value=TRUE)
    x <- as.numeric(sub(".* x='([0-9.]+)'.*","\\1",ticks))
    y <- as.numeric(sub(".* y='([0-9.]+)'.*","\\1",ticks))
    pt <- dim*72/25.4
    y <- sort(y[x>pt[["width"]]*2/3 & y>pt[["height"]]*39/169 & y<pt[["height"]]*77/169])
    stopifnot(length(y)>1L,length(y)<=12L,all(diff(y)>=6))
  }
  if(p$type=="sequential") stopifnot(!any(grepl("coverage",text_lines,ignore.case=TRUE)))
  if(p$type=="diverging") stopifnot(any(grepl("Coverage scatterplot",text_lines,fixed=TRUE)))
}
d <- group_data(4)
stopifnot(identical(d,group_data(4)),length(unique(d$lines$value[d$lines$time==5]))==1)
m <- read_manifest()
stopifnot(length(m$palettes)==41L)
stage <- prepare_explorer()
stopifnot(file.exists(file.path(stage,"catalog.R")))
old <- setwd(stage)
source("app.R",local=TRUE)
shiny::testServer(server,{
  for(p in catalog) {
    session$setInputs(type=p$type,count=as.character(length(p$colours)),palette=p$id)
    stopifnot(identical(selected()$id,p$id),identical(output$r_code,p$r_code),
      file.exists(file.path("www",p$figure_path)),grepl(p$figure_path,output$gallery$html,fixed=TRUE))
  }
})
setwd(old)
cat("Screening, all 25 plot templates, SVG typography, gallery checksums and Shiny server passed.\n")
