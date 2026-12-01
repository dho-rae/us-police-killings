# Checks run on every push (see .github/workflows/report.yml), after the
# report has been rebuilt from the data:
#   1. the data files are there and complete
#   2. every figure in the README's "Key findings" appears in the fresh report
# Run locally:  Rscript tests/check_report.R path/to/rendered/index.html

args <- commandArgs(trailingOnly = TRUE)
report_path <- if (length(args)) args[[1]] else "docs/index.html"
failures <- character()
check <- function(ok, msg) if (!isTRUE(ok)) failures <<- c(failures, msg)

# 1. Data -----------------------------------------------------------------
killings <- readr::read_csv("data/police_killings.csv", show_col_types = FALSE,
                            col_types = readr::cols(.default = "c"))
needed <- c("Victim's Name", "Victim's Age", "Victim's Gender", "Victim's Race", "Year", "State",
            "Criminal Charges", "Armed Status")
check(all(needed %in% names(killings)),
      paste("police_killings.csv is missing:", paste(setdiff(needed, names(killings)), collapse = ", ")))
years <- suppressWarnings(as.integer(killings$Year))
check(all(2013:2023 %in% years), "police_killings.csv doesn't cover every year from 2013 to 2023")

population <- readr::read_csv("data/us_population_by_race_2020.csv", show_col_types = FALSE)
check(nrow(population) >= 50, "us_population_by_race_2020.csv should have a row for every state")
by_year <- readr::read_csv("data/us_population_by_year.csv", show_col_types = FALSE)
check(all(2013:2023 %in% by_year$Year), "us_population_by_year.csv doesn't cover 2013 to 2023")

# 2. README figures -------------------------------------------------------
readme <- readLines("README.md", encoding = "UTF-8")
start <- grep("^## Key findings", readme)
end <- grep("^## ", readme)
end <- min(c(end[end > start], length(readme) + 1)) - 1
findings <- paste(readme[(start + 1):end], collapse = " ")
figures <- unique(regmatches(findings, gregexpr("[0-9][0-9,]*(\\.[0-9]+)?(%|×)?", findings))[[1]])

html <- paste(readLines(report_path, encoding = "UTF-8", warn = FALSE), collapse = " ")
text <- gsub("\\s+", " ", gsub("<[^>]+>", " ", html))
missing <- figures[!vapply(figures, function(f) grepl(f, text, fixed = TRUE), logical(1))]
check(length(missing) == 0,
      paste("README figures not found in the rebuilt report:", paste(missing, collapse = ", ")))

if (length(failures)) {
  message(paste("FAILED:", failures, collapse = "\n"))
  quit(status = 1)
}
cat(sprintf("All checks passed: data complete, and all %d README figures match the rebuilt report.\n",
            length(figures)))
