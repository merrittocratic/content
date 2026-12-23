# cfp_first_round_gap_dumbbell.R
# Projected vs. actual per-play gap, CFP first round ("Life Finds A Way.")
# Output: graphics/cfp_first_round_wrap/gap_dumbbell.png (1200x800, 150 dpi, white background)
# Gap = adjusted-method projection vs. game EPA per play, signed so that positive
# favors the side the preview's method leaned to. Numbers from the Dec. 2026 data packet.
# Run from the repo root: Rscript scripts/cfp_first_round_gap_dumbbell.R

library(ggplot2)
library(dplyr)

# --- Palette (white theme) ----------------------------------------------------
col_bg      <- "#FFFFFF"
col_text    <- "#1A1A1A"
col_subtext <- "#666666"
col_line    <- "#B5B5B5"
col_win     <- "#2E7D32"
col_loss    <- "#C0392B"

# --- Data ---------------------------------------------------------------------
# proj / actual: gap favoring the side the method leaned to (leaned_won: did that side win?)
games <- tibble::tribble(
  ~y, ~label,                                                       ~proj,  ~actual, ~leaned_won,
  4,  "Texas vs. Boise State\nleaned Texas, won 44-18",              0.145,   0.267,  TRUE,
  3,  "Iowa vs. Tennessee\nleaned Iowa, won 25-24",                  0.023,  -0.277,  TRUE,
  2,  "Miami vs. Texas Tech\nleaned Miami, won 35-33 (2OT)",         0.206,  -0.081,  TRUE,
  1,  "Indiana vs. BYU\nleaned Indiana, lost 31-21",                 0.090,   0.014,  FALSE
) |>
  mutate(result_col = ifelse(leaned_won, col_win, col_loss))

fmt_gap <- function(x) sub("^([+-])0\\.", "\\1.", sprintf("%+.3f", x))

# --- Plot ---------------------------------------------------------------------
p <- ggplot(games) +
  # zero line drawn in pieces that stop below each row's value labels, so it never crosses text
  geom_segment(aes(x = 0, xend = 0, y = y - 0.5, yend = y + 0.17), color = col_text, linewidth = 0.5) +
  geom_segment(aes(x = proj, xend = actual, y = y, yend = y),
               color = col_line, linewidth = 1.4) +
  geom_point(aes(x = proj, y = y), shape = 21, fill = "white",
             color = col_subtext, size = 5, stroke = 1.4) +
  geom_point(aes(x = actual, y = y, color = result_col), size = 5.5) +
  scale_color_identity() +
  # value labels sit above their own dot
  geom_label(aes(x = proj, y = y + 0.30, label = fmt_gap(proj)),
             fill = "white", color = col_subtext, linewidth = 0,
             label.padding = unit(0.12, "lines"), size = 3.4) +
  geom_label(aes(x = actual, y = y + 0.30, label = fmt_gap(actual), color = result_col),
             fill = "white", linewidth = 0,
             label.padding = unit(0.12, "lines"), size = 3.6, fontface = "bold") +
  annotate("text", x = -0.30, y = 4.78, label = "Other side better per play",
           hjust = 0, size = 3.2, color = col_subtext) +
  annotate("text", x = 0.30, y = 4.78, label = "Leaned-to side better per play",
           hjust = 1, size = 3.2, color = col_subtext) +
  scale_x_continuous(limits = c(-0.32, 0.32), breaks = seq(-0.3, 0.3, 0.1),
                     labels = function(x) ifelse(abs(x) < 1e-9, "0", fmt_gap(x))) +
  scale_y_continuous(breaks = games$y, labels = games$label, limits = c(0.5, 5)) +
  labs(
    title    = "Three Winners Had The Worse Per-Play Game",
    subtitle = paste0("Hollow dot: the gap the method projected. Solid dot: the gap the game produced.\n",
                      "Green: the side the method leaned to won. Red: it lost."),
    x        = "EPA per play gap, favoring the side the method leaned to",
    y        = NULL,
    caption  = paste0("TheMerrittocracy - Data via cfbfastR, 2026 season. EPA excludes garbage time. ",
                      "Miami-Texas Tech is regulation only (overtime plays carry no EPA).")
  ) +
  theme_minimal(base_size = 12) +
  theme(
    plot.background    = element_rect(fill = col_bg, color = NA),
    panel.background   = element_rect(fill = col_bg, color = NA),
    panel.grid         = element_blank(),
    axis.text.x        = element_text(color = col_subtext, size = 9),
    axis.text.y        = element_text(color = col_text, size = 9.5, hjust = 0, lineheight = 1.15),
    axis.title.x       = element_text(color = col_text, size = 10, margin = margin(t = 8)),
    plot.title         = element_text(color = col_text, face = "bold", size = 16,
                                      margin = margin(b = 4)),
    plot.subtitle      = element_text(color = col_subtext, size = 10, margin = margin(b = 10)),
    plot.caption       = element_text(color = col_subtext, size = 8, hjust = 0,
                                      margin = margin(t = 10)),
    plot.title.position   = "plot",
    plot.caption.position = "plot",
    plot.margin        = margin(14, 20, 10, 14)
  )

# --- Save ---------------------------------------------------------------------
out_dir <- file.path("graphics", "cfp_first_round_wrap")
if (!dir.exists(out_dir)) dir.create(out_dir, recursive = TRUE)
out_file <- file.path(out_dir, "gap_dumbbell.png")
ggsave(out_file, p, width = 1200 / 150, height = 800 / 150, dpi = 150, bg = col_bg)
message("Saved ", out_file)
