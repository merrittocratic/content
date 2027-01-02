"""Head-to-head results this season for each pairing used in the graphics (read-only).
/Users/stephenmerritt/nba-props/.venv/bin/python graphics/nba_christmas_slate/export_h2h.py"""
from pathlib import Path

import pandas as pd
from nbaprops import storyline as s

TIDY = Path("/Users/stephenmerritt/nba-props/data/mini/tidy_long")
OUT = Path("graphics/nba_christmas_slate")
games, box = s.load(TIDY)
tg = s.team_games(games, box)
pairs = [("San Antonio Spurs", "New York Knicks"), ("Miami Heat", "Boston Celtics"),
         ("Philadelphia 76ers", "Los Angeles Lakers"), ("Oklahoma City Thunder", "Minnesota Timberwolves"),
         ("Denver Nuggets", "Golden State Warriors"), ("Philadelphia 76ers", "Boston Celtics"),
         ("Dallas Mavericks", "Los Angeles Lakers"), ("Houston Rockets", "Minnesota Timberwolves"),
         ("Memphis Grizzlies", "Denver Nuggets"), ("Oklahoma City Thunder", "Denver Nuggets"),
         ("Memphis Grizzlies", "Houston Rockets"), ("San Antonio Spurs", "Miami Heat"),
         ("Boston Celtics", "Philadelphia 76ers"), ("Minnesota Timberwolves", "Denver Nuggets")]
rows = []
for a, b in pairs:
    m = tg[(tg.team == a) & (tg.opponent == b)]
    det = "; ".join(
        str(r.game_date_et) + " " + a.split()[-1] + " " + str(int(r.pts)) + "-" + str(int(r.opp_pts))
        for r in m.itertuples())
    rows.append(dict(a=a, b=b, meetings=len(m), detail=det))
pd.DataFrame(rows).to_csv(OUT / "head_to_head.csv", index=False)
print(pd.DataFrame(rows).to_string())
