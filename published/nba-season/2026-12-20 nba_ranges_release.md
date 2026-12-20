---
repo: nba-props
---

# So You're Telling Me There's a Chance.

On any given night during an NBA broadcast, someone will tell you that a player "should get you 25." Should he? How often? And how far off can that number be before anybody admits it was just a guess? Those questions have been bugging me, so I built something that has to answer them. 

I'm not a gambler. I think I've only placed four sports bets in my life, but the math fascinates me.  How does Vegas know to set someone's points at 18.5, only to have them score 18 that night?  This result, of course, then leads to claims of rigging for everyone who bet the over on that fictional player.  It seemed like a worthy challenge to me: could I get close to the Vegas prop lines in a given sport?  

I chose basketball, because the unofficial launch of the NBA season is right around the corner on Christmas Day.  What a perfect time to launch a new website!  It's live at [merrittocracy.org/nba](https://merrittocracy.org/nba). For every game over a rolling seven day period, our model takes ten rotation players a team and gives each one a range for points, rebounds, assists, threes made, points plus rebounds, points plus rebounds plus assists, and minutes. It doesn't give you a single number to hang your hat on, because basketball doesn't work that way.

## Never Tell Me The Odds!

Here is Shai Gilgeous-Alexander as the page had him on the morning of Sunday, Dec. 13, before the Thunder played the Raptors.

The thin bar that runs from 20 to 45 points is where we expect him to land 8 times in 10. The thick bar that runs from 25 to 38 points represents the range where we expect him to land 50% of the time. The middle estimate, the number he's as likely to finish above or below, was 31. His chance of scoring 30 or more versus the Raptors that night was 53%.

Next to that sits a diamond, which is the average line for several popular sportsbooks. Seven book lines averaged him at 31.1 points. So our model, which never sees a betting line, and the market, which is nothing but betting lines, landed within a tenth of a point from each other. For the record, Shai went for 32 against the Raptors, and the final average line dropped to 30.9 before tipoff, so our model's middle estimate was technically closer. Take that, Vegas!



The 20 to 45 point range probably looks uselessly wide, but I'd argue it's the most honest thing on the page. One of the best scorers alive still has a 1-in-10 chance of scoring below 20 or scoring above 45 points, and a lone "31 points" hides both possibilities. This is what makes sports so compelling!  Just because there is a small chance of something happening, doesn't mean it's impossible.  What were the odds that the Chiefs would tie the Bills with 13 seconds left in the game after Buffalo had just taken a 36-33 lead in 2022?  I bet there was an AWS graphic on the screen after the Buffalo touchdown that said: Bills win probability, 98%. I also bet there is a ceremonial "jumping through the table" that happens in Buffalo every time "13 seconds" is mentioned.

Sorry.  Back to the site!  Tap a player and you get the rest of their data: every stat, the chance of a few rounded totals like a double-double, the injury report status, and what pushed the model results up or down. You'll also see the friendliest posted number on each side, meaning the lowest line for an over and the highest line for an under. Think of it as comparison shopping. It isn't a claim that the odd sportsbook out is wrong, and none of this is betting advice. It's just there to "inform the conversation". Yeah, yeah, let's go with that.

## Just A Bit Outside

So can a model that never sees the line keep up with Vegas? Well, nearly.

The yardstick to measure against is the closing line, the last number posted before tip-off and the best public forecast there is. Once the model design was finalized and cleared the necessary bars in training, we locked it in, then tested it a single time on games it had never seen: all of the 2025-26 season and the start of this season. We haven't adjusted it since, because a test you can retake isn't really a test.

Two models currently feed the site.  The primary predictions on the page are made days ahead, before anyone knows who's starting. They miss a player's points by 4.45 on average, which is 2.8% worse than the closing line, and it stays within 3.9% on every market. We also have a tip-off version that gets the starting five, the late scratches, and the game spread and total. It misses by 4.33 points, 1.1% worse than the closing line, and stays within 1.4% on every market.  The model switching happens auto-magically in the background as games get nearer to tip and more lineup information begins coming in.

Read those two together and you can see what the last bit of information is made of. Most of the gap between our early number and the market's final one is game-day news. The page gets some of it, not all. On 2024-25, the season we built on, the injury report read that morning closed about a third of the points gap, and the last report before tip left us about 1% behind the closing line. 

Are the ranges honest? When the ahead model said something was 60% to 70% likely to occur at a mark we picked, it happened 65.7% of the time. Read the same kind of call at the sportsbook's line and it came true only 55.6% of the time. Both of those figures are from 2024-25, the season we used to choose the model's inputs. We picked what worked best on those games, so the scores run a little kind.  But the line isn't a random place to stand. The line carries what the books know, in particular where the money has gone, so where they put the line tells you something our model doesn't have and never will. 

## You're Gonna Need A Bigger Boat

Getting that close to Vegas took 922 candidate inputs, nine seasons of box scores and play-by-play, and 225,662 player-games. The engine is boosted trees, which is a lot of small yes-or-no decision rules stacked on top of each other. It projects minutes first, then what a player does with each one.

Naturally I assumed something fancier would do better. We tried a neural network, a Markov chain that plays the game one possession at a time, a simulator that learned the game on its own, and a Bayesian box score model. On single stats, none of them beat the trees. The Markov chain finished 1.8% to 4.7% behind.

The simulators weren't a waste, though, because they understand things that move together. A player's points and the game total rise and fall with each other, and the simulators reproduce that relationship almost exactly. The neural network version of the game simulator even got the substitution rhythm right: it changed lineups exactly as often as real teams do. This work wasn't just an experiment. A model that plays a game possession-by-possession can also pick one up partway through, and the learned simulator is one of three candidates for the live in-game forecast we're still building.

## 'Tis But A Scratch

The biggest headache in forecasting the NBA is whether the guy even plays. Across 2024-25, a player listed as out the day before played 1.2% of the time, questionable played 46% of the time and probable played 85%.

To counteract this, the page rebuilds twelve times a day to keep up. When a player is listed as out, he loses his range and his teammates' ranges get reworked. A player who has missed games without being officially listed gets dimmed. Knowing the injury report helps a lot with guessing who plays, and much less with guessing points: with the report six hours before tip, the average miss on points improved by about 1%.

## Roads? Where We're Going We Don't Need Roads.

Here's what it isn't yet. Tonight's games are redone through the day as the NBA's injury report changes, but nothing updates once a game starts. Games later in the week still come from the days-ahead model. Next is the confirmed starting five, which teams post about 25 minutes before tip, and after that, in-game views. 

There's now a question box at the bottom of the NBA page. Type a question in plain English, such as "who has the best chance of a double-double tonight," "what is the range for Shai Gilgeous-Alexander," or "where does the model differ most from the books," and it answers with a small table. Every number in that table is taken straight from the page. A language model reads your question and works out what to look up, but it never writes the answer, so it can't invent a stat. It will tell you what our model expects and how that compares with the line. It won't tell you what to bet. It's a beta: it can misread a question, and it only takes about 200 questions a day across all visitors, so if it tells you it's busy, try again later.

There's also an [NFL page](https://merrittocracy.org/nfl) built off our NFL fantasy model, and golf and college football have a spot reserved.

So go find the player you argue about most and look at how wide his bar is. The model will give you a middle number if you insist, but the bar is the answer. When it's wide, that's the model telling you it doesn't know, and I'd love to hear a broadcaster try that sometime.

---

*Data via ESPN box scores and play-by-play, 2018-19 to date. Average miss is mean absolute error. Closing line comparisons cover 2025-26 and 2026-27 through Dec. 3, scored once on Dec. 4 after the model was frozen. Calibration, injury report and model comparison figures are from the 2024-25 development season. The Gilgeous-Alexander example was pulled from the page on Dec. 13; ranges and lines change daily. Model and page at [merrittocracy.org](https://merrittocracy.org).*
