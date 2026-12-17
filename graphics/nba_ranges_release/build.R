# Hero candidates for draft/nba_ranges_release.md (repo: nba-props)
# Run from the content repo root: Rscript graphics/nba_ranges_release/build.R
suppressPackageStartupMessages({
  library(ggplot2)
  library(dplyr)
  library(glue)
  library(scales)
  library(ggtext)
  library(ggrepel)
  library(patchwork)
  library(gt)
  library(gtExtras)
})

src <- "../nba-props/data/tidy_long"
out <- "graphics/nba_ranges_release"
rd <- function(f) read.csv(file.path(src, f), check.names = FALSE)

blue <- "#3A7CA5"; red <- "#C0392B"; gold <- "#B8860B"
ink <- "#1A1A1A"; sub <- "#666666"; grid <- "#EEEEEE"

theme_merrittocracy_light <- function(base_size = 12) {
  theme_minimal(base_size = base_size) +
    theme(
      plot.background  = element_rect(fill = "#FFFFFF", color = NA),
      panel.background = element_rect(fill = "#FFFFFF", color = NA),
      panel.grid.major = element_line(color = grid, linewidth = 0.4),
      panel.grid.minor = element_blank(),
      axis.text        = element_text(color = sub, size = 9),
      axis.title       = element_text(color = ink, size = 10),
      plot.title       = element_text(color = ink, face = "bold", size = 15,
                                      margin = margin(b = 4)),
      plot.subtitle    = element_text(color = sub, size = 10,
                                      margin = margin(b = 10),
                                      lineheight = 1.2),
      plot.caption     = element_text(color = sub, size = 8, hjust = 0,
                                      margin = margin(t = 10)),
      plot.title.position   = "plot",
      plot.caption.position = "plot",
      legend.position  = "none",
      plot.margin      = margin(14, 20, 10, 14)
    )
}

save_png <- function(p, name) {
  ggsave(file.path(out, name), p, width = 8, height = 800 / 150, dpi = 150,
         bg = "#FFFFFF")
}

# ---- 1. gt table: gap to the closing line (eda_catalog.md, entry F7) -------
gap <- data.frame(
  market = c("Points", "Rebounds", "Assists", "Threes made",
             "Points + rebounds", "Points + rebounds + assists"),
  early  = c(2.78, 1.86, 1.92, 0.37, 3.34, 3.89) / 100,
  tipoff = c(1.10, 0.75, 1.06, -0.18, 1.25, 1.32) / 100
)

tbl <- gap |>
  gt() |>
  cols_label(
    market = "Market",
    early  = "Early model (on the page)",
    tipoff = "Tip-off model (not on the page)"
  ) |>
  tab_header(
    title = md("**How Far Behind Vegas?**"),
    subtitle = md("Extra average miss vs. the closing line. 0% is a tie; lower is better.")
  ) |>
  fmt_percent(columns = c(early, tipoff), decimals = 1, force_sign = TRUE) |>
  data_color(columns = c(early, tipoff), palette = c("#FFFFFF", "#F1B7AF"),
             domain = c(-0.002, 0.04)) |>
  tab_style(cell_text(color = "#2E7D32", weight = "bold"),
            cells_body(columns = tipoff, rows = tipoff < 0)) |>
  tab_source_note(md("Scored once on 2025-26 and 2026-27 through Dec. 3, on player-games that had a closing line.")) |>
  tab_source_note(md("**TheMerrittocracy** - nba-props test-season run, Dec. 4")) |>
  cols_align("center", columns = c(early, tipoff)) |>
  cols_width(market ~ px(230), early ~ px(150), tipoff ~ px(170)) |>
  tab_options(
    table.background.color = "#FFFFFF",
    table.font.size = px(14),
    heading.title.font.size = px(21),
    heading.subtitle.font.size = px(12),
    data_row.padding = px(9),
    source_notes.font.size = px(10),
    table.border.top.color = "#222222",
    heading.border.bottom.color = "#222222",
    table_body.border.bottom.color = "#222222"
  ) |>
  tab_style(cell_text(weight = "bold"), cells_column_labels())
gtsave(tbl, file.path(out, "candidate_1.png"), vwidth = 600, zoom = 2,
       expand = 12)

# ---- 2. Calibration: our own marks vs the sportsbook's line ----------------
fixed <- rd("pricecompare_fixed_marks.csv") |>
  filter(timing == "close", market == "all") |>
  transmute(bin, n, said = mean_chance, got = share_happened,
            set = "Marks we picked")
line <- rd("pricecompare_calibration.csv") |>
  filter(timing == "close", market == "all", chance == "ahead_B") |>
  transmute(bin, n, said = mean_chance, got = share_over,
            set = "The sportsbook's line")
# Bins under 200 rows are dropped at the line (too thin to read).
cal <- bind_rows(fixed, line) |> filter(n >= 200)
pts2 <- cal |> filter(bin == "60-70%")

p2 <- ggplot(cal, aes(said, got, color = set)) +
  geom_abline(slope = 1, intercept = 0, color = gold, linetype = "dashed",
              linewidth = 0.5) +
  geom_line(linewidth = 1) +
  geom_point(size = 2.6) +
  geom_point(data = pts2, size = 5, shape = 21, fill = "white", stroke = 1.6) +
  geom_label_repel(
    data = pts2,
    aes(label = glue("{set}\nsaid 60-70%, happened {percent(got, 0.1)}")),
    seed = 42, size = 3.3, fontface = "bold", label.size = 0,
    nudge_x = c(-0.24, 0.17), nudge_y = c(0.13, -0.16),
    min.segment.length = 0, segment.color = sub, point.padding = 0.4
  ) +
  annotate("text", x = 1.0, y = 0.72, label = "dashed: a perfect forecast",
           color = gold, size = 3, fontface = "italic", hjust = 1) +
  scale_color_manual(values = c("Marks we picked" = blue,
                                "The sportsbook's line" = red)) +
  scale_x_continuous(labels = percent, limits = c(0, 1),
                     breaks = seq(0, 1, 0.2)) +
  scale_y_continuous(labels = percent, limits = c(0, 1),
                     breaks = seq(0, 1, 0.2)) +
  labs(
    title = "Same Model, Same Season, Two Places to Stand",
    subtitle = "Stated chance vs. how often it happened. Blue: marks chosen without a line. Red: the book's line.",
    x = "Chance the early model gave", y = "How often it happened",
    caption = "2024-25, the season used to choose the model's inputs. All markets, closing snapshot. Bins under 200 rows not shown.\nTheMerrittocracy - nba-props"
  ) +
  theme_merrittocracy_light()
save_png(p2, "candidate_2.png")

# ---- 3. Injury report: how often each status played ------------------------
st <- rd("injhist_status_main.csv") |>
  filter(report == "day-ahead (lead)",
         state %in% c("Out", "Doubtful", "Questionable", "Probable")) |>
  mutate(
    state = factor(state, levels = c("Out", "Doubtful", "Questionable",
                                     "Probable")),
    y = as.numeric(state)
  )

p3 <- ggplot(st, aes(appeared, y)) +
  geom_segment(aes(x = 0, xend = appeared, yend = y), color = blue,
               linewidth = 7, alpha = 0.25) +
  geom_point(color = blue, size = 7) +
  geom_text(aes(label = percent(appeared, 1)), hjust = 0, nudge_x = 0.035,
            size = 6, fontface = "bold", color = ink) +
  geom_text(aes(x = 1.14, label = comma(rows)), hjust = 1, size = 3.6,
            color = sub) +
  annotate("text", x = 1.14, y = 4.6, label = "listings", hjust = 1,
           size = 3.2, color = sub, fontface = "italic") +
  scale_x_continuous(labels = percent, breaks = seq(0, 1, 0.25),
                     limits = c(0, 1.15)) +
  scale_y_continuous(breaks = 1:4, labels = levels(st$state),
                     limits = c(0.6, 4.75)) +
  labs(
    title = "'Questionable' Was a Coin Flip",
    subtitle = "Share of listed players who played, by day-ahead injury report status, 2024-25",
    x = "Played", y = NULL,
    caption = "Official NBA injury report as of the day before the game, matched to box scores.\nTheMerrittocracy - nba-props"
  ) +
  theme_merrittocracy_light() +
  theme(panel.grid.major.y = element_blank(),
        axis.text.y = element_text(size = 13, color = ink, face = "bold"))
save_png(p3, "candidate_3.png")

# ---- 4. Wildcard: lose the box score, learn the game -----------------------
bb <- rd("boxbayes_main_scores.csv") |>
  filter(roster == "earlier-games roster")
ch <- rd("chain_whole_scores.csv") |>
  filter(method == "whole chain, earlier-games roster", split == "all")

stats <- c("pts", "reb", "ast", "fg3m", "minutes")
stat_lab <- c("Points", "Rebounds", "Assists", "Threes", "Minutes")
pick <- function(d, col) d[[col]][match(stats, d$series)]
trees <- pick(filter(bb, version == "A"), "mean miss, median point")
models <- list(
  "Boosted trees (on the page)" = trees,
  "Bayesian box score" = pick(filter(bb, version == "BB"),
                              "mean miss, median point"),
  # eda_catalog.md Part N, 2024-25, earlier-games roster, seed 42
  "Learned simulator" = c(4.540, 1.876, 1.310, 0.836, 5.000),
  "Markov chain" = pick(ch, "mean miss")
)
heat <- bind_rows(lapply(names(models), function(m) {
  data.frame(model = m, stat = stat_lab, miss = models[[m]],
             behind = models[[m]] / trees - 1)
})) |>
  mutate(model = factor(model, levels = rev(names(models))),
         stat = factor(stat, levels = stat_lab))

panel_theme <- theme_merrittocracy_light(11) +
  theme(plot.title = element_text(size = 11.5),
        plot.subtitle = element_text(size = 8.5, margin = margin(b = 4)),
        plot.margin = margin(4, 8, 2, 4))

a <- ggplot(heat, aes(stat, model, fill = behind)) +
  geom_tile(color = "white", linewidth = 2) +
  geom_text(aes(label = sprintf("%.3f", miss),
                color = behind > 0.035), size = 3.5, fontface = "bold") +
  scale_fill_gradient(low = "#DCEBF4", high = red, limits = c(0, 0.065)) +
  scale_color_manual(values = c(`FALSE` = ink, `TRUE` = "#FFFFFF")) +
  scale_x_discrete(position = "top") +
  labs(title = "Single stats: nobody beat the trees",
       subtitle = "Average miss, lower is better. Darker red is further behind the trees.",
       x = NULL, y = NULL) +
  panel_theme +
  theme(panel.grid = element_blank(),
        axis.text = element_text(color = ink, size = 9))

# Correlation of a player's points with the game total (catalog I5, N, L)
joint <- data.frame(
  model = factor(c("Bayesian", "Learned sim", "Markov chain"),
                 levels = c("Bayesian", "Learned sim", "Markov chain")),
  sim = c(0.164, 0.163, 0.165),
  real = c(0.169, 0.174, 0.177)
)
b <- ggplot(joint, aes(y = model)) +
  geom_segment(aes(x = sim, xend = real, yend = model), color = "#BBBBBB",
               linewidth = 1.2) +
  geom_point(aes(x = real), shape = 21, fill = "white", color = ink,
             size = 3.6, stroke = 1.1) +
  geom_point(aes(x = sim), color = blue, size = 3.6) +
  geom_text(aes(x = sim, label = sprintf("%.3f", sim)), hjust = 1,
            nudge_x = -0.008, size = 3, color = blue, fontface = "bold") +
  geom_text(aes(x = real, label = sprintf("%.3f", real)), hjust = 0,
            nudge_x = 0.008, size = 3, color = ink) +
  scale_x_continuous(limits = c(0.10, 0.22)) +
  labs(title = "Points move with the game total",
       subtitle = "Correlation: simulated (blue dot) vs. real (open circle)",
       x = NULL, y = NULL) +
  panel_theme +
  theme(panel.grid = element_blank(), axis.text.x = element_blank())

# New five on the floor, share of team possessions (catalog Part N table)
who_lab <- c("Real NBA", "Learned sim", "Chain, hazard rule",
             "Chain, simple rule")
subs <- data.frame(
  who = factor(who_lab, levels = rev(who_lab)),
  share = c(8.6, 8.6, 9.1, 13.4),
  kind = c("real", "match", "other", "other")
)
cc <- ggplot(subs, aes(share, who, fill = kind)) +
  geom_col(width = 0.65) +
  geom_text(aes(label = sprintf("%.1f%%", share)), hjust = 0, nudge_x = 0.25,
            size = 3.2, fontface = "bold", color = ink) +
  scale_fill_manual(values = c(real = ink, match = blue, other = "#BBBBBB")) +
  scale_x_continuous(limits = c(0, 17), expand = c(0, 0)) +
  labs(title = "It subbed like a coach",
       subtitle = "Possessions that start with a new five",
       x = NULL, y = NULL) +
  panel_theme +
  theme(panel.grid = element_blank(), axis.text.x = element_blank())

p4 <- (a / (b | cc)) +
  plot_layout(heights = c(1.25, 1)) +
  plot_annotation(
    title = "Lost the Box Score, Learned the Game",
    subtitle = "Fancier models against boosted trees, 2024-25",
    caption = "Pre-game, roster from earlier games: no model is told who will play.\nEach simulated correlation is compared with the real value on that model's own scoring rows.\nTheMerrittocracy - nba-props",
    theme = theme_merrittocracy_light()
  )
save_png(p4, "candidate_4.png")

cat("done\n")
