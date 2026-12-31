# build_table.R
# Smith/Toney and Sayin/Mensah against each pair's five toughest defenses, in
# the merrittocracy.org look. Data typed from the cfbfastR/CFBD packet into
# receivers.csv and quarterbacks.csv (this folder). Run from the repo root.
# Output: graphics/smith_sayin_toney_mensah/smith_sayin_toney_mensah.png

library(webshot2)

dir <- "graphics/smith_sayin_toney_mensah"
rec <- read.csv(file.path(dir, "receivers.csv"), stringsAsFactors = FALSE, check.names = FALSE)
qb  <- read.csv(file.path(dir, "quarterbacks.csv"), stringsAsFactors = FALSE, check.names = FALSE)

panel <- function(d, a, b, a_name, b_name, a_team, b_team, title) {
  rows <- vapply(seq_len(nrow(d)), function(i) {
    r <- d[i, ]
    ca <- if (identical(r$better, a)) "win" else ""
    cb <- if (identical(r$better, b)) "win" else ""
    sprintf('<div class="r"><div class="m">%s</div><div class="v %s">%s</div><div class="v %s">%s</div></div>',
            r$stat, ca, r[[a]], cb, r[[b]])
  }, character(1))
  sprintf('<div class="panel"><div class="ptitle">%s</div>
<div class="r hd"><div></div><div class="v"><span class="who">%s</span><span class="tm">%s</span></div><div class="v"><span class="who">%s</span><span class="tm">%s</span></div></div>%s</div>',
          title, a_name, a_team, b_name, b_team, paste(rows, collapse = "\n"))
}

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
.sub{color:var(--muted);font-size:15px;margin-bottom:14px;line-height:1.4}
.def{display:grid;grid-template-columns:1fr 1fr;column-gap:36px;margin-bottom:16px}
.dbox{border:1px solid var(--rule);border-radius:8px;padding:10px 14px;font-size:14px;color:var(--muted);line-height:1.4}
.dbox b{font-family:var(--display);font-size:24px;color:var(--ink);display:block;font-weight:700}
.dbox.osu b{color:var(--ink)} .dbox.mia b{color:var(--flag)}
.panels{display:grid;grid-template-columns:1fr 1fr;column-gap:36px}
.ptitle{font-family:var(--display);font-weight:700;font-size:22px;text-transform:uppercase;letter-spacing:.06em;margin-bottom:6px}
.r{display:grid;grid-template-columns:190px 1fr 1fr;align-items:center;padding:9px 0;border-bottom:1px solid var(--rule);font-size:16px}
.r.hd{border-bottom:2px solid var(--ink);padding-top:2px}
.m{color:var(--muted);font-size:14.5px}
.v{text-align:center;font-weight:500;padding:3px 0;border-radius:6px}
.v.win{background:var(--range-soft);font-weight:700}
.who{display:block;font-weight:700;font-size:16px}
.tm{display:block;font-size:11.5px;letter-spacing:.1em;text-transform:uppercase;color:var(--muted)}
.leg{margin-top:12px;font-size:13px;color:var(--muted)}
.leg span{display:inline-block;background:var(--range-soft);border-radius:4px;padding:0 8px;margin-right:6px;color:var(--ink);font-weight:600}
.foot{display:flex;justify-content:space-between;color:var(--muted);font-size:12.5px;padding-top:12px;line-height:1.45;gap:24px;border-top:1px solid var(--rule);margin-top:12px}
</style></head><body><div id="card">
<div class="brand">TheMerrittocracy</div>
<h1>Against each pair&#39;s five toughest defenses</h1>
<div class="sub">Defenses ranked by SP+ (opponent-adjusted, whole defense), only games both players appeared in.</div>
<div class="def"><div class="dbox osu"><b>Ohio State: 2nd to 7th</b>in SP+ defense, five games</div><div class="dbox mia"><b>Miami: 17th to 32nd</b>in SP+ defense, five games</div></div>
<div class="panels">',
panel(rec, "smith", "toney", "Jeremiah Smith", "Malachi Toney", "Ohio State", "Miami", "Receivers"),
panel(qb, "sayin", "mensah", "Julian Sayin", "Darian Mensah", "Ohio State", "Miami", "Quarterbacks"),
'</div>
<div class="leg"><span>teal</span> better number in the row. Rows left plain are volume or a tie.</div>
<div class="foot"><div>Source: cfbfastR / College Football Data API. EPA excludes garbage time; Sayin&#39;s figure leaves out his pick-six against Miami. Targets and EPA per target are play-by-play only.</div><div class="brand" style="font-size:13px;white-space:nowrap">merrittocracy.org</div></div>
</div></body></html>')

f <- tempfile(fileext = ".html")
writeLines(html, f, useBytes = TRUE)
webshot2::webshot(f, file.path(dir, "smith_sayin_toney_mensah.png"),
                  selector = "body", vwidth = 1200, vheight = 800, zoom = 2, delay = 2)
