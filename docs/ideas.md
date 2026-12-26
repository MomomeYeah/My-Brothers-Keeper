# Ideas and what's next

> **Spoilers.**

## Next up

**The first playtest by someone new (under way).** On 25 December 2026 a tester with an M1 Mac and the latest macOS was sent the GitHub link and the steps in the [README](../README.md#play-it-mac). They run the game through Godot itself, starting in the original look because it is lighter. No word back yet. The steps have never been tried on a Mac. When the tester replies, record what they say here, including which look they used.

**A medium graphics setting (likely next).** Keep the realistic surfaces but cut the heaviest effects and plants, for computers like an M1 Mac. The realistic look draws 40-57 million triangles a frame outdoors. Not started, and it may still not be enough for an M1.

**A packaged Mac app (fallback).** Only if running it through Godot doesn't work out, or for testers who aren't technical:

1. Download Godot's 4.8 export templates (1.35 GB). Ask first; not done yet.
2. Export one zip for Apple and Intel Macs with Godot's built-in ad-hoc signature. No paid Apple account is needed. Apple chips also need the ETC2/ASTC texture setting turned on in the project.
3. Make the lighter setting the default on Mac, and hide the Chapters menu, which spoils the ending.
4. Include a note: opening it for the first time (try once, then System Settings > Privacy & Security > Open Anyway), the controls, and what feedback helps.

The automated player's script has to stay in, or the game's references to it need removing first.

**Someone who doesn't know the twist.** Watch them play without helping. You get only one first playthrough per person. Things to find out:

- When did they first suspect? The end card asks.
- Did they understand within a few minutes that the table moves the valley?
- Where did they get stuck, or try things at random?
- Did the reveal feel awe-inspiring?
- Did they notice the bell tower fall? From the table it is small and off to the left.
- How long did it take?
- Where did they stop just to look?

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

**A way to keep the player's actions meaningful (suggested by Claude, not agreed):** the catastrophe is inevitable, but its *cost* isn't. The keeper can't stop the Sleeper's rising from destroying things, but can change who survives and what the next keeper inherits. That would fit the theme of gentleness, and might set the game apart from *The Entropy Centre*.

**Why it could work:** acceptance could feed the sense of awe, if it's done well. It needs a lot more thought before it's chosen.

### The keeper's colleagues (from the first version of the backstory)

Before the hidden truth was settled, the first idea was that a disaster broke the robot, wiped out the keeper's colleagues and took the keeper's memory, and that the keeper had seen it coming and left themselves notes. The notes and the lost memory survive in the [story](story.md). The colleagues don't, and could still be used.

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

## Watch out for

- **The twist may be too visible.** The ridges' rounder ends look a bit more like fingertips from the window than they used to. If testers guess early, make them blunter.
- **Realism can make a place feel ordinary.** Keep checking that it still feels mysterious.
- **Similar games.** *Maquette* also has a small model that changes the full-size world. Repeated keepers recall *Talos Principle 1*: there you know early on that you're a robot, while here it is a secret, and this keeper is the culmination and not one more try. *The Entropy Centre* also has a recurring catastrophe.

## Known rough edges

- **Speed:** 84-97 frames a second outdoors at 3440x1440 on an RTX 5080, below the original target of 120.
- **Shimmer:** fine detail shimmers slightly from the top of the ridges.
- **Light near the west gap:** the `steady_west` check fails narrowly (4.4% of points change, and the limit is 4%).
- **`flick` check:** already failed in the original look before the later changes, and hasn't been looked into.
- **The reveal from the window:** the thumb crosses in front early and hides some of the fingers. Left as it is unless it bothers a player.
