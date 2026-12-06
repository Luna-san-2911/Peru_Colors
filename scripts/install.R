# Use a dated CRAN snapshot to make new installs repeatable.
# PERU_CRAN can override the mirror for local installation.
mirror <- Sys.getenv("PERU_CRAN",unset="")
if(!nzchar(mirror)) {
  rspm <- Sys.getenv("RSPM",unset="")
  mirror <- if(nzchar(rspm)&&grepl("/latest/?$",rspm))
    sub("/latest/?$","/2026-12-06",rspm) else
    "https://packagemanager.posit.co/cran/2026-12-06"
}
options(repos=c(CRAN=mirror))
packages <- c("shiny","ggplot2","patchwork","colorspace","farver","scales",
              "svglite","ggrastr","ragg","shinylive","RColorBrewer","viridisLite","httpuv")
missing <- setdiff(packages,rownames(installed.packages()))
if(length(missing)) install.packages(missing)
stopifnot(all(packages %in% rownames(installed.packages())))
dir.create("build",showWarnings=FALSE)
write.csv(as.data.frame(installed.packages()[,c("Package","Version")]),
  "build/installed-versions.csv",row.names=FALSE)
