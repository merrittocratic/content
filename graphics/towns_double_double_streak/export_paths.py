"""Game-by-game path of every 10+ double-double streak, for the wildcard (read-only)."""

from pathlib import Path

import pandas as pd
from nbaprops import storyline as st

TIDY = Path("/Users/stephenmerritt/nba-props/data/mini/tidy_long")
OUT = Path("graphics/towns_double_double_streak")

rows, sid = [], 0
for season in range(2019, 2028):
    games, box = st.load(TIDY, season)
    opening = pd.to_datetime(games.game_date_et.astype(str)).min()
    p = box[~box.did_not_play.fillna(False)].merge(
        games[["espn_game_id", "tip_utc", "game_date_et"]], on="espn_game_id")
    p = p.sort_values(["tip_utc", "espn_game_id"], kind="stable")
    p["dd"] = (p[["pts", "reb", "ast"]] >= 10).sum(axis=1) >= 2
    p["day"] = (pd.to_datetime(p.game_date_et.astype(str)) - opening).dt.days
    for _, d in p.groupby("espn_player_id", sort=False):
        d = d.reset_index(drop=True)
        block = (~d.dd).cumsum()
        for _, run in d[d.dd].groupby(block[d.dd]):
            if len(run) >= 10:
                sid += 1
                for n, r in enumerate(run.itertuples(), 1):
                    rows.append((sid, season, r.player_name, n, r.day, len(run)))
pd.DataFrame(rows, columns=["streak_id", "season", "player", "game_in_streak", "season_day",
                            "length"]).to_csv(OUT / "streak_paths.csv", index=False)
print(sid, "streaks")
