# nba_ranges_release_season_split_table.R
# How the NBA model's seasons were split: training, validation, test (holdout)
# Output: graphics/nba_ranges_release/season_split_table.png
# Packages: gt, gtExtras, dplyr, tibble

library(gt)
library(dplyr)
library(tibble)

splits <- tibble::tribble(
  ~role,                           ~seasons,                                      ~what,
  "Learning<br><span class='std'>training set</span>",
  "<span class='nb'>2018-19</span> through <span class='nb'>2023-24</span>",
  "While we were designing the model, it learned its patterns from these games.",
  "Choosing<br><span class='std'>validation set</span>",
  "<span class='nb'>2024-25</span>",
  "We tried many versions and kept the inputs and settings that scored best on this season. Scores here run a little kind.",
  "Final exam<br><span class='std'>test set (holdout)</span>",
  "<span class='nb'>2025-26</span> and the first six weeks of <span class='nb'>2026-27</span>",
  "With the design locked, the model was refitted on every season through 2024-25, then scored a single time on these games. Nothing was changed afterward."
)

tbl <- splits |>
  gt() |>
  fmt_markdown(columns = c(role, seasons)) |>
  cols_label(role = "Role", seasons = "Seasons", what = "What happened there") |>
  cols_width(role ~ px(170), seasons ~ px(230), what ~ px(500)) |>
  tab_header(
    title    = md("**How We Split the Seasons**"),
    subtitle = "Only the last row is a test the model could not have studied for"
  ) |>
  tab_source_note(
    source_note = md("**TheMerrittocracy** \u00b7 Data via ESPN box scores and play-by-play, 2018-19 through the first six weeks of 2026-27")
  ) |>
  tab_options(
    table.font.size                   = px(14),
    heading.title.font.size           = px(20),
    heading.subtitle.font.size        = px(13),
    column_labels.font.size           = px(13),
    data_row.padding                  = px(10),
    heading.padding                   = px(8),
    source_notes.font.size            = px(10),
    table.border.top.color            = "#222222",
    heading.border.bottom.color       = "#222222",
    column_labels.border.bottom.color = "#666666",
    table_body.border.bottom.color    = "#222222",
    table.background.color            = "#FFFFFF"
  ) |>
  tab_style(
    style     = cell_text(weight = "bold"),
    locations = cells_body(columns = c(role, seasons))
  ) |>
  tab_style(
    style     = cell_fill(color = "#F5F5F5"),
    locations = cells_body(rows = 1)
  ) |>
  tab_style(
    style     = cell_fill(color = "#FFF8E1"),
    locations = cells_body(rows = 2)
  ) |>
  tab_style(
    style     = list(cell_fill(color = "#E8F5E9"), cell_text(color = "#1B5E20")),
    locations = cells_body(rows = 3)
  ) |>
  opt_css(css = ".nb { white-space: nowrap; } .std { font-weight: normal; font-size: 12px; color: #666666; }")

dir.create("graphics/nba_ranges_release", showWarnings = FALSE, recursive = TRUE)
gtsave(tbl, "graphics/nba_ranges_release/season_split_table.png", vwidth = 980, expand = 10)
