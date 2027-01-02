"""Candidates 2-4 for nba_christmas_slate, rebuilt on data through Dec. 23.
Run from repo root:
/Users/stephenmerritt/content/.venv-graphics/bin/python graphics/nba_christmas_slate/build.py
Inputs are CSVs exported from nba-props (teams.csv, forecast_dec25.csv, lines_dec25.csv)."""
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import matplotlib.font_manager as fm
import pandas as pd

D = "graphics/nba_christmas_slate/"
INK, MUTED, RULE, TEAL, SOFT, AMBER, AMBSOFT, PURPLE = (
    "#15233b", "#5b6779", "#d9dee6", "#1f7a8c", "#b9dbe2", "#a45a00", "#fbefdc", "#7a3fb0")
have = {f.name for f in fm.fontManager.ttflist}
BODY = "IBM Plex Sans" if "IBM Plex Sans" in have else "Arial"
DISP = "Barlow Condensed" if "Barlow Condensed" in have else BODY
plt.rcParams.update({"font.family": BODY, "text.color": INK, "axes.labelcolor": MUTED,
                     "xtick.color": MUTED, "ytick.color": MUTED, "figure.facecolor": "white",
                     "axes.facecolor": "white", "axes.edgecolor": RULE})

tm = pd.read_csv(D + "teams.csv")
fc = pd.read_csv(D + "forecast_dec25.csv")
ln = pd.read_csv(D + "lines_dec25.csv")

CURRENT = ["San Antonio Spurs", "New York Knicks", "Miami Heat", "Boston Celtics",
           "Philadelphia 76ers", "Los Angeles Lakers", "Oklahoma City Thunder",
           "Minnesota Timberwolves", "Denver Nuggets", "Golden State Warriors"]
FLEXED = ["Los Angeles Lakers", "Dallas Mavericks", "Memphis Grizzlies", "Houston Rockets",
          "Minnesota Timberwolves", "Denver Nuggets", "San Antonio Spurs", "Miami Heat",
          "Boston Celtics", "Philadelphia 76ers"]
SHORT = {"Portland Trail Blazers": "Trail Blazers"}


def short(x):
    return SHORT.get(x, x.split()[-1])


def title(fig, head, sub):
    fig.text(0.04, 0.965, "THEMERRITTOCRACY", fontsize=10, color=TEAL, family=DISP, weight="bold")
    fig.text(0.04, 0.905, head, fontsize=18, family=DISP, weight="bold", color=INK)
    fig.text(0.04, 0.862, sub, fontsize=9, color=MUTED)


def foot(fig, txt):
    fig.text(0.04, 0.02, txt, fontsize=8.5, color=MUTED)
    fig.text(0.96, 0.02, "merrittocracy.org/nba", fontsize=9, color=TEAL, ha="right",
             family=DISP, weight="bold")


# ------------------------------------------------------------ candidate 2
# All 30 teams by net rating; the top-ten teams that are home for Christmas are amber.
top10 = set(tm[tm.net_rtg_rank <= 10].team)
slate = set(CURRENT)
left_off = top10 - slate
t = tm.sort_values("net_rtg").reset_index(drop=True)
fig = plt.figure(figsize=(8, 5.333), dpi=150)
WORDS = {4: "Four", 5: "Five", 6: "Six", 7: "Seven"}
title(fig, f"{WORDS.get(len(left_off), len(left_off))} of the top ten teams are home for Christmas",
      "Net rating (points scored minus allowed per 100 possessions), all 30 teams, games through Dec. 23")
ax = fig.add_axes([0.20, 0.09, 0.74, 0.74])
cols = [TEAL if x in slate else AMBER if x in left_off else "#c3cad4" for x in t.team]
ax.barh(t.index, t.net_rtg, color=cols, height=0.72)
ax.axvline(0, color=MUTED, lw=0.8)
ax.set_yticks(t.index)
ax.set_yticklabels([short(x) for x in t.team], fontsize=7.2)
for lab, x in zip(ax.get_yticklabels(), t.team):
    if x in slate:
        lab.set_color(TEAL); lab.set_weight("bold")
    elif x in left_off:
        lab.set_color(AMBER); lab.set_weight("bold")
for i, r in t.iterrows():
    v = r.net_rtg
    ax.text(v + (0.25 if v >= 0 else -0.25), i, f"{v:+.1f}", va="center",
            ha="left" if v >= 0 else "right", fontsize=7, color=MUTED)
ax.set_xlim(-14, 12)
ax.grid(axis="x", color=RULE, lw=0.6); ax.set_axisbelow(True)
for s in ("top", "right", "left"):
    ax.spines[s].set_visible(False)
ax.tick_params(axis="y", length=0)
ax.text(11.8, 3, "On the Christmas slate", color=TEAL, ha="right", fontsize=9.5, weight="bold")
ax.text(11.8, 5, "Top ten in net rating, left off", color=AMBER, ha="right", fontsize=9.5, weight="bold")
ax.text(11.8, 7, "Neither", color="#8b94a3", ha="right", fontsize=9.5, weight="bold")
foot(fig, "Source: ESPN box scores via nba-props storyline tables; net rating is a box-score estimate.")
fig.savefig(D + "candidate_2.png", dpi=150)
plt.close(fig)

# ------------------------------------------------------------ candidate 3
# Rank strip: where the ten teams of each slate sit in the net rating ranking.
rk = dict(zip(tm.team, tm.net_rtg_rank))
n_cur = sum(rk[x] <= 10 for x in CURRENT)
n_flx = sum(rk[x] <= 10 for x in FLEXED)
fig = plt.figure(figsize=(8, 5.333), dpi=150)
title(fig, f"The flexed slate puts {n_flx} top-ten teams on the floor, not {n_cur}",
      "Each dot is one team, placed by net rating rank (1 is best) among 30 teams, through Dec. 23")
ax = fig.add_axes([0.16, 0.12, 0.80, 0.68])
ax.axvspan(0.5, 10.5, color="#eef6f8", zorder=0)
ax.text(5.5, 1.93, "Top ten", ha="center", va="top", fontsize=8.5, color=TEAL, weight="bold", family=DISP)
lanes = [("Current slate", 1.0, CURRENT, FLEXED), ("Flexed slate", 0.0, FLEXED, CURRENT)]
for name, y, teams, other in lanes:
    ax.axhline(y, color=RULE, lw=1.2, zorder=1)
    for x in teams:
        r = rk[x]
        c = MUTED if x in other else (AMBER if name == "Current slate" else TEAL)
        ax.scatter([r], [y], s=62, color=c, zorder=3, edgecolor="white", lw=0.9)
        ax.text(r, y + 0.07, short(x), rotation=55, ha="left", va="bottom", fontsize=8,
                color=c, weight="bold" if x not in other else "normal", rotation_mode="anchor")
ax.set_yticks([1.0, 0.0])
ax.set_yticklabels([f"Current slate\n{n_cur} of 10 in top ten", f"Flexed slate\n{n_flx} of 10 in top ten"], fontsize=8.5)
ax.set_xlim(0, 31)
ax.set_ylim(-0.35, 2.0)
ax.set_xticks([1, 5, 10, 15, 20, 25, 30])
ax.set_xlabel("Net rating rank", fontsize=8.5)
for s in ("top", "right", "left"):
    ax.spines[s].set_visible(False)
ax.tick_params(axis="y", length=0)
ax.scatter([], [], color=AMBER, label="Dropped (Knicks, Warriors, Thunder)")
ax.scatter([], [], color=TEAL, label="Added (Rockets, Grizzlies, Mavericks)")
ax.scatter([], [], color=MUTED, label="On both slates")
ax.legend(loc="upper right", bbox_to_anchor=(1.0, 0.86), frameon=False, fontsize=7.5)
foot(fig, "Source: ESPN box scores via nba-props storyline tables; net rating is a box-score estimate.")
fig.savefig(D + "candidate_3.png", dpi=150)
plt.close(fig)

# ------------------------------------------------------------ candidate 4 (wildcard)
# Model range vs the books' average points line for 14 players; right panel: chance of 30+.
games = [
    ("12:00  Spurs at Knicks", ["Victor Wembanyama", "Jalen Brunson", "Karl-Anthony Towns"]),
    ("2:30  Heat at Celtics", ["Giannis Antetokounmpo", "Jayson Tatum"]),
    ("5:00  76ers at Lakers", ["Luka Doncic", "LeBron James", "Tyrese Maxey", "Jaylen Brown"]),
    ("8:00  Thunder at Wolves", ["Shai Gilgeous-Alexander", "LaMelo Ball"]),
    ("10:30  Nuggets at Warriors", ["Nikola Jokic", "Jamal Murray", "Stephen Curry"]),
]
rows = []
for g, names in games:
    for n in names:
        f = fc[fc.player_name == n].iloc[0]
        l = ln[ln.player_name == n].iloc[0]
        rows.append(dict(game=g, name=n, q10=f.pts_q10, q50=f.pts_q50, q90=f.pts_q90,
                         line=l.line_mean, books=int(l.books), p30=f.chance_pts_30plus,
                         status=f.injury_status if isinstance(f.injury_status, str) else ""))
r = pd.DataFrame(rows)
r["under"] = r.line - r.q50
r.to_csv(D + "wildcard_data.csv", index=False)

fig = plt.figure(figsize=(8, 6.2), dpi=150)
title(fig, "Our model runs well under the books for three stars",
      "Dec. 25 points: our 10th-to-90th range and middle (dot) against the books' average line (diamond)")
axl = fig.add_axes([0.25, 0.19, 0.50, 0.64])
axr = fig.add_axes([0.79, 0.19, 0.15, 0.64])
ypos, y, gaps = [], 0, {}
for g, grp in r.groupby("game", sort=False):
    start = y
    for _ in range(len(grp)):
        ypos.append(y); y += 1
    gaps[g] = (start, y - 1)
    y += 0.9
r["y"] = ypos
ymax = max(ypos)
for k, (g, (a, b)) in enumerate(gaps.items()):
    shade = "#f3f5f7" if k % 2 == 0 else "white"
    axl.axhspan(a - 0.5, b + 0.5, color=shade, zorder=0)
    axr.axhspan(a - 0.5, b + 0.5, color=shade, zorder=0)
    axl.text(1, a - 0.62, g, fontsize=7.2, color=MUTED, weight="bold", va="center", ha="left")
for _, q in r.iterrows():
    flag = q.status.lower().startswith(("out", "day"))
    c = AMBER if flag else (INK if q.under >= 4 else TEAL)
    axl.plot([q.q10, q.q90], [q.y, q.y], color=c, lw=5, alpha=0.35, solid_capstyle="round", zorder=2)
    axl.scatter([q.q50], [q.y], s=42, color=c, zorder=4, edgecolor="white", lw=0.8)
    axl.scatter([q.line], [q.y], s=50, marker="D", color="white", edgecolor=PURPLE, lw=1.6, zorder=5)
    axl.text(max(q.q90, q.line) + 1.0, q.y, f"{q.q50:.0f}", fontsize=8, color=c, weight="bold", va="center")
    axr.barh(q.y, q.p30 * 100, color=c, alpha=0.8, height=0.55, zorder=3)
    axr.text(q.p30 * 100 + 2, q.y, f"{q.p30*100:.0f}%", fontsize=7.5, va="center", color=MUTED)
axl.set_yticks(r.y)
axl.set_yticklabels(r.name, fontsize=8)
axr.set_yticks([])
for ax in (axl, axr):
    ax.set_ylim(ymax + 0.6, -1.3)
    for s in ("top", "right", "left"):
        ax.spines[s].set_visible(False)
    ax.grid(axis="x", color=RULE, lw=0.6); ax.set_axisbelow(True)
axl.tick_params(axis="y", length=0)
axl.set_xlim(0, 58)
axr.set_xlim(0, 100)
axr.set_xticks([0, 50])
axr.set_xticklabels(["0", "50%"])
axl.set_xlabel("Points", fontsize=8.5)
axr.set_xlabel("Our chance of 30+", fontsize=8.5)
axl.scatter([], [], marker="D", s=40, color="white", edgecolor=PURPLE, lw=1.6, label="Books' average line")
axl.scatter([], [], s=40, color=TEAL, label="Our middle and range")
axl.legend(loc="upper center", bbox_to_anchor=(0.5, -0.095), ncol=2, frameon=False, fontsize=7.5)
fig.text(0.04, 0.052, "Source: nba-props days-ahead model, Dec. 24 run; books' lines read about 5 a.m. ET.", fontsize=8.5, color=MUTED)
foot(fig, "Dark: our middle is 4+ points under the books. Amber: out or day-to-day on ESPN's list.")
fig.savefig(D + "candidate_4.png", dpi=150)
print(r[["name", "status", "q10", "q50", "q90", "line", "books", "p30", "under"]].to_string())
