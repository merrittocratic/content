# build_race_table.R
# AFC wild-card race table in the merrittocracy.org look (tokens from the NBA
# slate table). Data: graphics/afc_wild_card_backup_qbs/race.csv, typed from the
# Week 16 packet (nflverse, through Sunday). Run from the repo root.
# Output: graphics/afc_wild_card_backup_qbs/afc_wild_card_race.png

library(webshot2)

d <- read.csv("graphics/afc_wild_card_backup_qbs/race.csv", stringsAsFactors = FALSE)

# combined win pct of the two remaining opponents (ties count half)
left_pct <- function(r) {
  if (is.na(r$w17_w)) return(NA_real_)
  w <- r$w17_w + 0.5 * r$w17_t + r$w18_w + 0.5 * r$w18_t
  g <- r$w17_w + r$w17_l + r$w17_t + r$w18_w + r$w18_l + r$w18_t
  w / g
}
fmt_pct <- function(x) if (is.na(x)) "-" else sub("^0", "", sprintf("%.3f", x))
ord <- function(n) {
  suf <- if (n %% 100 %in% 11:13) "th" else c("th","st","nd","rd","th","th","th","th","th","th")[n %% 10 + 1]
  paste0(n, suf)
}
rec <- function(r) if (r$t > 0) sprintf("%d-%d-%d", r$w, r$l, r$t) else sprintf("%d-%d", r$w, r$l)
pd  <- function(x) if (x > 0) paste0("+", x) else as.character(x)

rows <- vapply(seq_len(nrow(d)), function(i) {
  r <- d[i, ]
  out <- r$seed == "Out"
  kc  <- is.na(r$net_epa_rank)
  seedpill <- sprintf('<span class="seed %s">%s</span>', if (out) "out" else "in", r$seed)
  qb <- if (is.na(r$qb) || r$qb == "") "all but in" else paste("Sunday QB:", r$qb)
  sprintf(
    '<div class="row%s"><div>%s</div><div><div class="nm">%s</div><div class="qb">%s</div></div><div class="num">%s</div><div class="num">%s</div><div class="num">%s</div><div class="num">%s</div><div class="num">%s</div><div class="opp">%s<span class="line">%s</span></div><div class="opp">%s</div><div class="num strong">%s</div></div>',
    if (out) " outrow" else "", seedpill, r$team, qb,
    rec(r), r$conf, pd(r$pt_diff), r$last5,
    if (kc) "-" else ord(r$net_epa_rank),
    ifelse(is.na(r$w17) | r$w17 == "", "-", r$w17),
    ifelse(is.na(r$w17_line) | r$w17_line == "", "", r$w17_line),
    ifelse(is.na(r$w18) | r$w18 == "", "-", r$w18),
    fmt_pct(left_pct(r)))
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
.sub{color:var(--muted);font-size:15px;margin-bottom:18px;line-height:1.4}
.head,.row{display:grid;grid-template-columns:56px 226px 66px 62px 62px 62px 66px 168px 150px 78px;column-gap:8px;align-items:center}
.head{font-size:11.5px;letter-spacing:.1em;text-transform:uppercase;color:var(--muted);padding:0 0 8px;border-bottom:1px solid var(--rule)}
.head div.c{text-align:center}
.row{padding:14px 0;border-bottom:1px solid var(--rule);font-size:16px}
.outrow{background:var(--flag-soft);margin:0 -30px;padding:14px 30px;width:calc(100% + 60px)}
.nm{font-weight:600;font-size:17.5px}
.qb{font-size:12.5px;color:var(--muted);margin-top:2px}
.num{text-align:center;color:var(--ink)}
.strong{font-weight:600}
.seed{display:inline-block;min-width:46px;text-align:center;font-family:var(--display);font-weight:700;font-size:20px;border-radius:999px;padding:1px 0}
.seed.in{background:var(--range-soft);color:var(--ink)}
.seed.out{background:var(--flag);color:#fff}
.opp{font-size:14.5px;line-height:1.35}
.line{display:block;font-size:12.5px;color:var(--muted)}
.foot{display:flex;justify-content:space-between;color:var(--muted);font-size:12.5px;padding-top:12px;line-height:1.45;gap:24px}
</style></head><body><div id="card">
<div class="brand">TheMerrittocracy</div>
<h1>Three teams, two AFC wild-card spots</h1>
<div class="sub">Seeds and records through Sunday of Week 16. Net EPA rank is offense minus defense in points added per play, out of 32 teams. Last column: combined win percentage of the two opponents left.</div>
<div class="head"><div>Seed</div><div>Team</div><div class="c">Record</div><div class="c">Conf.</div><div class="c">Pt diff</div><div class="c">Last 5</div><div class="c">Net EPA</div><div>Week 17</div><div>Week 18</div><div class="c">Opp. left</div></div>',
paste(rows, collapse = "\n"),
'<div class="foot"><div>Source: nflverse through Week 16 Sunday. Market lines are the market&#39;s, not ours. Remaining-opponent percentage is our arithmetic (ties count half). Kansas City is all but in; Houston, the Jets and Las Vegas (6-9) need both New England and Cleveland to lose out.</div><div class="brand" style="font-size:13px;white-space:nowrap">merrittocracy.org</div></div>
</div></body></html>')

f <- tempfile(fileext = ".html")
writeLines(html, f, useBytes = TRUE)
webshot2::webshot(f, "graphics/afc_wild_card_backup_qbs/afc_wild_card_race.png",
                  selector = "body", vwidth = 1200, vheight = 700, zoom = 2, delay = 2)
