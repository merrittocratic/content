# week14_cfp_bracket_preview_field_table.R
#
# Field table for "Well, We're Waiting!" (cfb-season, 2026-12-13): the 12
# playoff teams with raw and schedule-adjusted EPA ranks, split into the four
# bye teams and the eight playing in the first round.
#
# Expected result (written before building):
#   - The four bye teams are all top-5 in adjusted net EPA (1st, 5th, 2nd,
#     3rd by seed order). Miami, the 7 seed, is the only other top-5 team (4th).
#   - Texas (5 seed) and Tennessee (6 seed) are 15th and 19th in adjusted net
#     EPA, with top-6 adjusted defenses and adjusted offenses of 58th and 76th.
#     Iowa has the same shape (53rd on offense, 7th on defense).
#   - The schedule adjustment moves Texas' offense the most upward (114th raw
#     to 58th) and Boise State's the most downward (9th raw to 22nd).
#   - Boise State has the worst unit in the field: 93rd in adjusted defense.
#
# Data: ranks are from the bracket data packet the article uses (cfbfastR /
# College Football Data API, 2026 season through championship weekend, garbage
# time excluded, ranks out of 138 FBS teams). Nothing is fetched here.
#
# Packages: dplyr, tibble, gt
# Output: graphics/week14_cfp_bracket_preview/field_table.png

library(dplyr)
library(tibble)
library(gt)

out_path <- "graphics/week14_cfp_bracket_preview/field_table.png"
dir.create(dirname(out_path), recursive = TRUE, showWarnings = FALSE)

ord <- function(n) paste0(n, ifelse(n %% 100 %in% 11:13, "th",
                     c("th", "st", "nd", "rd", rep("th", 6))[n %% 10 + 1]))

# --- 1. Data -------------------------------------------------------------------
field <- tribble(
  ~seed, ~team,         ~record, ~off_raw, ~off_adj, ~def_raw, ~def_adj, ~net_adj,
      1, "Georgia",     "12-1",         5,        2,        3,        3,        1,
      2, "Utah",        "13-0",         6,        5,       28,       12,        5,
      3, "Notre Dame",  "11-1",         3,        4,       14,        2,        2,
      4, "Wake Forest", "12-1",         1,        3,       13,        4,        3,
      5, "Texas",       "10-3",       114,       58,        7,        6,       15,
      6, "Tennessee",   "10-2",        97,       76,        1,        5,       19,
      7, "Miami",       "11-2",         2,        1,       75,       41,        4,
      8, "BYU",         "10-2",        34,       33,       43,       35,       22,
      9, "Indiana",     "11-2",        36,       34,       10,        8,       11,
     10, "Texas Tech",  "11-2",        48,       48,       37,       23,       23,
     11, "Iowa",        "10-2",        38,       53,       15,        7,       16,
     12, "Boise State", "11-2",         9,       22,      120,       93,       44
) |>
  mutate(group = ifelse(seed <= 4, "First-round bye", "Playing in the first round"))
print(as.data.frame(field))

rank_cols <- c("off_raw", "off_adj", "def_raw", "def_adj", "net_adj")
adj_cols  <- c("off_adj", "def_adj", "net_adj")

TOP_CUT <- 10   # green: 10th or better
BAD_CUT <- 50   # red: 50th or worse

tbl_df <- field |>
  mutate(across(all_of(rank_cols), ord, .names = "{.col}_txt"))

# --- 2. Table ------------------------------------------------------------------
fill_good <- "#E8F5E9"; text_good <- "#2E7D32"
fill_bad  <- "#FFEBEE"; text_bad  <- "#C62828"

tbl <- tbl_df |>
  select(group, seed, team, record, ends_with("_txt")) |>
  gt(groupname_col = "group") |>
  tab_header(
    title    = md("**The Field, Adjusted For Schedule**"),
    subtitle = md("EPA ranks for the 12 playoff teams, before and after accounting for who they played. In the adjusted columns, green is 10th or better and red is 50th or worse.")
  ) |>
  cols_label(
    seed = "Seed", team = "Team", record = "Record",
    off_raw_txt = "Raw", off_adj_txt = "Adjusted",
    def_raw_txt = "Raw", def_adj_txt = "Adjusted",
    net_adj_txt = "Adjusted"
  ) |>
  tab_spanner(label = "Offense", columns = c(off_raw_txt, off_adj_txt)) |>
  tab_spanner(label = "Defense", columns = c(def_raw_txt, def_adj_txt)) |>
  tab_spanner(label = "Net", columns = net_adj_txt) |>
  cols_align("center", columns = c(seed, record, ends_with("_txt"))) |>
  cols_align("left", columns = team) |>
  cols_width(seed ~ px(55), team ~ px(140), record ~ px(75),
             everything() ~ px(95)) |>
  tab_style(cell_text(weight = "bold"), cells_body(columns = team)) |>
  tab_style(cell_text(weight = "bold"), cells_row_groups()) |>
  tab_style(cell_text(color = "#888888"),
            cells_body(columns = c(off_raw_txt, def_raw_txt))) |>
  tab_style(cell_borders(sides = "left", color = "#BBBBBB", weight = px(1)),
            list(cells_body(columns = c(off_raw_txt, def_raw_txt, net_adj_txt)),
                 cells_column_labels(columns = c(off_raw_txt, def_raw_txt, net_adj_txt))))

for (col in adj_cols) {
  txt_col <- paste0(col, "_txt")
  tbl <- tbl |>
    tab_style(
      list(cell_fill(fill_good), cell_text(color = text_good, weight = "bold")),
      cells_body(columns = all_of(txt_col),
                 rows = seed %in% field$seed[field[[col]] <= TOP_CUT])) |>
    tab_style(
      list(cell_fill(fill_bad), cell_text(color = text_bad, weight = "bold")),
      cells_body(columns = all_of(txt_col),
                 rows = seed %in% field$seed[field[[col]] >= BAD_CUT]))
}

tbl <- tbl |>
  tab_footnote(
    "Each game's EPA per play minus what that opponent normally allows (or produces), averaged over FBS games. A one-step correction, not iterative.",
    locations = cells_column_labels(columns = off_adj_txt)
  ) |>
  tab_footnote(
    "Adjusted offense minus adjusted defense allowed.",
    locations = cells_column_spanners(spanners = "Net")
  ) |>
  tab_source_note(md("**TheMerrittocracy** \u00b7 Data via cfbfastR / College Football Data API, through championship weekend. Garbage time excluded. Ranks out of 138 FBS teams.")) |>
  tab_options(
    table.font.size = px(13), heading.title.font.size = px(18),
    heading.subtitle.font.size = px(12), column_labels.font.size = px(11),
    data_row.padding = px(5), source_notes.font.size = px(9),
    footnotes.font.size = px(9),
    table.border.top.color = "#222222",
    heading.border.bottom.color = "#222222",
    column_labels.border.bottom.color = "#666666",
    table_body.border.bottom.color = "#222222",
    row_group.background.color = "#F5F5F5"
  )

gtsave(tbl, out_path, vwidth = 800)
cat("wrote", out_path, "\n")
