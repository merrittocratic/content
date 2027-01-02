"""Read-only export of artifacts for the Christmas slate graphics.
Run with the nba-props interpreter from the content repo root:
  /Users/stephenmerritt/nba-props/.venv/bin/python graphics/nba_christmas_slate/export.py
Uses nbaprops.storyline's own functions (no new formulas)."""
from pathlib import Path

import pandas as pd
from nbaprops import storyline as s

TIDY = Path("/Users/stephenmerritt/nba-props/data/mini/tidy_long")
BUILD = Path("/Users/stephenmerritt/nba-props/data/mini/site_build")
OUT = Path("graphics/nba_christmas_slate")

games, box = s.load(TIDY)
tg = s.team_games(games, box)
season = s.team_season(tg)
sched = s.schedule(tg, season)
last10 = s.team_season(tg.groupby("team").tail(10))

t = season[["team", "wins", "losses", "off_rtg", "off_rtg_rank", "def_rtg", "def_rtg_rank",
            "net_rtg", "net_rtg_rank", "pace", "pace_rank"]]
t = t.merge(last10[["team", "wins", "losses", "net_rtg", "net_rtg_rank"]].rename(
    columns={"wins": "l10_wins", "losses": "l10_losses", "net_rtg": "l10_net_rtg",
             "net_rtg_rank": "l10_net_rtg_rank"}), on="team")
t = t.merge(sched[["team", "wins_vs_500", "losses_vs_500", "schedule_rank"]], on="team")
t.to_csv(OUT / "teams.csv", index=False)

pg = s.player_games(games, box, tg)
ptab, pool = s.player_season(pg, tg)
names = ["Luka Doncic", "Victor Wembanyama", "Shai Gilgeous-Alexander", "Stephen Curry",
         "Giannis Antetokounmpo", "Jayson Tatum", "Jamal Murray", "Jalen Brunson",
         "Karl-Anthony Towns", "Nikola Jokic", "Tyrese Maxey", "LeBron James",
         "Cooper Flagg", "Kevin Durant", "Alperen Sengun", "Jaylen Brown", "LaMelo Ball",
         "Joel Embiid", "Anthony Edwards"]
p = ptab[ptab.player_name.isin(names)][["player_name", "team", "gp", "team_games", "ppg", "ppg_rank",
                                        "rpg", "rpg_rank", "ts", "ts_rank"]]
p.to_csv(OUT / "players.csv", index=False)

f = pd.read_parquet(BUILD / "forecast.parquet")
f = f[f.game_date.astype(str) == "2026-12-25"]
keep = ["player_name", "team", "opponent", "tip_et", "injury_status", "pts_q10", "pts_q50", "pts_q90",
        "reb_q10", "reb_q50", "reb_q90", "ptsrebast_q10", "ptsrebast_q50", "ptsrebast_q90",
        "chance_pts_30plus", "chance_double_double", "chance_triple_double"]
f[keep].to_csv(OUT / "forecast_dec25.csv", index=False)
ln = pd.read_parquet(BUILD / "lines.parquet")
ln = ln[(ln.stat == "pts") & (ln.game_date.astype(str) == "2026-12-25")]
ln = ln.sort_values("snapshot_utc").groupby("player_name").tail(1)
ln[["player_name", "line_mean", "books", "snapshot_utc"]].to_csv(OUT / "lines_dec25.csv", index=False)
print(len(t), len(p), len(f), len(ln), pool)
