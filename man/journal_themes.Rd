\name{theme_nature}
\alias{theme_nature}
\alias{theme_science}
\alias{theme_cell}
\alias{theme_pnas}
\title{Scientific Figure Themes for Four Journals}
\usage{
theme_nature(base_size = 7, base_family = "sans", line_width = 0.5,
  tick_length = 0.65)

theme_science(base_size = 7, base_family = "sans", line_width = 0.5,
  tick_length = 0.65)

theme_cell(base_size = 7, base_family = "sans", line_width = 0.75,
  tick_length = 0.65)

theme_pnas(base_size = 8, base_family = "sans", line_width = 0.5,
  tick_length = 0.75)
}
\arguments{
  \item{base_size}{Base text size in points at the final figure size.
    Changing it also changes the relative label and panel-tag sizes.}
  \item{base_family}{Font family. The portable \code{"sans"} default
    resolves according to the graphics device; specify \code{"Arial"}
    or \code{"Helvetica"} when installed, and verify the final font.}
  \item{line_width}{Axis and tick stroke width in points, converted to
    ggplot2's historical linewidth units.}
  \item{tick_length}{Tick length in millimeters.}
}
\description{
  Compact, black-on-white ggplot2 themes informed by the figure preparation
  specifications of Nature, Science, Cell and PNAS. Each theme is independent
  of the selected palette and can be modified with \code{ggplot2::theme()}.
}
\value{A ggplot2 theme object.}
\details{
  \describe{
    \item{Nature}{The default uses 7-point titles, 6-point tick and legend
      text, and bold 8-point panel tags. Supply lowercase panel letters.
      The research figure guide specifies 89 or 183 mm widths and a
      maximum height of 170 mm. Prefer editable vector artwork; review
      the current image-resolution and font-embedding requirements.}
    \item{Science}{Uses 7-point body text, bold 10-point tags, and removes
      the in-plot title (put it in the figure caption). Supply uppercase
      panel letters. Science recommends 57, 121 or 184 mm figure widths,
      lettering about 7 pt (at least 5 pt), Helvetica where possible,
      0.5-pt minimum graphical strokes and 6-pt minimum data symbols.
      Vector art is preferred; raster artwork needs at least 300 dpi.}
    \item{Cell}{A provisional preset using 7-point text, bold 8-point
      uppercase panel tags, and 0.75-pt axes/ticks. The reported Cell Press
      production guidance specifies Arial, 6--8 pt text, 0.5--1.5 pt strokes
      and uppercase panel letters. Reported column widths are 85, 114 and
      174 mm. The live publisher guide was inaccessible during verification
      on 2026-12-08; confirm these values with the target journal.}
    \item{PNAS}{Uses 8-point text, bold 10-point tags and a compact layout.
      PNAS specifies 6--12 pt final text and typical figure sizes of
      approximately 90 x 60, 110 x 110 or 180 x 220 mm. It recommends vector
      artwork and specifies raster resolution by image type: 300 dpi for
      photographs without text, 600--900 dpi for images with text and
      1000--1200 dpi for line art. Font family, tag styling, stroke width
      and tick length here are package defaults, not prescribed by PNAS.}
  }

  These themes control styling, not the science or the export device.
  They do not assign panel letters, enforce dimensions, set geometry sizes,
  truncate or extend axes, change data values, or embed fonts. For PNAS,
  check whether numerical axes need to include zero (except logarithmic
  axes) and set appropriate scales explicitly; do not truncate data to
  satisfy a visual preference. Use units in axis labels and provide
  error-bar definitions where appropriate.

  The presets are not official publisher products or compliance guarantees.
  Guidelines can vary between journals in a family and can change.
}
\references{
  Nature research figure guide:
  \url{https://research-figure-guide.nature.com/figures/preparing-figures-our-specifications/}
  and \url{https://research-figure-guide.nature.com/figures/building-and-exporting-figure-panels/}.

  Science initial and revised manuscript instructions:
  \url{https://www.science.org/content/page/instructions-preparing-initial-manuscript}
  and \url{https://www.science.org/content/page/instructions-preparing-revised-manuscript}.

  Cell Press figure guide (verify current guidance directly):
  \url{https://www.cell.com/information-for-authors/figure-guidelines}.
  The provisional specifications were cross-checked against the
  independent SciFig summary:
  \url{https://scifig.org/journal-figure-requirements/cell-press}.

  PNAS manuscript submission guidance:
  \url{https://www.pnas.org/author-center/submitting-your-manuscript}.
}
\examples{
library(ggplot2)
d <- data.frame(x = 1:5, y = c(1, 3, 2, 4, 5))
p <- ggplot(d, aes(x, y)) + geom_point() +
  labs(x = "Time (days)", y = "Response (units)")
p + theme_nature() + labs(tag = "a")
p + theme_science() + labs(tag = "A")
p + theme_cell()
p + theme_pnas()
}
