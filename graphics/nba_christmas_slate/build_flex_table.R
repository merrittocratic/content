# build_flex_table.R
# The flexed Christmas slate: five pairings side by side, plus a computed
# before/after strip (current slate vs flexed slate). Site look, HTML -> webshot2.
# Inputs: teams.csv, head_to_head.csv (exported from nbaprops.storyline, data through Dec. 23).
# Run from repo root: Rscript graphics/nba_christmas_slate/build_flex_table.R
# Output: graphics/nba_christmas_slate/flex_slate_table.png
library(webshot2)

d <- "graphics/nba_christmas_slate/"
tm <- read.csv(paste0(d, "teams.csv"))
h2h <- read.csv(paste0(d, "head_to_head.csv"))

ord <- function(n) {
  suf <- ifelse(n %% 100 %in% 11:13, "th", c("th", "st", "nd", "rd", "th", "th", "th", "th", "th", "th")[n %% 10 + 1])
  paste0(n, suf)
}

current <- list(c("San Antonio Spurs", "New York Knicks"), c("Miami Heat", "Boston Celtics"),
                c("Philadelphia 76ers", "Los Angeles Lakers"), c("Oklahoma City Thunder", "Minnesota Timberwolves"),
                c("Denver Nuggets", "Golden State Warriors"))
flex <- list(
  list(a = "Los Angeles Lakers", b = "Dallas Mavericks", why = "Luka Doncic against Cooper Flagg"),
  list(a = "Memphis Grizzlies", b = "Houston Rockets", why = "Two top-five teams"),
  list(a = "Minnesota Timberwolves", b = "Denver Nuggets", why = "Nikola Jokic and Jamal Murray"),
  list(a = "San Antonio Spurs", b = "Miami Heat", why = "Victor Wembanyama against Giannis Antetokounmpo"),
  list(a = "Boston Celtics", b = "Philadelphia 76ers", why = "Jaylen Brown against his old team")
)

tr <- function(n) tm[tm$team == n, ]

# ---- computed summary: current vs flexed
slate_stats <- function(games) {
  teams <- unlist(games)
  r <- tm[tm$team %in% teams, ]
  w <- sum(r$wins); l <- sum(r$losses)
  top10 <- sum(r$net_rtg_rank <= 10)
  both <- sum(vapply(games, function(g) all(tr(g[1])$net_rtg_rank <= 10, tr(g[2])$net_rtg_rank <= 10), logical(1)))
  c(top10 = top10, both = both, pct = w / (w + l))
}
flex_games <- lapply(flex, function(x) c(x$a, x$b))
cur <- slate_stats(current)
fx <- slate_stats(flex_games)

stat <- function(label, before, after) {
  sprintf('<div class="st"><div class="lab">%s</div><div class="nums"><span class="bef">%s</span><span class="arr">to</span><span class="aft">%s</span></div></div>',
          label, before, after)
}
strip <- paste0(
  stat("Top-ten teams playing", cur["top10"], fx["top10"]),
  stat("Games between two top-ten teams", cur["both"], fx["both"]),
  stat("Combined winning percentage", sub("^0", "", sprintf("%.3f", cur["pct"])), sub("^0", "", sprintf("%.3f", fx["pct"]))))

cell_team <- function(r, side) {
  sprintf('<div class="tm %s"><div class="nm">%s</div><div class="sub2"><span class="rec">%d-%d</span><span class="pill%s">%+.1f &middot; %s</span></div></div>',
          side, r$team, r$wins, r$losses, ifelse(r$net_rtg_rank <= 10, " top", ""), r$net_rtg, ord(r$net_rtg_rank))
}
met_for <- function(a, b) {
  m <- h2h[h2h$a == a & h2h$b == b, ]
  if (nrow(m) == 0) m <- h2h[h2h$a == b & h2h$b == a, ]
  if (nrow(m) == 0 || m$meetings[1] == 0) return("Not met")
  x <- gsub("; ", "<br>", m$detail[1])
  gsub("20(\\d\\d)-(\\d\\d)-(\\d\\d)", "\\2/\\3", x)
}
rows <- vapply(flex, function(g) {
  ra <- tr(g$a); rb <- tr(g$b)
  sprintf('<div class="row">%s<div class="gap">%.1f</div>%s<div class="met">%s</div><div class="note">%s</div></div>',
          cell_team(ra, "r"), abs(ra$net_rtg - rb$net_rtg), cell_team(rb, "l"), met_for(g$a, g$b), g$why)
}, character(1))

html <- paste0('<!DOCTYPE html><html><head><meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Barlow+Condensed:wght@500;600;700&family=IBM+Plex+Sans:wght@400;500;600&display=swap" rel="stylesheet">
<style>
:root{--paper:#f3f5f7;--card:#fff;--ink:#15233b;--muted:#5b6779;--rule:#d9dee6;
--range:#1f7a8c;--range-soft:#b9dbe2;--flag:#a45a00;--flag-soft:#fbefdc;
--display:"Barlow Condensed","Arial Narrow",sans-serif;--body:"IBM Plex Sans",Arial,sans-serif}
*{box-sizing:border-box}
body{margin:0;background:var(--paper);color:var(--ink);font-family:var(--body);padding:28px;width:1200px}
#card{background:var(--card);border:1px solid var(--rule);border-radius:10px;padding:26px 30px 18px;width:1144px;overflow:hidden}
.brand{font-family:var(--display);font-weight:600;text-transform:uppercase;letter-spacing:.12em;color:var(--range);font-size:15px}
h1{font-family:var(--display);font-weight:700;font-size:38px;margin:4px 0 2px}
.sub{color:var(--muted);font-size:15px;margin-bottom:14px}
.head,.row{display:grid;grid-template-columns:290px 74px 290px 150px 1fr;column-gap:18px;align-items:center}
.head{font-size:12px;letter-spacing:.12em;text-transform:uppercase;color:var(--muted);padding:0 0 8px;border-bottom:1px solid var(--rule)}
.row{padding:9px 0;border-bottom:1px solid var(--rule)}
.tm{font-size:16px;padding:2px 0}.sub2{display:flex;align-items:center;gap:10px;margin-top:3px}
.tm.r{text-align:right}.tm.r .sub2{justify-content:flex-end}
.nm{font-weight:600;white-space:nowrap}.rec{color:var(--muted);font-size:14px}
.pill{display:inline-block;width:92px;text-align:center;font-size:13.5px;font-weight:600;border-radius:999px;padding:2px 0;border:1px solid var(--rule);color:var(--muted)}
.pill.top{background:var(--range-soft);border-color:var(--range-soft);color:var(--ink)}
.gap{font-family:var(--display);font-weight:700;font-size:34px;line-height:1;text-align:center;border-left:1px solid var(--rule);border-right:1px solid var(--rule)}
.met{font-size:13.5px;color:var(--muted);line-height:1.35}
.note{font-size:14px;color:var(--muted)}
.strip{display:grid;grid-template-columns:repeat(3,1fr);gap:16px;margin:16px 0 4px}
.st{border:1px solid var(--rule);border-radius:8px;padding:10px 14px;background:#f8fafb}
.lab{font-size:12px;letter-spacing:.1em;text-transform:uppercase;color:var(--muted)}
.nums{font-family:var(--display);font-weight:700;font-size:34px;line-height:1.1;margin-top:2px}
.bef{color:var(--muted)}.arr{font-family:var(--body);font-size:13px;font-weight:500;color:var(--muted);margin:0 10px}.aft{color:var(--range)}
.foot{display:flex;justify-content:space-between;color:var(--muted);font-size:12.5px;padding-top:12px;line-height:1.45}
</style></head><body><div id="card">
<div class="brand">TheMerrittocracy</div>
<h1>The flexed Christmas slate</h1>
<div class="sub">Drop the Knicks, Warriors and Thunder. Flex in the Rockets, Grizzlies and Mavericks. Record, then net rating and its rank of 30 teams, through Dec. 23.</div>
<div class="head"><div style="text-align:right">Team</div><div style="text-align:center">Gap</div><div>Team</div><div>Met this season</div><div>Why it is here</div></div>',
paste(rows, collapse = "\n"),
'<div class="strip">', strip, '</div>
<div class="foot"><div>Source: ESPN box scores via our storyline tables. Net rating is a box-score estimate. Scores list the first-named team first. The gap is the difference in unrounded net ratings. Top-ten counts and the winning percentage are for the ten teams in each slate; "current" is the real five games.</div><div class="brand" style="font-size:13px;white-space:nowrap;padding-left:20px">merrittocracy.org/nba</div></div>
</div></body></html>')

f <- tempfile(fileext = ".html")
writeLines(html, f, useBytes = TRUE)
webshot2::webshot(f, paste0(d, "flex_slate_table.png"), selector = "body", vwidth = 1200, vheight = 900,
                  zoom = 2, delay = 2)
cat("current:", cur, " flexed:", fx, "\n")
