# Approved collection; intentionally empty until curation.
# Records: id, name, type, inspiration, colours, origin, source,
# source_url ("" for firsthand sources), attribution ("" if not required),
# approved = TRUE only after numeric screening and human review.
curated_palettes <- list()

# Development fixtures only; never presented as curated Peruvian palettes.
fixture <- function(id,type,colours) list(id=id,name=paste("Demo",id),
  type=type,inspiration="Development fixture; not a curated palette.",
  colours=colours,origin="Development",source="Software test fixture",
  source_url="",attribution="",approved=FALSE)
demo_palettes <- list(
  fixture("3","categorical",c("#0072B2","#D55E00","#009E73")),
  fixture("4","categorical",c("#BB2056","#D27C00","#263B9A","#009D93")),
  fixture("5","categorical",c("#0072B2","#D55E00","#009E73","#CC79A7","#333333")),
  fixture("sequential","sequential",c("#E9F3F3","#99CBCC","#427F96","#143C58")),
  fixture("diverging","diverging",c("#235A85","#A6C5D8","#F4F2EE","#E4B3A6","#9D362E")),
  fixture("binary","binary",c("#AD493B","#28667E"))
)
type_names <- c(categorical="Categorical",sequential="Gradient - sequential",
  diverging="Gradient - diverging",binary="Binary")
