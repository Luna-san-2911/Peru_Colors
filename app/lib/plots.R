# All plots are ggplot2; patchwork only assembles panels.
manual <- function(colours,levels=NULL) {
  if(!is.null(levels)) colours <- setNames(colours,levels)
  scale_colour_manual(values=colours,aesthetics=c("colour","fill"),na.value="#666666")
}
gradient <- function(colours,diverging=FALSE,limits=NULL) {
  scale_colour_gradientn(colours=colours,aesthetics=c("colour","fill"),limits=limits,space="Lab",
    rescaler=if(diverging) scales::rescale_mid else scales::rescale)
}
pbase <- function(data=NULL,mapping=aes(),title=NULL,x=NULL,y=NULL) {
  ggplot(data,mapping)+labs(title=title,x=x,y=y)+nature_theme()
}
stat_plots <- function(colours) {
  n <- length(colours); g <- groups(n); d <- group_data(n)
  pca <- pbase(d$points,aes(x,y,colour=group),"PCA",
    sprintf("PC1 (%.1f%%)",d$pca_variance[1]),sprintf("PC2 (%.1f%%)",d$pca_variance[2]))+
    geom_point(size=.7,alpha=.9)+manual(colours,g)+
    guides(colour=guide_legend(override.aes=list(size=1.8,alpha=1)))+
    theme(legend.position="bottom",legend.title=element_blank())
  pd <- position_dodge(width=.85)
  bar <- pbase(d$bars,aes(treatment,mean,fill=group),"Factorial experiment","Treatment","Response")+
    geom_col(position=pd,width=.8)+
    geom_errorbar(aes(ymin=mean-se,ymax=mean+se,group=group),position=pd,width=.15,linewidth=lw(.5))+
    manual(colours,g)
  dens <- pbase(d$points,aes(value,colour=group,fill=group),"Trait distribution","Trait value","Density")+
    geom_density(alpha=.13,linewidth=lw(.75))+manual(colours,g)
  line <- pbase(d$lines,aes(time,value,colour=group),"Crossing trajectories","Time (days)","Response")+
    geom_line(linewidth=lw(.8))+geom_point(size=.8)+manual(colours,g)
  box <- pbase(d$points,aes(group,value,fill=group,colour=group),"Trait comparison","Group","Trait value")+
    geom_boxplot(alpha=.28,colour="black",linewidth=lw(.5),outlier.shape=NA)+
    geom_jitter(position=position_jitter(width=.17,height=0,seed=2026),size=.48,alpha=.85)+manual(colours,g)
  lol <- pbase(d$effects,aes(effect,reorder(trait,effect),colour=group),"Allelic effects","Effect size",NULL)+
    geom_vline(xintercept=0,colour="#777777",linetype=2,linewidth=lw(.5))+
    geom_segment(aes(x=0,xend=effect,yend=reorder(trait,effect)),linewidth=lw(.8))+
    geom_point(size=1.4)+manual(colours,g)
  list(pca=pca,bar=bar,density=dens,line=line,box=box,lollipop=lol)
}
categorical_plots <- function(colours) {
  n <- length(colours); g <- groups(n); s <- stat_plots(colours)
  a <- ancestry_data(n)
  admixture <- pbase(a,aes(id,fraction,fill=group),"Population structure","Accessions","Ancestry")+
    geom_col(width=1)+manual(colours,g)+scale_y_continuous(expand=c(0,0),breaks=c(0,.5,1))
  ci <- circos_data(n)
  circ <- ggplot()+
    geom_path(data=ci$links,aes(x,y,group=id),linewidth=lw(.3),colour="#AAAAAA")+
    geom_path(data=ci$arc,aes(x,y,group=chr),colour="#555555",linewidth=lw(1))+
    geom_path(data=ci$tracks,aes(x,y,group=id,colour=group),linewidth=lw(.65))+
    geom_text(data=ci$labels,aes(x,y,label=label),size=5/ggplot2::.pt)+
    manual(colours,g)+coord_equal()+labs(title="Circos")+diagram_theme()
  tr <- tree_data(n)
  tree <- ggplot()+
    geom_segment(data=tr$edges,aes(x,y,xend=xend,yend=yend,colour=group),linewidth=lw(.6))+
    geom_point(data=tr$tips,aes(x,y,colour=group),size=.6)+manual(colours,g)+
    coord_equal()+labs(title="Phylogenetic clades")+diagram_theme()
  ne <- network_data(n)
  network <- ggplot()+
    geom_segment(data=ne$edges,aes(x,y,xend=xend,yend=yend),colour="#909090",alpha=.5,linewidth=lw(.25))+
    geom_point(data=ne$nodes,aes(x,y,fill=group,size=size),shape=21,colour="white",stroke=.1)+
    manual(colours,g)+scale_size_identity()+coord_equal()+labs(title="Community network")+diagram_theme()
  sy <- synteny_data(n)
  synteny <- ggplot()+
    geom_polygon(data=sy$links,aes(x,y,group=id,fill=group),alpha=.28)+
    geom_rect(data=sy$blocks,aes(xmin=x,xmax=x+width,ymin=genome-.08,ymax=genome+.08,fill=group))+
    manual(colours,g)+scale_y_reverse(breaks=1:3,labels=paste("Genome",1:3))+
    labs(title="Chromosomal synteny",x=NULL,y=NULL)+nature_theme()+
    theme(axis.line=element_blank(),axis.ticks=element_blank(),axis.text.x=element_blank())
  c(s,list(circos=circ,tree=tree,network=network,ancestry=admixture,synteny=synteny))
}
sequential_plots <- function(colours,n_coverage=25000L,rasterize=identity) {
  hi <- pbase(heat_data(),aes(x,y,fill=value),"Hi-C contact map","Bin","Bin")+
    geom_tile()+gradient(colours)+coord_equal()+theme(legend.position="right")+
    labs(fill="log(1 + contacts)")
  pd <- position_dodge(width=.85)
  bar <- pbase(ordered_data(),aes(genotype,mean,fill=dose),"Ordered factorial design","Genotype","Response")+
    geom_col(width=.8,position=pd,colour="#333333",linewidth=lw(.25))+
    geom_errorbar(aes(ymin=mean-se,ymax=mean+se,group=dose),width=.14,position=pd,linewidth=lw(.5))+
    scale_fill_manual(values=gradient_sample(colours,4,c(.18,1)))+
    labs(fill="Dose")+theme(legend.position="bottom")
  regional <- regional_data()
  genes <- data.frame(start=c(24.06,24.32,24.62,24.85),end=c(24.23,24.45,24.76,24.97),
    name=paste0("Gene ",LETTERS[1:4]))
  exons <- do.call(rbind,lapply(seq_len(nrow(genes)),function(i) {
    pos <- seq(genes$start[i],genes$end[i]-.015,length.out=3)
    data.frame(xmin=pos,xmax=pos+.015,ymin=-.8,ymax=-.48)
  }))
  reg <- pbase(regional,aes(x,y,fill=ld),"Regional GWAS","Position (Mb)","-log10(P)")+
    geom_point(shape=21,size=.85,colour="#555555",stroke=.08)+gradient(colours,limits=c(0,1))+
    geom_hline(yintercept=5,linetype=2,linewidth=lw(.4),colour="#777777")+
    geom_point(data=regional[regional$lead,],shape=23,size=1.9,colour="black",stroke=.35)+
    geom_segment(data=genes,aes(x=start,xend=end,y=-.64,yend=-.64),inherit.aes=FALSE,
      colour="#333333",linewidth=lw(.65))+
    geom_rect(data=exons,aes(xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax),
      inherit.aes=FALSE,fill="#333333")+
    geom_text(data=genes,aes(x=(start+end)/2,y=-1.15,label=name),
      inherit.aes=FALSE,colour="black",size=5/ggplot2::.pt)+
    scale_y_continuous(breaks=function(z) pretty(c(0,max(z)),n=4)[pretty(c(0,max(z)),n=4)>=0])+
    labs(fill=expression(LD~(r^2)))+theme(legend.position="right")
  go <- pbase(enrichment_data(),aes(ratio,term,fill=score,size=count),"GO enrichment","Gene ratio",NULL)+
    geom_point(shape=21,colour="#333333",stroke=.15)+gradient(colours)+
    scale_size(range=c(1.5,3.4))+labs(fill="-log10(q)",size="Genes")+
    theme(legend.position="right")
  cov <- density_counts(coverage_data(n_coverage))
  dens <- pbase(cov,aes(x,depth),"Local density of coverage observations","Position (Mb)","Relative log2 depth")+
    rasterize(geom_point(data=cov[cov$density>4,],aes(colour=density),size=.25))+
    rasterize(geom_point(data=cov[cov$density<=4,],colour="black",size=.25))+
    gradient(colours)+labs(colour="Local count")+theme(legend.position="right")
  list(hic=hi,ordered=bar,regional=reg,go=go,density=dens)
}
diverging_plots <- function(colours,n_coverage=25000L,rasterize=identity) {
  de <- de_data()
  hm <- pbase(heat_data(TRUE),aes(x,y,fill=value),"Expression heatmap","Sample","Gene")+
    geom_tile()+gradient(colours,TRUE)+labs(fill="Z-score")+theme(legend.position="right")
  volcano <- pbase(de,aes(fc,-log10(padj)),"Volcano plot","log2 fold change","-log10(q)")+
    geom_point(data=de[de$padj>=.05 | abs(de$fc)<1,],colour="#AAAAAA",size=.32)+
    geom_point(data=de[de$padj<.05 & abs(de$fc)>=1,],aes(colour=fc),size=.4)+
    gradient(colours,TRUE)+geom_vline(xintercept=c(-1,1),linetype=2,linewidth=lw(.35))+
    geom_hline(yintercept=-log10(.05),linetype=2,linewidth=lw(.35))
  ma <- pbase(de,aes(mean,fc,colour=fc),"MA plot","Mean expression","log2 fold change")+
    geom_point(size=.38)+scale_x_log10()+gradient(colours,TRUE)+
    geom_hline(yintercept=0,linewidth=lw(.4),linetype=2)
  corr <- pbase(cor_data(),aes(x,y,fill=r),"Trait correlation",NULL,NULL)+
    geom_tile()+gradient(colours,TRUE,limits=c(-1,1))+coord_equal()+labs(fill="r")+
    theme(legend.position="right",axis.ticks=element_blank())
  cv <- coverage_data(n_coverage)
  # Entire black point layer, then smaller gradient-colored points. No envelope.
  cov <- pbase(cv,aes(x,depth),"Relative chromosome coverage","Position (Mb)","log2(observed / expected)")+
    rasterize(geom_point(colour="black",shape=16,size=.65))+
    rasterize(geom_point(aes(colour=depth),shape=16,size=.49))+
    gradient(colours,TRUE)+labs(colour="Relative depth")+theme(legend.position="right")
  list(expression=hm,volcano=volcano,ma=ma,correlation=corr,coverage=cov)
}
binary_plots <- function(colours,rasterize=identity) {
  s <- stat_plots(colours)
  pav <- pbase(pav_data(),aes(gene,accession,fill=present),"Gene presence-absence","Gene family","Accession")+
    geom_tile()+manual(colours,c("Absent","Present"))+theme(legend.position="right")+labs(fill=NULL)
  man <- pbase(manhattan_data(),aes(x,y,colour=group),"GWAS Manhattan plot","Chromosome","-log10(P)")+
    rasterize(geom_point(size=.35))+manual(colours,c("Odd","Even"))+
    scale_x_continuous(breaks=(0:11)*500+240,labels=1:12)+
    geom_hline(yintercept=6,linetype=2,linewidth=lw(.5),colour="#333333")
  list(pca=s$pca,density=s$density,box=s$box,pav=pav,manhattan=man)
}
gallery_dimensions <- function(type) c(width=183,height=if(type=="categorical")170 else 125)
make_plots <- function(type,colours,n_coverage=25000L,rasterize=identity) {
  switch(type,categorical=categorical_plots(colours),
    sequential=sequential_plots(colours,n_coverage,rasterize),
    diverging=diverging_plots(colours,n_coverage,rasterize),
    binary=binary_plots(colours,rasterize),stop("Unknown palette type"))
}
make_gallery <- function(type,colours,n_coverage=25000L,rasterize=identity) {
  p <- make_plots(type,colours,n_coverage,rasterize)
  if(type=="categorical") {
    design <- "ABC\nDEF\nGHI\nJJJ\nKKK"; heights <- c(1,1,1.05,.57,.72)
  } else if(type=="binary") {
    design <- "ABC\nDDD\nEEE"; heights <- c(1,.85,.9)
  } else {
    design <- "AB\nCD\nEE"; heights <- c(1,1,.8)
  }
  patchwork::wrap_plots(p,design=design,heights=heights)+
    patchwork::plot_annotation(tag_levels="a",theme=theme(plot.background=element_rect(fill="white",colour=NA)))
}
