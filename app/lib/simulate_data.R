# All examples are deterministic and independent of palette colours.
groups <- function(n) paste0("G",seq_len(n))
group_data <- function(n) {
  set.seed(2026+n); g <- groups(n)
  # Simulate shared segregating markers and weak population differentiation.
  # Compute actual PCA scores; deliberately retain overlap between populations.
  markers <- 240L
  ancestral <- runif(markers,.15,.85)
  geno <- do.call(rbind,lapply(seq_len(n),function(i) {
    p <- plogis(qlogis(ancestral)+rnorm(markers,0,.30))
    matrix(rbinom(95L*markers,2,rep(p,each=95L)),nrow=95L)
  }))
  geno <- geno[,apply(geno,2,sd)>0,drop=FALSE]
  pc <- prcomp(geno,center=TRUE,scale.=TRUE,rank.=2)
  variance <- 100*pc$sdev[1:2]^2/ncol(geno)
  d <- data.frame(group=factor(rep(g,each=95L),levels=g),
    x=pc$x[,1],y=pc$x[,2],value=rnorm(95L*n,rep(10+1.1*seq_len(n),each=95L),2.4))
  d <- d[sample(nrow(d)),]
  bars <- expand.grid(group=g,treatment=paste0("T",1:3))
  bars$group <- factor(bars$group,levels=g)
  bars$mean <- runif(nrow(bars),20,65); bars$se <- runif(nrow(bars),2,5)
  lines <- expand.grid(time=0:10,group=g)
  lines$group <- factor(lines$group,levels=g); i <- as.integer(lines$group)
  lines$value <- 40+18*sin((lines$time-5)*.48+i*2*pi/n)*
    pmin(1,abs(lines$time-5)/2)+5*sin(lines$time*.7)
  effects <- data.frame(group=factor(rep(g,each=2),levels=g),
    trait=paste0("Trait ",seq_len(2*n)),effect=runif(2*n,-2,2))
  list(points=d,bars=bars,lines=lines,effects=effects,pca_variance=variance)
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
  lengths <- c(58,49,42,41,35,31,28,24)
  ends <- 2*pi*c(0,cumsum(lengths)/sum(lengths))
  arc <- do.call(rbind,lapply(seq_along(lengths),function(i) {
    a <- seq(ends[i]+.035,ends[i+1]-.035,length.out=50)
    data.frame(circle_xy(a,1),chr=i)
  }))
  tracks <- do.call(rbind,lapply(seq_len(n),function(k)
    do.call(rbind,lapply(1:8,function(i) {
      a <- seq(ends[i]+.035,ends[i+1]-.035,length.out=70)
      t <- seq(0,1,length.out=70)
      r <- .88-(k-1)*.48/max(1,n-1)+.016*sin(14*t+i+k)+
        .011*cos(33*t+3*i+k)+.014*exp(-((t-.25-.06*(k%%3))/.09)^2)
      data.frame(circle_xy(a,r),id=paste(i,k),group=groups(n)[k])
    }))))
  links <- do.call(rbind,lapply(1:18,function(i) {
    a <- i*2.31; b <- a+1.8+i*.17; t <- seq(0,1,length.out=35)
    data.frame(x=.32*((1-t)^2*cos(a)+t^2*cos(b)),
      y=.32*((1-t)^2*sin(a)+t^2*sin(b)),id=i)
  }))
  labels <- data.frame(circle_xy((head(ends,-1)+tail(ends,-1))/2,1.12),label=1:8)
  tracks$group <- factor(tracks$group,levels=groups(n))
  list(arc=arc,tracks=tracks,links=links,labels=labels)
}
tree_data <- function(n) {
  # Simulated binary clades with positive, variable branch lengths.
  set.seed(2090+n)
  rows <- list(); tips <- list()
  add_edge <- function(parent,node,group) {
    rows[[length(rows)+1L]] <<- data.frame(x=parent$x,y=parent$y,
      xend=node$x,yend=node$y,group=group)
  }
  for(i in seq_len(n)) {
    angles <- (i-1)*2*pi/n + ((1:12)-.5)*2*pi/(12*n)
    group <- groups(n)[i]
    root_r <- runif(1,.16,.23)
    root <- circle_xy(mean(angles),root_r)
    add_edge(data.frame(x=0,y=0),root,NA_character_)
    branch <- function(indices,parent,radius) {
      if(length(indices)==1L) {
        tip <- circle_xy(angles[indices],radius+runif(1,.13,.24))
        add_edge(parent,tip,group)
        tips[[length(tips)+1L]] <<- data.frame(tip,group=group)
        return(invisible(NULL))
      }
      next_r <- radius+runif(1,.10,.18)
      node <- circle_xy(mean(angles[indices]),next_r)
      add_edge(parent,node,group)
      cut <- floor(length(indices)/2)
      branch(indices[seq_len(cut)],node,next_r)
      branch(indices[seq.int(cut+1,length(indices))],node,next_r)
      invisible(NULL)
    }
    branch(1:6,root,root_r); branch(7:12,root,root_r)
  }
  edges <- do.call(rbind,rows); tips <- do.call(rbind,tips)
  s <- max(sqrt(tips$x^2+tips$y^2))
  edges[,1:4] <- edges[,1:4]/s; tips[,1:2] <- tips[,1:2]/s
  list(edges=edges,tips=tips)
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
    t <- seq(0,1,length.out=30); s <- t*t*(3-2*t)
    # Swapped homologous blocks plus a reverse-oriented block.
    inv <- i==n && g==2
    left <- a+(b-a+if(inv) .96 else 0)*s
    right <- a+.96+(b-a-if(inv) .96 else 0)*s
    data.frame(x=c(left,rev(right)),y=c(g+.08+.84*t,rev(g+.08+.84*t)),
      group=groups(n)[i],id=paste(g,i))
  }))))
  list(blocks=blocks,links=links)
}
heat_data <- function(diverging=FALSE) {
  set.seed(2210+as.integer(diverging)); n <- if(diverging) 28 else 35
  z <- expand.grid(x=seq_len(if(diverging) 12 else n),y=seq_len(n))
  if(diverging) {
    # Log-expression matrix followed by actual row-wise standardization.
    log_expression <- matrix(rnorm(n*12,sd=.55),nrow=n)
    log_expression <- log_expression+runif(n,4,9)
    log_expression[,7:12] <- log_expression[,7:12]+
      ifelse(1:n<=14,1,-1)*runif(n,.7,2.5)
    standardized <- t(scale(t(log_expression)))
    z$value <- standardized[cbind(z$y,z$x)]
  } else {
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
  set.seed(2260)
  x <- sort(c(runif(599,24,25),24.5)); m <- length(x); n <- 400L
  # Copy the lead haplotype with distance-dependent probability; otherwise
  # sample a background allele. LD is measured on simulated dosages.
  lead <- matrix(rbinom(n*2L,1,.35),nrow=n)
  genotypes <- vapply(x,function(pos) {
    retain <- exp(-abs(pos-24.5)*9)
    copy <- matrix(runif(n*2L)<retain,nrow=n)
    background <- matrix(rbinom(n*2L,1,runif(1,.15,.5)),nrow=n)
    rowSums(ifelse(copy,lead,background))
  },numeric(n))
  phenotype <- .65*rowSums(lead)+rnorm(n,sd=1.1)
  r <- as.numeric(cor(genotypes,phenotype))
  statistic <- abs(r)*sqrt((n-2)/pmax(1-r^2,1e-12))
  p <- pmax(1e-300,2*pt(statistic,df=n-2,lower.tail=FALSE))
  best <- which.min(p)
  ld <- pmin(1,pmax(0,as.numeric(cor(genotypes,genotypes[,best]))^2))
  data.frame(x=x,ld=ld,y=-log10(p),lead=seq_len(m)==best)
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
