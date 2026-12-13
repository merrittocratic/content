---
repo: nba-props
---

# So You're Telling Me There's a Chance.

Somebody on a broadcast will tell you tonight that a player "should get you 27." Should he? How often? And how far off can that number be before anybody admits it was a guess? Those questions have been bugging me, so I built something that has to answer them. [STEVE: one or two sentences on why the NBA, why now.]

It's live at [merrittocracy.org/nba](https://merrittocracy.org/nba). For every game over the next seven days, our model takes ten rotation players a team and gives each one a range for points, rebounds, assists, threes made, points plus rebounds, points plus rebounds plus assists, and minutes. It doesn't give you a single number to hang your hat on, because basketball doesn't work that way.

## Never Tell Me The Odds!

Here is Shai Gilgeous-Alexander as the page had him on the morning of Sunday, Dec. 13, before the Thunder played the Raptors.

The thin bar ran from 20 points to 45. That's where we expect him to land 8 times in 10. The thick bar ran from 25 to 38, where he lands half the time. The middle estimate, the number he's as likely to finish above as below, was 31. The chance of 30 or more was 53%.

Next to that sits a diamond, which is the sportsbooks' average line. Seven books had him at 31.1. So our model, which never sees a betting line, and the market, which is nothing but betting lines, landed a tenth of a point apart.

[GRAPHIC: screenshot of the page, legend plus the Gilgeous-Alexander row and his detail view]

That 20 to 45 probably looks uselessly wide. I'd argue it's the most honest thing on the page. One of the best scorers alive still has a 1-in-10 night below 20 and a 1-in-10 night above 45, and a lone "31" hides both.

Tap a player and you get the rest: every stat, the chance of a few round marks like a double-double, the injury report status, and what pushed the model up or down. You'll also see the friendliest posted number on each side, meaning the lowest line for an over and the highest for an under. Think of it as comparison shopping. It isn't a claim that the odd sportsbook out is wrong, and none of this is betting advice. It's there to inform the conversation.

## Just A Bit Outside

So can a model that never sees the line keep up with Vegas? Nearly.

The yardstick is the closing line, the last number posted before tip-off and the best public forecast there is. We froze the model and then scored it once, on the 2025-26 season and the start of this one, with no tuning afterward.

The version on the page is made days ahead, before anyone knows who's starting. It misses a player's points by 4.45 on average, which is 2.8% worse than the closing line, and it stays within 3.9% on every market. We also have a tip-off version that gets the starting five, the late scratches, and the game spread and total. It misses by 4.33 points, 1.1% worse than the closing line, and stays within 1.4% on every market. That one isn't on the page yet.

Read those two together and you can see what the last bit is made of. Most of the gap between our early number and the market's final one closes when you hand the model what gets learned on game day.

Are the ranges honest? When the early model said something was 60% to 70% likely at a mark we picked, it happened 65.7% of the time. Read the same kind of call at the sportsbook's line and it came true only 55.6% of the time. The line isn't a random place to stand. It carries what the books know, and where they put it tells you something our model doesn't have. Both of those figures are from 2024-25, the season we used to choose the model's inputs, so treat them as practice scores and not the final exam.

## You're Gonna Need A Bigger Boat

Getting that close took 922 candidate inputs, nine seasons of box scores and play-by-play, and 225,662 player-games. The engine is boosted trees, which is a lot of small yes-or-no decision rules stacked on top of each other. It projects minutes first, then what a player does with each one.

Naturally I assumed something fancier would do better. We tried a neural network, a Markov chain that plays the game one possession at a time, a simulator that learned the game on its own, and a Bayesian box score model. On single stats, none of them beat the trees. The Markov chain finished 1.8% to 4.7% behind.

The simulators weren't a waste, though, because they understand things that move together. A player's points and the game total rise and fall with each other, and the simulators reproduce that relationship almost exactly. The learned one even substituted like a real coach, putting a new five on the floor as often as actual NBA teams do.

## 'Tis But A Scratch

The biggest headache in forecasting the NBA is whether the guy even plays. Across 2024-25, a player listed as out the day before played 1.2% of the time, questionable played 46% of the time and probable played 85%.

The page rebuilds twelve times a day to keep up with that. When a player is listed as out, he loses his range and his teammates' ranges get redone. A player who has missed games without being listed gets dimmed. Knowing the injury report helps a lot with guessing who plays, and much less with guessing points: the average miss only improved from 4.470 to 4.444.

## Roads? Where We're Going We Don't Need Roads.

Here's what it isn't yet. Every game on the page, including tonight's, comes from the early model plus the injury report. Nothing updates once the game starts. A same-day version is next on the list, followed by in-game views. There's also an [NFL page](https://merrittocracy.org/nfl) built off our fantasy model, and golf and college football have a spot reserved.

So go find the player you argue about most and look at how wide his bar is. The model will give you a middle number if you insist, but the bar is the answer. When it's wide, that's the model telling you it doesn't know, and I'd love to hear the broadcast try that sometime.

---

*Data via ESPN box scores and play-by-play, 2018-19 to date. Average miss is mean absolute error. Closing line comparisons cover 2025-26 and 2026-27 through Dec. 3, scored once on Dec. 4 after the model was frozen. Calibration, injury report and model comparison figures are from the 2024-25 development season. The Gilgeous-Alexander example was pulled from the page on Dec. 13; ranges and lines change daily. Model and page at [merrittocracy.org](https://merrittocracy.org).*
