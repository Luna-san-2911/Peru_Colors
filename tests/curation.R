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
}
m <- read_manifest(FALSE,preview=TRUE)
stopifnot(length(m$palettes)==17L,identical(m$preview,TRUE))
stage <- prepare_explorer(FALSE,preview=TRUE)
stopifnot(file.exists(file.path(stage,"catalog.R")),
  any(grepl("review_mode <- TRUE",readLines(file.path(stage,"catalog.R")),fixed=TRUE)))
# No proposed palette can be deployed as an approved public collection.
stopifnot(inherits(try(prepare_explorer(FALSE),silent=TRUE),"try-error"))
cat("17 proposed palettes, provenance, preview assets and release isolation verified.\n")
