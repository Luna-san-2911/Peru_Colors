# Website build only. Run from repository root; no website dependency is
# required when installing or using the R package.
library(ggplot2)
for(f in c("palette-data","palettes","scales","themes"))
  source(file.path("R",paste0(f,".R")),encoding="UTF-8")
source("scripts/pending-palettes.R",encoding="UTF-8")
type_names <- c(categorical="Categorical",sequential="Gradient - sequential",
  diverging="Gradient - diverging",binary="Binary")
for(f in c("colours","theme","simulate_data","plots"))
  source(file.path("app","lib",paste0(f,".R")),encoding="UTF-8")
