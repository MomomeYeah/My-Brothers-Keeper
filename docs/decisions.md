# Decisions

> **Spoilers.** From the conversations of 23-24 December 2026. Later decisions replace earlier ones. Details of each change are in the [act one design](act-one-design.md).

## What kind of game

| Decision | Why |
|---|---|
| Chase **unveiling awe** | The moments that stayed longest from other games: Talos Principle 2's megastructures, escaping GLaDOS, finding old Aperture. Solving a puzzle should *cause* the reveal, not earn a cutscene |
| Other inspirations | Talos Principle 1, Myst, Obduction, Quern, Metal Garden, Atomfall |
| **Godot 4**, not Unreal or Unity | Free and small, and its files are plain text, so changes are quick. Consider Unreal again only if Godot can't deliver the look |
| Scope: one place, one central idea, one secret, 15-20 minutes | Small enough to finish and learn from |
| Prototype first | Three rough experiments came before any story or art |

## What the prototypes taught

| Prototype | Worked | Didn't |
|---|---|---|
| **The Sleeper** (clear winner) | Epic scale, weighty sound, made you want to explore | Unclear how the puzzles related to the robot |
| The Model | Something small turning out to be huge; going back for the bridge | Not obvious how to open the door |
| Behind the Wall | Funny, and beams are a puzzle worth building on | Too much like Portal, so the twist is easy to predict |

The game joins The Sleeper's scale to The Model's small-moves-big idea. Every repair is to a part of the body, and you see it respond.

## Story

- It must **not** be obvious at the start that you're on a giant. Finding out is the end of act one.
- This run is the culmination of the cycle, not one turn of it.
- **No conversation with the Sleeper.** One question, a yes or a no, and then a force of nature. This replaced an idea in which it answered by moving, and each exchange woke it a little more, so that curiosity itself was the danger.
- Answers about purpose and history are found in the game, not told.
- The hidden truth and its open questions are in [story](story.md).
- Work on the story was set aside after the first playthrough, to come back to later.

## Act one

| Decision | Why |
|---|---|
| **One valley around a workshop** (option A) | Uses the table most and allows exploring. Rejected: a one-way journey along the arm, and only the last five minutes |
| The valley moves only while you're at the table | Nobody ever stands on moving ground. Set aside for this act: standing on the thing you're moving |
| Foothills hide the outline and fall away in the reveal | The first version showed two hand outlines on the table and gave it away |
| Ridges move slowly, after a rumble | You need time to turn from the table to the window |
| **No brake** | It let you move land fast or gently, but it was confusing and added little |
| **The bell tower always falls** when the west ridge drops | A story beat, not a punishment |
| **Permanent damage: use sparingly**, if at all | It needs careful thought, and might suit optional secrets |
| The west ridge only goes down, in one movement | It has done its job once the water has gone |
| **The four ridges stop responding once you've ridden down the tower** | Locking each one when it is right would give the answer away. Riding down is safe, because whatever got you there will again |
| The East House painting has no explanation beside it | The note made the puzzle too obvious |
| "The centre piece", not "the last piece" | Clearer name |
| Cables come off spools, look like cables, and light up when right | Clearer, and shows success at a glance |
| Lifts let you step on and off early | An invisible wall felt wrong |
| **Crossing the water early is allowed**, but the centre piece can't go in until the west ridge is down | Finding a way across feels clever, and everyone still sees the draining and the tower's fall. The reason is plain to see: the middle of the table is under the model lake. Rejected: closing the gap, and letting the act end with the water in |
| **A faint amber preview** shows the piece in hand lying in the gap you look at, for the west ridge too | A tester couldn't tell where a piece would go. It looks the same right or wrong, so it says where and never whether |
| In the reveal the whole hand closes as **one motion**, thumb just ahead | Thumb first and fingers afterwards looked unnatural. Nothing may pass through anything else |

## Look and sound

- **The realistic look is the default.** F2 keeps the original for comparison.
- It uses 14 free scanned assets from Poly Haven. Anything new to download gets agreed first.
- Realism must not cost the mood. Mystery was the first thing praised.
- Smoothing stays on, although turning it off is 10-20 frames a second faster, because without it fine detail shimmers.
- The falling rocks are fine as they are for now.
- The cellar note under the tally marks reads: *"I do not remember making these marks. I have added mine. The stairs are behind you. Begin with the table."* Chosen by the owner from three proposals.
- Notes are pale paper on a dark board, so they stand out from any wall.
- Cables, lines and pipes always visibly end in something. The underground should read as one machine.
- Small moments stay subtle and natural. Ripples, drops and dripping sounds on the table were tried and dropped as cartoonish.
- Weighty movement sounds set the standard. All sound is generated by code.
- The game is silent while another window is in front.

## How we work

- Play, list notes, fix, and check with the automated player before the next playthrough.
- Tests are silent unless the sounds themselves are being worked on (`SOUND=1`).
- Test windows stay hidden and never take the keyboard or mouse, so work can go on in front of them. `SHOW=1` shows them.
- Ask before downloading anything, and before committing or pushing.
- The repository is public, so no personal details go in it.
- Heavy calculations run as one low-priority process with pauses, never on every core.
- Before every playthrough, `game:full` must pass. It has caught faults the smaller checks missed.
