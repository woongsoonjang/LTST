# Long-Term Silviculture Trail BC

LTST Shiny App (Under Development)

Please note that all data, information, and details currently presented in this application are mock-ups for demonstration purposes only and do not represent actual project data or findings.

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
