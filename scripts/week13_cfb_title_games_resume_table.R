# week13_cfb_title_games_resume_table.R
#
# Side-by-side resume table for "Help Me, Obi-Wan Kenobi. You're My Only Hope."
# (cfb-season, 2026-12-06): the three teams nearest the playoff line that are
# in (Wake Forest, Texas Tech, Iowa) against the first two out (USC, Alabama).
#
# Expected result (written before building):
#   - Resume rows are shaded by win percentage (worst loss by margin): Alabama
#     is worst vs. SP+ top 40 (2-3), vs. winning teams (4-3) and in one-score
#     games (0-2); Wake Forest is worst vs. the CFP top 25 (0-1); Texas Tech is
#     best in all four of those rows (USC ties it at 3-0 in one-score games).
#   - Ratings and profile rows:
#   - Texas Tech is best of the five in no comparable row, and worst in points
#     allowed (59th) and turnover margin (0).
#   - Wake Forest is best in SP+ (3rd), net EPA (2nd), scoring (1st) and
#     turnover margin (+9), and worst in opponent win % (86th).
#   - Alabama is best in FPI (6th) and SRS (5th); Iowa is best in points
#     allowed (1st) and worst in scoring (60th).
#   - USC has the hardest schedule (9th) and the worst mark in all four ratings.
#
# Data: values are from the storyline packet pull of Dec. 1 (cfbfastR /
# College Football Data API, 2026 season through Week 13, CFP ranks from the
# Dec. 1 release), the same numbers the article uses. Nothing is fetched here.
#
# Packages: dplyr, gt
# Output: graphics/week13_cfb_title_games/resume_table.png

library(dplyr)
library(gt)

out_path <- "graphics/week13_cfb_title_games/resume_table.png"
dir.create(dirname(out_path), recursive = TRUE, showWarnings = FALSE)

teams <- c("wake", "tech", "iowa", "usc", "bama")

ord <- function(n) paste0(n, ifelse(n %% 100 %in% 11:13, "th",
                     c("th", "st", "nd", "rd", rep("th", 6))[n %% 10 + 1]))

# --- 1. Text rows (no best/worst shading) --------------------------------------
resume <- tribble(
  ~metric,              ~wake,   ~tech,   ~iowa,   ~usc,    ~bama,
  "Record",             "11-1",  "11-1",  "10-2",  "9-3",   "9-3",
  "vs. CFP top 25",     "0-1",   "2-0",   "2-1",   "3-3",   "1-3",
  "vs. SP+ top 40",     "2-1",   "4-0",   "4-1",   "4-3",   "2-3",
  "vs. winning teams",  "5-1",   "4-0",   "4-1",   "5-3",   "4-3",
  "One-score games",    "2-0",   "3-0",   "2-1",   "3-0",   "0-2",
  "Worst loss",         "by 13", "by 13", "by 17", "by 17", "by 16",
  "FCS games",          "1",     "1",     "1",     "0",     "1"
) |> mutate(group = "Resume")

# --- 2. Numeric rows (best of five green, worst red) ---------------------------
# higher = TRUE means a bigger number is better (only turnover margin).
nums <- tribble(
  ~group,               ~metric,           ~wake, ~tech, ~iowa, ~usc, ~bama, ~higher,
  "Ratings (FBS rank)", "SP+",                 3,    11,    13,   19,     9,  FALSE,
  "Ratings (FBS rank)", "FPI",                 8,    14,    15,   17,     6,  FALSE,
  "Ratings (FBS rank)", "SRS",                 8,    13,    11,   21,     5,  FALSE,
  "Ratings (FBS rank)", "Net EPA per play",    2,    26,    12,   36,    13,  FALSE,
  "Profile (FBS rank)", "Opponent win %",     86,    58,    80,    9,    21,  FALSE,
  "Profile (FBS rank)", "Points scored",       1,    11,    60,   33,    16,  FALSE,
  "Profile (FBS rank)", "Points allowed",      8,    59,     1,   53,    18,  FALSE,
  "Profile (FBS rank)", "Turnover margin",     9,     0,     3,    3,     6,  TRUE
)

fmt_num <- function(x, metric) {
  if (metric == "Turnover margin") ifelse(x == 0, "0", sprintf("%+d", as.integer(x)))
  else ord(as.integer(x))
}

num_txt <- nums |>
  rowwise() |>
  mutate(across(all_of(teams), ~ fmt_num(.x, metric))) |>
  ungroup() |>
  select(group, metric, all_of(teams))

tbl_df <- bind_rows(resume |> select(group, metric, all_of(teams)), num_txt)
print(as.data.frame(tbl_df))

# Best / worst cell per row (ties shade every tied cell).
mark_row <- function(metric, score) {
  tibble(metric = metric, team = teams,
         best = score == max(score), worst = score == min(score))
}

num_marks <- bind_rows(lapply(seq_len(nrow(nums)), function(i) {
  v <- unlist(nums[i, teams])
  mark_row(nums$metric[i], if (nums$higher[i]) v else -v)
}))

# Resume rows: W-L records score by win percentage, worst loss by margin
# (smaller is better). FCS games is left unshaded.
resume_score <- function(x) {
  if (all(grepl("^by ", x))) return(-as.numeric(sub("^by ", "", x)))
  wl <- do.call(rbind, lapply(strsplit(x, "-"), as.numeric))
  wl[, 1] / (wl[, 1] + wl[, 2])
}

resume_marks <- bind_rows(lapply(seq_len(nrow(resume)), function(i) {
  if (resume$metric[i] == "FCS games") return(NULL)
  mark_row(resume$metric[i], resume_score(unlist(resume[i, teams])))
}))

marks <- bind_rows(resume_marks, num_marks)
print(as.data.frame(marks |> filter(best | worst)))

# --- 3. Table -----------------------------------------------------------------
fill_good <- "#E8F5E9"; text_good <- "#2E7D32"
fill_bad  <- "#FFEBEE"; text_bad  <- "#C62828"

tbl <- tbl_df |>
  gt(groupname_col = "group") |>
  tab_header(
    title    = md("**On Either Side Of The Line**"),
    subtitle = md("The three teams nearest the playoff cut that are in, and the first two out. Green is the best of the five, red the worst.")
  ) |>
  cols_label(
    metric = "",
    wake = md("**Wake Forest**<br>CFP 7th (was 8th)"),
    tech = md("**Texas Tech**<br>CFP 9th (was 11th)"),
    iowa = md("**Iowa**<br>CFP 10th (was 13th)"),
    usc  = md("**USC**<br>CFP 12th (was 15th)"),
    bama = md("**Alabama**<br>CFP 13th (was 6th)")
  ) |>
  tab_spanner(label = "In the field", columns = c(wake, tech, iowa)) |>
  tab_spanner(label = "First two out", columns = c(usc, bama)) |>
  cols_align("center", columns = all_of(teams)) |>
  cols_align("left", columns = metric) |>
  cols_width(metric ~ px(170), everything() ~ px(140)) |>
  tab_style(cell_text(weight = "bold"), cells_body(columns = metric)) |>
  tab_style(cell_text(weight = "bold"), cells_row_groups()) |>
  tab_style(cell_borders(sides = "left", color = "#666666", weight = px(2)),
            list(cells_body(columns = usc), cells_column_labels(columns = usc)))

for (i in seq_len(nrow(marks))) {
  m <- marks[i, ]
  if (m$best) {
    tbl <- tbl |> tab_style(
      list(cell_fill(fill_good), cell_text(color = text_good, weight = "bold")),
      cells_body(columns = all_of(m$team), rows = metric == m$metric))
  }
  if (m$worst) {
    tbl <- tbl |> tab_style(
      list(cell_fill(fill_bad), cell_text(color = text_bad, weight = "bold")),
      cells_body(columns = all_of(m$team), rows = metric == m$metric))
  }
}

tbl <- tbl |>
  tab_footnote(
    "Records are shaded by win percentage and worst loss by margin; ties share the shading. FCS games is not shaded.",
    locations = cells_row_groups(groups = "Resume")
  ) |>
  tab_footnote(
    "SP+ is Bill Connelly's season-long, opponent-adjusted rating; FPI is ESPN's; SRS is point margin adjusted for schedule.",
    locations = cells_row_groups(groups = "Ratings (FBS rank)")
  ) |>
  tab_footnote(
    "Offensive minus defensive EPA per play, garbage time excluded, not opponent-adjusted. Rank out of 138.",
    locations = cells_body(columns = metric, rows = metric == "Net EPA per play")
  ) |>
  tab_footnote(
    "Opponents' combined win percentage; 1st is the hardest schedule. Rank out of 138.",
    locations = cells_body(columns = metric, rows = metric == "Opponent win %")
  ) |>
  tab_footnote(
    "Turnover margin is the season total, not a rank.",
    locations = cells_body(columns = metric, rows = metric == "Turnover margin")
  ) |>
  tab_source_note(md("**TheMerrittocracy** · Data via cfbfastR / College Football Data API, through Week 13. CFP ranks from the Dec. 1 release.")) |>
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

gtsave(tbl, out_path, vwidth = 920)
cat("wrote", out_path, "\n")
