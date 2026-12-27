source("scripts/load.R")
dir.create("build",showWarnings=FALSE)
validate_catalog(peru_catalog)
validate_catalog(pending_palettes,require_screening=FALSE)
pals <- c(peru_catalog,pending_palettes)
pending_ids <- vapply(pending_palettes,function(p)p$id,character(1))
details <- do.call(rbind,lapply(pals,function(p) {
  a <- assess_palette(p); d <- a$details
  d$id <- p$id; d$type <- p$type
  d$status <- if(p$id %in% pending_ids) "pending" else "released"
  d$palette_pass <- a$pass
  d[,c("id","type","status","mode","severity","score","white","pass","palette_pass")]
}))
write.csv(details,"build/accessibility-details.csv",row.names=FALSE)
summary <- do.call(rbind,lapply(pals,function(p) {
  a <- assess_palette(p); d <- a$details
  data.frame(id=p$id,type=p$type,
    status=if(p$id %in% pending_ids) "pending" else "released",
    pass=a$pass,failed_cases=sum(!d$pass),min_screen_score=min(d$score),
    min_white_contrast=if(all(is.na(d$white))) NA_real_ else min(d$white,na.rm=TRUE))
}))
write.csv(summary,"build/accessibility-summary.csv",row.names=FALSE)
print(summary,row.names=FALSE)
stopifnot(all(summary$pass[summary$status=="released"]))

# Intermediate severities can be more limiting than the four catalog checks.
discrete <- Filter(function(p) p$type %in% c("categorical", "binary"), peru_catalog)
sweep_results <- do.call(rbind, lapply(discrete, function(p) {
  cases <- assess_palette(p, severities = seq_len(100) / 100)$details
  data.frame(id = p$id, cases)
}))
write.csv(sweep_results, "build/accessibility-discrete.csv", row.names = FALSE)
if (any(!sweep_results$pass)) {
  print(subset(sweep_results, !pass), row.names = FALSE)
  stop("Discrete palettes failed the full severity sweep.")
}
