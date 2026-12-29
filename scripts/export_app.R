source("scripts/load.R")
source("scripts/build.R")
stopifnot(length(commandArgs(trailingOnly=TRUE))==0L)
prepare_explorer(include_figures=FALSE)
# Export a single clean release to a commit-specific URL. This scopes the
# Shinylive service worker to that release and avoids stale app.json and
# runtime bundles from the previous deployment. Serve the 88 pre-rendered SVGs
# as static HTTP files under dest/figures/ (referenced via "../figures/..."
# from the app_<id>/ iframe so shinylive-sw.js bypasses app.json).
sha <- Sys.getenv("GITHUB_SHA")
if(nzchar(sha)) stopifnot(grepl("^[0-9a-f]{40}$",sha))
revision <- if(nzchar(sha)) substr(sha,1,12) else "local"
cat("\nsite_revision <- ",deparse(revision),"\n",
  "asset_prefix <- \"../\"\n",file="build/explorer/catalog.R",
  append=TRUE,sep="")
unlink("build/site",recursive=TRUE,force=TRUE)
release <- paste0("v-",revision)
dest <- file.path("build/site",release)
dir.create(dest,recursive=TRUE,showWarnings=FALSE)
shinylive::export("build/explorer",dest,template_params=list(title="Peru Colors"))
stopifnot(file.exists(file.path(dest,"index.html")),
  file.exists(file.path(dest,"app.json")),
  file.exists(file.path(dest,"shinylive-sw.js")))
dir.create(file.path(dest,"figures"),recursive=TRUE,showWarnings=FALSE)
for(d in c("categorical","sequential","diverging","binary")) {
  src <- file.path(gallery_root,d)
  stopifnot(dir.exists(src),file.copy(src,file.path(dest,"figures"),recursive=TRUE,overwrite=TRUE))
}
stopifnot(file.info(file.path(dest,"app.json"))$size < 500000L)
# The Spanish landing page and the explorer share a versioned catalog.
assets <- list.files("scripts/site", full.names=TRUE)
stopifnot(all(file.copy(assets[basename(assets) != "index.html"], dest, overwrite=TRUE)))
photos <- jsonlite::read_json("scripts/site/credits.json")
stopifnot(all(names(photos) %in% vapply(peru_catalog, function(p) p$id, "")),
          all(file.exists(file.path(dest, paste0(names(photos), ".webp")))))
data <- list(palettes=unname(read_manifest()$palettes), photos=photos)
html <- readLines("scripts/site/index.html", encoding="UTF-8")
html <- sub("RELEASE_PATH", release, html, fixed=TRUE)
writeLines(enc2utf8(html), "build/site/index.html", useBytes=TRUE)
writeLines(paste0("const catalog = ", jsonlite::toJSON(data, auto_unbox=TRUE), ";"),
           file.path(dest,"catalog.js"),useBytes=TRUE)
writeLines(release,"build/site/revision.txt")
cat("Fresh Shinylive release:",release,"\n")
