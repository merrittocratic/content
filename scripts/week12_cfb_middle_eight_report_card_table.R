# week12_cfb_middle_eight_report_card_table.R
#
# Report-card table for "What We've Got Here Is Failure To Communicate."
# (cfb-season, 2026-11-29): each of the eight teams' full schedule vs. the
# middle of it (two best and two worst opponents dropped), grouped into the
# article's three schedule tiers.
#
# Expected result (written before building):
#   - Texas (.639, 7th in FBS) and Oregon (.634) top the middle tier list;
#     Alabama and Indiana tie at .589.
#   - Iowa has the biggest jump, 92nd to 53rd; Tennessee (55th to 71st) and
#     BYU (45th to 57th) are the schedules the trim hurts.
#   - Alabama's .398 middle net EPA is the high, BYU's .043 the low.
#
# Data: cfbfastR / College Football Data API (CFBD_API_KEY from the
# environment), 2026 regular season, completed games only. Opponents are
# ranked by current record, ties broken by SP+ (FCS opponents set to -25);
# the two best and two worst are dropped. Opponent win % excludes games against
# the team itself and is pooled (total wins / total games). Middle net EPA per
# play (garbage time excluded) is from the storyline packet pull of Friday
# night, Nov. 27, the same numbers the article uses.
#
# Packages: cfbfastR, dplyr, gt
# Output: graphics/week12_cfb_middle_eight/report_card_table.png

library(cfbfastR)
library(dplyr)
library(gt)

out_path <- "graphics/week12_cfb_middle_eight/report_card_table.png"
dir.create(dirname(out_path), recursive = TRUE, showWarnings = FALSE)

# --- 1. Games, records, SP+ ---------------------------------------------------
games <- cfbd_game_info(2026, season_type = "regular") |>
  as.data.frame() |>
  as_tibble() |>
  filter(completed, !is.na(home_points)) |>
  distinct(game_id, .keep_all = TRUE)

long <- bind_rows(
  games |> transmute(team = home_team, div = home_division, opp = away_team,
                     pf = home_points, pa = away_points),
  games |> transmute(team = away_team, div = away_division, opp = home_team,
                     pf = away_points, pa = home_points)
)

rec <- long |> group_by(team) |> summarise(w = sum(pf > pa), l = sum(pf < pa), .groups = "drop")

sp <- cfbd_ratings_sp(2026) |> as.data.frame() |> select(team, rating, ranking)

# --- 2. Trim each team's schedule ---------------------------------------------
trim_schedule <- function(tm) {
  long |>
    filter(team == tm) |>
    left_join(rec, by = c("opp" = "team")) |>
    left_join(sp, by = c("opp" = "team")) |>
    mutate(ow = w - (pa > pf), ol = l - (pf > pa),      # drop the game vs. tm
           rating = coalesce(rating, -25)) |>
    arrange(desc(w / (w + l)), desc(rating)) |>
    mutate(rk = row_number(), mid = rk > 2 & rk <= n() - 2)
}

summarise_team <- function(tm) {
  trim_schedule(tm) |>
    summarise(
      team     = tm,
      record   = sprintf("%d-%d", sum(pf > pa), sum(pf < pa)),
      full_wp  = sum(ow) / (sum(ow) + sum(ol)),
      mid_wp   = sum(ow[mid]) / (sum(ow[mid]) + sum(ol[mid])),
      mid_rec  = sprintf("%d-%d", sum(pf > pa & mid), sum(pf < pa & mid)),
      mid_marg = mean((pf - pa)[mid]),
      mid_ww   = sum(pf > pa & w > l & mid),
      sp25     = sum(pf > pa & !is.na(ranking) & ranking <= 25)
    )
}

fbs <- long |> filter(div == "fbs") |> distinct(team) |> pull(team)
all_fbs <- bind_rows(lapply(fbs, summarise_team)) |>
  mutate(full_rk = rank(-full_wp, ties.method = "min"),
         mid_rk  = rank(-mid_wp,  ties.method = "min"))

# --- 3. The eight -------------------------------------------------------------
cfp     <- c(Texas = 3, Tennessee = 5, Alabama = 6, BYU = 10, `Texas Tech` = 11,
             Oregon = 12, Iowa = 13, Indiana = 14)              # Nov. 24 release
net_epa <- c(Alabama = .398, Iowa = .211, `Texas Tech` = .186, Indiana = .167,
             Tennessee = .165, Oregon = .124, Texas = .099, BYU = .043)
tiers <- c(Texas = "Hardest middles", Oregon = "Hardest middles",
           Alabama = "The middle tier", Indiana = "The middle tier",
           Iowa = "The lower group", `Texas Tech` = "The lower group",
           BYU = "The lower group", Tennessee = "The lower group")

fmt_wp <- function(x) sub("^0", "", sprintf("%.3f", x))
ord <- function(n) paste0(n, ifelse(n %% 100 %in% 11:13, "th",
                     c("th", "st", "nd", "rd", rep("th", 6))[n %% 10 + 1]))

tbl_df <- all_fbs |>
  filter(team %in% names(tiers)) |>
  mutate(
    tier     = tiers[team],
    order    = match(team, names(tiers)),
    team_lbl = sprintf("%s (%d)", team, cfp[team]),
    full_txt = sprintf("%s (%s)", fmt_wp(full_wp), ord(full_rk)),
    mid_txt  = sprintf("%s (%s)", fmt_wp(mid_wp), ord(mid_rk)),
    move     = full_rk - mid_rk,
    move_txt = ifelse(move > 0, sprintf("+%d", move), as.character(move)),
    marg_txt = sprintf("%+.1f", mid_marg),
    epa      = net_epa[team],
    epa_txt  = fmt_wp(epa)
  ) |>
  arrange(order) |>
  select(tier, team_lbl, record, full_txt, mid_txt, move, move_txt,
         mid_rec, marg_txt, epa, epa_txt, mid_ww, sp25)

print(as.data.frame(tbl_df))

# --- 4. Table -----------------------------------------------------------------
fill_good <- "#E8F5E9"; text_good <- "#2E7D32"
fill_bad  <- "#FFEBEE"; text_bad  <- "#C62828"

tbl <- tbl_df |>
  gt(groupname_col = "tier") |>
  cols_hide(c(move, epa)) |>
  tab_header(
    title    = md("**What's Left After The Trim**"),
    subtitle = md("Each team's two best and two worst opponents thrown out. CFP rank in parentheses.")
  ) |>
  cols_label(
    team_lbl = "Team", record = "Record",
    full_txt = "Full", mid_txt = "Middle", move_txt = "Spots moved",
    mid_rec = "Record", marg_txt = "Avg margin", epa_txt = "Net EPA/play",
    mid_ww = "Wins vs. winning teams", sp25 = "Wins vs. SP+ top 25"
  ) |>
  tab_spanner(label = "Opponent win % (FBS rank)", columns = c(full_txt, mid_txt, move_txt)) |>
  tab_spanner(label = "Middle games only", columns = c(mid_rec, marg_txt, epa_txt, mid_ww)) |>
  tab_spanner(label = "Full season", columns = sp25) |>
  cols_align("center", columns = -team_lbl) |>
  cols_align("left", columns = team_lbl) |>
  tab_style(cell_text(weight = "bold"), cells_body(columns = team_lbl)) |>
  tab_style(cell_text(weight = "bold"), cells_row_groups()) |>
  tab_style(list(cell_fill(fill_good), cell_text(color = text_good, weight = "bold")),
            cells_body(columns = move_txt, rows = move >= 20)) |>
  tab_style(list(cell_fill(fill_bad), cell_text(color = text_bad, weight = "bold")),
            cells_body(columns = move_txt, rows = move <= -10)) |>
  tab_style(list(cell_fill(fill_good), cell_text(color = text_good, weight = "bold")),
            cells_body(columns = epa_txt, rows = epa == max(epa))) |>
  tab_style(list(cell_fill(fill_bad), cell_text(color = text_bad, weight = "bold")),
            cells_body(columns = epa_txt, rows = epa == min(epa))) |>
  tab_footnote(
    "Iowa, Texas and Texas Tech have played 12 games (middle of eight, through Friday, Nov. 27); the other five have played 11 (middle of seven).",
    locations = cells_column_spanners(spanners = "Middle games only")
  ) |>
  tab_footnote(
    "Opponents ranked by current record, ties broken by SP+. Excludes games against the team itself.",
    locations = cells_column_spanners(spanners = "Opponent win % (FBS rank)")
  ) |>
  tab_footnote(
    "Offensive minus defensive EPA per play, garbage time excluded. Iowa, Alabama, Texas Tech and Indiana have an FCS opponent in their middle.",
    locations = cells_column_labels(columns = epa_txt)
  ) |>
  tab_source_note(md("**TheMerrittocracy** · Data via cfbfastR / College Football Data API. CFP ranks from the Nov. 24 release.")) |>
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

gtsave(tbl, out_path, vwidth = 1000)
cat("wrote", out_path, "\n")
