# nba_christmas_slate graphics (rebuilt on data through Dec. 23, forecast run Dec. 24)

Article placeholders:
- `slate_table.png` - table - the real Christmas slate (intro placeholder): records, net rating ranks, last-season fall-backs, what to watch. Script: scripts/nba_christmas_slate_table.R
- `flex_slate_table.png` - table - the flexed slate (Lakers-Mavericks, Grizzlies-Rockets, Timberwolves-Nuggets, Spurs-Heat, Celtics-76ers), teams side by side with net rating gap and meetings, plus a computed strip: top-ten teams 4 to 7, top-ten games 0 to 2, winning percentage .640 to .688. Script: build_flex_table.R

Optional hero candidates:
- `candidate_2.png` - chart - all 30 teams by net rating; six top-ten teams (Rockets, Grizzlies, Pistons, Hawks, Mavericks, Trail Blazers) are home for Christmas.
- `candidate_3.png` - chart - rank strip: where the ten teams of the real slate and the flexed slate sit in the net rating ranking (4 top-ten teams vs 7).
- `candidate_4.png` - chart, WILDCARD - model range and middle vs the books' average line for 14 stars; Wembanyama, Antetokounmpo and LaMelo Ball sit 4+ points under; Doncic and LeBron James in amber.

Data: teams.csv, players.csv, forecast_dec25.csv, lines_dec25.csv, head_to_head.csv (exported by export.py and export_h2h.py via nbaprops.storyline).
