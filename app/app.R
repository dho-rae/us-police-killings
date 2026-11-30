# State explorer: compare each state's share of police killings by race with its population share.
# Run from the project root in RStudio with: shiny::runApp("app")
library(shiny)
library(dplyr)
library(tidyr)
library(ggplot2)

data_dir <- if (dir.exists("data")) "data" else file.path("..", "data")
groups <- c("White", "Black", "Hispanic", "Asian", "Native American", "Pacific Islander")

killings <- readr::read_csv(file.path(data_dir, "police_killings.csv"),
                            show_col_types = FALSE, col_types = readr::cols(.default = "c")) |>
  rename(race = `Victim's Race`) |>
  mutate(Year = as.integer(Year)) |>
  filter(Year >= 2013, Year <= 2023, race %in% groups)

population <- readr::read_csv(file.path(data_dir, "us_population_by_race_2020.csv"),
                              show_col_types = FALSE, col_types = readr::cols(.default = "c")) |>
  select(State, ends_with("Population"), -starts_with("%"), -`Total Population`) |>
  pivot_longer(-State, names_to = "race", values_to = "people") |>
  mutate(race = sub(" Population$", "", race), people = as.numeric(gsub(",", "", people))) |>
  filter(race %in% groups)

ui <- fluidPage(
  titlePanel("Police killings vs population, by race and state (2013–2023)"),
  sidebarLayout(
    sidebarPanel(selectInput("state", "State", choices = sort(unique(population$State)), selected = "California"),
                 helpText("Bars show each group's share of people killed and share of residents.",
                          "Where the red bar is longer than the grey one, the group is killed",
                          "more often than its population share would suggest.")),
    mainPanel(plotOutput("shares", height = "420px"))
  )
)

server <- function(input, output, session) {
  output$shares <- renderPlot({
    deaths <- killings |> filter(State == input$state) |> count(race) |> mutate(share = n / sum(n))
    pop <- population |> filter(State == input$state) |> mutate(share = people / sum(people))
    both <- bind_rows(mutate(deaths, measure = "Share of people killed"),
                      mutate(pop, measure = "Share of residents")) |>
      complete(race = groups, measure, fill = list(share = 0))
    ggplot(both, aes(share, reorder(race, share), fill = measure)) +
      geom_col(position = position_dodge(width = 0.7), width = 0.65) +
      scale_fill_manual(values = c("Share of people killed" = "#B5302F", "Share of residents" = "#9AA0A6")) +
      scale_x_continuous(labels = scales::percent, expand = c(0, 0)) +
      labs(x = NULL, y = NULL, fill = NULL, title = input$state) +
      theme_minimal(base_size = 14) + theme(legend.position = "top", panel.grid.minor = element_blank())
  })
}

shinyApp(ui, server)
