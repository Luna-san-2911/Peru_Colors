# Network access is intentionally restricted to development/CI, never the
# installed package or R CMD check examples and tests.
options(timeout=120)
package <- tolower(read.dcf("DESCRIPTION")[1,"Package"])
cran <- "https://cran.r-project.org"
current <- utils::available.packages(contriburl=paste0(cran,"/src/contrib"),
  filters=list(),type="source")
stopifnot(nrow(current)>10000L)
archive <- readLines(paste0(cran,"/src/contrib/Archive/"),warn=FALSE)
stopifnot(length(archive)>10000L)
# Extract directory links rather than relying on the listing's visual layout.
archive_links <- unlist(regmatches(archive,gregexpr('href="[^"]+/"',archive)))
archive_names <- sub('/"$','',sub('^href="','',archive_links))
stopifnot(length(archive_names)>10000L)
if(package %in% tolower(c(rownames(current),archive_names)))
  stop("Name already used by a current or archived CRAN package: ",package)
# Query the current Bioconductor release's standard package repositories.
bioc_base <- "https://bioconductor.org/packages/release"
for(component in c("bioc","data/annotation","data/experiment","workflows","books")) {
  url <- paste0(bioc_base,"/",component,"/src/contrib")
  index <- utils::available.packages(contriburl=url,filters=list(),type="source")
  if(nrow(index)==0L) stop("Could not verify Bioconductor index: ",url)
  if(package %in% tolower(rownames(index)))
    stop("Name already used by a current Bioconductor package: ",package)
}
cat("Package name not found in active/archived CRAN or current Bioconductor indices.\n")
