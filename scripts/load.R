# Run from the repository root.
library(ggplot2)
library(patchwork)
library(colorspace)
library(farver)
library(scales)
for(f in c("palettes","colours","theme","simulate_data","plots"))
  source(file.path("app","lib",paste0(f,".R")))
