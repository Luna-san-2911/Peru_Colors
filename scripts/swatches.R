# Deterministic source-only SVG strips for the package README.
source("R/palette-data.R",encoding="UTF-8")
swatch_lines <- function(p) {
  x <- c('<svg xmlns="http://www.w3.org/2000/svg" width="600" height="42" viewBox="0 0 600 42">',
    paste0('  <title>',p$name,'</title>'))
  if(p$type %in% c("sequential","diverging")) {
    x <- c(x,'  <defs>','    <linearGradient id="g" x1="0" y1="0" x2="1" y2="0">',
      sprintf('      <stop offset="%.4f%%" stop-color="%s"/>',
        seq(0,100,length.out=length(p$colours)),p$colours),
      '    </linearGradient>','  </defs>',
      '  <rect x="0" y="0" width="600" height="42" fill="url(#g)"/>')
  } else {
    n <- length(p$colours)
    x <- c(x,sprintf('  <rect x="%d" y="0" width="%d" height="42" fill="%s"/>',
      as.integer((seq_len(n)-1L)*600L/n),diff(as.integer((0:n)*600L/n)),p$colours))
  }
  c(x,"</svg>")
}
check <- "--check" %in% commandArgs(trailingOnly=TRUE)
dir.create("man/figures",recursive=TRUE,showWarnings=FALSE)
for(p in peru_catalog) {
  file <- file.path("man/figures",paste0(p$id,".svg"))
  if(check) stopifnot(file.exists(file),
    identical(readLines(file,warn=FALSE),swatch_lines(p)))
  else writeLines(swatch_lines(p),file,useBytes=TRUE)
}
cat(if(check) "Swatches verified.\n" else "Swatches written.\n")
