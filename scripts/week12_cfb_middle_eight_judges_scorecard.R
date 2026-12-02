# week12_cfb_middle_eight_judges_scorecard.R
#
# Hero graphic for "What We've Got Here Is Failure To Communicate."
# (cfb-season, 2026-11-29): every opponent on each of the eight schedules,
# placed by that opponent's current win percentage. The two best and two worst
# are "thrown out by the judges" (grey X); the middle games that count are
# filled dots, blue for a win and red for a loss.
#
# Expected result (written before building):
#   - Alabama's two thrown-out best opponents (Georgia, Tennessee) are both
#     losses, and its middle is all blue.
#   - Iowa's thrown-out low end includes 0-11 Northern Illinois at the far
#     left; Northern Iowa (FCS) stays in the middle.
#   - BYU's thrown-out high end is 12-0 Utah and Notre Dame.
#
# Data: cfbfastR / College Football Data API (CFBD_API_KEY from the
# environment), 2026 regular season, completed games only. Opponents are
# ranked by current record, ties broken by SP+ (FCS opponents set to -25).
# Dot position is the opponent's current win %, all games included.
#
# Packages: cfbfastR, dplyr, ggplot2, ggrepel
# Output: graphics/week12_cfb_middle_eight/judges_scorecard.png

library(cfbfastR)
library(dplyr)
library(ggplot2)
library(ggrepel)

out_path <- "graphics/week12_cfb_middle_eight/judges_scorecard.png"
dir.create(dirname(out_path), recursive = TRUE, showWarnings = FALSE)

# --- 1. Data ------------------------------------------------------------------
games <- cfbd_game_info(2026, season_type = "regular") |>
  as.data.frame() |>
  as_tibble() |>
  filter(completed, !is.na(home_points)) |>
  distinct(game_id, .keep_all = TRUE)

long <- bind_rows(
  games |> transmute(team = home_team, opp = away_team, pf = home_points, pa = away_points),
  games |> transmute(team = away_team, opp = home_team, pf = away_points, pa = home_points)
)

rec <- long |> group_by(team) |> summarise(w = sum(pf > pa), l = sum(pf < pa), .groups = "drop")
sp  <- cfbd_ratings_sp(2026) |> as.data.frame() |> select(team, rating)

# Rows top to bottom in the article's tier order (hardest middle first)
teams <- c("Texas", "Oregon", "Alabama", "Indiana", "Iowa", "Texas Tech", "BYU", "Tennessee")

trimmed <- bind_rows(lapply(teams, function(tm) {
  long |>
    filter(team == tm) |>
    left_join(rec, by = c("opp" = "team")) |>
    left_join(sp, by = c("opp" = "team")) |>
    mutate(rating = coalesce(rating, -25), opp_wp = w / (w + l)) |>
    arrange(desc(opp_wp), desc(rating)) |>
    mutate(rk = row_number(),
           status = case_when(rk <= 2 | rk > n() - 2 ~ "Thrown out",
                              pf > pa ~ "Counted: win",
                              TRUE    ~ "Counted: loss"))
})) |>
  mutate(team = factor(team, levels = rev(teams)))

# Opponents with the same record would sit on top of each other: split them
# vertically within the team's row so every game is visible.
trimmed <- trimmed |>
  group_by(team, opp_wp) |>
  mutate(y = as.numeric(team) + (row_number() - (n() + 1) / 2) * 0.19) |>
  ungroup()

print(trimmed |> filter(status == "Thrown out") |>
        select(team, opp, w, l, pf, pa) |> as.data.frame())

# Middle opponent win % (excluding the game vs. the team), shown at the right
mid_lbl <- trimmed |>
  filter(status != "Thrown out") |>
  mutate(ow = w - (pa > pf), ol = l - (pf > pa)) |>
  group_by(team) |>
  summarise(mid = sum(ow) / (sum(ow) + sum(ol)), .groups = "drop") |>
  mutate(lbl = sub("^0", "", sprintf("%.3f", mid)))

# A few thrown-out opponents worth naming
callouts <- trimmed |>
  filter(status == "Thrown out",
         (team == "Alabama" & opp %in% c("Georgia", "Tennessee")) |
         (team == "BYU" & opp %in% c("Utah", "Notre Dame")) |
         (team == "Iowa" & opp == "Northern Illinois")) |>
  mutate(lbl = sprintf("%s %d-%d", opp, w, l))

# --- 2. Palette (house light theme) -------------------------------------------
col_bg      <- "#FFFFFF"
col_grid    <- "#EEEEEE"
col_text    <- "#1A1A1A"
col_subtext <- "#666666"
col_blue    <- "#3A7CA5"
col_red     <- "#C0392B"
col_gold    <- "#B8860B"
col_out     <- "#A0A0A0"

theme_merrittocracy_light <- function(base_size = 12) {
  theme_minimal(base_size = base_size) +
    theme(
      plot.background    = element_rect(fill = col_bg, color = NA),
      panel.background   = element_rect(fill = col_bg, color = NA),
      panel.grid.major.x = element_line(color = col_grid, linewidth = 0.4),
      panel.grid.major.y = element_line(color = "#F4F4F4", linewidth = 6),
      panel.grid.minor   = element_blank(),
      axis.text          = element_text(color = col_subtext, size = 9),
      axis.text.y        = element_text(color = col_text, size = 11, face = "bold"),
      axis.title         = element_text(color = col_text, size = 10),
      plot.title         = element_text(color = col_text, face = "bold",
                                        size = 15, margin = margin(b = 4)),
      plot.subtitle      = element_text(color = col_subtext, size = 10,
                                        margin = margin(b = 8)),
      plot.caption       = element_text(color = col_subtext, size = 8,
                                        hjust = 0, margin = margin(t = 10)),
      legend.position    = "top",
      legend.justification = "left",
      legend.title       = element_blank(),
      legend.text        = element_text(color = col_text, size = 9),
      plot.margin        = margin(14, 20, 10, 14)
    )
}

# --- 3. Plot ------------------------------------------------------------------
set.seed(42)
legend_order <- c("Counted: win", "Counted: loss", "Thrown out")

p <- ggplot(trimmed, aes(opp_wp, y)) +
  geom_point(aes(color = status, shape = status, size = status), stroke = 1.1) +
  # White halo behind the text so no gridline runs through it
  geom_text_repel(
    data = callouts, aes(x = opp_wp, y = y, label = lbl),
    size = 2.8, color = col_subtext, bg.color = col_bg, bg.r = 0.25, seed = 42,
    nudge_y = 0.45, direction = "x", min.segment.length = 0,
    segment.color = "#BBBBBB", segment.size = 0.3, box.padding = 0.15
  ) +
  geom_text(data = mid_lbl, aes(x = 1.08, y = as.numeric(team), label = lbl),
            inherit.aes = FALSE, color = col_gold, fontface = "bold", size = 3.4) +
  annotate("text", x = 1.08, y = length(teams) + 0.65, label = "Middle\nopp. win %",
           color = col_gold, size = 2.7, lineheight = 0.9, fontface = "bold") +
  scale_color_manual(breaks = legend_order,
                     values = c("Counted: win" = col_blue, "Counted: loss" = col_red,
                                "Thrown out" = col_out)) +
  scale_shape_manual(breaks = legend_order,
                     values = c("Counted: win" = 16, "Counted: loss" = 16, "Thrown out" = 4)) +
  scale_size_manual(breaks = legend_order,
                    values = c("Counted: win" = 3.2, "Counted: loss" = 3.2, "Thrown out" = 2.8)) +
  scale_x_continuous(limits = c(-0.02, 1.13), breaks = seq(0, 1, 0.25),
                     labels = function(x) sub("^0", "", sprintf("%.3f", x))) +
  scale_y_continuous(breaks = seq_along(teams), labels = rev(teams),
                     limits = c(0.5, length(teams) + 0.95), expand = c(0, 0)) +
  labs(
    title    = "The East German judge has been removed",
    subtitle = "Every opponent, placed by its current win %. The two best and two worst on each schedule are thrown out (X).",
    x        = "Opponent's current win percentage",
    y        = NULL,
    caption  = "TheMerrittocracy  |  Data via cfbfastR / College Football Data API. Opponents ranked by record, ties broken by SP+.\nGames through Friday, Nov. 27; Iowa, Texas and Texas Tech have played 12 games, the other five 11."
  ) +
  theme_merrittocracy_light()

# --- 4. Save ------------------------------------------------------------------
ggsave(out_path, p, width = 1200 / 150, height = 800 / 150, dpi = 150, bg = col_bg)
cat("wrote", out_path, "\n")
