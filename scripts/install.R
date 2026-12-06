if(any(getOption("repos")=="@CRAN@"))
  options(repos=c(CRAN="https://cloud.r-project.org"))
packages <- c("shiny","ggplot2","patchwork","colorspace","farver","scales",
              "svglite","ggrastr","shinylive")
missing <- setdiff(packages,rownames(installed.packages()))
if(length(missing)) install.packages(missing)
stopifnot(all(packages %in% rownames(installed.packages())))
