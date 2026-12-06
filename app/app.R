library(shiny)
library(ggplot2)
library(patchwork)
library(colorspace)
library(farver)
library(scales)
for(f in c("palettes","colours","theme","simulate_data","plots"))
  source(file.path("lib",paste0(f,".R")),local=TRUE)
validate_catalog(curated_palettes)
demo <- !length(curated_palettes)
catalog <- if(demo) demo_palettes else curated_palettes
palette_types <- unique(vapply(catalog,function(p)p$type,character(1)))
type_choices <- setNames(palette_types,unname(type_names[palette_types]))
swatch <- function(c,gradient=FALSE) {
  if(gradient) tags$div(class="gradient-strip",
    style=paste0("background:linear-gradient(90deg,",paste(c,collapse=","),");"),
    role="img","aria-label"="Gradient palette")
  else tags$div(class="swatch-strip",lapply(c,function(x)
    tags$div(class="swatch",style=paste0("background:",x),title=x,"aria-label"=x)))
}
copy_button <- function(id,label="Copy") tags$button(type="button",class="copy-button",
  "data-copy-target"=id,label)
ui <- fluidPage(
  tags$head(tags$link(rel="stylesheet",href="style.css"),tags$script(src="copy.js")),
  tags$main(class="shell",
    tags$header(class="intro",
      tags$div(class="eyebrow","PERU COLORS / SCIENTIFIC PALETTES"),
      tags$h1("Colors of ",tags$span(class="accent-text","Peru")),
      tags$p("A curated collection of scientific color palettes inspired by Peruvian landscapes and culture."),
      tags$a(href="https://github.com/Luna-san-2911/Peru_Colors","GitHub repository"),
      if(demo) tags$p(class="notice","Development preview. These test palettes are not part of the curated collection.")),
    tags$section(class="panel controls",
      tags$div(class="control-grid",
        selectInput("type","Palette category",choices=type_choices,selectize=FALSE),
        uiOutput("count_control"),uiOutput("palette_control")),
      radioButtons("vision","View",choices=c("Normal"="normal","Colorblind preview"="cvd"),
        selected="normal",inline=TRUE)),
    tags$section(class="panel gallery-panel",uiOutput("palette_header"),
      uiOutput("swatches"),textOutput("vision_note"),
      tags$div(class="figure",plotOutput("gallery",height="auto",width="100%")),
      tags$p(class="muted","Simulated data. All panels are generated in ggplot2.")),
    tags$section(class="panel",tags$h2("Use in ggplot2"),
      tags$p(class="muted","Add this scale to your plot with +. The code always uses the original colors."),
      tags$div(class="code-header",tags$span("R"),copy_button("r_code","Copy R code")),
      verbatimTextOutput("r_code"),uiOutput("ordered_ui")),
    tags$section(class="panel",tags$h2("Color codes"),
      tags$div(class="code-header",tags$span("HEX / RGB / HSL"),copy_button("colour_codes","Copy codes")),
      verbatimTextOutput("colour_codes")),
    tags$footer("Peru Colors | Reproducible scientific color previews")))
server <- function(input,output,session) {
  eligible_type <- reactive({req(input$type);Filter(function(p)p$type==input$type,catalog)})
  output$count_control <- renderUI({
    p <- eligible_type()
    if(input$type!="categorical") return(NULL)
    n <- sort(unique(vapply(p,function(x)length(x$colours),integer(1))))
    selected <- isolate(input$count)
    if(is.null(selected)||!selected %in% as.character(n)) selected <- n[1]
    selectInput("count","Number of colors",choices=n,selected=selected,selectize=FALSE)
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
    selected <- isolate(input$palette)
    if(is.null(selected)||!selected %in% ids) selected <- ids[1]
    selectInput("palette","Palette",choices=ids,selected=selected,selectize=FALSE)
  })
  selected <- reactive({
    p <- eligible(); req(length(p)>0)
    ids <- vapply(p,function(x)x$id,character(1))
    idx <- match(input$palette,ids)
    if(!length(idx)||is.na(idx)) idx <- 1L
    p[[idx]]
  })
  vision_mode <- reactive({
    if(is.null(input$vision)||input$vision=="normal") "normal" else worst_mode(selected())
  })
  output$palette_header <- renderUI({
    p <- selected()
    tags$div(tags$h2(p$name),tags$p(class="muted",p$inspiration),
      if(!demo) tags$p(class="status","Reviewed palette; passed project accessibility screening."))
  })
  output$swatches <- renderUI({
    p <- selected(); is_grad <- p$type %in% c("sequential","diverging")
    if(vision_mode()=="normal") return(swatch(p$colours,is_grad))
    tags$div(class="cvd-swatches",lapply(c("protan","deutan","tritan"),function(m)
      tags$div(class="cvd-row",tags$span(switch(m,protan="Protanopia",deutan="Deuteranopia",tritan="Tritanopia")),
        swatch(preview_colours(p,m),is_grad))))
  })
  output$vision_note <- renderText({
    if(vision_mode()=="normal") "Normal vision" else paste0("Composite shows the least-separated full-severity simulation: ",
      switch(vision_mode(),protan="protanopia",deutan="deuteranopia",tritan="tritanopia"),
      ". Simulations do not guarantee accessibility.")
  })
  output$gallery <- renderPlot({
    p <- selected(); print(make_gallery(p$type,preview_colours(p,vision_mode())))
  },width=1050,height=function() round(1050*gallery_dimensions(selected()$type)["height"]/183),
    res=146,bg="white")
  output$r_code <- renderText(scale_code(selected()))
  output$ordered_ui <- renderUI({
    code <- ordered_code(selected())
    if(is.null(code)) return(NULL)
    tags$div(tags$p("For four ordered factor levels (as in the factorial barplot):"),
      tags$div(class="code-header",tags$span("R"),copy_button("ordered_code","Copy ordered scale")),
      tags$pre(id="ordered_code",code))
  })
  output$colour_codes <- renderText({
    d <- format_colours(selected()$colours)
    paste(c("HEX | RGB | HSL",apply(d,1,paste,collapse=" | ")),collapse="\n")
  })
}
shinyApp(ui,server)
