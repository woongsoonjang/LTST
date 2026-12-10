# Long-Term Silviculture Trail BC
LTST Shiny App (in developing)


# Install required packages once
```
required_packages <- c("shiny", "shinydashboard", 
  "shinydashboardPlus", "dplyr",
  "readr", "DT",
  "readxl", "leaflet",
  "markdown", "commonmark",
  "htmltools", "plotly")

missing_packages <- setdiff(
  required_packages,
  rownames(installed.packages())
)

if (length(missing_packages) > 0) {
  install.packages(
    missing_packages,
    repos = "https://cloud.r-project.org"
  )
}
```

# Download and run the app locally
```
shiny::runGitHub(
  repo = "woongsoonjang/LTST",
  ref = "main"
)
```