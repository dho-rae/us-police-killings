# Police Killings in the United States, 2013–2023

[![report builds](https://github.com/dho-rae/us-police-killings/actions/workflows/report.yml/badge.svg)](https://github.com/dho-rae/us-police-killings/actions/workflows/report.yml)

**Who is killed by US police, at what rate once population is taken into account, and how rarely it leads to charges.**

**[Read the report](https://dho-rae.github.io/us-police-killings/)**: an interactive web page, no installation needed.

Built in R with dplyr, ggplot2, plotly and Shiny, as my final project for CS544 Foundations of Analytics at Boston University.

## Key findings

| | |
|---|---|
| People killed by police, 2013–2023 | **12,365** |
| Black Americans' rate relative to White Americans | **2.7×** (7.21 vs 2.66 per million per year) |
| Native American and Pacific Islander rates relative to White | **2.6×** each |
| Victims who were unarmed | **13.8%** |
| Killings that led to criminal charges | **1.9%** (232) |
| Killings that led to a conviction | **0.53%** (65) |

- The yearly count rose 16% between 2013 and 2023 while the population grew 6.6%, so the rate per million residents still rose 9% (3.41 to 3.70).
- Per resident, the highest rates are in New Mexico, Alaska and Oklahoma, not in the largest states.
- These are **disparities**, not causes: the data shows who is killed and how often, not why. The report's limitations section sets out what the data can convey, and where it falls short.

## Data

| File | Source | Notes |
|---|---|---|
| `data/police_killings.csv` | [Mapping Police Violence](https://mappingpoliceviolence.us), downloaded 2024 | One row per person killed by police. 2024 is excluded as a partial year. |
| `data/us_population_by_race_2020.csv` | 2020 US Census | Population by state and race/ethnicity. Groups are mutually exclusive. |
| `data/us_population_by_year.csv` | US Census Bureau annual population estimates (Vintage 2019 for 2013–2019, Vintage 2024 for 2020–2023) | Total US resident population each year, for the yearly rate. |

## Method

- Rates by race and by state are killings per million people per year, using 2020 Census population for every year, with exact Poisson 95% confidence intervals. The yearly trend divides each year's killings by that year's population estimate.
- Victims whose race is unknown or recorded as more than one group (about 6%) are excluded from rate comparisons only. Victims of unknown age are excluded from the age chart only.
- An appendix covers the original CS544 course requirements: the age distribution, a Central Limit Theorem demonstration and a comparison of simple random, systematic and stratified sampling. The main findings use the full dataset, not samples.
- Charts follow one rule: the group under discussion in red, everything else in grey, and every axis starting at zero.

## Run it yourself

In RStudio, open the project folder, then:

```r
install.packages(c("rmarkdown", "dplyr", "tidyr", "ggplot2", "forcats", "scales", "readr", "shiny", "sampling", "plotly"))

# Rebuild the report (writes docs/index.html)
rmarkdown::render("report/police_killings_report.Rmd", output_file = "index.html", output_dir = "docs")

# Optional: interactive state explorer
shiny::runApp("app")
```

## Structure

```
data/      source data
report/    the analysis (R Markdown) and its page styling (header.html)
docs/      the rendered report, published with GitHub Pages
app/       Shiny app comparing each state's share of killings with its population, by race
```

## Limitations

- Mapping Police Violence compiles its data from news reports, public records and official databases, so some killings may be missing or misclassified.
- Population-based rates cannot account for differences in how often, or why, people come into contact with police.
- Criminal-case outcomes are as recorded when the data was collected; some cases may since have been resolved.

---
Final project for CS544 Foundations of Analytics at Boston University (June 2024).
