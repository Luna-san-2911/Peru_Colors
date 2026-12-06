gradient_sample <- function(colours,n=101L,interval=c(0,1)) {
  # Exactly the same CIELAB interpolation as the ggplot2 scale.
  toupper(scales::pal_gradient_n(colours,space="Lab")(
    seq(interval[1],interval[2],length.out=n)))
}
simulate_vision <- function(colours,mode="normal",severity=1) {
  switch(mode,normal=colours,
    protan=colorspace::protan(colours,severity=severity),
    deutan=colorspace::deutan(colours,severity=severity),
    tritan=colorspace::tritan(colours,severity=severity),
    stop("Unknown vision mode"))
}
delta_matrix <- function(colours) {
  x <- farver::decode_colour(colours,to="rgb")
  farver::compare_colour(x,x,from_space="rgb",method="cie2000")
}
min_delta <- function(colours) {
  d <- delta_matrix(colours); min(d[upper.tri(d)])
}
contrast_white <- function(colours) {
  rgb <- t(grDevices::col2rgb(colours))/255
  lin <- ifelse(rgb<=.04045,rgb/12.92,((rgb+.055)/1.055)^2.4)
  1.05/(as.vector(lin %*% c(.2126,.7152,.0722))+.05)
}
check_structure <- function(p) {
  stopifnot(is.list(p),is.character(p$id),length(p$id)==1,
    grepl("^[a-z0-9][a-z0-9_-]*$",p$id),length(p$name)==1,
    length(p$type)==1,p$type %in% names(type_names),
    is.character(p$colours),all(grepl("^#[[:xdigit:]]{6}$",p$colours)),
    !anyDuplicated(toupper(p$colours)))
  n <- length(p$colours)
  stopifnot(if(p$type=="binary") n==2 else if(p$type=="categorical") n>=3
    else if(p$type=="diverging") n>=3 && n%%2==1 else n>=2)
  invisible(p)
}
# Conservative project screening heuristics, not a universal certification.
# Human review is also required before setting approved=TRUE.
assess_palette <- function(p,severities=c(.25,.5,.75,1)) {
  check_structure(p)
  discrete <- p$type %in% c("categorical","binary")
  cases <- rbind(data.frame(mode="normal",severity=0),
    expand.grid(mode=c("protan","deutan","tritan"),severity=severities,
      stringsAsFactors=FALSE))
  rows <- lapply(seq_len(nrow(cases)),function(i) {
    mode <- as.character(cases$mode[i]); severity <- cases$severity[i]
    if(discrete) {
      x <- simulate_vision(p$colours,mode,severity)
      sep <- min_delta(x); wc <- min(contrast_white(x))
      return(data.frame(mode,severity,score=sep,white=wc,pass=sep>=15 && wc>=3))
    }
    x <- simulate_vision(gradient_sample(p$colours,101),mode,severity)
    l <- farver::decode_colour(x,to="lab")[,1]
    coarse <- x[seq(1,101,by=10)]
    d <- delta_matrix(coarse); steps <- d[cbind(1:10,2:11)]
    uniform <- max(steps)/max(min(steps),.01)
    if(p$type=="sequential") {
      monotone <- all(diff(l)*sign(l[101]-l[1])>=-.35)
      span <- abs(l[101]-l[1])
      bars <- simulate_vision(gradient_sample(p$colours,4,c(.18,1)),mode,severity)
      bar_sep <- min_delta(bars)
      pass <- monotone && span>=40 && uniform<=3 && bar_sep>=15
      score <- min(min(steps),bar_sep)
    } else {
      left <- l[51]-l[1]; right <- l[51]-l[101]
      monotone <- all(diff(l[1:51])>=-.35) && all(diff(l[51:101])<=.35)
      opposite <- d[cbind(1:4,11:8)]
      pass <- monotone && min(left,right)>=35 && abs(left-right)<=20 &&
        uniform<=3 && min(opposite)>=8 && d[1,11]>=15
      score <- min(min(steps),min(opposite))
    }
    data.frame(mode,severity,score=score,white=NA_real_,pass=pass)
  })
  result <- do.call(rbind,rows)
  list(pass=all(result$pass),details=result)
}
validate_catalog <- function(palettes,require_approval=TRUE) {
  if(!length(palettes)) return(invisible(TRUE))
  ids <- vapply(palettes,function(p)p$id,character(1))
  stopifnot(!anyDuplicated(ids))
  for(p in palettes) {
    check_structure(p)
    for(field in c("origin","source","source_url","attribution")) {
      value <- p[[field]]
      if(!is.character(value)||length(value)!=1L||is.na(value))
        stop("Missing palette provenance field ",field,": ",p$id)
    }
    if(!nzchar(p$origin)||!nzchar(p$source))
      stop("Palette origin and source description are required: ",p$id)
    if(nzchar(p$source_url)&&!grepl("^https?://",p$source_url))
      stop("Source URL must be HTTP(S): ",p$id)
    if(require_approval && (!isTRUE(p$approved)||!assess_palette(p)$pass))
      stop("Palette not approved or did not pass screening: ",p$id)
  }
  invisible(TRUE)
}
scale_code <- function(p) {
  check_structure(p)
  x <- paste(sprintf('"%s"',p$colours),collapse=", ")
  if(p$type %in% c("categorical","binary"))
    sprintf('scale_colour_manual(\n  values = c(%s),\n  aesthetics = c("colour", "fill")\n)',x)
  else sprintf('scale_colour_gradientn(\n  colours = c(%s),%s\n  aesthetics = c("colour", "fill")\n)',
    x,if(p$type=="diverging") "\n  rescaler = scales::rescale_mid," else "")
}
ordered_code <- function(p) {
  if(p$type!="sequential") return(NULL)
  sprintf('scale_fill_manual(\n  values = c(%s)\n)',paste(sprintf('"%s"',
    gradient_sample(p$colours,4,c(.18,1))),collapse=", "))
}
format_colours <- function(x) {
  rgb <- t(grDevices::col2rgb(x))
  hsl <- farver::decode_colour(x,to="hsl")
  data.frame(HEX=toupper(x),RGB=sprintf("rgb(%d, %d, %d)",rgb[,1],rgb[,2],rgb[,3]),
    HSL=sprintf("hsl(%.0f, %.1f%%, %.1f%%)",hsl[,1],hsl[,2],hsl[,3]),check.names=FALSE)
}
