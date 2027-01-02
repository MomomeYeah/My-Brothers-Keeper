# Act one demo: design

> **Spoilers.** This gives away the whole story, including the ending of act one.

*Approved 23 December 2026, and built in what is now `game/act_one`. The original plan comes first and the changes after each playthrough follow it. Where they disagree, the later one is right. See also [decisions](decisions.md), [story](story.md) and [ideas](ideas.md).*

Items marked **(call)** were proposed by Claude rather than asked for. Any of them can change.

## 1. What we're making

A first-person exploration and puzzle demo, 15-20 minutes long, for Windows with mouse and keyboard.

You wake in a workshop above a strange valley. On the workbench is a broken tabletop landscape. When you repair and move it, the real valley moves too. You believe you're maintaining the terrain. When you fit the last piece, the hills on the table close into a fist, and so do the hills outside.

**Why:** the moments you remember most from games are moments of unveiling awe. The Sleeper prototype had that, and made you want to explore. The Model had small things turning out to be huge. This joins them.

### It works if a new player
- can explain that the table moves the valley within about three minutes, without being told
- never resorts to trying things at random
- stops somewhere just to look
- doesn't work out that the valley is a body until the last piece goes in, or only begins to suspect it during the third repair
- wants to know what happens next

### It fails if
- the reveal is guessed early, or feels like a cutscene
- the puzzles feel unrelated to the place
- it reads as a copy of Portal or Talos

### Not in this demo
Acts two and three, the endings, new game plus, the Sleeper's face or voice, combat, characters to talk to, collectibles, gamepad support.

## 2. The hidden truth

*The story as first discussed. None of it is locked in: see [story](story.md).*

Players don't learn this in act one, but every clue must agree with it.

- A catastrophe returns every few centuries. The Sleeper was built to stand up and stop it, and always succeeds.
- People settle on it while it sleeps. Its rising destroys them.
- Earlier keepers repaired its strength perfectly. It saved the world and killed everyone living on it.
- After the last waking, it closed one hand around the few who were left. That hand is still closed.
- The player is a small Sleeper, restarted many times. The notes were written by the player's earlier runs.
- This run is the culmination of the cycle, because this keeper can finally read all the notes together.
- The task isn't to make it strong, but to make it *gentle*.
- It always rises. What changes is whether the closed hand stays safe.
- Late in the full game the player asks one question: "Will we survive this time?" It answers with one word, the only word it ever says. Then you can move and look, but no longer change anything.

| Act | What the player believes | What is revealed |
|---|---|---|
| **1 (this demo)** | I maintain a strange landscape | It's a body |
| 2 | I'm repairing the giant | Others tried before me, and they were all me |
| 3 | I must wake it safely | Why every earlier waking ended in disaster |

## 3. The place

The player only ever hears the names in the left column.

| Name in the game | What it really is |
|---|---|
| The workshop | A building on the wrist |
| The Hollow, a flooded valley floor | The palm |
| West Ridge, with Bell Hill at its end | The thumb and its tip |
| The Four Ridges | The fingers |
| The Deep Works | Tendons inside the wrist |
| The Still Hill, far off, never moves | The other hand, closed |

```
                    Still Hill (across a sea of cloud)

              |  |  |  |
              Four Ridges
   Bell Hill  |  |  |  |   
        \    ............     East House
   West  \   : The Hollow :  /
   Ridge  \  :  (flooded) : /
           \ :............:/
             [ WORKSHOP ]     window faces north, table beneath it
                  |
              Deep Works (underneath, entered from the ridges)
```

The table sits directly under the big window, so the small landscape and the real one are always in view together.

**The most important rule for the builder:** the valley only moves while the player is at the table. Nobody is ever standing on ground that is moving, which avoids a whole class of bugs. The one exception is the lift in the Deep Works.

## 4. The table

- Pieces are fragments of landscape. A missing piece leaves a broken socket. Each socket's notches fit one ridge piece, a second clue beside the skyline.
- A fitted ridge can be set to one of four heights, so the Four Ridges can make a full staircase. The real ridge follows. Look at a piece and use the main button to raise it, the second button to lower it. **(call)**
- The table has a **brake**. On, movement is slow and careful. Off, it's fast and rough. It starts on.
- Every movement can be reversed. The player can't get stuck.
- One bare patch, in the far corner, has no piece. The player will never find one in act one.

**Fixing The Model's problem:** you said it wasn't obvious how to open the door. Here, the first thing you touch teaches the rule. One loose hill on the table can be pressed. Outside, Bell Hill dips, and its bell rings.

**Fixing The Sleeper's problem:** you said the puzzles didn't seem related to the robot. Here, every repair is to a part of the hand, and you see and hear that part respond.

## 5. The walkthrough

**Opening (2 min).** You wake in a small, dark room under the workshop. Climb the stairs and see the valley through the window: the first big view. Press the loose hill. The bell rings.

**Repair 1: West Ridge (3-4 min).** Follow the path west to a small winding house and bring back the ridge's table piece. Lowering the ridge drains the Hollow through a gap, uncovering old steps, doorways and hearths on the lake bed. It passes for a sluice gate.
*Teaches: bring a piece back, change the valley, reach somewhere new.*

**Repair 2: the Four Ridges (5-6 min).** Cross the drained Hollow to the East House and collect four pieces.
1. Put them in the right order. The clue is the real skyline: match each piece's profile to the ridge outside. A right piece latches with a clunk and its ridge answers; a wrong one sits loose and nothing moves.
2. Set their heights to make steps, crossing from the East House side up to a high door in a stone tower just beyond the westernmost ridge (a door in the ridge itself would have moved with it). The clue is an old wall painting in the East House, showing the ridges as a staircase.

It passes for landslides and old earthworks.
*Teaches: the view from the window is evidence.*

**Repair 3: the Deep Works (4-5 min).** Climb the ridges and go through the high door. A long passage leads down and back under the valley into a huge interior beneath the workshop, where four great cables run to one drum. Each has come loose from its coupling. Match each cable to its ridge using the marks from the four table pieces. Pull a coupling and you hear its ridge groan far above, so a wrong match gives a clear answer. With all four right, the drum turns and releases the last table piece: the middle of the Hollow, which joins all the ridges together. A lift returns you to the workshop.
*Teaches: the ridges are connected.*

**The reveal (2 min).** Fit the last piece.
1. The table moves by itself. Its hills, West Ridge included, curl slowly into a fist.
2. The room darkens. Outside, four ridges are rising, bending and closing over the valley you just walked through.
3. They stop. Silence, then falling dust.
4. The hand half opens and light returns. Across the cloud you can see the Still Hill clearly for the first time. It has four ridges too, and they are closed.
5. The title appears.

You can walk and look around the workshop throughout, but its door stays jammed until the movement stops, so nobody can be caught outside. The camera is never taken from you, nobody speaks, and nothing explains it.

## 6. What we plant for later

- **People lived here:** steps, doorways, hearths and small household objects in the Hollow.
- **Two notes that disagree**, in the same handwriting. Nobody points that out. Draft wording:
  - *"Finish the table. Whatever you find, finish it. There is less time than it looks."*
  - *"Leave the last piece where it is. I have seen what finishing does."*
- **The Still Hill**, and the bare patch on the table.
- **What the player is:** the workshop has no bed, food or mirror. We never show the player's hands. **(call)**
- **Care matters:** a third note asks you to keep the brake on. Moving anything twice with it off brings the bell tower down. The bell then stays silent during the reveal; otherwise it rings once, by itself. This is the only lasting consequence in act one, and the first thing to cut if we run over. **Your steer:** permanent breakage needs careful thought and should be used sparingly, for example for optional secrets. So nothing in act one depends on the tower, the brake starts on, and a note gives warning.

**Words to avoid** in anything the player reads before the reveal: hand, finger, thumb, wrist, palm, fist, body, giant, sleep, wake.

## 7. Look and sound

- Weathered stone, long shadows, mist, a few warm lights in a cold valley. Quiet rather than frightening.
- Tight interiors always open onto large views.
- Dread comes from scale and silence: a deep breath-like sound that could be wind, and movements that go on slightly too long.
- You praised the weighty movement sounds in The Sleeper, so those carry over and set the standard.
- Few captions, and none during the reveal.

## 8. Approaches considered

| | Trade-off |
|---|---|
| **A. One valley around a workshop (you chose this)** | Uses the table most and allows exploration, but the secret is easiest to guess |
| B. A one-way journey along the arm | Hides the secret best, but the table is barely used and it needs the most scenery |
| C. Only the last five minutes | Smallest, but the reveal has little build-up |

We keep C's advantage by building A's reveal first, and some of B's contrast through the Deep Works.

## 9. How it gets built

- A new Godot 4.8 project. The three prototypes stay as they are.
- **Carried over and tidied:** walking and looking, using objects, notes and captions, sound playback and the sound generator, stone and mist materials, and the automated test player.
- **The key technique:** the prototypes already use one builder to make the same object at tabletop and colossal size. The whole valley will work this way, with one shared set of positions driving both, so the table and the world can never disagree.
- **Ridges that bend:** each is a chain of jointed segments, as in The Sleeper. Their joints must look like natural folds and cliffs until the reveal.
- Scenery is generated in code at first. If the look falls short at the first checkpoint, we discuss hand-made models, which would mean installing Blender. **(call)**
- Progress saves after each repair. The pause menu has volume, mouse sensitivity and a switch for screen shake. **(call)**
- Target: at least 120 frames per second at 3440x1440 on your PC. **(call)**

## 10. Order of work

You play at the end of every step, and we change course if needed.

1. **The reveal.** Workshop, table, last piece and closing hand, with simple scenery. *Question: is it awe-inspiring?* If not, we stop and rethink before building more.
2. **The valley.** The opening and repairs 1 and 2, with rough scenery. *Is the table clear and satisfying?*
3. **The Deep Works.** Repair 3 and one continuous run from start to finish.
4. **The finish.** Notes, traces of people, lighting, sound and the bell.
5. **A new player.** Someone who knows nothing about it plays while you watch without helping. We compare what happens with section 1.

The automated player checks that every puzzle can be completed, in one continuous run as well as in parts. It can't judge difficulty, sound or awe. People have to.

## Changes after the first playthrough (23 December 2026)

What worked: the reveal, the table and valley moving in step, the scale, the Deep Works, the mood and music, the traces of people. Keep all of these.

- **Hiding the twist.** The outlines are gone from the table. Foothills now surround the valley, on the table and outside, so neither reads as an island or a hand. Broken sockets with notched edges mark the gaps; each ridge piece has teeth that fit only its own. One bare patch with no piece replaces the small outline in the corner. In the reveal, the foothills break up and fall away as the ridges lift.
- **Grander movement.** With the brake on, a ridge gathers itself for about 3 seconds (rumble, rockfall, birds), then takes 10 or more seconds a level. All of them can travel at once, and more presses simply extend the journey.
- **The brake.** Off is about nine times faster. The first rough move, of any ridge, cracks the bell tower and leaves it leaning. The second brings it down. The lever says so both times. Still optional, and nothing depends on it.
- **Graphics.** Better lighting alone did not help; realistic surfaces and plants did. The new look uses 14 free (CC0) scanned assets from Poly Haven for ground, cliffs, stone, timber, firs, grass, ferns, rocks and sky. It covers the whole demo, not just the window view, because the surfaces are shared. F2 switches between the two looks. Still in the old style: the clouds, the machinery, the painting, the paper notes, and the blocky stones on the lake bed. Awaiting your verdict before going further.
- **Set aside for later, at your request:** why the pieces must be collected, and who scattered them.

## 11. Main risks

| Risk | What we do |
|---|---|
| The hand is recognised early | Uneven ridges, broken outlines, trees and mist; no view from directly above; the table is missing pieces, so it never shows the full shape |
| The table itself looks like a hand | Test it at step 1 by showing a picture of the unfinished table to someone new and asking what it is |
| The closing fist looks like moving rocks | Step 1 exists to settle this |
| It grows too large | Cut in this order: the bell tower's fall, the Hollow's smaller details, then the lift (replaced by stairs). The clues for the puzzles are never cut |

## 12. Backlog

- **Title: "My Brother's Keeper"** (your idea). It covers caring for the robot and for the last people. It also gains a hidden third meaning: the player is a small Sleeper, so the giant really is a kind of brother. Before settling on it, check whether other games use the name. Until then the project is called "Act One".
- New game plus: a bad ending makes you one of the failed keepers, and your next run contains the notes and marks you left.
- Endings that depend on what you noticed and how you repaired it, with fair warning in the notes.
- More puzzles built on small versions of the Sleeper.
- Collectibles, gamepad support.

## Changes after the second playthrough

- **New look is now the default.** F2 still shows the original.
- **Never stuck.** Lifts can be called from both ends. A fall underground returns you underground. The lift has a solid roof, and a jump inside it travels with it. `tests/hunt.gd` tries every reachable step below ground and in the workshop, looking for a way out of the world.
- **West ridge.** One long movement instead of three. The water level follows the height of the ridge, so it pours out as the ridge drops.
- **Which way is which.** North is the way the window looks, towards the four ridges. N/E/S/W on the table rim, brass compasses in the workshop and the Deep Works (where you walk in facing south), signpost below the workshop steps.
- **The last piece.** Brass channels run from each socket to the plate and light with each line; the hall dims and a beam finds the plate as the piece rises.
- **The painting** shows the four real landmarks, the ruled levels and the route, with a note beside it.
- **Carrying.** A list at the bottom right; Q brings the next piece to hand anywhere.
- **Flicker.** Caused by surfaces in exactly the same plane. `Kit.proud()` gives each box a slightly different size, and `tests/overlap.gd` fails if any two faces share a plane.
- **Trees** hand over between detailed and distant versions speck by speck (`land/fade.gdshaderinc`).
- **Graphics added:** cloud sea with depth, layered mountains, carved cliffs, riveted iron and a wound drum, boulders on the lake bed, handwritten paper notes, water that thins out at the shore.

## Changes after the third playthrough

These replace anything above that says otherwise.

- **No brake.** Every ridge moves at one speed, about half as fast again as the old gentle one. The lever and its note are gone.
- **The bell tower always falls** when the west ridge drops: it leans, holds, then goes. Nothing the player does can prevent or repeat it, so it is a story beat and not a punishment. During the reveal the fallen bell shifts once, faintly.
- **The west ridge only goes down.** Once it is lowered the table offers nothing more there.
- **The East House painting stands alone**, without the note that explained it.
- **Deep Works:** the lines wind on spools on the wall, which turn as a line is pulled out. Each line hangs beside its sign.
- **"The centre piece"** is the new name of the last piece.
- **Ridges** (`land/mantle.gd`): one continuous landform over each, with bluffs, gullies and ledges, level only where people walk or a building stands. It is cut into pieces that slide away at the reveal. The three moving parts underneath are hidden until then.
- **Masonry** (`land/mason.gd`): lays walls stone by stone. Used for the thirteen houses, broken tower, arch, twin stones, bell tower, both huts and the lift tower.

## Changes after the fourth playthrough

- Shadows: the sun no longer has a "width" (that soft-edge effect made shadows slide or vanish with distance). Anything that moves with the ridges is left out of the bounced light, which is recorded once and would otherwise keep a ridge's old position.
- Ridge sides: shelves step outwards going down, with buttresses and a few clefts, and a rounded nose. The top follows the weathered edge.
- Twin stones: surface was inside out; fixed.
- New checks: `steady_*` (light stays put on five walks), `climb` (no way up a raised ridge but the stair), `flanks` (pictures), `litter`.

## Changes after the fifth playthrough

- **Shadows:** the sun's sharpest shadow band ended 24 m away, and a chimney's narrow shadow did not survive the next one. The bands now end at 60, 110 and 230 m (`Kit.sun`).
- **Grass** (`land/look.gd`, `land/meadow.gdshader`): laid in squares round the player; every clump has its own vanishing distance, so it thins out evenly to 170 m and there is no edge.
- **Mountains:** a much finer ring, kept in `assets/baked/mountains.res`. After changing `Outside.mountains()` run `tests/bake_mountains.tscn`. Rock is blended from three sides, which removed the square-edged patches.
- **Lifts:** no gate. The upper opening is shut only while the platform is more than 1.1 m below; the lower one only underneath the platform.
- **Cables** (`places/cable.gd`): stranded steel, hanging from the spool and lying on the floor. One strand lights, with pulses running along it, when the line is on the right socket. The brass channels are now cables too.
- **Light on the plate:** comes down a well in the ceiling, behind two iron shutters that open when the drum has turned.
- **West ridge in the reveal:** rears up, rolls until its green side faces in, then bends over at the joint. The far one keeps its old pose.
- New checks: `eaves` (chimney shadows), `hop0`-`hop3` (lifts), `carry`, and pictures `ropes`, `beam`, `thumb`, `meadow`, `peaks`, `home`.

## Changes after the sixth playthrough

- **Sound while testing:** `scripts/test.sh`, `scripts/test_prototypes.sh` and `scripts/look.sh` use a silent audio device, and any run driven by a test is muted (`Sfx.hushed`). `SOUND=1 bash scripts/test.sh ...` lets it be heard, for work on the sounds. In normal play the game is silent while another window is in front. Check: `tests/quiet.tscn`.
- **Lift floors** come to rest 5 cm above the lower floor instead of level with it or under it (`Lift.SILL`). Checks: `sill0`, `sill1` (`--sunk` puts the fault back).
- **West ridge in the reveal** goes in first, leaning up and then bending over; the other four close down over it, and it comes out last. The order is in `Game.close_at` and `open_at`, the pose in `Valley.apply`. Check: `fist` measures any overlap, and also the winding house.
- **Heavy calculations** (searching for a pose, for example) run as one low-priority process with pauses, never spread over every core.

## Changes after the seventh playthrough

- **The ridges stop answering** once the player has ridden down the tower (`Save.s.below`), like the west ridge once lowered. Not when they are in the right place, because a ridge that goes dead when it is right gives the answer away. Riding down is safe: whatever arrangement reached the lift reaches it again. Older saves are worked out in `Save.infer`. Check: `lock`.
- **The reveal is one motion:** the west ridge leads by just under a second and each of the others follows the last by about 0.3 s. Opening is blended the same way. `fist` now also fails if any of them lags the one before by a second or more.

## Changes after the first outside playtest

- **The ridges could go dead for good.** Anywhere deeper than 30 m counted as underground. Falling off the outer side of the west ridge's far half reached 43 m, so the game took it for the ride down the tower and retired the ridges. `Works.holds()` now goes by the rooms themselves, a fall is caught at 30 m, and `Save.infer()` works `below` out afresh, which mends saves already caught by it. Checks: `slip0`, `slip1`.
- **Preview** (`Workshop._aim`, `places/ghost.gdshader`): the piece in hand, faint and amber, in the gap being looked at.
- **Notes** (`Kit.note`): paler paper, on a dark board.
- **Footsteps** are 6 dB quieter.
- **Great cables** go through the north wall in bolted couplings (`Works._gland`). Lamps on them light with their line.
- **Lines** end in forged hooks (`Works._hook`), which go round a bar on the wall and on each plinth (`Works._receiver`). The lamp there replaces a bar that was meant to glow and never did.
- **Cellar:** a note hangs under the tally marks. The marks are now plain chalk with a small lamp near them, because they could hardly be seen in the realistic look. Check: `marks`.
- **Winding house:** the wheel that ran through the walls is gone. Eight spare cogs of different sizes lean on the walls and lie on the floor, the largest behind the bench (`Outside._cog`, `_cog_flat`).
- **The lake's western end on the table:** with no west ridge in place, the water runs down its bed and sinks into the ground before the brink, instead of stopping in mid-air at a ragged edge (`Valley.unheld`).
- **The lake's western end in the valley:** boulders are jammed between the bank and the west ridge (`Valley.jam`), where the water used to stop in a line. The ridge and the water hold them there. As the lake drains they tumble down the bank and come to rest on the lowered ridge (`Valley._tumble`), because left behind they looked as if they defied gravity. The ridge can't be raised again, so they fall only once. Checks: `tumble`, `pile0`, `pile1`. Anyone who falls in beside them goes back to the workshop before their view reaches the water. The realistic boulders are slimmer than the plain ones, so one more stands at the exact spot where the water stops (`Look._litter`), and the last 3 m of water dip into the ground behind it. Checks: `brink`, `seam`, `under0`, `under1`.
- **Pipes in the passage** turn into the wall through a bolted plate at each end, with joints and brackets between (`Works._pipes`).
- **The middle of the table is under water** until the west ridge is down (`Game.drowned`). The prompt says so and names the west ridge. Trying anyway dips the piece in with one soft splash, the piece comes back, and the west ridge or its gap glows for a few seconds (`Game._refused`, `Workshop._beckon`). The hint on the pause menu follows what is left to do. Before the piece is found, the prompt there is "There is a gap down there, under the water", as a reason to want the water gone. Checks: `flooded`, `early`.
- **A sure way home for early crossers.** Jumping back on to the west ridge is much harder than jumping off it, and falls could return the player to the far shore, holding the ridges with no way to the table. While the water is in, dropping into the gap beside the west ridge now always leads back to the workshop, as falling in the lake already did. Checks: `crossing`, `stranded0`, `stranded1`.
