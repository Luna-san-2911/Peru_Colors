source("scripts/load.R")
source("scripts/build.R")
expected <- c(categorical=7L,sequential=4L,diverging=2L,binary=4L)
stopifnot(length(proposed_palettes)==17L, length(curated_palettes)==0L)
validate_catalog(proposed_palettes,require_approval=FALSE)
stopifnot(all(!vapply(proposed_palettes,function(p)isTRUE(p$approved),logical(1))))
types <- vapply(proposed_palettes,function(p)p$type,character(1))
stopifnot(identical(as.integer(table(factor(types,levels=names(expected)))),unname(expected)))
names_by_id <- setNames(vapply(proposed_palettes,function(p)p$name,character(1)),
  vapply(proposed_palettes,function(p)p$id,character(1)))
stopifnot(identical(names_by_id[["mantos-paracas"]],"Mantos Paracas"),
  identical(names_by_id[["arte-chicha"]],"Arte Chicha"),
  identical(names_by_id[["shipibo-konibo"]],"Shipibo-Konibo"),
  identical(names_by_id[["vinicunca-divergente"]],"Vinicunca"),
  identical(names_by_id[["vinicunca-estratos"]],"Vinicunca"),
  identical(names_by_id[["amazonia"]],"Amazonía"))
amazon <- proposed_palettes[[which(vapply(proposed_palettes,
  function(p)p$id=="amazonia",logical(1)))]]
stopifnot(identical(amazon$type,"diverging"),length(amazon$colours)==7L,
  identical(amazon$colours[c(1L,4L,7L)],
    c("#7A5038","#F3F2E9","#1F6145")))
for(p in proposed_palettes) {
  report <- assess_palette(p)
  stopifnot(nrow(report$details)==13L,all(is.finite(report$details$score)))
  path <- file.path("build/preview",figure_paths(p))
  stopifnot(all(file.exists(path)),all(file.info(path)$size>100L))
  stopifnot(!any(c("source","source_url","attribution") %in% names(p)),
    is.character(p$inspiration),nzchar(p$inspiration))
  # Validate actual exported physical dimensions and editable font declarations.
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
    # A complete lower row must have its axis and third genome labels.
    stopifnot(any(grepl(">Accessions</text>",text_lines,fixed=TRUE)),
      any(grepl(">Genome 3</text>",text_lines,fixed=TRUE)))
  }
  if(p$type=="sequential") stopifnot(!any(grepl("coverage",text_lines,ignore.case=TRUE)))
  if(p$type=="diverging") stopifnot(any(grepl("Coverage scatterplot",text_lines,fixed=TRUE)))
}
m <- read_manifest(FALSE,preview=TRUE)
stopifnot(length(m$palettes)==17L,identical(m$preview,TRUE))
stage <- prepare_explorer(FALSE,preview=TRUE)
stopifnot(file.exists(file.path(stage,"catalog.R")),
  any(grepl("review_mode <- TRUE",readLines(file.path(stage,"catalog.R")),fixed=TRUE)))
# No proposed palette can be deployed as an approved public collection.
stopifnot(inherits(try(prepare_explorer(FALSE),silent=TRUE),"try-error"))
cat("17 proposed palettes, retained descriptions, physical dimensions, typography, preview assets and release isolation verified.\n")
