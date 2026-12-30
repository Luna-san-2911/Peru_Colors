library(perucolors)

local({
  work <- tempfile("palette-preview-")
  dir.create(work)
  previous_wd <- setwd(work)
  previous_options <- options(device = grDevices::pdf)
  on.exit({
    options(previous_options)
    setwd(previous_wd)
    unlink(work, recursive = TRUE)
  })

  swatch <- function(preview = TRUE) {
    peru_palettes("chinancocha", preview = preview, quiet = TRUE)
  }
  expected <- swatch(preview = FALSE)
  stopifnot(grDevices::dev.cur() == 1L,
            identical(swatch(), expected),
            grDevices::dev.cur() == 1L,
            length(list.files()) == 0L)

  grDevices::pdf("explicit.pdf")
  device <- grDevices::dev.cur()
  tryCatch({
    margins <- graphics::par("mar")
    graphics::par(usr = c(-1, 1, -1, 1))
    stopifnot(identical(swatch(), expected),
              identical(grDevices::dev.cur(), device),
              identical(graphics::par("mar"), margins),
              identical(graphics::par("usr"), c(0, 1, 0, 1)))
  }, finally = grDevices::dev.off(device))
  stopifnot(file.info("explicit.pdf")$size > 0,
            identical(list.files(), "explicit.pdf"))
})
