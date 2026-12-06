# Generate or verify the public-facing, explicitly UNAPPROVED palette
# preview in README.md. The approved release remains a separate build.
source("scripts/load.R")
source("scripts/build.R")
args <- commandArgs(trailingOnly=TRUE)
check <- "--check" %in% args

palettes <- lapply(selected_catalog(FALSE,preview=TRUE),function(p) {
  p$swatch_path <- paste0("docs/swatches/",p$id,".svg")
  p$r_code <- scale_code(p)
  p$ordered_code <- NULL
  p$codes <- format_colours(p$colours)
  p
})
for(p in palettes) stopifnot(file.exists(p$swatch_path))
expected <- readme_content(palettes,preview=TRUE)
if(check) {
  if(!identical(readLines("README.md",warn=FALSE),expected))
    stop("README differs from source palettes. Run Rscript scripts/readme_preview.R and commit README.md.")
  cat("All 17 README swatches, ggplot2 scales and color codes match the palette source.\n")
} else {
  writeLines(expected,"README.md",useBytes=TRUE)
  cat("Updated the 17-palette review README.\n")
}
