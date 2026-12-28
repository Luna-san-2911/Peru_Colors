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
# Keep the public root stable. Use location.replace for JS browsers (with a
# noscript meta-refresh fallback) to avoid Back-button bounce or double navigation.
writeLines(c("<!doctype html>",'<html lang="en"><head><meta charset="UTF-8">',
  '<meta name="viewport" content="width=device-width, initial-scale=1">',
  '<title>Peru Colors</title>',
  sprintf('<noscript><meta http-equiv="refresh" content="0; url=./%s/"></noscript>',release),
  sprintf('<link rel="canonical" href="./%s/">',release),
  sprintf('<script>location.replace("./%s/");</script>',release),
  '</head><body>',
  sprintf('<a href="./%s/">Open the current Peru Colors gallery</a>',release),
  '</body></html>'),"build/site/index.html",useBytes=TRUE)
writeLines(release,"build/site/revision.txt")
cat("Fresh Shinylive release:",release,"\n")
