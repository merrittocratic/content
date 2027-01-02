"""Which streak definition gives the draft's 65 (10+) and 8 (20+)? (read-only)"""

from pathlib import Path

import pandas as pd
from nbaprops import storyline as st

TIDY = Path("/Users/stephenmerritt/nba-props/data/mini/tidy_long")


def lengths(flags):
    n, out = 0, []
    for f in list(flags) + [False]:
        if f:
            n += 1
        elif n:
            out.append(n)
            n = 0
    return out


res = {"missed team game ends it": [], "carries across seasons": [], "zero-minute rows dropped": []}
carry = []
for season in range(2019, 2027):
    games, box = st.load(TIDY, season)
    g = games[["espn_game_id", "tip_utc"]]
    played = box[~box.did_not_play.fillna(False)].merge(g, on="espn_game_id")
    played["dd"] = (played[["pts", "reb", "ast"]] >= 10).sum(axis=1) >= 2
    played = played.sort_values(["tip_utc", "espn_game_id"], kind="stable")
    carry.append(played)
    tg = st.team_games(games, box)[["espn_game_id", "team"]].merge(g, on="espn_game_id")
    tg = tg.sort_values("tip_utc")
    tg["n"] = tg.groupby("team").cumcount()
    p = played.merge(tg[["espn_game_id", "team", "n"]], on=["espn_game_id", "team"])
    for _, d in p.groupby("espn_player_id", sort=False):
        d = d.sort_values("n")
        cont = d.dd & d.dd.shift(fill_value=False) & (d.n.diff() == 1) & (d.team == d.team.shift())
        block = (~cont).cumsum()
        res["missed team game ends it"] += d[d.dd].groupby(block[d.dd]).size().tolist()
    for _, d in played[played.minutes > 0].groupby("espn_player_id", sort=False):
        res["zero-minute rows dropped"] += lengths(d.dd)
for _, d in pd.concat(carry).groupby("espn_player_id", sort=False):
    res["carries across seasons"] += lengths(d.dd)
for k, v in res.items():
    print(k, [sum(x >= t for x in v) for t in (10, 20, 30)], sorted(v)[-4:])
