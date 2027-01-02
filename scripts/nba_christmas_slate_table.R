# nba_christmas_slate_table.R
# Christmas Day slate table in the merrittocracy.org/nba look (tokens copied
# from nba-props site/nba.template.html). Rendered from HTML via webshot2.
# Output: graphics/nba_christmas_slate/slate_table.png

library(webshot2)

tm <- read.csv("graphics/nba_christmas_slate/teams.csv")
tmr <- function(n) {
  r <- tm[tm$team == n, ]
  list(n, sprintf("%d-%d", r$wins, r$losses), r$net_rtg_rank)
}
# last-season net rating rank, only for the three teams that fell back
games <- list(
  list(tip = "12:00", a = c(tmr("San Antonio Spurs"), NA),
       h = c(tmr("New York Knicks"), "5th"),
       watch = "Jalen Brunson against the league's 2nd-best shot defense.", best = FALSE),
  list(tip = "2:30", a = c(tmr("Miami Heat"), NA),
       h = c(tmr("Boston Celtics"), NA),
       watch = "Giannis Antetokounmpo against Jayson Tatum, and Miami's pace against Boston's.", best = FALSE),
  list(tip = "5:00", a = c(tmr("Philadelphia 76ers"), NA),
       h = c(tmr("Los Angeles Lakers"), NA),
       watch = "Luka Doncic is day-to-day with a quad. Embiid is out and LeBron James' back is open.", best = FALSE),
  list(tip = "8:00", a = c(tmr("Oklahoma City Thunder"), "1st"),
       h = c(tmr("Minnesota Timberwolves"), NA),
       watch = "Edwards, Williams and Holmgren out; Ajay Mitchell out for the season.", best = FALSE),
  list(tip = "10:30", a = c(tmr("Denver Nuggets"), "7th"),
       h = c(tmr("Golden State Warriors"), NA),
       watch = "Stephen Curry is back. Jamal Murray scored 39 last night.", best = FALSE)
)

team_line <- function(t, role) {
  rank <- t[[3]]
  cls <- if (rank <= 10) "pill top" else "pill"
  last <- if (is.na(t[[4]])) "" else
    sprintf('<span class="last">last season %s</span>', t[[4]])
  sprintf(
    '<div class="team"><span class="nm">%s</span><span class="role">%s</span><span class="rec">%s</span><span class="%s">%d%s</span>%s</div>',
    t[[1]], role, t[[2]], cls, rank,
    c("th","st","nd","rd")[ifelse(rank %% 10 %in% 1:3 & !(rank %in% 11:13), rank %% 10 + 1, 1)],
    last)
}

rows <- vapply(games, function(g) {
  sprintf(
    '<div class="game%s"><div class="tip"><span class="t">%s</span><span class="et">ET</span></div><div class="teams">%s%s</div><div class="watch">%s%s</div></div>',
    if (g$best) " best" else "", g$tip,
    team_line(g$a, "away"), team_line(g$h, "home"),
    if (g$best) '<span class="tag">Best game on the slate</span>' else "",
    g$watch)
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
h1{font-family:var(--display);font-weight:700;font-size:38px;margin:4px 0 2px;letter-spacing:.01em}
.sub{color:var(--muted);font-size:15px;margin-bottom:18px}
.head,.game{display:grid;grid-template-columns:92px 1fr 300px;column-gap:26px;align-items:center}
.head{font-size:12px;letter-spacing:.12em;text-transform:uppercase;color:var(--muted);padding:0 0 8px;border-bottom:1px solid var(--rule)}
.game{padding:14px 0;border-bottom:1px solid var(--rule)}
.game.best{background:#f3fafb;border-left:4px solid var(--range);margin-left:-30px;padding-left:26px;margin-right:-30px;padding-right:30px;width:calc(100% + 60px)}
.tip{font-family:var(--display);font-weight:700;font-size:34px;line-height:1}
.et{font-size:12px;color:var(--muted);font-family:var(--body);margin-left:4px;font-weight:500}
.team{display:grid;grid-template-columns:230px 52px 64px 62px 1fr;align-items:center;padding:3px 0;font-size:17px}
.nm{font-weight:600}
.role{font-size:11px;letter-spacing:.1em;text-transform:uppercase;color:var(--muted)}
.rec{color:var(--muted)}
.pill{display:inline-block;width:56px;text-align:center;font-size:14px;font-weight:600;border-radius:999px;padding:2px 0;border:1px solid var(--rule);color:var(--muted)}
.pill.top{background:var(--range-soft);border-color:var(--range-soft);color:var(--ink)}
.last{font-size:13px;color:var(--flag);background:var(--flag-soft);border-radius:6px;padding:2px 8px;justify-self:start;margin-left:10px;white-space:nowrap}
.watch{padding-right:6px;font-size:14.5px;color:var(--muted);line-height:1.4}
.tag{display:block;font-family:var(--display);font-weight:600;text-transform:uppercase;letter-spacing:.1em;color:var(--range);font-size:14px;margin-bottom:2px}
.foot{display:flex;justify-content:space-between;color:var(--muted);font-size:12.5px;padding-top:12px;line-height:1.45}
.leg{display:flex;gap:16px;align-items:center;margin:12px 0 0;font-size:13px;color:var(--muted)}
</style></head><body><div id="card">
<div class="brand">TheMerrittocracy</div>
<h1>The Christmas Day slate</h1>
<div class="sub">Records and net rating rank (points scored minus points allowed per 100 possessions, out of 30 teams), games through Dec. 23.</div>
<div class="head"><div>Tip</div><div style="display:grid;grid-template-columns:230px 52px 64px 62px 1fr"><span>Team</span><span></span><span>Record</span><span style="white-space:nowrap">Net rtg</span><span></span></div><div>What to watch</div></div>',
paste(rows, collapse = "\n"),
'<div class="leg"><span class="pill top">6th</span> top ten in net rating <span class="last">last season 1st</span> fell back from last season&#39;s net rating rank</div>
<div class="foot"><div>Source: ESPN box scores. Injuries from ESPN&#39;s list as of 3:10 a.m. ET Dec. 24. Ratings and possessions are box-score estimates.</div><div class="brand" style="font-size:13px">merrittocracy.org/nba</div></div>
</div></body></html>')

f <- tempfile(fileext = ".html")
writeLines(html, f, useBytes = TRUE)
webshot2::webshot(f, "graphics/nba_christmas_slate/slate_table.png",
                  selector = "body", vwidth = 1200, vheight = 900,
                  zoom = 2, delay = 2)
