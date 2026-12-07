source("scripts/load.R")
source("scripts/build.R")
demo <- "--demo" %in% commandArgs(trailingOnly=TRUE)
preview <- "--preview" %in% commandArgs(trailingOnly=TRUE)
stopifnot(!(demo && preview))
prepare_explorer(demo,preview)
# Export a single clean release to a commit-specific URL. This scopes the
# Shinylive service worker to that release and avoids stale app.json and
# runtime bundles from the previous deployment. Do not delete required
# Shinylive runtime files from an export.
sha <- Sys.getenv("GITHUB_SHA")
if(nzchar(sha)) stopifnot(grepl("^[0-9a-f]{40}$",sha))
revision <- if(nzchar(sha)) substr(sha,1,12) else "local"
cat("\nsite_revision <- ",deparse(revision),"\n",file="build/explorer/catalog.R",
  append=TRUE,sep="")
unlink("build/site",recursive=TRUE,force=TRUE)
release <- paste0("v-",revision)
dest <- file.path("build/site",release)
dir.create(dest,recursive=TRUE,showWarnings=FALSE)
shinylive::export("build/explorer",dest,template_params=list(title="Peru Colors"))
stopifnot(file.exists(file.path(dest,"index.html")),
  file.exists(file.path(dest,"app.json")),
  file.exists(file.path(dest,"shinylive-sw.js")))
# Keep the public root stable. The versioned app is also directly accessible
# if a visitor still has a stale root document in their browser.
writeLines(c("<!doctype html>",'<html lang="en"><head><meta charset="UTF-8">',
  '<meta name="viewport" content="width=device-width, initial-scale=1">',
  '<title>Peru Colors</title>',
  sprintf('<meta http-equiv="refresh" content="0; url=./%s/">',release),
  sprintf('<link rel="canonical" href="./%s/">',release),
  '</head><body>',
  sprintf('<a href="./%s/">Open the current Peru Colors gallery</a>',release),
  '</body></html>'),"build/site/index.html",useBytes=TRUE)
writeLines(release,"build/site/revision.txt")
cat("Fresh Shinylive release:",release,"\n")
