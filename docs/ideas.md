# Ideas and what's next

> **Spoilers.**

## Next up

**A Mac version for a playtest.** Waiting to learn the tester's Mac: its chip and macOS version. The plan:

1. Download Godot's 4.8 export templates (1.35 GB). Not done yet.
2. Add a lighter graphics setting and make it the default on Mac. The outdoor views draw 40-57 million triangles a frame, which is too much for most Macs.
3. Export one zip for Apple and Intel Macs with Godot's built-in ad-hoc signature. No paid Apple account is needed. Apple chips also need the ETC2/ASTC texture setting turned on in the project.
4. Hide the Chapters menu, which spoils the ending.
5. Include a note for the tester: opening it for the first time (try once, then System Settings > Privacy & Security > Open Anyway), the controls, and what feedback helps.

It can't be tested on a Windows PC, so the first launch on the Mac is the real test. The automated player's script has to stay in, or the game's references to it need removing first.

**Someone who doesn't know the twist.** Watch them play without helping. You get only one first playthrough per person. Things to find out:

- When did they first suspect? The end card asks.
- Did they understand within a few minutes that the table moves the valley?
- Where did they get stuck, or try things at random?
- Did the reveal feel awe-inspiring?
- Did they notice the bell tower fall? From the table it is small and off to the left.
- How long did it take?

## Story to come back to

- Why the pieces must be collected, and who scattered them. A proposal is waiting in [story](story.md#why-must-the-pieces-be-collected-open).
- Whether "My Brother's Keeper" is free to use as a title.

### The catastrophe can't be avoided (possible twist, undecided)

*Added 25 December 2026.*

As [agreed so far](story.md), the Sleeper prevents an apocalypse but causes a smaller catastrophe that the next keepers must recover from, and the good ending comes from calibrating it so that the catastrophe never happens.

**The idea:** it turns out that causing a catastrophe is inevitable, and part of the keeper's work is to reset things for the next iteration.

**The doubt:** it may be too close to the ending of *The Entropy Centre*. Kept for later, not chosen.

**What it would affect, if chosen:**

- The good ending, which currently breaks the cycle and keeps the closed hand safe.
- The decision that this run is the culmination of the cycle, not one more turn of it. The player's actions would still need to matter.
- **The message of the game.** It would be about realisation and acceptance, not about being able to break the cycle.

**Why it could work:** acceptance could feed the sense of awe, if it's done well. It needs a lot more thought before it's chosen.

## Put off until later

- **Acts two and three**, the endings and new game plus.
- **Smaller Sleepers in puzzles.** Small versions of the robot as clues that make sense on a second playthrough.
- **Standing on what you move.** Raise something from the table, then cross it.
- **Permanent consequences** for optional secrets, used rarely.
- **Collectibles.**
- **Gamepad support.**
- **Light-beam puzzles**, from Behind the Wall.
- **Humour.** Behind the Wall's was liked. Whether it fits this game is undecided.
- **Birds and falling rocks.** Both are simple shapes. The rocks are fine for now, and the birds went unnoticed.
- **Hand-made models** (with Blender), if code-built scenery stops being enough.

## Known rough edges

- **Speed:** 84-97 frames a second outdoors at 3440x1440 on an RTX 5080, below the original target of 120.
- **Shimmer:** fine detail shimmers slightly from the top of the ridges.
- **Light near the west gap:** the `steady_west` check fails narrowly (4.4% of points change, and the limit is 4%).
- **`flick` check:** already failed in the original look before the later changes, and hasn't been looked into.
- **The reveal from the window:** the thumb crosses in front early and hides some of the fingers. Left as it is unless it bothers a player.
