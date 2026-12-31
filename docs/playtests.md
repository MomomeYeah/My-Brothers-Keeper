# Playtester feedback

> **Spoilers.**

What playtesters said, and what came of it. The owner's own notes from playing are in [act one design](act-one-design.md), [act two puzzles](act-two-puzzles.md) and [transition design](transition-design.md). The repository is public, so testers are never named.

When feedback leads to a change, update its status here and record the choice in [decisions](decisions.md). What to watch for in the next playtest is in [ideas](ideas.md#next-up).

## To do

Nothing here has been started. The ideas are the owner's unless marked otherwise, and none is designed yet.

| Feedback | From | Idea |
|---|---|---|
| **Act two's pipe pieces look like sex toys.** The owner now sees it too | Several | Redesign the shapes a bit. This one needs doing |
| **Crafting wheels is confusing** and unintuitive | Several | Rethink it together with the pieces, [below](#act-twos-puzzles-one-redesign-for-three-problems) |
| **Act two's puzzles are too simple** next to act one's | Several | The same redesign |
| **Some places are too dark:** one corner of act one's starting room, and the basement corridor where you wait for the lift back to the surface | Third tester | A touch more light in both |
| **The tower lift can be sent down without you.** Nothing breaks, because it can be called back | Third tester | Put the button at the back of the lift, and block the exit once it is pushed. [More below](#the-tower-lift) |
| **The basement puzzle reads east to west,** but the ridges outside read west to east. What to do was clear; the flipped order was confusing | Third tester | None yet |
| **The order of the ridges is hard to remember** in the basement | Third tester | Find a way to make it more memorable |
| **The sounds are a little overbearing,** most of all when the ridges move and in the giant sequence between acts one and two | Third tester | Simple audio settings. There is only one overall volume now |

### Act two's puzzles: one redesign for three problems

The piece shapes, the wheels and the difficulty could be solved together (the owner's idea, "maybe"). Act two would mirror act one more closely: find the pieces of the heart, and put each in its correct place, so that the model has to match the layout of the world.

This reopens some [decisions](decisions.md#act-two-being-designed-december-2026): that the puzzles are fairly simple, and that the ones in The Ascent are settled.

**Whatever changes, the overriding feeling must be awe** (the owner, 31 December 2026). Part of that is being able to walk around and see the environment from all angles, so the redesign must keep room for it.

### The tower lift

*From reading the code, not from the tester.*

- The button stands on the side of the lift you enter from at the top, so it can be reached from the doorway.
- Blocking the exit goes against an earlier [decision](decisions.md#act-one): lifts let you step on and off early, because an invisible wall felt wrong. Moving the button might be enough by itself, or a visible gate could do the blocking (Claude's suggestions).
- The basement lift is built by the same code, so a change would affect both unless they are separated.

## What worked

- **The end of act one was a big surprise** that they didn't see coming (several testers).
- **The transition into the body was great** and worked well (several testers).
- **Act two's atmosphere and graphics** were enjoyed (several testers).

## The first playtest

*December 2026, on an M1 Mac through Godot. Which look the tester used and how smoothly it ran were not recorded.*

- **The ending was very surprising and very epic**, which is exactly the reaction hoped for. As far as the owner could tell, they never suspected anything: the reveal was a total surprise.
- They reached the East House without draining the water, by jumping from the west ridge to the northern shore. This is now allowed; see [decisions](decisions.md#act-one).
- **They were stuck for good:** the four ridges stopped answering. Found and fixed; see the [design history](act-one-design.md#changes-after-the-first-outside-playtest).
- It was hard to tell which gap a piece would go into. There is now a preview.
- Footsteps were a bit loud. Now quieter.
- They missed the buildings under the water, and wanted more to be epic and intriguing. See [ideas](ideas.md#something-under-the-water-and-more-to-find).
- They suggested background music. Undecided; see [ideas](ideas.md#sound).
