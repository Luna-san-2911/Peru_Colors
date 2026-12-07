# Proposed artistic collection. Color sketches were selected by the project owner.
# Publication approval follows R CVD screening AND visual review of 25 plot
# templates. Proposals may only be served in explicitly labeled review mode, never as approved production palettes.
palette_candidate <- function(id,name,type,colours,inspiration,origin) {
  list(id=id,name=name,type=type,colours=colours,inspiration=inspiration,
       origin=origin,approved=FALSE)
}
proposed_palettes <- list(
  palette_candidate("mantos-paracas", "Mantos Paracas", "categorical",
    c("#792F38", "#B38529", "#286C78"),
    "Paracas embroidered ceremonial mantles, with burgundy cloth, gold and blue-green thread.",
    "Paracas, Ica, Peru"),
  palette_candidate("textil-de-chinchero", "Textil de Chinchero", "categorical",
    c("#A21B24", "#17476B", "#57886F", "#BB711A"),
    "Chinchero lliklla weaving: cochineal red, natural indigo, green and ochre.",
    "Chinchero, Cusco, Peru"),
  palette_candidate("vinicunca-estratos", "Vinicunca", "categorical",
    c("#9E4333", "#AF8747", "#4C7770", "#434073"),
    "Distinct iron-red, sandstone, mineral-sage and slate-violet sediment bands.",
    "Vinicunca, Cusco, Peru"),
  palette_candidate("retablo-ayacuchano", "Retablo Ayacuchano", "categorical",
    c("#A13B29", "#228488", "#4A326D", "#B08A28"),
    "Hand-painted Ayacucho retablos: red, turquoise, violet and golden pigments.",
    "Ayacucho, Peru"),
  palette_candidate("arte-chicha", "Arte Chicha", "categorical",
    c("#D42168", "#A78900", "#088B91", "#542992", "#2F3E32"),
    "Peruvian chicha poster lettering and silkscreen art, adapted for white scientific figures.",
    "Lima, Peru"),
  palette_candidate("polleras", "Polleras", "categorical",
    c("#C32C77", "#115EDF", "#376C2D", "#AC861C", "#302238"),
    "Bright embroidery and dark fabrics of traditional Peruvian polleras.",
    "Andean Peru (Cusco, Ayacucho, Junin)"),
  palette_candidate("shipibo-konibo", "Shipibo-Konibo", "categorical",
    c("#1C1C20", "#5F5F5F", "#F20C92", "#7C9407", "#2B8ED9"),
    "Contemporary colorful kene embroidery and mural work: near-black, gray and fluorescent accents. An original interpretation, not a reproduction of sacred patterns.",
    "Shipibo-Konibo communities of the Peruvian Amazon and Cantagallo, Lima"),
  palette_candidate("chinancocha", "Chinancocha", "sequential",
    c("#E5F7EF", "#ABDCCB", "#5DB8AF", "#248D91", "#145D6A", "#083446"),
    "Green-turquoise glacial water, mist and dark deep-water shadows.",
    "Llanganuco, Parque Nacional Huascaran, Ancash, Peru"),
  palette_candidate("orconcocha", "Orconcocha", "sequential",
    c("#EAF4F9", "#B5DDED", "#72B5D3", "#3883AF", "#255581", "#172C52"),
    "Pale glacial blue through deep alpine blue.",
    "Llanganuco, Parque Nacional Huascaran, Ancash, Peru"),
  palette_candidate("maiz-morado", "Maíz Morado", "sequential",
    c("#F6E9E5", "#DAB4BB", "#B87891", "#93445F", "#65263F", "#42182C", "#210D1D"),
    "Warm mauve, wine and near-black anthocyanin pigments of purple Peruvian corn.",
    "Peruvian Andean valleys"),
  palette_candidate("papa-morada", "Papa Morada", "sequential",
    c("#F2E9F6", "#D8C4E8", "#B394CF", "#8D65AF", "#69468D", "#46285F", "#241333"),
    "Cool lavender to dark violet, inspired by the purple flesh of native Andean potatoes.",
    "Peruvian Andes"),
  palette_candidate("vinicunca-divergente", "Vinicunca", "diverging",
    c("#953A32", "#CC7B5C", "#E7B99B", "#F5EBDD", "#A9C3BC", "#588A91", "#29546F"),
    "Iron-oxide red layers transition through pale mineral rock to cool blue-green sediment.",
    "Vinicunca, Cusco, Peru"),
  palette_candidate("amazonia", "Amazonía", "diverging",
    c("#7A5038", "#B47C58", "#DDC1A8", "#F3F2E9", "#C1DCC6", "#6EAA82", "#1F6145"),
    "Sediment-rich brown Amazon river water versus dense green forest vegetation, meeting at a light neutral center. Left=river, right=vegetation.",
    "Amazon basin, Peru"),
  palette_candidate("gallito-de-las-rocas", "Gallito de las Rocas", "binary",
    c("#DE4C14", "#171D27"),
    "Male Rupicola peruvianus: brilliant orange-red crest and dark wings.",
    "Eastern Andean cloud forests, Peru"),
  palette_candidate("helena", "Helena", "binary",
    c("#1E2326", "#1FA3B3"),
    "Matte charcoal-black and turquoise-blue iridescence of the Helena-inspired Morpho butterfly.",
    "Amazonian tropical forest, South America"),
  palette_candidate("cantuta", "Cantuta", "binary",
    c("#BE2D73", "#9C8508"),
    "Magenta petals and golden-yellow tones of the Andean cantuta flower.",
    "Andean Peru"),
  palette_candidate("playa-roja", "Playa Roja", "binary",
    c("#B44E37", "#226C83"),
    "Red granodiorite sand and cool blue Pacific water at Playa Roja.",
    "Reserva Nacional de Paracas, Ica, Peru")
)
# Only human-reviewed, numerically validated records enter this list.
curated_palettes <- list()

# Development fixtures only; never presented as curated Peruvian palettes.
fixture <- function(id,type,colours) list(id=id,name=paste("Demo",id),
  type=type,inspiration="Development fixture; not a curated palette.",
  colours=colours,origin="Development",approved=FALSE)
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
