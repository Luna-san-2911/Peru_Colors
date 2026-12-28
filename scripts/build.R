# One gallery, one catalog, one set of checksums. All generated files stay
# outside the R source tarball and are rebuilt on every site deployment.
gallery_root <- "build/gallery"
source_fingerprint <- function() {
  paths <- sort(c(list.files("R",pattern="[.]R$",full.names=TRUE),
    list.files("app/lib",pattern="[.]R$",full.names=TRUE),
    "scripts/build.R","scripts/generate_gallery.R","scripts/load.R"))
  as.list(tools::md5sum(paths))
}
figure_paths <- function(p) {
  stem <- paste0(p$type,"/",p$id)
  c(figure=paste0(stem,".svg"),swatch=paste0(stem,"-swatches.svg"))
}
metadata <- function(p,root=gallery_root) {
  paths <- figure_paths(p)
  p$figure_path <- paste0("figures/",paths[["figure"]])
  p$swatch_path <- paste0("figures/",paths[["swatch"]])
  p$r_code <- scale_code(p)
  p$ordered_code <- ordered_code(p)
  p$codes <- format_colours(p$colours)
  p$checksums <- as.list(setNames(unname(tools::md5sum(file.path(root,paths))),names(paths)))
  p
}
build_manifest <- function() {
  validate_catalog(peru_catalog)
  manifest <- list(fingerprint=source_fingerprint(),r_version=R.version.string,
    palettes=lapply(peru_catalog,metadata))
  writeLines(c("manifest <-",capture.output(dput(manifest))),
    file.path(gallery_root,"catalog.R"),useBytes=TRUE)
  manifest
}
read_manifest <- function() {
  env <- new.env(parent=baseenv())
  sys.source(file.path(gallery_root,"catalog.R"),envir=env)
  m <- env$manifest
  if(!identical(m$fingerprint,source_fingerprint())||
     !identical(m$palettes,lapply(peru_catalog,metadata)))
    stop("Stale gallery assets; regenerate with scripts/generate_gallery.R.")
  for(p in peru_catalog) {
    paths <- file.path(gallery_root,figure_paths(p))
    stopifnot(all(file.exists(paths)),all(file.info(paths)$size>100L))
  }
  m
}
prepare_explorer <- function(include_figures=TRUE) {
  m <- read_manifest()
  stage <- "build/explorer"; unlink(stage,recursive=TRUE,force=TRUE)
  dir.create(file.path(stage,"www"),recursive=TRUE,showWarnings=FALSE)
  stopifnot(file.copy("app/app.R",stage))
  stopifnot(all(file.copy(list.files("app/www",full.names=TRUE),
    file.path(stage,"www"),recursive=TRUE)))
  if(isTRUE(include_figures)) {
    dir.create(file.path(stage,"www","figures"),recursive=TRUE,showWarnings=FALSE)
    for(p in m$palettes) {
      for(path in figure_paths(p)) {
        target <- file.path(stage,"www","figures",path)
        dir.create(dirname(target),recursive=TRUE,showWarnings=FALSE)
        source <- file.path(gallery_root,path)
        stopifnot(file.copy(source,target),identical(unname(tools::md5sum(source)),
          unname(tools::md5sum(target))))
      }
    }
  }
  writeLines(c("type_names <-",capture.output(dput(type_names)),
    "catalog <-",capture.output(dput(m$palettes))),
    file.path(stage,"catalog.R"),useBytes=TRUE)
  invisible(stage)
}
