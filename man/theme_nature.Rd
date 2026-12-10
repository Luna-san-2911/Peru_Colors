\name{theme_nature}
\alias{theme_nature}
\title{Format a ggplot2 Figure for Nature}
\usage{
theme_nature(base_size = 7, base_family = "Arial", line_width = 0.5,
  tick_length = 0.65)
}
\arguments{
  \item{base_size}{Base text size in points at the final figure size.
    Changing it also changes the relative label and panel-tag sizes.
    The default is recommended for Nature figures.}
  \item{base_family}{Font family, default \code{"Arial"}. The selected
    font must be supported by the graphics device. Use an installed Arial
    font for final artwork; \code{"sans"} can be used for a portable
    preview on devices without Arial support. The package does not
    install or register fonts.}
  \item{line_width}{Axis and tick stroke width in points, converted to
    ggplot2's historical linewidth units. Defaults to 0.5 pt.}
  \item{tick_length}{Tick length in millimeters. Defaults to 0.65 mm.}
}
\description{
  Apply a compact scientific figure theme informed by Nature's research
  figure preparation specifications. The theme is independent of the
  selected color palette and can be modified with \code{ggplot2::theme()}.
}
\value{A ggplot2 theme object.}
\details{
  Defaults are Arial typography, 7-point titles, 6-point tick and legend
  labels, and bold 8-point panel tags. Supply lowercase panel letters
  with \code{ggplot2::labs(tag = "a")}. Axis lines and tick marks are
  black, background gridlines are omitted, and margins are compact.
  Axis stroke width and tick length are package defaults rather than
  prescribed Nature values.

  Nature's main-figure guide specifies 89 or 183 mm widths, a maximum
  height of 170 mm, editable text between 5 and 7 pt (except the 8-pt
  panel letters), and axis labels with units in parentheses where
  applicable. Prefer editable PDF or EPS vector artwork with embedded
  fonts; use at least 450 dpi for raster images in the final export.

  Arial is requested in the theme. Actual font resolution depends on the
  graphics device and the fonts installed on the system. A supported Cairo
  device (check \code{capabilities("cairo")}) is one option for exporting
  PDF using installed system fonts. The standard PDF device does not
  recognize arbitrary installed font families. Use the \code{"sans"}
  fallback for a portable preview if needed, or use a graphics device
  that supports Arial. Inspect the final embedded fonts; the package
  does not guarantee that a device will not substitute a font.

  Themes control plot styling, not data values, axis ranges, geometry
  sizes, panel composition, export dimensions or font embedding.
  The preset is not an official publisher product or compliance
  guarantee. Requirements may vary among Nature journals.
}
\references{
  Nature research figure guide:
  \url{https://research-figure-guide.nature.com/figures/preparing-figures-our-specifications/}
  and \url{https://research-figure-guide.nature.com/figures/building-and-exporting-figure-panels/}.
}
\seealso{\code{\link{scale_color_peru}}, \code{\link{peru_palettes}}}
\examples{
library(ggplot2)
d <- data.frame(x = 1:5, y = c(1, 3, 2, 4, 5))
p <- ggplot(d, aes(x, y)) + geom_point() +
  labs(x = "Time (days)", y = "Response (units)", tag = "a")
# Default Arial for an Arial-capable graphics device:
nature <- p + theme_nature()
# Portable preview for the default example/check graphics device:
p + theme_nature(base_family = "sans")
}
