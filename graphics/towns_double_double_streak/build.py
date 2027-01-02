"""candidate_2 (rebound log), candidate_3 (on/off), candidate_4 (wildcard)."""

from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import pandas as pd
from matplotlib import font_manager as fm
from matplotlib.patches import Rectangle

OUT = Path("graphics/towns_double_double_streak")
INK, MUTED, RULE = "#15233b", "#5b6779", "#d9dee6"
TEAL, SOFT, AMBER, FLAGSOFT = "#1f7a8c", "#b9dbe2", "#a45a00", "#fbefdc"

have = {f.name for f in fm.fontManager.ttflist}
BODY = "IBM Plex Sans" if "IBM Plex Sans" in have else "Arial"
if "Barlow Condensed" in have:
    DISPLAY = {"family": "Barlow Condensed", "weight": "bold"}
else:
    DISPLAY = {"family": "Arial", "weight": "bold"}
plt.rcParams.update({"font.family": BODY, "text.color": INK, "axes.edgecolor": RULE,
                     "axes.labelcolor": MUTED, "xtick.color": MUTED, "ytick.color": MUTED,
                     "figure.facecolor": "white", "axes.facecolor": "white"})

MON = {10: "Oct.", 11: "Nov.", 12: "Dec.", 1: "Jan."}


def day(d):
    d = pd.Timestamp(d)
    return f"{MON[d.month]} {d.day}"


def header(fig, title, sub, source, size=21):
    h = fig.get_figheight()
    fig.text(0.035, 1 - 0.16 / h, "THEMERRITTOCRACY", color=TEAL, fontsize=8.5, va="top",
             **DISPLAY)
    fig.text(0.035, 1 - 0.34 / h, title, fontsize=size, va="top", **DISPLAY)
    fig.text(0.035, 1 - 0.74 / h, sub, fontsize=9, color=MUTED, va="top", linespacing=1.4)
    fig.text(0.035, 0.1 / h, source, fontsize=7, color=MUTED, va="bottom", linespacing=1.4)
    fig.text(0.965, 0.1 / h, "merrittocracy.org/nba", fontsize=8.5, color=TEAL, ha="right",
             va="bottom", **DISPLAY)


def bare(ax, keep=("bottom",)):
    for s in ax.spines:
        ax.spines[s].set_visible(s in keep)
    ax.tick_params(length=0)


log = pd.read_csv(OUT / "game_log.csv")
nxt = pd.read_csv(OUT / "forecast_next.csv")
SHORT = {"Boston Celtics": "Boston", "Cleveland Cavaliers": "Cleveland",
         "Miami Heat": "Miami", "Charlotte Hornets": "Charlotte", "Utah Jazz": "Utah",
         "Phoenix Suns": "Phoenix", "Denver Nuggets": "Denver"}


# ---------------------------------------------------------------- candidate 2
def candidate_2():
    fig = plt.figure(figsize=(8, 16 / 3), dpi=150)
    ax = fig.add_axes([0.065, 0.135, 0.9, 0.62])
    x = list(range(1, len(log) + 1))
    xn = [33.0, 35.7, 38.4]
    for xi, r in zip(x, log.itertuples()):
        c = AMBER if r.reb == 10 else (TEAL if r.reb > 11 else "#d9a45c")
        ax.plot([xi, xi], [10, r.reb], color=c, lw=2, zorder=2)
        ax.scatter(xi, r.reb, s=62, color=c, zorder=3)
        ax.text(xi, r.reb + 0.6, f"{int(r.reb)}", ha="center", va="bottom", fontsize=7,
                color=INK)
    ax.axhline(10, color=INK, lw=1.2, zorder=1)
    ax.text(9.0, 9.75, "10: the line that keeps it alive", fontsize=7.5, va="top")
    # the four exactly-10 games, labelled under the line, each under its own dot
    for xi, r in zip(x, log.itertuples()):
        if r.reb == 10:
            ax.plot([xi, xi], [9.75, 8.0], color=AMBER, lw=0.7, ls=":")
    for xi, r in zip(x, log.itertuples()):
        if r.reb == 10:
            xx, ha = {17: (17.15, "right"), 18: (17.95, "left")}.get(xi, (xi, "center"))
            where = ("at " if not r.home else "vs. ") + SHORT[r.opponent]
            ax.text(xx, 7.85, f"{day(r.game_date_et)}\n{where}", ha=ha, va="top",
                    fontsize=7, color=AMBER, linespacing=1.3)
    # next three: the model's 80% range and middle
    ax.axvspan(31.4, 40.0, color="#f3f5f7", zorder=0)
    for xi, r in zip(xn, nxt.itertuples()):
        ax.plot([xi, xi], [r.reb_q10, r.reb_q90], color=SOFT, lw=9, solid_capstyle="round")
        ax.scatter(xi, r.reb_q50, s=55, color="white", edgecolor=TEAL, lw=2, zorder=4)
        ax.text(xi, r.reb_q90 + 0.9, f"{r.chance_reb_10plus:.0%}", ha="center", va="bottom",
                fontsize=8.5, color=TEAL, fontweight="bold")
        ax.text(xi, 6.55,
                f"{day(r.game_date)}\n{SHORT[r.opponent]}", ha="center", va="top",
                fontsize=7, color=INK, linespacing=1.3)
    ax.text(35.7, 22.6, "NEXT THREE\nchance of 10+ rebounds", ha="center", va="bottom",
            fontsize=7.5, color=MUTED, linespacing=1.4)
    ax.set_xlim(0, 40.0)
    ax.set_ylim(4, 24.6)
    ax.set_yticks([10, 15, 20])
    ax.set_xticks([1, 5, 10, 15, 20, 25, 30])
    ax.set_xticklabels([f"Game {v}" if v == 1 else str(v) for v in [1, 5, 10, 15, 20, 25, 30]],
                       fontsize=8)
    ax.tick_params(axis="y", labelsize=8)
    bare(ax)
    header(fig, "FOUR TIMES, TOWNS LANDED ON EXACTLY 10",
           "Karl-Anthony Towns' rebounds in each game this season (amber: 10 or 11). His lowest "
           "scoring game is 11,\nso rebounds decide the streak. Right: the model's range "
           "(where it expects him to land\n4 times in 5: 8 to 19) and middle estimate (12).",
           "Source: ESPN box scores through Dec. 27. Forecast: merrittocracy.org model run "
           "Dec. 28, 2026.")
    fig.savefig(OUT / "candidate_2.png", dpi=150)
    plt.close(fig)


# ---------------------------------------------------------------- candidate 3
def candidate_3():
    oo = pd.read_csv(OUT / "knicks_on_off.csv").head(9).sort_values("on_off")
    fig = plt.figure(figsize=(8, 16 / 3), dpi=150)
    ax = fig.add_axes([0.215, 0.135, 0.65, 0.6])
    for i, r in enumerate(oo.itertuples()):
        me = r.player_name == "Karl-Anthony Towns"
        if me:
            ax.axhspan(i - 0.45, i + 0.45, color="#eaf5f7", zorder=0)
        ax.plot([r.net_off, r.net_on], [i, i], color=TEAL if me else RULE,
                lw=4 if me else 3, zorder=2, solid_capstyle="round")
        ax.scatter(r.net_off, i, s=60, color="white", edgecolor=INK if me else MUTED, lw=1.6,
                   zorder=3)
        ax.scatter(r.net_on, i, s=70, color=INK if me else MUTED, zorder=4)
        ax.text(1.09, i, f"{r.on_off:+.1f}", transform=ax.get_yaxis_transform(), ha="center",
                va="center", fontsize=9.5 if me else 8.5, color=INK,
                fontweight="bold" if me else "normal")
        if me:
            ax.text(r.net_on + 0.6, i, f"{r.net_on:+.1f} on", va="center", fontsize=8,
                    fontweight="bold")
            ax.text(r.net_off - 0.6, i, f"{r.net_off:+.1f} off", va="center", ha="right",
                    fontsize=8, fontweight="bold")
    ax.axvline(0, color=INK, lw=0.9, zorder=1)
    ax.set_yticks(range(len(oo)))
    ax.set_yticklabels(oo.player_name, fontsize=9, color=INK)
    for t in ax.get_yticklabels():
        if t.get_text() == "Karl-Anthony Towns":
            t.set_fontweight("bold")
    ax.set_xlim(-13, 13)
    ax.set_ylim(-0.6, len(oo) - 0.4)
    ax.set_xticks([-10, -5, 0, 5, 10])
    ax.set_xticklabels(["-10", "-5", "0", "+5", "+10"], fontsize=8)
    ax.set_xlabel("Knicks' point margin per 48 minutes", fontsize=8)
    bare(ax)
    ax.text(1.09, len(oo) - 0.3, "SWING", transform=ax.get_yaxis_transform(), ha="center",
            va="bottom", fontsize=7.5, color=MUTED)
    fig.text(0.215, 0.755, "\u25cf  player on the floor      \u25cb  player off the floor",
             fontsize=8, color=MUTED, fontfamily="DejaVu Sans")
    header(fig, "THE KNICKS ARE 16-16. TOWNS IS NOT WHY.",
           "Knicks' point margin per 48 minutes with each player on and off the floor, in the "
           "games\nhe played. The nine Knicks with the most minutes. On/off also reflects who "
           "a player shares the floor with.",
           "Source: ESPN play-by-play stints, regular-season games through Dec. 27, 2026.")
    fig.savefig(OUT / "candidate_3.png", dpi=150)
    plt.close(fig)


# ---------------------------------------------------------------- candidate 4
def candidate_4():
    p = pd.read_csv(OUT / "streak_paths.csv")
    fig = plt.figure(figsize=(8, 10), dpi=150)
    header(fig, "TO INFINITY, AND BEYOND!",
           "Every double-double streak of 10+ games since 2018-19, climbing game by game from "
           "its place on the season calendar.\nThen: how close Towns has come, and how far the "
           "model thinks this one can fly.",
           "Source: ESPN box scores through Dec. 27, 2026; model run Dec. 28. Streaks count "
           "within one season, over games played.", size=27)

    # flight paths
    ax = fig.add_axes([0.075, 0.43, 0.885, 0.43])
    for _, d in p.groupby("streak_id"):
        r = d.iloc[0]
        kat = r.player == "Karl-Anthony Towns" and r.season == 2027
        big = r.length >= 36
        color = TEAL if kat else (INK if big else "#aab4c2")
        ax.plot(d.season_day, d.game_in_streak, color=color,
                lw=3.6 if kat else (1.8 if big else 0.8), alpha=1 if (kat or big) else 0.7,
                zorder=5 if kat else (4 if big else 2))
        last = d.iloc[-1]
        if kat:
            ax.scatter(last.season_day, last.game_in_streak, s=90, color=TEAL, zorder=6)
            ax.text(last.season_day - 4, last.game_in_streak + 2.2,
                    "Karl-Anthony Towns\n30 and counting", color=TEAL, fontsize=10,
                    fontweight="bold", ha="right", va="bottom", linespacing=1.3)
        elif big:
            ax.scatter(last.season_day, last.game_in_streak, s=30, color=INK, zorder=6)
            lab = f"{r.player}, {int(r.length)}\n{r.season - 1}-{r.season % 100:02d}"
            side = r.length == 36
            ax.text(last.season_day + (5 if side else -4),
                    last.game_in_streak + (0 if side else 1), lab, fontsize=8.5,
                    ha="left" if side else "right", va="center" if side else "bottom",
                    linespacing=1.3)
    ax.set_xlim(0, p.season_day.max() + 5)
    ax.set_ylim(0, 66)
    ax.set_yticks([10, 20, 30, 40, 50, 60])
    ax.grid(axis="y", color=RULE, lw=0.6)
    ax.set_axisbelow(True)
    ax.tick_params(labelsize=8)
    ax.set_xlabel("Days after that season's opening night", fontsize=8)
    ax.text(0, 66.5, "Consecutive double-doubles", fontsize=8, color=MUTED, va="bottom")
    ax.text(230, 21.5, "2019-20 shutdown", fontsize=7.5, color=MUTED, ha="center",
            va="bottom")
    bare(ax)

    # 30 games, one tile each, shaded by rebounds to spare
    fig.text(0.035, 0.362, "HOW CLOSE: REBOUNDS IN ALL 30 GAMES", fontsize=12, **DISPLAY)
    ax2 = fig.add_axes([0.035, 0.105, 0.47, 0.245])
    for i, r in enumerate(log.itertuples()):
        col, row = i % 6, i // 6
        if r.reb == 10:
            fc, tc = AMBER, "white"
        elif r.reb == 11:
            fc, tc = FLAGSOFT, INK
        elif r.reb < 15:
            fc, tc = SOFT, INK
        else:
            fc, tc = TEAL, "white"
        ax2.add_patch(Rectangle((col, 4 - row), 0.92, 0.9, color=fc, lw=0))
        ax2.text(col + 0.46, 4 - row + 0.56, f"{int(r.reb)}", ha="center", va="center",
                 fontsize=11, color=tc, fontweight="bold")
        ax2.text(col + 0.46, 4 - row + 0.2, day(r.game_date_et), ha="center", va="center",
                 fontsize=5.6, color=tc)
    ax2.set_xlim(0, 6)
    ax2.set_ylim(0, 5)
    ax2.axis("off")
    for j, (fc, lab) in enumerate([(AMBER, "10"), (FLAGSOFT, "11"), (SOFT, "12-14"),
                                   (TEAL, "15+")]):
        x0 = 0.04 + j * 0.1
        fig.patches.append(Rectangle((x0, 0.079), 0.016, 0.012, color=fc,
                                     transform=fig.transFigure))
        fig.text(x0 + 0.022, 0.085, lab, fontsize=7.5, color=MUTED, va="center")

    # survival staircase
    fig.text(0.56, 0.362, "HOW FAR: CHANCE IT IS STILL ALIVE", fontsize=12, **DISPLAY)
    ax3 = fig.add_axes([0.56, 0.115, 0.4, 0.22])
    alive = nxt.chance_double_double.cumprod().tolist()
    for i, (r, a) in enumerate(zip(nxt.itertuples(), alive)):
        ax3.bar(i, a, width=0.68, color=[TEAL, "#62a2b0", SOFT][i])
        ax3.text(i, a + 0.025, f"{a:.0%}", ha="center", va="bottom", fontsize=14, **DISPLAY)
        ax3.text(i, -0.04, f"{31 + i} straight\n{day(r.game_date)}, {SHORT[r.opponent]}",
                 ha="center", va="top", fontsize=7.2, linespacing=1.4)
    ax3.set_ylim(0, 0.82)
    ax3.set_xlim(-0.5, 2.5)
    ax3.set_yticks([])
    ax3.set_xticks([])
    bare(ax3)
    fig.text(0.56, 0.062, "Each game's double-double chance, multiplied together.",
             fontsize=7.5, color=MUTED)
    fig.savefig(OUT / "candidate_4.png", dpi=150)
    plt.close(fig)


candidate_2()
candidate_3()
candidate_4()
print(BODY, DISPLAY)
