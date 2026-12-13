# Data packet: the NBA model and merrittocracy.org (release article)

Prepared 2026-12-13 from the nba-props repo (CLAUDE.md, docs/eda_catalog.md, the site code and
the Mac Mini's first runs). This is source material for a draft, not prose to publish. Every
number below is from the repo's own records; where a number has a caveat it is stated beside it.
Anything not listed here should be asked for, not guessed.

## 1. What launched

- merrittocracy.org went live on 2026-12-12. Landing page, an NBA page (/nba) and, from
  2026-12-13, an NFL page (/nfl, from the fantasy model; a separate piece of work). Golf and
  college football are placeholders.
- The NBA page shows, for every rotation player (ten a team) in every game of the next seven
  days: a range for points, rebounds, assists, threes made, points + rebounds, points +
  rebounds + assists, and minutes.
- A range is two bars and a line: where he lands 8 times in 10, where he lands half the time,
  and the middle estimate.
- Beside the range, where sportsbooks have posted one: the books' average line (about eight
  sportsbooks), how far our middle estimate is from it, and the friendliest posted number on
  each side with its price. No sportsbook is named.
- Per player, on a tap: every stat, the chance of a few round marks (for example 30 or more
  points, a double-double, a triple-double), injury report status, and the model's biggest
  pushes up or down.
- The injury report is applied: a player listed as out gets no range, his teammates' ranges are
  redone, and a player who has missed games without being listed is dimmed.
- It runs by itself: new games in at 03:15, forecast at 04:30, the page rebuilt twelve times a
  day (06:00, 11:25, hourly 13:25 to 22:25 Eastern) so same-day lines and injury changes show.
- First live build (2026-12-12): 55 games over 7 days, 1,100 player rows, lines for all 8 of
  that night's games from 8 sportsbooks.

## 2. What the model is

- Trained on nine seasons of ESPN box scores and play-by-play (2018-19 on): 225,662
  player-games as of 2026-12-12.
- 922 candidate features per player-game in 12 groups; boosted trees; minutes first, then a
  per-minute rate for each stat. Pruned lists per stat.
- It does NOT take the betting line as an input. The line is shown for comparison only.
- Two named versions. Say which one a number comes from:
  - The AHEAD model: uses nothing that is only known on game day (no starting five, no late
    scratches, no game spread or total). This is the one on the page, because the page is made
    days ahead.
  - The TIP-OFF model: uses all 12 groups, including game-day information. Used for the
    comparison with the closing line. It is not on the page yet (see section 6).
- Every forecast is a range, built from the model's own out-of-sample misses.

## 3. How good is it (the honest scoreboard)

The yardstick is the sportsbooks' closing line: the best public forecast there is. The test
seasons (2025-26 and 2026-27 through 2026-12-03) were scored ONCE, on 2026-12-04, after the
model was frozen. Nothing was tuned against them.

- Tip-off model: its average miss is 1.1% worse than the closing line's on points, and within
  1.4% on every market. Average miss 4.33 points, 4.31 minutes.
- Ahead model: 2.8% worse than the closing line on points, within 3.9% on every market. Average
  miss 4.45 points, 4.71 minutes.
- Plain reading: a model that never sees a betting line, working a day or more ahead, misses a
  player's points by about four and a half on average, and the market at tip-off does about a
  tenth of a point better.
- Are the ranges honest? On fixed marks, when the ahead model says 60% to 70%, it happens
  65.7% of the time (2024-25 season; see the caveat in section 7).

## 4. What we learned building it (candidate storylines)

Each of these has numbers behind it in the repo's catalog. 2024-25 figures are from the season
the model's feature lists were chosen on, so they are development results, not a clean test.

1. The closing line is very hard to beat, and getting within about 1% to 3% of it took 922
   features. The last several ideas each moved the score by tenths of a percent.
2. Fancier did not mean better. Tried beside the boosted trees: a neural network, a Markov chain
   that plays the game one possession at a time, a learned game simulator, a Bayesian box-score
   model fitted by MCMC. On single stats none beat the main model. The Markov chain was 1.8% to
   4.7% behind it.
3. What the simulators ARE good for: things that move together. A player's points and the game
   total rise and fall together (real correlation about +0.18); the simulators reproduce that
   (+0.165 to +0.183). The learned simulator's substitution pattern matched real games (a new
   five on the floor in 8.6% of possessions, real 8.6%).
4. In-game: models that read the game so far (at minutes 6 to 42) beat a straight-line
   projection at every checkpoint; a sequence network and boosted trees finished within about
   1% of each other. None of it is live yet.
5. The injury report, measured (2024-25, 45,040 player rows): a player listed Out the day
   before plays 1.2% of the time, Questionable 46%, Probable 85%. At 5:30 PM Eastern the day
   before, 54% of player rows are on teams that have not reported yet. Knowing the report
   improved the who-plays forecast a lot (log loss 0.394 to 0.296 by late evening) but moved
   the points forecast only a little (average miss 4.470 to 4.444).
6. Sportsbooks disagree more than people think, and it mostly does not matter. In 2024-25 a
   book's main line was a full point away from the consensus in about 10% of cases at the open
   and 13% at the close. Most of that gap is cancelled by the price the book attaches. About
   three quarters of the gaps at the open were gone by the close, and the consensus moved toward
   the odd book (30%) almost as often as the book moved to the consensus (38%).
7. The best posted line differs from the most common line for 16% to 23% of props. On the first
   live night it was 19% (13 of 70). That is why the page shows a "friendliest posted number":
   as a shopping aid, with no claim that the odd book is wrong.
8. Our chance against the book's: at the opening line the ahead model's chances score 0.4%
   behind the book's own (log loss 0.69084 against 0.68794), better than a coin flip, and ahead
   of the book on assists. A blend of the two beat the opening book.
9. A subtle one: read at the book's line, our 60% to 70% calls come true only 55.6% of the
   time; read at marks we choose, 65.7%. The line itself carries the book's information; the
   ranges are not wrong.
10. Lines appear later than assumed: the evening before or game day. So the page shows ranges
    days ahead and fills in lines as they post; our early number is kept and shown beside the
    books' opening line once it exists.

## 5. Angles for the piece

- Release piece: "here is what we built and how to read it", with one worked player.
- Narrative check: "Can a model that never sees the line keep up with Vegas?" Answer: nearly,
  within 1% to 3%, and here is what the last 1% is made of (game-day information).
- Ranges over point estimates: why "16 to 39 points, middle 26" is more honest than "26.5".
- The kitchen-sink story: five kinds of model, what each was good and bad at.
- House voice: "our model"; ranges, never a bare number; full player names; every rank names
  its measure; test what everyone is saying against the data.

## 6. What it is not, and what is next

- Not picks and not betting advice. Site wording: "They're here to inform the conversation, not
  to tell anyone how to bet."
- No same-day model on the page yet. The tip-off model exists and was scored, but on the page
  today every game, including tonight's, comes from the ahead model plus the injury report.
- Nothing is live in-game.
- Next: a same-day version, in-game views, NFL (live), golf and college football.

## 7. Guardrails for whoever drafts

- Do not lead with, or build the piece on, betting returns. The repo has return figures; they
  are secondary tables at first-posted prices and are deliberately left out of this packet.
- Do not say the model "beats" the sportsbooks. It is 1.1% (tip-off) and 2.8% (ahead) behind
  the closing line on points.
- Keep the two models apart: the 1.1% figure is the tip-off model, which is not on the page.
- Test-season figures (section 3, first three bullets) are the clean ones. Figures marked
  2024-25 are from the development season.
- Name no sportsbook. "Sportsbooks' average line", "friendliest posted number".
- Any player example must be pulled fresh on the day of writing; ranges change daily. Format of
  a row, from the 2026-12-11 preview (illustrative only, out of date): Victor Wembanyama,
  points 16 to 39, middle 26, books' average line 30.4.
- Terms a general reader needs once: "middle estimate" (the median), "8 times in 10" (the 10th
  to 90th percentile), "closing line" (the last line before tip-off), "average miss" (mean
  absolute error).

## 8. Available on request (not in this packet)

- Average miss by stat for both models beside the closing line (a small table or chart).
- A fresh worked example for any player on the current slate, with his reasons.
- Screenshots of the page (legend, one game, one player's detail).
- The calibration table (stated chance against how often it happened).
- Feature groups and the most important features per stat.
