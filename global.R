# global.R
# Final Silviculture Research application globals
# UTF-8-safe version for EP.csv text fields.


library(shiny)
library(shinydashboard)
library(shinydashboardPlus)
library(dplyr)
library(readr)
library(DT)
library(readxl)
library(leaflet)
library(markdown)
library(commonmark)
library(htmltools)
library(plotly)

options(stringsAsFactors = FALSE)

app_data_path <- function(filename) {
  candidates <- c(file.path("data", filename), filename)
  existing <- candidates[file.exists(candidates)]
  
  if (!length(existing)) {
    stop(
      "Required data file was not found: ", filename,
      ". Put it in the app's data/ folder or beside global.R."
    )
  }
  
  existing[1]
}

# Converts malformed Windows/Latin-1 text safely to valid UTF-8.
# This avoids trimws()/string processing errors when CSV text contains
# smart punctuation such as en dashes or curly apostrophes.
to_utf8_safe <- function(x) {
  x <- as.character(x)
  x[is.na(x)] <- ""
  iconv(x, from = "Windows-1252", to = "UTF-8", sub = "")
}

Short_desc <- readr::read_csv(
  app_data_path("Short_description.csv"),
  locale = readr::locale(encoding = "Windows-1252"),
  show_col_types = FALSE
) %>%
  mutate(
    ITEM = trimws(to_utf8_safe(ITEM)),
    SHORT_DESC = to_utf8_safe(SHORT_DESC)
  )

EP_list <- readxl::read_excel(app_data_path("EP_list.xlsx"), sheet = 1) %>%
  as.data.frame()

names(EP_list) <- trimws(names(EP_list))

if (!"THEME" %in% names(EP_list)) {
  stop("Column 'THEME' was not found in EP_list.xlsx.")
}

EP_list <- EP_list %>%
  mutate(THEME = trimws(to_utf8_safe(THEME)))

# EP.csv uses text such as en dashes in KEYWORDS. Read raw character data,
# then convert all text fields to safe UTF-8 before any dplyr/string operation.
EP_sites <- readr::read_csv(
  app_data_path("EP.csv"),
  locale = readr::locale(encoding = "Windows-1252"),
  show_col_types = FALSE,
  name_repair = "minimal"
)

required_site_columns <- c(
  "EP_KEY", "SITE_NAME", "PROJ_TITLE", "KEYWORDS",
  "BEC_ZONE", "REGION", "LAT", "LONG", "THUMBNAIL"
)

missing_site_columns <- setdiff(required_site_columns, names(EP_sites))
if (length(missing_site_columns)) {
  stop(
    "EP.csv is missing required column(s): ",
    paste(missing_site_columns, collapse = ", ")
  )
}

site_text_columns <- c(
  "EP_KEY", "SITE_NAME", "PROJ_TITLE", "KEYWORDS", "BEC_ZONE", "REGION", "THUMBNAIL"
)

EP_sites <- EP_sites %>%
  mutate(
    across(all_of(site_text_columns), ~trimws(to_utf8_safe(.x))),
    LAT = suppressWarnings(as.numeric(LAT)),
    LONG = suppressWarnings(as.numeric(LONG))
  ) %>%
  filter(!is.na(LAT), !is.na(LONG))

if (!nrow(EP_sites)) {
  stop("EP.csv was loaded but has no valid LAT/LONG records.")
}

site_region_choices <- c(
  "All",
  sort(unique(EP_sites$REGION[EP_sites$REGION != ""]))
)

site_bec_choices <- c(
  "All",
  sort(unique(EP_sites$BEC_ZONE[EP_sites$BEC_ZONE != ""]))
)


keyword_terms <- unlist(
  strsplit(paste(EP_sites$KEYWORDS, collapse = ";"), ";", fixed = TRUE),
  use.names = FALSE
)
keyword_terms <- trimws(keyword_terms)
keyword_terms <- keyword_terms[nzchar(keyword_terms)]

# Preserve the first spelling/case, but remove duplicate terms regardless of case.
site_keyword_choices <- keyword_terms[!duplicated(tolower(keyword_terms))]
site_keyword_choices <- c("All", sort(site_keyword_choices, na.last = TRUE))

silviculture_themes <- c(
  "Planting density",
  "Pre-commercial thinning",
  "Fertilization",
  "Pruning",
  "Commercial thinning",
  "Broadleaves and mixedwood management",
  "Silvicultural systems"
)

theme_lookup <- data.frame(
  tabName = paste0("subitem", seq_along(silviculture_themes)),
  theme = silviculture_themes,
  stringsAsFactors = FALSE
)


message(
  "Silviculture Research data loaded: ", nrow(EP_list),
  " theme records; ", nrow(EP_sites), " mapped sites."
)

timeline_data <- read_csv(
  app_data_path("Timeline.csv"),
  show_col_types = FALSE
) |>
  mutate(
    EP = trimws(as.character(EP)),
    Date = as.integer(Date),
    Type = trimws(as.character(Type)),
    Title = trimws(as.character(Title)),
    Description = trimws(as.character(Description))
  )

get_event_style <- function(event_type) {
  switch(
    event_type,
    
    "Establishment" = list(
      icon = "tree",
      color = "green"
    ),
    
    "Treatment" = list(
      icon = "wrench",
      color = "orange"
    ),
    
    "Measurement" = list(
      icon = "clipboard",
      color = "blue"
    ),
    
    list(
      icon = "circle",
      color = "gray"
    )
  )
}

# =========================================================
# Tree-growth measurement data
# =========================================================

tree_growth <- readr::read_csv(
  "data/Tree_growth.csv",
  show_col_types = FALSE
) |>
  dplyr::mutate(
    dplyr::across(
      c(EP_KEY, SITE_NAME, Species, Treatment),
      ~ trimws(as.character(.x))
    ),
    Year = as.integer(Year),
    Measurement_Age = as.numeric(Measurement_Age),
    dplyr::across(
      c(
        Mean_Height_m,
        Mean_DBH_cm,
        Mean_Volume_m3_ha,
        Mean_Ring_Width_mm,
        Survival_pct,
        N_Trees
      ),
      as.numeric
    )
  )

metric_options <- c(
  "Height growth" = "Mean_Height_m",
  "Diameter growth" = "Mean_DBH_cm",
  "Volume growth" = "Mean_Volume_m3_ha",
  "Tree-ring growth" = "Mean_Ring_Width_mm",
  "Survival" = "Survival_pct"
)

metric_label <- function(metric) {
  switch(
    metric,
    Mean_Height_m = "Mean height (m)",
    Mean_DBH_cm = "Mean DBH (cm)",
    Mean_Volume_m3_ha = "Mean volume (m³/ha)",
    Mean_Ring_Width_mm = "Mean ring width (mm)",
    Survival_pct = "Survival (%)",
    metric
  )
}

metric_unit <- function(metric) {
  switch(
    metric,
    Mean_Height_m = "m",
    Mean_DBH_cm = "cm",
    Mean_Volume_m3_ha = "m³/ha",
    Mean_Ring_Width_mm = "mm",
    Survival_pct = "%",
    ""
  )
}

metric_icon <- function(metric) {
  switch(
    metric,
    Mean_Height_m = "seedling",
    Mean_DBH_cm = "ruler-combined",
    Mean_Volume_m3_ha = "chart-column",
    Mean_Ring_Width_mm = "circle",
    Survival_pct = "heart-pulse",
    "chart-line"
  )
}

