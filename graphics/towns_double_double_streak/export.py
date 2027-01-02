"""Export every number the Towns candidates plot, from nba-props artifacts.

Read-only on nba-props. Run with nba-props' own interpreter so storyline imports.
Streaks and double-doubles are counts of box-score rows (10+ in two of pts, reb, ast,
the repo's definition), within a regular season, over games the player appeared in.
"""

from pathlib import Path

import pandas as pd
from nbaprops import storyline as st

REPO = Path("/Users/stephenmerritt/nba-props/data/mini")
TIDY = REPO / "tidy_long"
BUILD = REPO / "site_build"
OUT = Path("graphics/towns_double_double_streak")
KAT = "Karl-Anthony Towns"


def runs(flags):
    """Lengths of consecutive True runs as (start_index, length)."""
    out, start = [], None
    for i, f in enumerate(list(flags) + [False]):
        if f and start is None:
            start = i
        elif not f and start is not None:
            out.append((start, i - start))
            start = None
    return out


streaks, rates = [], []
for season in range(2019, 2028):
    games, box = st.load(TIDY, season)
    g = games[["espn_game_id", "tip_utc", "game_date_et"]]
    p = box[~box.did_not_play.fillna(False)].merge(g, on="espn_game_id")
    p = p.sort_values(["tip_utc", "espn_game_id"], kind="stable")
    p["dd"] = ((p[["pts", "reb", "ast"]] >= 10).sum(axis=1) >= 2)
    for pid, d in p.groupby("espn_player_id", sort=False):
        d = d.reset_index(drop=True)
        name = d.player_name.iloc[-1]
        if name == KAT:
            rates.append((season, len(d), int(d.dd.sum()), d.dd.mean(), d.reb.mean(),
                          d.minutes.mean()))
        for start, n in runs(d.dd):
            if n >= 10:
                streaks.append((season, pid, name, n, d.game_date_et.iloc[start],
                                d.game_date_et.iloc[start + n - 1], start == 0,
                                start + n == len(d)))
s = pd.DataFrame(streaks, columns=["season", "player_id", "player", "length", "first_day",
                                   "last_day", "opening", "open_ended"])
s.sort_values(["length", "season"], ascending=[False, True]).to_csv(OUT / "streaks.csv",
                                                                     index=False)
pd.DataFrame(rates, columns=["season", "games", "double_doubles", "dd_rate", "rpg",
                             "mpg"]).to_csv(OUT / "towns_seasons.csv", index=False)

# 2026-27 game log
games, box = st.load(TIDY, 2027)
g = games[["espn_game_id", "tip_utc", "game_date_et", "home_team", "away_team"]]
k = box[(box.player_name == KAT) & ~box.did_not_play.fillna(False)].merge(g, on="espn_game_id")
k = k.sort_values("tip_utc").reset_index(drop=True)
k["opponent"] = k.away_team.where(k.home, k.home_team)
k[["game_date_et", "tip_utc", "opponent", "home", "minutes", "pts", "reb", "ast"]].to_csv(
    OUT / "game_log.csv", index=False)

# season ranks
tg = st.team_games(games, box)
pg = st.player_games(games, box, tg)
players, pool = st.player_season(pg, tg)
me = players[players.player_name == KAT].copy()
me["qualifiers"] = pool["qualifiers"]
me[["player_name", "gp", "ppg", "rpg", "mpg", "reb_per36", "reb_per36_rank", "rpg_rank",
    "qualifiers"]].to_csv(OUT / "towns_ranks.csv", index=False)

# on / off
stints = pd.read_parquet(TIDY / "stints.parquet")
oo = st.on_off(stints, games, box, "New York Knicks")
oo.to_csv(OUT / "knicks_on_off.csv", index=False)

# stored forecasts: the run made on the day of each game (pregame), and the latest run
rows = []
for fn in sorted((BUILD / "archive").glob("forecast_*.parquet")):
    f = pd.read_parquet(fn)
    f = f[f.player_name == KAT]
    for r in f.itertuples():
        if str(r.as_of)[:10] == str(r.game_date)[:10]:
            rows.append((str(r.game_date)[:10], r.opponent, str(r.tip_utc), r.reb_q10,
                         r.reb_q50, r.reb_q90, r.chance_reb_10plus, r.chance_double_double))
cols = ["game_date", "opponent", "tip_utc", "reb_q10", "reb_q50", "reb_q90",
        "chance_reb_10plus", "chance_double_double"]
pre = pd.DataFrame(rows, columns=cols)
pre = pre.merge(k[["game_date_et", "pts", "reb", "ast"]].rename(
    columns={"game_date_et": "game_date"}).astype({"game_date": str}), on="game_date")
pre.to_csv(OUT / "forecast_pregame.csv", index=False)

f = pd.read_parquet(BUILD / "forecast.parquet")
f = f[f.player_name == KAT].sort_values("game_date")
f[["as_of", "game_date", "opponent", "venue", "reb_q10", "reb_q25", "reb_q50", "reb_q75",
   "reb_q90", "chance_reb_10plus", "chance_double_double"]].to_csv(
    OUT / "forecast_next.csv", index=False)

# checks
print(s.sort_values("length", ascending=False).head(6).to_string(index=False))
print(s[s.opening].sort_values("length", ascending=False).head(4).to_string(index=False))
done = s[s.season < 2027]
print("finished seasons >=10/20/30:", (done.length >= 10).sum(), (done.length >= 20).sum(),
      (done.length >= 30).sum())
print("Towns streaks:", s[s.player == KAT][["season", "length"]].values.tolist())
print(pd.DataFrame(rates).to_string(index=False))
print("reb==10", (k.reb == 10).sum(), "reb 10 or 11", k.reb.isin([10, 11]).sum(),
      "reb<=11", (k.reb <= 11).sum(), "min pts", k.pts.min(), "n", len(k))
print(me[["gp", "ppg", "rpg", "mpg", "reb_per36", "reb_per36_rank"]].to_string(index=False), pool)
print(oo.head(9)[["player_name", "games", "net_on", "net_off", "on_off"]].to_string(index=False))
mine = tg[tg.team == "New York Knicks"]
print([c for c in mine.columns][:14])
m = mine.pts - mine.opp_pts
print("record", (m > 0).sum(), (m < 0).sum(), "close", ((m > 0) & (m <= 5)).sum(),
      ((m < 0) & (m >= -5)).sum())
print(mine[mine.opponent == "Utah Jazz"][["game_date_et", "pts", "opp_pts"]].to_string(index=False))
print(pre.to_string(index=False))
print("mean", pre.chance_double_double.mean(), "product", pre.chance_double_double.prod())
print(f[["game_date", "chance_double_double"]].to_string(index=False),
      f.chance_double_double.prod())
print("odds", 1 / 0.73**30, 1 / 0.78**30, 0.5 ** (1 / 30))
