# Build/verify assets once, outside the browser.
source_fingerprint <- function() {
  paths <- sort(c(list.files("app/lib",pattern="[.]R$",full.names=TRUE),
    "scripts/build.R","scripts/generate_gallery.R"))
  as.list(tools::md5sum(paths))
}
catalog_root <- function(demo,preview=FALSE) {
  stopifnot(!(demo && preview))
  if(preview) "build/preview" else if(demo) "build/demo" else "figures"
}
selected_catalog <- function(demo,preview=FALSE) {
  stopifnot(!(demo && preview))
  if(demo) return(demo_palettes)
  if(preview) {
    if(!length(proposed_palettes)) stop("No proposed palettes to preview.")
    validate_catalog(proposed_palettes,require_approval=FALSE)
    stopifnot(all(!vapply(proposed_palettes,function(p)isTRUE(p$approved),logical(1))))
    return(proposed_palettes)
  }
  if(!length(curated_palettes)) stop("No approved palettes; public build is disabled.")
  validate_catalog(curated_palettes); curated_palettes
}
write_assignment <- function(path,name,value) {
  writeLines(c(paste0(name," <-"),capture.output(dput(value))),path,useBytes=TRUE)
}
figure_paths <- function(p) {
  stem <- paste0(p$type,"/",p$id)
  c(figure=paste0(stem,".svg"),swatch=paste0(stem,"-swatches.svg"))
}
metadata <- function(p,root) {
  paths <- figure_paths(p)
  p$figure_path <- paste0("figures/",paths[["figure"]])
  p$swatch_path <- paste0("figures/",paths[["swatch"]])
  p$r_code <- scale_code(p); p$ordered_code <- ordered_code(p)
  p$codes <- format_colours(p$colours)
  p$checksums <- as.list(setNames(unname(tools::md5sum(file.path(root,paths))),names(paths)))
  p
}
build_manifest <- function(demo,preview=FALSE) {
  root <- catalog_root(demo,preview); p <- selected_catalog(demo,preview)
  manifest <- list(demo=demo,preview=preview,fingerprint=source_fingerprint(),
    r_version=R.version.string,packages=vapply(
      c("ggplot2","patchwork","scales","farver","colorspace","svglite","ggrastr","ragg"),
      function(pkg)as.character(utils::packageVersion(pkg)),character(1)),
    palettes=lapply(p,metadata,root=root))
  write_assignment(file.path(root,"catalog.R"),"manifest",manifest)
  manifest
}
read_manifest <- function(demo,preview=FALSE) {
  root <- catalog_root(demo,preview); p <- selected_catalog(demo,preview)
  path <- file.path(root,"catalog.R")
  if(!file.exists(path)) stop("Missing pre-rendered catalog. Run scripts/generate_gallery.R",
    if(demo) " --demo" else "",".")
  env <- new.env(parent=baseenv()); sys.source(path,envir=env)
  m <- env$manifest
  if(!identical(m$demo,demo)||!identical(m$preview,preview)||
     !identical(m$fingerprint,source_fingerprint()))
    stop("Stale gallery source fingerprint. Regenerate the gallery.")
  expected <- lapply(p,metadata,root=root)
  if(!identical(m$palettes,expected))
    stop("Catalog metadata or figure checksums differ. Regenerate the gallery.")
  for(entry in p) {
    paths <- file.path(root,figure_paths(entry))
    if(any(!file.exists(paths))||any(file.info(paths)$size<100L))
      stop("Missing or empty figure asset: ",entry$id)
  }
  m
}
readme_content <- function(palettes,preview=FALSE) {
  start <- "<!-- BEGIN GENERATED PALETTES -->"; end <- "<!-- END GENERATED PALETTES -->"
  old <- readLines("README.md",warn=FALSE)
  a <- match(start,old); b <- match(end,old); stopifnot(!is.na(a),!is.na(b),a<b)
  fence <- strrep(intToUtf8(96),3)
  body <- if(preview) c(
    "> **Review preview:** These 17 color concepts are not yet fully accessibility-validated or approved for publication. Three palettes (Maíz Morado, Amazonía, Helena) still need refinement.",
    "") else character()
  code_lines <- function(x) strsplit(x,"\n",fixed=TRUE)[[1]]
  headings <- c(categorical="Categorical",sequential="Sequential gradients",
    diverging="Diverging gradients",binary="Binary")
  for(type in names(headings)) {
    body <- c(body,paste0("## ",headings[[type]]),"")
    entries <- Filter(function(p)p$type==type,palettes)
    if(!length(entries)) body <- c(body,"*Coming soon.*","")
    for(p in entries) {
      body <- c(body,paste0("### ",p$name),"",
        paste0("![",p$name," color swatches](",p$swatch_path,")"),"",
        paste0(fence,"r"),code_lines(p$r_code),fence,"")
      if(type=="sequential" && !preview) body <- c(body,"**ggplot2 (four ordered factor levels)**","",
        paste0(fence,"r"),code_lines(p$ordered_code),fence,"")
      # Keep the swatch and primary scale visible, with copy-ready color
      # formats grouped in one native GitHub disclosure below each palette.
      body <- c(body,"<details>","<summary>Color codes (HEX, RGB, HSL)</summary>","")
      for(fmt in c("HEX","RGB","HSL")) {
        body <- c(body,paste0("**",fmt,"**"),"",paste0(fence,"text"),
          p$codes[[fmt]],fence,"")
      }
      body <- c(body,"</details>","")
      # Required credits remain visible when the source license requires them.
      if(nzchar(p$attribution)) body <- c(body,p$attribution,"")
    }
  }
  c(old[seq_len(a)],body,old[seq.int(b,length(old))])
}
prepare_explorer <- function(demo,preview=FALSE) {
  m <- read_manifest(demo,preview)
  if(!demo && !preview && !identical(readLines("README.md",warn=FALSE),readme_content(m$palettes)))
    stop("README is out of date. Regenerate and commit the gallery.")
  stage <- "build/explorer"; unlink(stage,recursive=TRUE)
  dir.create(file.path(stage,"www","figures"),recursive=TRUE,showWarnings=FALSE)
  stopifnot(file.copy("app/app.R",stage))
  assets <- list.files("app/www",full.names=TRUE)
  stopifnot(all(file.copy(assets,file.path(stage,"www"),recursive=TRUE)))
  for(p in m$palettes) {
    for(path in figure_paths(p)) {
      target <- file.path(stage,"www","figures",path)
      dir.create(dirname(target),recursive=TRUE,showWarnings=FALSE)
      source <- file.path(catalog_root(demo,preview),path)
      stopifnot(file.copy(source,target),identical(unname(tools::md5sum(source)),
        unname(tools::md5sum(target))))
    }
  }
  writeLines(c(paste0("demo <- ",if(demo)"TRUE" else "FALSE"),
    paste0("review_mode <- ",if(preview)"TRUE" else "FALSE"),
    "type_names <-",capture.output(dput(type_names)),
    "catalog <-",capture.output(dput(m$palettes))),file.path(stage,"catalog.R"),useBytes=TRUE)
  invisible(stage)
}
