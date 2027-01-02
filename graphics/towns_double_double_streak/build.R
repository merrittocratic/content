# candidate_1: streak leaderboard table in the merrittocracy.org/nba look.
# Data: graphics/towns_double_double_streak/streaks.csv (export.py)

library(webshot2)

s <- read.csv("graphics/towns_double_double_streak/streaks.csv")
s$opening <- s$opening == "True"
s$open_ended <- s$open_ended == "True"
s <- s[order(-s$length, s$season), ]

season_lab <- function(y) sprintf("%d-%02d", y - 1, y %% 100)
day_lab <- function(d) {
  d <- as.Date(d)
  paste0(c("Jan.", "Feb.", "March", "April", "May", "June", "July", "Aug.", "Sept.",
           "Oct.", "Nov.", "Dec.")[as.integer(format(d, "%m"))], " ",
         as.integer(format(d, "%d")))
}

top_len <- max(s$length)
row_html <- function(r, rank) {
  me <- r$player == "Karl-Anthony Towns"
  active <- me && r$season == 2027 && r$open_ended
  tag <- if (active) '<span class="tag">Active</span>' else ""
  sprintf(paste0('<div class="row%s"><div class="rk">%s</div><div class="nm">%s%s</div>',
                 '<div class="se">%s</div><div class="dt">%s to %s</div>',
                 '<div class="bar"><span style="width:%.1f%%"></span></div>',
                 '<div class="n">%d</div></div>'),
          if (me) " me" else "", rank, r$player, tag, season_lab(r$season),
          day_lab(r$first_day), day_lab(r$last_day), 100 * r$length / top_len, r$length)
}
block <- function(d) {
  rank <- vapply(d$length, function(n) {
    r <- sum(d$length > n) + 1
    if (sum(d$length == n) > 1) paste0("T", r) else as.character(r)
  }, character(1))
  paste(vapply(seq_len(nrow(d)), function(i) row_html(d[i, ], rank[i]), character(1)),
        collapse = "\n")
}

longest <- head(s, 6)
opening <- head(s[s$opening, ], 4)

html <- paste0('<!DOCTYPE html><html><head><meta charset="utf-8">
<link href="https://fonts.googleapis.com/css2?family=Barlow+Condensed:wght@500;600;700&family=IBM+Plex+Sans:wght@400;500;600&display=swap" rel="stylesheet">
<style>
:root{--paper:#f3f5f7;--card:#fff;--ink:#15233b;--muted:#5b6779;--rule:#d9dee6;
--range:#1f7a8c;--range-soft:#b9dbe2;
--display:"Barlow Condensed","Arial Narrow",sans-serif;--body:"IBM Plex Sans",Arial,sans-serif}
*{box-sizing:border-box}
body{margin:0;background:var(--paper);color:var(--ink);font-family:var(--body);padding:28px;width:1200px}
#card{background:var(--card);border:1px solid var(--rule);border-radius:10px;padding:26px 30px 18px;width:1144px;overflow:hidden}
.brand{font-family:var(--display);font-weight:600;text-transform:uppercase;letter-spacing:.12em;color:var(--range);font-size:15px}
h1{font-family:var(--display);font-weight:700;font-size:42px;margin:4px 0 2px}
.sub{color:var(--muted);font-size:15px;margin-bottom:16px}
h2{font-family:var(--display);font-weight:600;text-transform:uppercase;letter-spacing:.1em;font-size:18px;margin:18px 0 0;padding-bottom:6px;border-bottom:2px solid var(--ink)}
.row{display:grid;grid-template-columns:46px 310px 80px 180px 1fr 64px;column-gap:14px;align-items:center;padding:9px 10px;border-bottom:1px solid var(--rule);font-size:17px}
.row.me{background:#eaf5f7;box-shadow:inset 4px 0 0 var(--range)}
.rk,.se,.dt{color:var(--muted)}
.dt,.se{font-size:14.5px}
.nm{font-weight:600}
.tag{font-family:var(--display);font-weight:600;text-transform:uppercase;letter-spacing:.1em;font-size:13px;color:#fff;background:var(--range);border-radius:4px;padding:1px 7px;margin-left:10px}
.bar{height:12px}
.bar span{display:block;height:12px;border-radius:3px;background:var(--range-soft)}
.row.me .bar span{background:var(--range)}
.n{font-family:var(--display);font-weight:700;font-size:30px;text-align:right;line-height:1}
.foot{display:flex;justify-content:space-between;gap:30px;color:var(--muted);font-size:12.5px;padding-top:14px;line-height:1.45}
</style></head><body><div id="card">
<div class="brand">TheMerrittocracy</div>
<h1>30 straight, and it started on opening night</h1>
<div class="sub">Consecutive regular-season double-doubles (10+ in two of points, rebounds, assists), 2018-19 through Dec. 27, 2026.</div>
<h2>Longest streaks, any point in a season</h2>',
block(longest),
'<h2>Longest streaks to open a season</h2>',
block(opening),
'<div class="foot"><div>Source: ESPN box scores. Streaks are counted within one season, over games the player appeared in.</div><div class="brand" style="font-size:13px;white-space:nowrap">merrittocracy.org/nba</div></div>
</div></body></html>')

f <- tempfile(fileext = ".html")
writeLines(html, f, useBytes = TRUE)
webshot2::webshot(f, "graphics/towns_double_double_streak/candidate_1.png",
                  selector = "body", vwidth = 1200, vheight = 700,
                  zoom = 2, delay = 2)
