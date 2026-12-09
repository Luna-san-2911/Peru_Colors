\name{scale_color_peru}
\alias{scale_color_peru}
\alias{scale_fill_peru}
\title{Use a Peruvian Palette in ggplot2}
\usage{
scale_color_peru(name, type = NULL, discrete = NULL, reverse = FALSE,
  midpoint = 0, na.value = "#808080", ...)

scale_fill_peru(name, type = NULL, discrete = NULL, reverse = FALSE,
  midpoint = 0, na.value = "#808080", ...)
}
\arguments{
  \item{name}{Palette ID or unambiguous display name.}
  \item{type}{Optional palette category to disambiguate display names.}
  \item{discrete}{Logical, or \code{NULL} for automatic selection:
    categorical and binary palettes are discrete, sequential and diverging
    palettes continuous. Sequential palettes also support ordered discrete
    scales of up to four levels.}
  \item{reverse}{Logical; reverse the palette order.}
  \item{midpoint}{Finite numeric center for a diverging gradient. This is
    interpreted in the scale's transformed coordinate space. Ignored for
    non-diverging palettes.}
  \item{na.value}{Color used for missing values.}
  \item{...}{Other arguments passed to \code{ggplot2::discrete_scale()} or
    \code{ggplot2::scale_colour_gradientn()}, such as limits, breaks and
    labels. Do not supply arguments already managed by these functions
    (aesthetics, palette, colours, rescaler or space).}
}
\value{A ggplot2 scale object for the color or fill aesthetic.}
\description{
  Apply one of the original Peruvian palettes to a ggplot2 visualization.
  Color scales affect lines, points and outlines; fill scales affect bars,
  areas, polygons and tiles.
}
\details{
  Categorical and binary palettes use their original colors without
  recycling or generating additional colors. Asking for more groups than
  the palette contains raises an error during scale training. Specify
  consistent discrete limits when a group must retain the same color
  across multiple figures.

  Sequential and diverging gradients are interpolated in Lab color space.
  A diverging gradient places its central color at \code{midpoint},
  including when the data range is asymmetric. Categorical and binary
  palettes cannot be treated as continuous gradients, and diverging
  palettes are not available as discrete scales. Ordered discrete
  sequential scales sample the darker 82 percent of the original
  gradient, using at most four levels.
}
\seealso{\code{\link{peru_palettes}}, \code{\link{theme_nature}}}
\examples{
library(ggplot2)
d <- data.frame(x = 1:6, y = c(1, 3, 2, 4, 5, 4),
                group = rep(c("A", "B", "C"), each = 2))
ggplot(d, aes(x, y, color = group)) +
  geom_point() +
  scale_color_peru("mantos-paracas") +
  theme_nature(base_family = "sans")

z <- expand.grid(x = 1:3, y = 1:3)
z$value <- seq(-2, 2, length.out = 9)
ggplot(z, aes(x, y, fill = value)) +
  geom_tile() +
  scale_fill_peru("vinicunca-divergente", midpoint = 0)
}
