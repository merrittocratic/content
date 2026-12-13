# week14_cfp_bracket_preview_layoff_chart.R
#
# Hero graphic for "Well, We're Waiting!" (cfb-season, 2026-12-13): days off
# before the quarterfinal for every first-round bye team in the 12-team
# playoff, next to the days off for the team it played.
#
# Expected result (written before building):
#   - The eight bye teams from 2024 and 2025 all sit at 25 or 26 days, against
#     opponents at 10 to 13 days. Seven of the eight rows are losses; Indiana
#     in 2025 is the only win.
#   - Of this year's four, Utah (25) and Georgia and Wake Forest (27 each) sit
#     about where every earlier bye team did.
#   - Notre Dame is alone at 34 days, a week past the previous longest wait
#     (26), with the widest rest gap on the chart (21 days over Iowa).
#
# Data: 2024 and 2025 rows are from the rest-history packet used in the
# article (College Football Data API). 2026 days off are computed from game
# dates: Notre Dame last played Nov. 28; Georgia, Utah and Wake Forest played
# title games Dec. 5; first-round games are Dec. 18 (BYU-Indiana) and Dec. 19;
# quarterfinals are Dec. 30 (Fiesta, Utah) and Jan. 1 (Cotton, Rose, Peach).
# 2026 opponents are the article's first-round picks. Nothing is fetched here.
#
# Packages: ggplot2, dplyr, tibble
# Output: graphics/week14_cfp_bracket_preview/layoff_chart.png (1200x800px)

library(ggplot2)
library(dplyr)
library(tibble)

out_path <- "graphics/week14_cfp_bracket_preview/layoff_chart.png"
dir.create(dirname(out_path), recursive = TRUE, showWarnings = FALSE)

# --- 1. Data -------------------------------------------------------------------
games <- tribble(
  ~season, ~bye,            ~opp,         ~bye_days, ~opp_days, ~result,
  2024,    "Boise State",   "Penn State",        25,        10, "L 14-31",
  2024,    "Arizona State", "Texas",             25,        11, "L 31-39",
  2024,    "Oregon",        "Ohio State",        25,        11, "L 21-41",
  2024,    "Georgia",       "Notre Dame",        26,        13, "L 10-23",
  2025,    "Ohio State",    "Miami",             25,        11, "L 14-24",
  2025,    "Indiana",       "Alabama",           26,        13, "W 38-3",
  2025,    "Georgia",       "Ole Miss",          26,        12, "L 34-39",
  2025,    "Texas Tech",    "Oregon",            26,        12, "L 0-23",
  2026,    "Utah",          "Miami",             25,        11, "Dec. 30",
  2026,    "Georgia",       "Indiana",           27,        14, "Jan. 1",
  2026,    "Wake Forest",   "Texas",             27,        13, "Jan. 1",
  2026,    "Notre Dame",    "Iowa",              34,        13, "Jan. 1"
)

# Rows run top to bottom; one blank row (y = 5) separates this year's four.
games <- games |>
  mutate(
    y = c(13:6, 4:1),
    status = case_when(
      season == 2026           ~ "pending",
      startsWith(result, "W")  ~ "win",
      TRUE                     ~ "loss"
    ),
    row_label = as.character(season),
    opp_label = paste0(opp, "   ", opp_days),
    bye_label = paste0(bye_days, "   ", bye),
    is_nd = bye == "Notre Dame"
  )
print(as.data.frame(games))

PREV_MAX <- max(games$bye_days[games$season < 2026])   # 26

# --- 2. Palette and theme (house light theme) ----------------------------------
col_bg      <- "#FFFFFF"
col_grid    <- "#EEEEEE"
col_text    <- "#1A1A1A"
col_subtext <- "#666666"
col_win     <- "#3A7CA5"   # steel blue
col_loss    <- "#C0392B"   # red
col_pending <- "#B8860B"   # dark goldenrod
status_cols <- c(win = col_win, loss = col_loss, pending = col_pending)

theme_merrittocracy_light <- function(base_size = 12) {
  theme_minimal(base_size = base_size) +
    theme(
      plot.background    = element_rect(fill = col_bg, color = NA),
      panel.background   = element_rect(fill = col_bg, color = NA),
      panel.grid.major.x = element_blank(),
      axis.ticks.x       = element_line(color = col_subtext, linewidth = 0.3),
      axis.line.x        = element_line(color = col_subtext, linewidth = 0.3),
      panel.grid.major.y = element_blank(),
      panel.grid.minor   = element_blank(),
      axis.text.x        = element_text(color = col_subtext, size = 9),
      axis.text.y        = element_text(color = col_text, size = 9.5),
      axis.title         = element_text(color = col_text, size = 10),
      plot.title         = element_text(color = col_text, face = "bold",
                                        size = 15, margin = margin(b = 4)),
      plot.subtitle      = element_text(color = col_subtext, size = 10,
                                        margin = margin(b = 10)),
      plot.caption       = element_text(color = col_subtext, size = 8,
                                        hjust = 0, margin = margin(t = 10)),
      plot.title.position = "plot",
      plot.caption.position = "plot",
      legend.position    = "none",
      plot.margin        = margin(14, 20, 10, 14)
    )
}

# --- 3. Plot -------------------------------------------------------------------
# No vertical gridlines or reference lines: every number label sits in open
# space, so nothing can cross a label.
RESULT_X <- 43.5   # fixed column for the result text, right of every label

p <- ggplot(games) +
  geom_segment(aes(x = opp_days, xend = bye_days, y = y, yend = y,
                   color = status), linewidth = 1.1, alpha = 0.55) +
  geom_point(aes(x = opp_days, y = y, color = status),
             shape = 21, fill = col_bg, size = 3.2, stroke = 1.1) +
  geom_point(aes(x = bye_days, y = y, color = status), size = 3.8) +
  # days labels sit outside the two dots, never on the connecting line
  geom_text(aes(x = opp_days - 0.9, y = y, label = opp_label),
            hjust = 1, size = 3.1, color = col_subtext) +
  geom_text(aes(x = bye_days + 0.9, y = y, label = bye_label, color = status),
            hjust = 0, size = 3.3, fontface = "bold") +
  geom_text(aes(x = RESULT_X, y = y, label = result, color = status),
            hjust = 0, size = 3.2, fontface = "bold") +
  annotate("text", x = 1, y = 5, hjust = 0, size = 3.1, fontface = "italic",
           color = col_pending,
           label = "This year, with my first-round picks as the opponents") +
  scale_color_manual(values = status_cols) +
  scale_y_continuous(breaks = games$y, labels = games$row_label,
                     limits = c(0.4, 13.8), expand = c(0, 0)) +
  scale_x_continuous(breaks = seq(10, 35, 5), limits = c(1, 49),
                     expand = c(0, 0)) +
  labs(
    title    = "Nobody Has Waited This Long",
    subtitle = paste0(
      "Days off before the quarterfinal for every first-round bye team in the ",
      "12-team playoff (filled dot,\nnamed on the right) and for the team it played (open dot, named on the left). ",
      "\nBye teams are 1-7. Notre Dame will sit 34 days, eight more than any bye team before it."),
    x = "Days since previous game", y = NULL,
    caption = paste0(
      "TheMerrittocracy \u00b7 Data via College Football Data API. ",
      "2026 days off are from scheduled game dates; 2026 opponents are ",
      "projected, not set.")
  ) +
  theme_merrittocracy_light()

ggsave(filename = out_path, plot = p,
       width = 1200 / 150, height = 800 / 150, dpi = 150)
cat("wrote", out_path, "\n")
