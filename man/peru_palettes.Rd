\name{peru_palettes}
\alias{peru_palettes}
\title{Browse Peruvian Color Palettes}
\usage{
peru_palettes(name = NULL, type = NULL, preview = interactive(),
  quiet = FALSE)
}
\arguments{
  \item{name}{A palette ID or unambiguous display name. If \code{NULL},
  list all available palettes. Matching is case-insensitive.}
  \item{type}{Optional category: \code{"categorical"}, \code{"sequential"},
  \code{"diverging"} or \code{"binary"}. Also disambiguates a repeated name.}
  \item{preview}{Logical; draw a palette swatch when a name is provided.
  Defaults to \code{interactive()}. See Details for device selection.}
  \item{quiet}{Logical; suppress the console listing and color codes.
  Set \code{preview = FALSE} as well for silent retrieval.}
}
\value{
  Invisibly, a data frame with palette IDs, display names, types and color
  counts if \code{name} is \code{NULL}; otherwise a character vector of
  the palette's original hexadecimal colors.
}
\description{
  Browse original palettes inspired by the landscapes, biodiversity and
  cultural heritage of Peru. Selecting a palette prints its description,
  HEX, RGB and HSL codes and optionally draws its swatch.
}
\details{
  The two Vinicunca palettes have distinct IDs:
  \code{"vinicunca-estratos"} and \code{"vinicunca-divergente"}.
  Gradients are previewed using Lab interpolation. The returned colors are
  the original gradient anchors, not the interpolated preview.

  Preview uses the active graphics device, including a file device opened
  by the caller. With no active device, an interactive session can open
  its default device if R recognizes it as interactive or it is RStudio's
  plot device. Otherwise, the swatch is skipped and the colors are still
  returned. To save a swatch in a script, open a device with an explicit
  filename, call \code{peru_palettes(..., preview = TRUE)}, and close the
  device with \code{grDevices::dev.off()}.

  Included palettes passed a numerical screening under normal vision and
  simulated protan, deutan and tritan deficiencies at severities of
  0.25, 0.5, 0.75 and 1. Discrete palettes are screened using minimum
  CIEDE2000 separation of 15 and white-background contrast of 3.
  Gradient screening considers lightness ordering, dynamic range,
  uniformity and separability. These are project heuristics, not
  accessibility certification; the final figure must also be assessed.
}
\seealso{\code{\link{scale_color_peru}}, \code{\link{theme_nature}}}
\examples{
peru_palettes()
peru_palettes(type = "binary")
peru_palettes("Mantos Paracas", preview = FALSE)
cols <- peru_palettes("vinicunca-divergente", preview = FALSE,
                      quiet = TRUE)
}
