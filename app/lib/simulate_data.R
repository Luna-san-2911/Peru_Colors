# All examples are deterministic and independent of palette colours.
groups <- function(n) paste0("G",seq_len(n))
group_data <- function(n) {
  set.seed(2026+n); g <- groups(n)
  d <- do.call(rbind,lapply(seq_len(n),function(i) {
    a <- 2*pi*(i-1)/n
    data.frame(group=g[i],x=rnorm(95,1.1*cos(a),1.05),
      y=rnorm(95,1.1*sin(a),1.05),value=rnorm(95,10+1.1*i,2.4))
  }))
  d$group <- factor(d$group,levels=g); d <- d[sample(nrow(d)),]
  bars <- expand.grid(group=g,treatment=paste0("T",1:3))
  bars$group <- factor(bars$group,levels=g)
  bars$mean <- runif(nrow(bars),20,65); bars$se <- runif(nrow(bars),2,5)
  lines <- expand.grid(time=0:10,group=g)
  lines$group <- factor(lines$group,levels=g); i <- as.integer(lines$group)
  lines$value <- 40+18*sin((lines$time-5)*.48+i*2*pi/n)*
    pmin(1,abs(lines$time-5)/2)+5*sin(lines$time*.7)
  effects <- data.frame(group=factor(rep(g,each=2),levels=g),
    trait=paste0("Trait ",seq_len(2*n)),effect=runif(2*n,-2,2))
  list(points=d,bars=bars,lines=lines,effects=effects)
}
ancestry_data <- function(n) {
  set.seed(2050+n); m <- max(100,20*n)
  out <- do.call(rbind,lapply(seq_len(m),function(i) {
    a <- .25+5*exp(-((i/m-(seq_len(n)-.5)/n)*n)^2)
    v <- rgamma(n,a); data.frame(id=i,group=groups(n),fraction=v/sum(v))
  }))
  out$group <- factor(out$group,levels=groups(n)); out
}
circle_xy <- function(theta,r) data.frame(x=r*cos(theta),y=r*sin(theta))
circos_data <- function(n) {
  arc <- do.call(rbind,lapply(1:8,function(i) {
    a <- seq((i-1)*pi/4+.035,i*pi/4-.035,length.out=50)
    data.frame(circle_xy(a,1),chr=i)
  }))
  tracks <- do.call(rbind,lapply(seq_len(n),function(k)
    do.call(rbind,lapply(1:8,function(i) {
      a <- seq((i-1)*pi/4+.035,i*pi/4-.035,length.out=70)
      r <- .88-(k-1)*.48/max(1,n-1)+.024*sin(seq(0,14,length.out=70)+i+k)
      data.frame(circle_xy(a,r),id=paste(i,k),group=groups(n)[k])
    }))))
  links <- do.call(rbind,lapply(1:18,function(i) {
    a <- i*2.31; b <- a+1.8+i*.17; t <- seq(0,1,length.out=35)
    data.frame(x=.32*((1-t)^2*cos(a)+t^2*cos(b)),
      y=.32*((1-t)^2*sin(a)+t^2*sin(b)),id=i)
  }))
  labels <- data.frame(circle_xy((1:8-.5)*pi/4,1.12),label=1:8)
  tracks$group <- factor(tracks$group,levels=groups(n))
  list(arc=arc,tracks=tracks,links=links,labels=labels)
}
tree_data <- function(n) {
  # A small rooted radial tree with n clades and 12 terminal leaves per clade.
  rows <- list(); tips <- list(); k <- 0L
  for(i in seq_len(n)) {
    start <- (i-1)*2*pi/n; span <- 2*pi/n; root <- circle_xy(start+span*.5,.22)
    k <- k+1L; rows[[k]] <- data.frame(x=0,y=0,xend=root$x,yend=root$y,group=NA_character_)
    for(j in 1:3) {
      node <- circle_xy(start+span*(j-.5)/3,.47)
      k <- k+1L; rows[[k]] <- data.frame(x=root$x,y=root$y,xend=node$x,yend=node$y,group=groups(n)[i])
      for(l in 1:4) {
        tip <- circle_xy(start+span*((j-1)+(l-.5)/4)/3,.92)
        k <- k+1L; rows[[k]] <- data.frame(x=node$x,y=node$y,xend=tip$x,yend=tip$y,group=groups(n)[i])
        tips[[length(tips)+1L]] <- data.frame(tip,group=groups(n)[i])
      }
    }
  }
  list(edges=do.call(rbind,rows),tips=do.call(rbind,tips))
}
network_data <- function(n) {
  set.seed(2100+n); m <- 18
  nodes <- do.call(rbind,lapply(seq_len(n),function(i) {
    a <- 2*pi*(i-1)/n
    data.frame(x=cos(a)+rnorm(m,0,.23),y=sin(a)+rnorm(m,0,.23),
      group=groups(n)[i],size=c(3,runif(m-1,1,2)))
  }))
  edges <- do.call(rbind,lapply(seq_len(n),function(i) {
    ids <- (i-1)*m+seq_len(m)
    data.frame(a=c(rep(ids[1],m-1),sample(ids,24,TRUE),ids[1]),
      b=c(ids[-1],sample(ids,24,TRUE),((i%%n)*m)+1))
  }))
  edges <- edges[edges$a!=edges$b,]
  list(nodes=nodes,edges=data.frame(x=nodes$x[edges$a],y=nodes$y[edges$a],
    xend=nodes$x[edges$b],yend=nodes$y[edges$b]))
}
synteny_data <- function(n) {
  ord <- rbind(seq_len(n),c(2,1,seq_len(n)[-(1:2)]),seq_len(n))
  blocks <- do.call(rbind,lapply(1:3,function(g)
    data.frame(genome=g,group=groups(n),x=(match(seq_len(n),ord[g,])-1)*1.15,width=1)))
  links <- do.call(rbind,lapply(1:2,function(g) do.call(rbind,lapply(seq_len(n),function(i) {
    a <- blocks$x[blocks$genome==g & blocks$group==groups(n)[i]]
    b <- blocks$x[blocks$genome==g+1 & blocks$group==groups(n)[i]]
    t <- seq(0,1,length.out=30); s <- t*t*(3-2*t); x <- a+(b-a)*s
    data.frame(x=c(x,rev(x+.96)),y=c(g+.08+.84*t,rev(g+.08+.84*t)),
      group=groups(n)[i],id=paste(g,i))
  }))))
  list(blocks=blocks,links=links)
}
heat_data <- function(diverging=FALSE) {
  set.seed(2210+as.integer(diverging)); n <- if(diverging) 28 else 35
  z <- expand.grid(x=seq_len(if(diverging) 12 else n),y=seq_len(n))
  if(diverging) z$value <- (ifelse(z$x<=6,1,-1)*ifelse(z$y<=14,1,-1))*
    runif(nrow(z),.4,2)+rnorm(nrow(z),0,.35)
  else {
    same <- (z$x-1)%/%7==(z$y-1)%/%7
    z$value <- log1p(12*exp(-abs(z$x-z$y)/3)+4*same+.4*sin((z$x+z$y)*.8)^2)
  }
  z
}
ordered_data <- function() {
  set.seed(2202); x <- expand.grid(genotype=paste0("G",1:3),dose=factor(1:4))
  x$mean <- 15+as.integer(x$dose)*10+rnorm(nrow(x),0,4)
  x$se <- runif(nrow(x),2,4); x
}
regional_data <- function() {
  set.seed(2260); x <- sort(runif(600,24,25))
  ld <- pmin(1,pmax(0,exp(-abs(x-24.5)*8)*runif(length(x),.35,1)))
  y <- -log10(runif(length(x)))+8*ld^1.5
  data.frame(x=x,ld=ld,y=y)
}
enrichment_data <- function() {
  set.seed(2261); terms <- c("Transport","DNA repair","Signaling","Metabolism","Photosynthesis","Stress response")
  data.frame(term=factor(terms,levels=rev(terms)),ratio=runif(6,.06,.25),
    count=sample(8:40,6),score=runif(6,2,8))
}
coverage_data <- function(n=25000L) {
  set.seed(2262); x <- runif(n,0,50)
  depth <- .38*sin(x/5)+.16*cos(x*1.4)+rnorm(n,0,.36+.1*sin(x*.7)^2)
  data.frame(x=x,depth=depth)
}
density_counts <- function(d,bins=85L) {
  ix <- as.integer(cut(d$x,bins,include.lowest=TRUE))
  iy <- as.integer(cut(d$depth,bins,include.lowest=TRUE))
  key <- ix+(iy-1L)*bins
  mat <- matrix(tabulate(key,nbins=bins*bins),bins,bins)
  pad <- matrix(0,bins+2,bins+2); pad[2:(bins+1),2:(bins+1)] <- mat
  smooth <- matrix(0,bins,bins)
  for(a in 0:2) for(b in 0:2) smooth <- smooth+pad[(1:bins)+a,(1:bins)+b]
  d$density <- smooth[cbind(ix,iy)]; d
}
de_data <- function() {
  set.seed(2263); n <- 1800; mean <- exp(runif(n,0,9))
  fc <- rnorm(n,0,1)+sample(c(-2,0,2),n,TRUE,prob=c(.1,.8,.1))
  se <- .35+1/sqrt(mean); p <- pmax(1e-12,2*pnorm(-abs(fc/se)))
  data.frame(mean,fc,padj=p.adjust(p,"BH"))
}
cor_data <- function() {
  set.seed(2264); z <- matrix(rnorm(600),100,6)
  y <- cbind(z,z[,1:3]+matrix(rnorm(300,sd=.3),100,3),
    -z[,4:6]+matrix(rnorm(300,sd=.3),100,3))
  m <- cor(y); dimnames(m) <- list(paste0("T",1:12),paste0("T",1:12))
  d <- as.data.frame(as.table(m)); names(d) <- c("x","y","r"); d
}
pav_data <- function() {
  set.seed(2265); d <- expand.grid(gene=1:100,accession=factor(1:12))
  pr <- c(rep(1,25),rep(.92,25),rep(.55,30),rep(.12,20))
  d$present <- factor(ifelse(runif(nrow(d))<pr[d$gene],"Present","Absent"),
    levels=c("Absent","Present")); d
}
manhattan_data <- function() {
  set.seed(2266); d <- expand.grid(pos=1:480,chr=1:12)
  d$x <- d$pos+(d$chr-1)*500; d$y <- -log10(runif(nrow(d)))
  d$y <- d$y+ifelse(d$chr %in% c(3,8),7*exp(-((d$pos-250)/28)^2)*runif(nrow(d)),0)
  d$group <- factor(ifelse(d$chr%%2,"Odd","Even"),levels=c("Odd","Even")); d
}
