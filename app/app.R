# Staged by scripts/export_app.R. Only Shiny is required in the browser.
library(shiny)
source("catalog.R",local=TRUE)
if(!exists("site_revision",inherits=FALSE)) site_revision <- "local"
if(!exists("asset_prefix",inherits=FALSE)) asset_prefix <- ""
palette_types <- unique(vapply(catalog,function(p)p$type,character(1)))
type_choices <- setNames(palette_types,unname(type_names[palette_types]))
copy_button <- function(id,label="Copy") tags$button(type="button",class="copy-button",
  "data-copy-target"=id,label)
ui <- fluidPage(lang="en",
  tags$head(tags$link(rel="stylesheet",href="style.css"),tags$script(src="copy.js")),
  tags$main(class="shell",
    tags$header(class="intro",
      tags$div(class="eyebrow","PERU COLORS / SCIENTIFIC PALETTES"),
      tags$h1("Colors of ",tags$span(class="accent-text","Peru")),
      tags$p("Scientific palettes inspired by Peruvian landscapes, biodiversity and culture."),
      tags$a(href="https://github.com/Luna-san-2911/Peru_Colors","R package on GitHub"),
      tags$p(class="muted",id="catalog_notice",
        paste(length(catalog),"palettes screened under simulated color vision deficiencies."))),
    tags$section(class="panel controls",
      tags$div(class="control-grid",
        selectInput("type","Palette category",choices=type_choices,selectize=FALSE),
        uiOutput("count_control"),uiOutput("palette_control"))),
    tags$section(class="panel gallery-panel",
      uiOutput("palette_header"),uiOutput("swatches"),
      tags$div(class="figure",uiOutput("gallery")),
      tags$p(class="muted","Simulated data. All panels were generated in ggplot2."),
      uiOutput("figure_link")),
    tags$section(class="panel",tags$h2("Use in ggplot2"),
      tags$p(class="muted","Install perucolors from GitHub, then add either scale to your plot with +. Use color for points and lines, fill for bars and heatmaps."),
      tags$div(class="code-header",tags$span("R"),copy_button("r_code","Copy R code")),
      verbatimTextOutput("r_code"),uiOutput("ordered_ui")),
    tags$section(class="panel",tags$h2("Color codes"),
      uiOutput("colour_table")),
    tags$footer("Peru Colors | Reproducible scientific color previews | Build ",
      tags$span(id="site_revision",site_revision)),
    tags$span(id="copy_status",class="sr-only",role="status","aria-live"="polite")))
server <- function(input,output,session) {
  eligible_type <- reactive({req(input$type);Filter(function(p)p$type==input$type,catalog)})
  output$count_control <- renderUI({
    p <- eligible_type()
    if(input$type!="categorical") return(NULL)
    n <- sort(unique(vapply(p,function(x)length(x$colours),integer(1))))
    choice <- isolate(input$count)
    if(is.null(choice)||!choice %in% as.character(n)) choice <- n[1]
    selectInput("count","Number of colors",choices=n,selected=choice,selectize=FALSE)
  })
  eligible <- reactive({
    p <- eligible_type()
    if(input$type=="categorical") {
      n <- sort(unique(vapply(p,function(x)length(x$colours),integer(1))))
      count <- input$count
      if(is.null(count)||!count %in% as.character(n)) count <- n[1]
      p <- Filter(function(x)length(x$colours)==as.integer(count),p)
    }
    p
  })
  output$palette_control <- renderUI({
    p <- eligible(); req(length(p)>0)
    ids <- vapply(p,function(x)x$id,character(1))
    names(ids) <- vapply(p,function(x)x$name,character(1))
    choice <- isolate(input$palette)
    if(is.null(choice)||!choice %in% ids) choice <- ids[1]
    selectInput("palette","Palette",choices=ids,selected=choice,selectize=FALSE)
  })
  selected <- reactive({
    p <- eligible(); req(length(p)>0)
    idx <- match(input$palette,vapply(p,function(x)x$id,character(1)))
    if(!length(idx)||is.na(idx)) idx <- 1L
    p[[idx]]
  })
  output$palette_header <- renderUI({
    p <- selected()
    tags$div(tags$h2(p$name),tags$p(class="muted",id="palette_description",p$inspiration),
      tags$p(class="status","Passed the project color vision screening; assess accessibility in the final figure."))
  })
  output$swatches <- renderUI({
    p <- selected()
    tags$img(class="palette-strip",src=paste0(asset_prefix,p$swatch_path),alt=paste(p$name,"color swatches"))
  })
  output$gallery <- renderUI({
    p <- selected()
    tags$img(src=paste0(asset_prefix,p$figure_path),alt=paste(p$name,"composite gallery of",p$type,"plots"),
      width="100%",loading="eager")
  })
  output$figure_link <- renderUI({
    p <- selected()
    tags$a(href=paste0(asset_prefix,p$figure_path),download=basename(p$figure_path),class="download-link","Download composite SVG")
  })
  output$r_code <- renderText(selected()$r_code)
  output$ordered_ui <- renderUI({
    code <- selected()$ordered_code
    if(is.null(code)) return(NULL)
    tags$div(tags$p("For up to four ordered factor levels (as in the grouped barplot):"),
      tags$div(class="code-header",tags$span("R"),copy_button("ordered_code","Copy ordered scale")),
      tags$pre(id="ordered_code",code))
  })
  output$colour_table <- renderUI({
    p <- selected(); d <- p$codes
    tags$div(class="code-table",
      lapply(names(d),function(fmt) {
        id <- paste0("codes_",tolower(fmt))
        tags$div(class="code-column",tags$div(class="code-header",tags$span(fmt),
          copy_button(id,paste("Copy",fmt))),tags$pre(id=id,paste(d[[fmt]],collapse="\n")))
      }))
  })
}
shinyApp(ui,server)
