# Ideas and what's next

> **Spoilers.**

## Next up

**More to discover under the water (idea).** See [below](#something-under-the-water-and-more-to-find).

**A medium graphics setting (likely next).** Keep the realistic surfaces but cut the heaviest effects and plants, for computers like an M1 Mac. The realistic look draws 40-57 million triangles a frame outdoors. Not started, and it may still not be enough for an M1.

**Someone who doesn't know the twist.** Watch them play without helping. You get only one first playthrough per person. Things to find out:

- When did they first suspect? The end card asks.
- Did they understand within a few minutes that the table moves the valley?
- Where did they get stuck, or try things at random?
- Did the reveal feel awe-inspiring?
- Did they notice the bell tower fall? From the table it is small and off to the left.
- How long did it take?
- Where did they stop just to look?

## The first playtest by someone new

*December 2026, on an M1 Mac through Godot. Which look the tester used, how smoothly it ran and when they first suspected were not recorded.*

- **The ending was very surprising and very epic**, which is exactly the reaction hoped for.
- They reached the East House without draining the water, by jumping from the west ridge to the northern shore. This is now allowed; see [decisions](decisions.md#act-one).
- **They were stuck for good:** the four ridges stopped answering. Found and fixed; see the [design history](act-one-design.md#changes-after-the-first-outside-playtest).
- It was hard to tell which gap a piece would go into. There is now a preview.
- Footsteps were a bit loud. Now quieter.
- They missed the buildings under the water, and wanted more to be epic and intriguing.

## Something under the water, and more to find

*From the first outside playtest. Ideas for later, not designed.*

**The aim:** make people want to drain the water because they have glimpsed something in it, and then reward them for exploring. What is there now is too subtle to notice.

- Environmental storytelling in the ruined houses: signs of people afraid of a catastrophe they could feel coming, like the pebbles in the jar.
- More to see in each ruin, so that exploring unravels a little of the mystery.

**Proposals from Claude, not agreed:**

- **Seen from the window before draining:** a chimney or roof ridge breaking the surface, and one light still burning under the water.
- **Heard:** a second, muffled bell under the water that answers when the hill is pressed.
- **In the houses:** a door barred from the inside; belongings packed by a door and never taken; a child's height marks that stop; a row of jars, each year's fuller than the last; a table laid for people who left in a hurry.
- Nothing may explain the truth too early, and the [words to avoid](story.md#rules-for-anything-the-player-reads) apply.

## Sound

- **Background music (undecided).** The tester suggested it. The owner likes the quiet. A middle way to try (Claude's proposal): no music while exploring, only a few long notes at the big moments, such as the water draining and the tower's fall.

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

### Ideas from the owner, after the first outside playtest

*December 2026. For later; none is designed.*

- **Different parts of the robot as different environments.** The insides could be a lava area, the top of the head could be in the clouds, and so on.
- **How the player travels between them.** The obvious idea is that the newly unveiled hand carries them from place to place.
- **Why putting things in the map changes the world.** One idea: the robot was made by an advanced, ancient scientific society that is now extinct. Nobody fully understands its upkeep any more, so it has become a kind of religion.
- **Two kinds of notes.** It is confusing that some notes urge the player on and others warn them. There could be two groups of writers: fixers or maintainers, who leave hints about how to go on, and survivors, who express fear and caution.

**To settle if the two kinds of notes are chosen:** the [agreed story](story.md#the-truth-at-the-centre-agreed) says the notes came from the keeper's own earlier runs, and the demo has two notes in the *same* handwriting that disagree on purpose. The slate beside the pebbles is already a survivor's voice in different writing. A possible fit (Claude's proposal): survivors' notes look and read differently from the start, and the keeper's own change of mind stays as one rare, deliberate exception.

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
