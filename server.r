# server.R
# Silviculture Research application server

function(input, output, session) {
  
  # ===========================================================================
  # Theme pages
  # ===========================================================================
  
  get_desc <- function(theme) {
    
    x <- Short_desc %>%
      filter(trimws(tolower(ITEM)) == trimws(tolower(theme))) %>%
      pull(SHORT_DESC)
    
    x <- x[!is.na(x) & trimws(x) != ""]
    
    if (!length(x)) {
      return("No description available.")
    }
    
    paste(x, collapse = "\n\n")
  }
  
  get_projects <- function(theme) {
    
    EP_list %>%
      filter(trimws(tolower(THEME)) == trimws(tolower(theme)))
  }
  
  description_ui <- function(text) {
    
    paragraphs <- unlist(strsplit(text, "\\n\\s*\\n"))
    
    tagList(
      lapply(
        paragraphs,
        function(x) {
          tags$p(x, class = "theme-description")
        }
      )
    )
  }
  
  project_table_ui <- function(data) {
    
    if (!nrow(data)) {
      return(
        div(
          class = "no-projects",
          icon("circle-info"),
          span("No experimental projects are currently listed for this theme.")
        )
      )
    }
    
    table_data <- data %>%
      select(-any_of("THEME"))
    
    column_labels <- c(
      EP_NUMS = "Experimental project #",
      TITLE = "Title",
      NUM_INST = "# Inst.",
      YR_ESTAB = "Year established",
      COAST_INTER = "Area"
    )
    
    old_names <- names(table_data)
    
    new_names <- unname(column_labels[old_names])
    
    missing_labels <- is.na(new_names)
    
    new_names[missing_labels] <- tools::toTitleCase(
      gsub(
        "\\.",
        " ",
        gsub("_", " ", old_names[missing_labels])
      )
    )
    
    names(table_data) <- make.unique(new_names)
    
    DT::datatable(
      table_data,
      rownames = FALSE,
      class = "compact stripe hover",
      options = list(
        pageLength = 10,
        lengthChange = FALSE,
        searching = FALSE,
        info = TRUE,
        autoWidth = FALSE,
        scrollX = TRUE,
        dom = "t",
        columnDefs = list(
          list(
            className = "dt-left",
            targets = "_all"
          )
        )
      ),
      selection = "none",
      escape = TRUE
    )
  }
  
  theme_map <- c(
    subitem1 = "Planting density",
    subitem2 = "Pre-commercial thinning",
    subitem3 = "Fertilization",
    subitem4 = "Pruning",
    subitem5 = "Commercial thinning",
    subitem6 = "Broadleaves and mixedwood management",
    subitem7 = "Silvicultural systems"
  )
  
  render_theme_page <- function(tab_id) {
    
    output[[paste0("theme_page_", tab_id)]] <- renderUI({
      
      theme <- unname(theme_map[[tab_id]])
      
      description <- get_desc(theme)
      
      project_data <- get_projects(theme)
      
      div(
        class = "theme-page",
        
        div(
          class = "theme-header",
          h1(theme, class = "theme-title"),
          div(
            class = "updated-line",
            icon("star"),
            span("Silviculture Research")
          )
        ),
        
        div(
          class = "theme-banner",
          tags$img(
            src = "silviculture_banner.jpg",
            class = "silviculture-banner",
            alt = "Silviculture research"
          )
        ),
        
        div(
          class = "description-card",
          description_ui(description)
        ),
        
        div(
          class = "project-card",
          
          div(
            class = "project-card-header",
            h2("Experimental projects"),
            
            span(
              paste0(
                nrow(project_data),
                " project",
                ifelse(nrow(project_data) == 1, "", "s")
              ),
              class = "project-count"
            )
          ),
          
          div(
            class = "project-table",
            project_table_ui(project_data)
          )
        )
      )
    })
  }
  
  invisible(
    lapply(names(theme_map), render_theme_page)
  )
  
  # ===========================================================================
  # Site Search filters
  # ===========================================================================
  
  filtered_sites <- reactive({
    
    dat <- EP_sites
    
    region <- input$site_region_filter
    bec_zone <- input$site_bec_filter
    keywords <- input$site_keyword_filter
    
    is_active_single <- function(x) {
      
      !is.null(x) &&
        length(x) == 1L &&
        !is.na(x) &&
        nzchar(trimws(x)) &&
        trimws(x) != "All"
    }
    
    if (is_active_single(region)) {
      dat <- dat %>%
        filter(REGION == trimws(region))
    }
    
    if (is_active_single(bec_zone)) {
      dat <- dat %>%
        filter(BEC_ZONE == trimws(bec_zone))
    }
    
    selected_keywords <- unique(
      tolower(trimws(keywords))
    )
    
    selected_keywords <- selected_keywords[
      !is.na(selected_keywords) &
        nzchar(selected_keywords) &
        selected_keywords != "all"
    ]
    
    if (length(selected_keywords)) {
      
      has_any_keyword <- vapply(
        dat$KEYWORDS,
        function(value) {
          
          if (is.na(value) || !nzchar(trimws(value))) {
            return(FALSE)
          }
          
          site_keywords <- unlist(
            strsplit(
              as.character(value),
              ";",
              fixed = TRUE
            )
          )
          
          site_keywords <- tolower(
            trimws(site_keywords)
          )
          
          site_keywords <- site_keywords[
            nzchar(site_keywords)
          ]
          
          any(site_keywords %in% selected_keywords)
        },
        logical(1)
      )
      
      dat <- dat[has_any_keyword, , drop = FALSE]
    }
    
    dat
  })
  
  # ===========================================================================
  # Shared selected site state
  # ===========================================================================
  # 지도 클릭, 팝업 링크 클릭, 이후 Overview 상세/타임라인 렌더링은
  # 모두 이 reactiveVal 하나를 사용합니다.
  selected_ep_key <- reactiveVal(NULL)
  
  # ===========================================================================
  # Leaflet map
  # ===========================================================================
  
  output$site_map <- renderLeaflet({
    
    leaflet(
      options = leafletOptions(
        zoomControl = TRUE,
        minZoom = 5,
        maxZoom = 14
      )
    ) |>
      addTiles() |>
      setView(
        lng = -124.5,
        lat = 54.5,
        zoom = 5
      )
  })
  
  update_site_map <- function(dat) {
    
    proxy <- leafletProxy(
      "site_map",
      data = dat
    ) |>
      clearMarkers() |>
      clearControls()
    
    if (nrow(dat) > 0) {
      
      proxy |>
        addCircleMarkers(
          lng = ~LONG,
          lat = ~LAT,
          
          # 매우 중요:
          # 클릭한 marker id가 input$site_map_marker_click$id로 전달됨
          layerId = ~EP_KEY,
          
          radius = 7,
          color = "#0d2a24",
          fillColor = "#79a867",
          fillOpacity = 0.95,
          weight = 2,
          
          popup = ~paste0(
            "<div class='site-popup'>",
            
            "<div class='site-popup-id'>",
            htmltools::htmlEscape(EP_KEY),
            "</div>",
            
            "<strong>",
            htmltools::htmlEscape(SITE_NAME),
            "</strong>",
            
            "<div class='site-popup-title'>",
            htmltools::htmlEscape(PROJ_TITLE),
            "</div>",
            
            ifelse(
              !is.na(THUMBNAIL) & THUMBNAIL != "",
              
              paste0(
                "<img class='site-popup-thumbnail' src='thumbnails/",
                utils::URLencode(
                  basename(THUMBNAIL),
                  reserved = TRUE
                ),
                "' alt='Experimental project site photo' />"
              ),
              
              ""
            ),
            
            "<hr/>",
            
            "<b>BEC zone:</b> ",
            htmltools::htmlEscape(BEC_ZONE),
            "<br/>",
            
            "<b>Region:</b> ",
            htmltools::htmlEscape(REGION),
            "<br/>",
            
            "<b>Keywords:</b> ",
            htmltools::htmlEscape(KEYWORDS),
            
            "<div class='site-detail-link-wrap'>",
            
            "<a href='#' class='site-detail-link' data-ep-key='",
            htmltools::htmlEscape(EP_KEY),
            "'>",
            
            "View project details ",
            "<span aria-hidden='true'>&rarr;</span>",
            
            "</a>",
            "</div>",
            
            "</div>"
          ),
          
          label = ~SITE_NAME,
          
          labelOptions = labelOptions(
            direction = "top",
            textsize = "12px"
          )
        )
      
      if (nrow(dat) > 1) {
        
        proxy |>
          fitBounds(
            lng1 = min(dat$LONG, na.rm = TRUE) - 0.5,
            lat1 = min(dat$LAT, na.rm = TRUE) - 0.5,
            lng2 = max(dat$LONG, na.rm = TRUE) + 0.5,
            lat2 = max(dat$LAT, na.rm = TRUE) + 0.5
          )
        
      } else {
        
        proxy |>
          setView(
            lng = dat$LONG[1],
            lat = dat$LAT[1],
            zoom = 8
          )
      }
    }
    
    proxy |>
      addControl(
        html = paste0(
          "<b>",
          nrow(dat),
          "</b> site",
          ifelse(nrow(dat) == 1, "", "s"),
          " shown"
        ),
        position = "bottomleft",
        className = "site-count-control"
      )
  }
  
  observeEvent(
    list(
      input$tabs,
      input$site_region_filter,
      input$site_bec_filter,
      input$site_keyword_filter
    ),
    {
      
      if (!identical(input$tabs, "site_search")) {
        return()
      }
      
      update_site_map(filtered_sites())
    },
    
    ignoreInit = FALSE
  )
  
  # ===========================================================================
  # 지도 marker 클릭:
  # - Leaflet 기본 팝업은 그대로 열린다.
  # - 선택한 EP만 내부 상태에 저장한다.
  # - Overview 탭으로 이동하지 않는다.
  # ===========================================================================
  
  observeEvent(input$site_map_marker_click, {
    
    clicked_ep <- input$site_map_marker_click$id
    
    req(clicked_ep)
    
    selected_ep_key(trimws(as.character(clicked_ep)))
  })
  
  # ===========================================================================
  # Popup 안의 "View project details" 링크 클릭:
  # - 선택 EP를 저장한다.
  # - 이때만 Overview 탭으로 이동한다.
  # ===========================================================================
  
  observeEvent(input$selected_ep_key, {
    
    clicked_ep <- input$selected_ep_key
    
    req(clicked_ep)
    
    selected_ep_key(trimws(as.character(clicked_ep)))
    
    updateTabItems(
      session,
      "tabs",
      selected = "Overview"
    )
  })
  
  
  # ===========================================================================
  # Overview: selected site Markdown detail
  # ===========================================================================
  
  # ===========================================================================
  # Overview: selected EP header
  # ===========================================================================
  # 왼쪽 상세 패널의 상단을 오른쪽 Timeline 카드의 상단과 맞춥니다.
  # ===========================================================================
  
  output$selected_site_header <- renderUI({
    
    ep_key <- selected_ep_key()
    
    if (
      is.null(ep_key) ||
      length(ep_key) != 1L ||
      is.na(ep_key) ||
      !nzchar(trimws(ep_key))
    ) {
      return(
        div(
          class = "selected-site-bar selected-site-bar-empty",
          icon("map-marker-alt"),
          span("Select a site from Site Search")
        )
      )
    }
    
    site_row <- EP_sites |>
      filter(trimws(as.character(EP_KEY)) == trimws(ep_key)) |>
      slice(1)
    
    site_name <- if (nrow(site_row)) {
      as.character(site_row$SITE_NAME[1])
    } else {
      "Selected experimental project"
    }
    
    div(
      class = "selected-site-bar",
      
      tags$span(
        class = "selected-site-id",
        trimws(ep_key)
      ),
      
      tags$span(
        class = "selected-site-name",
        site_name
      )
    )
  })
  
  
  output$site_detail_page <- renderUI({
    
    ep_key <- selected_ep_key()
    
    if (
      is.null(ep_key) ||
      length(ep_key) != 1L ||
      is.na(ep_key) ||
      !nzchar(trimws(ep_key))
    ) {
      return(
        tags$div(
          class = "site-detail-empty",
          
          tags$div(
            class = "site-detail-empty-icon",
            icon("map-location-dot", verify_fa = FALSE)
          ),
          
          tags$h2("Select an experimental project"),
          
          tags$p(
            "Select a site marker in Site Search to view its project overview and trial timeline."
          )
        )
      )
    }
    
    site_row <- EP_sites |>
      filter(as.character(EP_KEY) == ep_key) |>
      slice(1)
    
    markdown_path <- file.path(
      "site_descriptions",
      paste0(ep_key, ".md")
    )
    
    if (!file.exists(markdown_path)) {
      return(
        tags$div(
          class = "site-detail-empty",
          
          tags$div(
            class = "site-detail-empty-icon",
            icon("file-circle-xmark", verify_fa = FALSE)
          ),
          
          tags$h2("Project description unavailable"),
          
          tags$p(
            paste0(
              "No Markdown description file was found for ",
              ep_key,
              "."
            )
          )
        )
      )
    }
    
    markdown_text <- paste(
      readLines(
        markdown_path,
        warn = FALSE,
        encoding = "UTF-8"
      ),
      collapse = "\n"
    )
    
    rendered_html <- markdown::markdownToHTML(
      text = markdown_text,
      fragment.only = TRUE
    )
    
    tags$div(
      class = "site-detail-page",
      
      tags$div(
        class = "site-detail-card",
        htmltools::HTML(rendered_html)
      )
    )
    
  })
  
  # ===========================================================================
  # Overview: selected site's timeline
  # ===========================================================================
  # 기본 HTML/CSS로 구성:
  # shinydashboardPlus timelineBlock()을 사용하지 않으므로
  # 좁은 오른쪽 Overview 패널에서도 레이아웃이 안정적입니다.
  # ===========================================================================
  
  output$trial_timeline <- renderUI({
    
    ep_key <- selected_ep_key()
    
    # 아직 지도에서 사이트를 선택하지 않은 상태
    if (
      is.null(ep_key) ||
      length(ep_key) != 1L ||
      is.na(ep_key) ||
      !nzchar(trimws(ep_key))
    ) {
      return(
        div(
          class = "timeline-empty",
          icon("map-marker-alt"),
          tags$span(
            " Select a site in Site Search, then open its project details."
          )
        )
      )
    }
    
    # 선택 EP의 Timeline.csv 이벤트만 사용
    timeline_df <- timeline_data |>
      mutate(
        EP = trimws(as.character(EP)),
        Date = suppressWarnings(as.integer(Date)),
        Type = trimws(as.character(Type)),
        Title = trimws(as.character(Title)),
        Description = trimws(as.character(Description))
      ) |>
      filter(
        EP == trimws(ep_key),
        !is.na(Date),
        !is.na(Type),
        !is.na(Title),
        nzchar(Title)
      ) |>
      arrange(desc(Date), desc(Type))
    
    # Timeline.csv에 해당 EP의 이벤트가 없는 경우
    if (!nrow(timeline_df)) {
      return(
        div(
          class = "timeline-empty",
          icon("calendar-times"),
          tags$span(
            paste0(" No timeline events are available for ", ep_key, ".")
          )
        )
      )
    }
    
    # 같은 연도 이벤트를 묶어 표시
    years <- sort(unique(timeline_df$Date), decreasing = TRUE)
    
    tagList(
      lapply(years, function(year) {
        
        year_rows <- timeline_df |>
          filter(Date == year)
        
        div(
          class = "trial-timeline-year-group",
          
          div(
            class = "trial-timeline-year",
            as.character(year)
          ),
          
          div(
            class = "trial-timeline-events",
            
            lapply(seq_len(nrow(year_rows)), function(i) {
              
              event_type <- year_rows$Type[i]
              event_title <- year_rows$Title[i]
              event_description <- year_rows$Description[i]
              
              event_style <- get_event_style(event_type)
              
              type_class <- tolower(
                gsub(
                  "[^a-z0-9]+",
                  "-",
                  trimws(event_type)
                )
              )
              
              div(
                class = "trial-timeline-event",
                
                div(
                  class = paste(
                    "trial-timeline-icon",
                    paste0("timeline-icon-", event_style$color)
                  ),
                  
                  icon(
                    event_style$icon,
                    verify_fa = FALSE
                  )
                ),
                
                div(
                  class = "trial-timeline-content",
                  
                  div(
                    class = "trial-timeline-event-header",
                    
                    tags$h3(event_title),
                    
                    tags$span(
                      class = paste(
                        "timeline-event-type",
                        paste0("timeline-event-type-", type_class)
                      ),
                      event_type
                    )
                  ),
                  
                  if (
                    !is.na(event_description) &&
                    nzchar(trimws(event_description))
                  ) {
                    tags$p(
                      class = "trial-timeline-description",
                      event_description
                    )
                  }
                )
              )
            })
          )
        )
      })
    )
  })
  
  # ===========================================================================
  # Summary: filtered experimental-project network
  # ===========================================================================
  
  summary_sites <- reactive({
    
    dat <- EP_sites
    
    region <- input$summary_region_filter
    bec_zone <- input$summary_bec_filter
    keyword <- trimws(input$summary_keyword_filter)
    
    if (
      !is.null(region) &&
      nzchar(region) &&
      region != "All"
    ) {
      dat <- dat |>
        filter(REGION == region)
    }
    
    if (
      !is.null(bec_zone) &&
      nzchar(bec_zone) &&
      bec_zone != "All"
    ) {
      dat <- dat |>
        filter(BEC_ZONE == bec_zone)
    }
    
    if (!is.null(keyword) && nzchar(keyword)) {
      
      keyword_pattern <- tolower(keyword)
      
      dat <- dat |>
        filter(
          grepl(
            keyword_pattern,
            tolower(
              paste(
                SITE_NAME,
                PROJ_TITLE,
                KEYWORDS,
                sep = " "
              )
            ),
            fixed = TRUE
          )
        )
    }
    
    dat
  })
  
  # ===========================================================================
  # Summary: reset filters
  # ===========================================================================
  
  observeEvent(input$summary_clear_filters, {
    
    updateSelectInput(
      session,
      "summary_region_filter",
      selected = "All"
    )
    
    updateSelectInput(
      session,
      "summary_bec_filter",
      selected = "All"
    )
    
    updateTextInput(
      session,
      "summary_keyword_filter",
      value = ""
    )
  })
  
  # ===========================================================================
  # Summary: KPI cards
  # ===========================================================================
  
  output$summary_kpi_sites <- renderUI({
    
    div(
      class = "summary-kpi-card",
      
      div(
        class = "summary-kpi-icon summary-kpi-icon-green",
        icon("location-dot", verify_fa = FALSE)
      ),
      
      div(
        class = "summary-kpi-text",
        
        tags$span(
          class = "summary-kpi-value",
          nrow(summary_sites())
        ),
        
        tags$span(
          class = "summary-kpi-label",
          "Sites shown"
        )
      )
    )
  })
  
  output$summary_kpi_regions <- renderUI({
    
    div(
      class = "summary-kpi-card",
      
      div(
        class = "summary-kpi-icon summary-kpi-icon-blue",
        icon("map", verify_fa = FALSE)
      ),
      
      div(
        class = "summary-kpi-text",
        
        tags$span(
          class = "summary-kpi-value",
          dplyr::n_distinct(summary_sites()$REGION)
        ),
        
        tags$span(
          class = "summary-kpi-label",
          "Regions represented"
        )
      )
    )
  })
  
  output$summary_kpi_bec <- renderUI({
    
    div(
      class = "summary-kpi-card",
      
      div(
        class = "summary-kpi-icon summary-kpi-icon-orange",
        icon("tree", verify_fa = FALSE)
      ),
      
      div(
        class = "summary-kpi-text",
        
        tags$span(
          class = "summary-kpi-value",
          dplyr::n_distinct(summary_sites()$BEC_ZONE)
        ),
        
        tags$span(
          class = "summary-kpi-label",
          "BEC zones represented"
        )
      )
    )
  })
  
  output$summary_filtered_count <- renderUI({
    
    div(
      class = "summary-filtered-count",
      
      tags$strong(nrow(summary_sites())),
      
      span(
        if (nrow(summary_sites()) == 1) {
          " site"
        } else {
          " sites"
        }
      )
    )
  })
  
  # ===========================================================================
  # Summary tab: selected-site interactive tree-growth results
  # ===========================================================================
  # selected_ep_key()는 이미 Site Search marker / popup link / Overview에서
  # 공유하는 reactiveVal입니다. 새 reactiveVal을 만들지 마세요.
  
  selected_site_growth <- reactive({
    
    ep_key <- selected_ep_key()
    
    # 선택 사이트가 아직 없는 경우에는 0-row data.frame 반환
    if (is.null(ep_key) || length(ep_key) != 1L || !nzchar(trimws(ep_key))) {
      return(tree_growth[0, , drop = FALSE])
    }
    
    tree_growth |>
      filter(EP_KEY == trimws(as.character(ep_key)))
  })
  
  # ===========================================================================
  # Summary filters: update choices from the currently selected site
  # ===========================================================================
  
  observeEvent(selected_site_growth(), {
    
    dat <- selected_site_growth()
    
    # 선택 사이트가 없거나 Tree_growth.csv에 해당 사이트의 데이터가 없는 경우
    if (!nrow(dat)) {
      
      updateSelectizeInput(
        session,
        "growth_species_filter",
        choices = character(0),
        selected = character(0),
        server = TRUE
      )
      
      updateSelectizeInput(
        session,
        "growth_treatment_filter",
        choices = character(0),
        selected = character(0),
        server = TRUE
      )
      
      return()
    }
    
    # 현재 선택된 EP에서만 가능한 Species / Treatment 목록
    species_choices <- sort(unique(dat$Species))
    treatment_choices <- sort(unique(dat$Treatment))
    
    # 사이트가 변경되면 해당 사이트에서 이용 가능한 값 전체를 기본 선택
    updateSelectizeInput(
      session,
      "growth_species_filter",
      choices = species_choices,
      selected = species_choices,
      server = TRUE
    )
    
    updateSelectizeInput(
      session,
      "growth_treatment_filter",
      choices = treatment_choices,
      selected = treatment_choices,
      server = TRUE
    )
    
  }, ignoreInit = FALSE)
  
  filtered_growth <- reactive({
    
    dat <- selected_site_growth()
    
    species <- input$growth_species_filter
    treatments <- input$growth_treatment_filter
    
    if (!is.null(species) && length(species)) {
      dat <- dat |> filter(Species %in% species)
    }
    
    if (!is.null(treatments) && length(treatments)) {
      dat <- dat |> filter(Treatment %in% treatments)
    }
    
    dat
  })
  
  observeEvent(input$growth_clear_filters, {
    
    site_dat <- selected_site_growth()
    
    updateSelectizeInput(
      session,
      "growth_species_filter",
      choices = sort(unique(site_dat$Species)),
      selected = sort(unique(site_dat$Species)),
      server = TRUE
    )
    
    updateSelectizeInput(
      session,
      "growth_treatment_filter",
      choices = sort(unique(site_dat$Treatment)),
      selected = sort(unique(site_dat$Treatment)),
      server = TRUE
    )
    
    updateSelectInput(
      session,
      "growth_metric",
      selected = "Mean_Height_m"
    )
    
    updateRadioButtons(
      session,
      "growth_x_axis",
      selected = "Year"
    )
  })
  
  latest_measurements <- reactive({
    
    dat <- filtered_growth()
    
    dat |>
      group_by(EP_KEY, SITE_NAME, Species, Treatment) |>
      slice_max(order_by = Year, n = 1, with_ties = FALSE) |>
      ungroup()
  })
  
  # 선택 사이트/데이터가 없을 때 모든 Plotly output에 사용할 빈 메시지
  empty_growth_plot <- function(message) {
    
    plotly::plot_ly() |>
      plotly::layout(
        paper_bgcolor = "transparent",
        plot_bgcolor = "transparent",
        xaxis = list(visible = FALSE),
        yaxis = list(visible = FALSE),
        annotations = list(
          text = message,
          showarrow = FALSE,
          x = 0.5,
          y = 0.5,
          xref = "paper",
          yref = "paper",
          font = list(size = 14, color = "#6b7a72")
        )
      )
  }
  
  no_site_selected <- function() {
    
    ep_key <- selected_ep_key()
    
    is.null(ep_key) ||
      length(ep_key) != 1L ||
      is.na(ep_key) ||
      !nzchar(trimws(as.character(ep_key)))
  }
  
  output$growth_status <- renderUI({
    
    if (no_site_selected()) {
      return(
        div(
          class = "growth-status-pill growth-status-empty",
          "No site selected"
        )
      )
    }
    
    dat <- filtered_growth()
    
    if (!nrow(dat)) {
      return(
        div(
          class = "growth-status-pill growth-status-empty",
          "No matching records"
        )
      )
    }
    
    site_name <- dat$SITE_NAME[1]
    
    div(
      class = "growth-status-pill",
      tags$strong(unique(dat$EP_KEY)[1]),
      span(paste0(" · ", site_name))
    )
  })
  
  output$growth_kpi_latest <- renderUI({
    
    metric <- input$growth_metric
    dat <- latest_measurements()
    
    value_text <- "—"
    
    if (nrow(dat)) {
      value <- mean(dat[[metric]], na.rm = TRUE)
      
      if (is.finite(value)) {
        value_text <- paste0(
          format(round(value, 2), nsmall = 2),
          " ",
          metric_unit(metric)
        )
      }
    }
    
    div(
      class = "growth-kpi-card",
      
      div(
        class = "growth-kpi-icon growth-kpi-icon-green",
        icon(metric_icon(metric), verify_fa = FALSE)
      ),
      
      div(
        class = "growth-kpi-text",
        tags$span(class = "growth-kpi-value", value_text),
        tags$span(class = "growth-kpi-label", "Mean latest result")
      )
    )
  })
  
  output$growth_kpi_change <- renderUI({
    
    dat <- filtered_growth()
    metric <- input$growth_metric
    value_text <- "—"
    
    if (nrow(dat)) {
      
      changes <- dat |>
        arrange(Treatment, Year) |>
        group_by(Treatment) |>
        summarise(
          first_value = first(.data[[metric]]),
          last_value = last(.data[[metric]]),
          .groups = "drop"
        ) |>
        mutate(change = last_value - first_value)
      
      mean_change <- mean(changes$change, na.rm = TRUE)
      
      if (is.finite(mean_change)) {
        value_text <- paste0(
          ifelse(mean_change >= 0, "+", ""),
          format(round(mean_change, 2), nsmall = 2),
          " ",
          metric_unit(metric)
        )
      }
    }
    
    div(
      class = "growth-kpi-card",
      
      div(
        class = "growth-kpi-icon growth-kpi-icon-blue",
        icon("arrow-trend-up", verify_fa = FALSE)
      ),
      
      div(
        class = "growth-kpi-text",
        tags$span(class = "growth-kpi-value", value_text),
        tags$span(
          class = "growth-kpi-label",
          "Mean change since first measurement"
        )
      )
    )
  })
  
  output$growth_kpi_samples <- renderUI({
    
    div(
      class = "growth-kpi-card",
      
      div(
        class = "growth-kpi-icon growth-kpi-icon-orange",
        icon("clipboard-list", verify_fa = FALSE)
      ),
      
      div(
        class = "growth-kpi-text",
        tags$span(class = "growth-kpi-value", nrow(filtered_growth())),
        tags$span(class = "growth-kpi-label", "Measurement records")
      )
    )
  })
  
  output$growth_trajectory_plot <- plotly::renderPlotly({
    
    if (no_site_selected()) {
      return(
        empty_growth_plot(
          "Select a site in Site Search to view its growth results."
        )
      )
    }
    
    dat <- filtered_growth()
    
    if (!nrow(dat)) {
      return(
        empty_growth_plot(
          "No measurement records match the active filters."
        )
      )
    }
    
    metric <- input$growth_metric
    x_axis <- input$growth_x_axis
    y_label <- metric_label(metric)
    
    dat <- dat |>
      arrange(Treatment, .data[[x_axis]]) |>
      mutate(
        Hover = paste0(
          "<b>", EP_KEY, " — ", SITE_NAME, "</b>",
          "<br>Treatment: ", Treatment,
          "<br>Species: ", Species,
          "<br>Year: ", Year,
          "<br>Age: ", Measurement_Age,
          "<br>", y_label, ": ", round(.data[[metric]], 2),
          " ", metric_unit(metric),
          "<extra></extra>"
        )
      )
    
    plotly::plot_ly(
      data = dat,
      x = dat[[x_axis]],
      y = dat[[metric]],
      color = ~Treatment,
      type = "scatter",
      mode = "lines+markers",
      text = ~Hover,
      hoverinfo = "text",
      line = list(width = 3),
      marker = list(size = 8)
    ) |>
      plotly::layout(
        margin = list(l = 62, r = 22, t = 20, b = 64),
        paper_bgcolor = "transparent",
        plot_bgcolor = "transparent",
        hoverlabel = list(
          bgcolor = "#173f33",
          font = list(color = "white")
        ),
        xaxis = list(
          title = if (x_axis == "Year") {
            "Measurement year"
          } else {
            "Measurement age (years)"
          },
          showgrid = TRUE,
          gridcolor = "#e5eee8",
          zeroline = FALSE
        ),
        yaxis = list(
          title = y_label,
          showgrid = TRUE,
          gridcolor = "#e5eee8",
          zeroline = FALSE
        ),
        legend = list(
          title = list(text = "Treatment"),
          orientation = "h",
          y = -0.24,
          x = 0,
          font = list(size = 10)
        )
      )
  })
  
  output$growth_treatment_plot <- plotly::renderPlotly({
    
    if (no_site_selected()) {
      return(
        empty_growth_plot(
          "Select a site in Site Search to compare treatments."
        )
      )
    }
    
    dat <- latest_measurements()
    
    if (!nrow(dat)) {
      return(
        empty_growth_plot(
          "No measurement records match the active filters."
        )
      )
    }
    
    metric <- input$growth_metric
    
    dat <- dat |>
      arrange(.data[[metric]]) |>
      mutate(
        Hover = paste0(
          "<b>", EP_KEY, " — ", SITE_NAME, "</b>",
          "<br>Treatment: ", Treatment,
          "<br>Species: ", Species,
          "<br>Measurement year: ", Year,
          "<br>", metric_label(metric), ": ",
          round(.data[[metric]], 2), " ", metric_unit(metric),
          "<extra></extra>"
        )
      )
    
    plotly::plot_ly(
      data = dat,
      x = dat[[metric]],
      y = ~reorder(Treatment, dat[[metric]]),
      color = ~Treatment,
      type = "bar",
      orientation = "h",
      text = ~Hover,
      hoverinfo = "text",
      showlegend = FALSE
    ) |>
      plotly::layout(
        margin = list(l = 105, r = 25, t = 16, b = 48),
        paper_bgcolor = "transparent",
        plot_bgcolor = "transparent",
        xaxis = list(
          title = metric_label(metric),
          gridcolor = "#e5eee8",
          zeroline = FALSE
        ),
        yaxis = list(
          title = "",
          tickfont = list(size = 11, color = "#174c3d")
        )
      )
  })
  
  output$growth_table <- DT::renderDT({
    
    dat <- filtered_growth() |>
      transmute(
        Year,
        Age = Measurement_Age,
        Species,
        Treatment,
        `Height (m)` = Mean_Height_m,
        `DBH (cm)` = Mean_DBH_cm,
        `Volume (m³/ha)` = Mean_Volume_m3_ha,
        `Ring width (mm)` = Mean_Ring_Width_mm,
        `Survival (%)` = Survival_pct,
        Trees = N_Trees
      )
    
    DT::datatable(
      dat,
      rownames = FALSE,
      escape = TRUE,
      class = "compact stripe hover growth-datatable",
      options = list(
        pageLength = 8,
        lengthChange = FALSE,
        searching = TRUE,
        info = TRUE,
        autoWidth = FALSE,
        scrollX = TRUE,
        dom = "ftip",
        language = list(
          search = "",
          searchPlaceholder = "Search selected-site records...",
          emptyTable = "Select a site in Site Search to view measurements."
        )
      )
    ) |>
      DT::formatRound(
        c("Height (m)", "DBH (cm)", "Volume (m³/ha)", "Ring width (mm)"),
        2
      ) |>
      DT::formatRound("Survival (%)", 1)
  })
  
  
  
  
  
}
