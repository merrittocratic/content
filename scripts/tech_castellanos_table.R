# tech_castellanos_table.R
# Hammond vs. Castellanos comparison table for "He's Going To Play Either Way."
# Output: graphics/tech_castellanos_miami/hammond_castellanos_table.png
# Numbers come from the Dec. 16 data packet (cfbfastR play-by-play, garbage time excluded).
# Run from the repo root: Rscript scripts/tech_castellanos_table.R

library(gt)
library(dplyr)
library(tibble)

# --- Data -------------------------------------------------------------------
# winner: "H" Hammond better, "C" Castellanos better, "T" tie / no edge

rows <- tibble::tribble(
  ~grp,         ~metric,                                  ~hammond,             ~castellanos,         ~winner,
  "Box score",  "Record",                                 "6-1",                "5-1",                "T",
  "Box score",  "Points per game",                        "35.9",               "40.0",               "C",
  "Box score",  "Passing TD-INT",                         "6-6",                "20-3",               "C",
  "Box score",  "Yards per attempt",                      "7.6",                "10.2",               "C",
  "Box score",  "Rushes-yards",                           "40-110",             "110-500",            "C",
  "Per play",   "EPA per dropback (rank of 139 QBs)",     ".033 (63rd)",        ".031 (64th)",        "T",
  "Per play",   "Dropback success rate (rank of 139)",    "45.8% (31st)",       "36.8% (114th)",      "H",
  "Per play",   "Dropbacks costing a point or more",      "19%",                "29%",                "H",
  "Per play",   "Dropbacks gaining 20+ yards",            "8.4%",               "15.8%",              "C",
  "Per play",   "Team offense EPA per play",              ".036",               ".082",               "C",
  "Per play",   "Opponent-adjusted offense (of 138)",     "78th",               "27th",               "C"
)

green <- "#E8F5E9"
green_txt <- "#2E7D32"
grey <- "#F0F0F0"

tbl <- rows |>
  gt(groupname_col = "grp") |>
  cols_label(
    metric       = "",
    hammond      = md("**Will Hammond**<br><span style='font-weight:normal;color:#666;'>7 games</span>"),
    castellanos  = md("**Thomas Castellanos**<br><span style='font-weight:normal;color:#666;'>6 games</span>")
  ) |>
  cols_hide(winner) |>
  tab_header(
    title    = md("**Same Passer, Different Offense**"),
    subtitle = md("Texas Tech's 2026 quarterbacks. Green marks the better number.")
  ) |>
  tab_source_note(
    source_note = md("**TheMerrittocracy** \u00b7 Data via cfbfastR play-by-play, 2026 season through conference title games. EPA excludes garbage time. Quarterback ranks are among FBS passers with 150+ dropbacks. Hammond's adjusted rank covers his six FBS games.")
  ) |>
  tab_options(
    table.font.size                   = px(13),
    heading.title.font.size           = px(18),
    heading.subtitle.font.size        = px(12),
    column_labels.font.size           = px(12),
    row_group.font.weight             = "bold",
    row_group.background.color        = "#F5F5F5",
    data_row.padding                  = px(6),
    heading.padding                   = px(8),
    source_notes.font.size            = px(10),
    table.border.top.color            = "#222222",
    heading.border.bottom.color       = "#222222",
    column_labels.border.bottom.color = "#666666",
    table_body.border.bottom.color    = "#222222"
  ) |>
  tab_style(
    style     = cell_text(weight = "bold", size = px(12)),
    locations = cells_body(columns = metric)
  ) |>
  cols_align(align = "center", columns = c(hammond, castellanos)) |>
  cols_align(align = "left",   columns = metric) |>
  cols_width(metric ~ px(250), hammond ~ px(150), castellanos ~ px(170))

# Shade the better cell in each row; grey both cells on ties
hr <- which(rows$winner == "H")
cr <- which(rows$winner == "C")
tr <- which(rows$winner == "T")

tbl <- tbl |>
  tab_style(
    style     = list(cell_fill(color = green), cell_text(weight = "bold", color = green_txt)),
    locations = cells_body(columns = hammond, rows = hr)
  ) |>
  tab_style(
    style     = list(cell_fill(color = green), cell_text(weight = "bold", color = green_txt)),
    locations = cells_body(columns = castellanos, rows = cr)
  ) |>
  tab_style(
    style     = list(cell_fill(color = grey), cell_text(color = "#555555")),
    locations = cells_body(columns = c(hammond, castellanos), rows = tr)
  )

# --- Save -------------------------------------------------------------------

out_dir <- file.path("graphics", "tech_castellanos_miami")
if (!dir.exists(out_dir)) dir.create(out_dir, recursive = TRUE)
out_file <- file.path(out_dir, "hammond_castellanos_table.png")
gtsave(tbl, filename = out_file, vwidth = 640)
message("Saved ", out_file)
