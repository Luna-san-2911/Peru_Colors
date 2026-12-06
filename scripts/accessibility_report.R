source("scripts/load.R")
dir.create("build",showWarnings=FALSE)
# viridisLite returns opaque #RRGGBBAA values. Strip only an opaque alpha
# channel from reference data; preserve the strict catalog RGB-HEX schema.
viridis_reference <- toupper(viridisLite::viridis(7,end=0.95))
stopifnot(all(grepl("^#[0-9A-F]{6}(FF)?$",viridis_reference)))
viridis_reference <- substr(viridis_reference,1,7)
benchmarks <- list(
  fixture("okabe-ito","categorical",c("#000000","#E69F00","#56B4E9","#009E73","#F0E442","#0072B2","#D55E00","#CC79A7")),
  fixture("tol-bright","categorical",c("#4477AA","#EE6677","#228833","#CCBB44","#66CCEE","#AA3377","#BBBBBB")),
  fixture("brewer-dark2","categorical",RColorBrewer::brewer.pal(8,"Dark2")),
  fixture("viridis","sequential",viridis_reference),
  fixture("brewer-rdbu","diverging",RColorBrewer::brewer.pal(11,"RdBu")))
# Reference palettes are comparisons, not additions to the collection.
# Report all failures without silently weakening the project thresholds.
validate_catalog(proposed_palettes,require_approval=FALSE)
pals <- c(demo_palettes,benchmarks,curated_palettes,proposed_palettes)
proposal_ids <- vapply(proposed_palettes,function(p)p$id,character(1))
results <- do.call(rbind,lapply(pals,function(p) {
  a <- assess_palette(p); d <- a$details
  d$id <- p$id; d$type <- p$type; d$palette_pass <- a$pass
  d$stage <- if(p$id %in% proposal_ids) "proposed" else "reference_or_published"
  d[,c("id","type","stage","mode","severity","score","white","pass","palette_pass")]
}))
write.csv(results,"build/accessibility-details.csv",row.names=FALSE)
summary <- do.call(rbind,lapply(pals,function(p) {
  a <- assess_palette(p); d <- a$details
  # Report composited fills separately, because alpha depends on geometry.
  blended <- if(p$type %in% c("categorical","binary")) {
    min(vapply(c("normal","protan","deutan","tritan"),function(mode) {
      cols <- t(grDevices::col2rgb(p$colours))
      mixed <- grDevices::rgb((.28*cols+255*.72)/255)
      min_delta(simulate_vision(mixed,mode))
    },numeric(1)))
  } else NA_real_
  data.frame(id=p$id,type=p$type,
    stage=if(p$id %in% proposal_ids) "proposed" else "reference_or_published",
    pass=a$pass,
    failed_cases=sum(!d$pass),min_screen_score=min(d$score),
    min_white_contrast=if(all(is.na(d$white))) NA_real_ else min(d$white,na.rm=TRUE),
    alpha28_min_delta=blended)
}))
write.csv(summary,"build/accessibility-summary.csv",row.names=FALSE)
print(summary,row.names=FALSE)
capture.output(sessionInfo(),file="build/session-info.txt")
validate_catalog(curated_palettes)
