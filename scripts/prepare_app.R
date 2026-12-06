source("scripts/load.R")
source("scripts/build.R")
prepare_explorer("--demo" %in% commandArgs(trailingOnly=TRUE))
cat("Prepared build/explorer; run shiny::runApp('build/explorer').\n")
