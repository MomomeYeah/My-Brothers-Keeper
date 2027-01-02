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

**None of this is locked in** (the owner, 2 January 2027). These are early choices, kept for the reasoning. The same goes for anything about the story elsewhere in this document. See [story](story.md).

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

## Act two (being designed, December 2026)

| Decision | Why |
|---|---|
| **Set in a vast hall inside the chest** | It must be truly vast, to match the scale of the hand in act one |
| The player can't explore all of it | Being inside something that large should be awe-inspiring enough |
| **The reveal is row upon row of small Sleepers**, running almost to infinity | Something seen, not told. The owner's reference is the fields of pods in *The Matrix* |
| No visit to the closed hand, and no rise to the head | Too early for both. See [ideas](ideas.md#two-story-beats-to-come-back-to-after-act-two) |
| The small Sleepers must match the player's own shadow | The shadow can already be seen in act one. It is a plain pill shape now, and will need work |
| **The heart is a forge, and the forge makes the keepers** | It answers why the small Sleepers would be beside a forge: they don't live there, they are made there |
| **One keeper, many bodies** | It makes sense of the rows. This replaced one body restarted many times |
| **The puzzles are about directing molten metal** | Either by hand in the hall itself, or through a second table used in a new way: a ruined ribcage, rebuilt so that the metal flows where it must. Three rough tests were built to compare: The Rows, The Rib Table, and Pour and Walk (`play-prototypes.cmd`). The owner liked parts of all three. A fourth, **The Heart**, joins them: the opening, and one full loop of bridges, wheel and model. The owner found it solid: the goal was clear, and it took a moment's thought. Worth building on. A fifth, **The Climb**, puts the same puzzle in an upright chest, with metal that visibly flows. The owner thinks climbing towards the heart will be very cool. The light level is fine; it needs to be much bigger |
| **You cross the level by setting and melting bridges** | The owner found it really fun. It still needs turning into a real puzzle |
| **The act starts dark or very dimly lit**, and something the player does, such as pulling a lever, sets the rest going | The opening of The Rows worked |
| **The rows of figures are the final reveal of the act**, stretching into the distance in an extremely large space | The strongest use of the scale |
| **The small Sleepers wear cloth hoods** (look 2 in The Rows) | Just the right amount of creepy, ominous and mysterious. They needn't be miniature copies of the giant; that is left for later. Rejected: stone plates, and a bare iron frame |
| **The hall starts dark and lights up as puzzles are solved** | It could feel very epic |
| **The giant is sitting upright**, so the chest is upright too | It is how the owner has always pictured it. It fits the hand resting on the land in act one, and a giant that will one day stand up |
| **The act is a climb towards the heart** | You start at the bottom with the heart far above. The more it is repaired, the higher it can push the metal, and the higher you can go. The ribs surround the whole area, in the model and in the world alike |
| **Levers work where the metal physically is** | Metal always flows past them, and melted bridges drain back to the heart. You can see what will work and what won't |
| **The heart is about 300 m tall**, close to the size of the hand in act one, in a chest about 820 m wide | It keeps the sense of awe. The owner compared 45, 150 and 300 m in The Climb, and the biggest felt the most epic. The 100 m ride up took 22 seconds, which was a bit slow; it's now 12. Exact scale doesn't matter, and the giant needn't have human proportions: it could have huge hands |
| **You can't walk off where there is no bridge** | In the dark opening you could walk straight backwards and fall. Gates across every bridge end open only while the bridge is there |
| **Puzzles are fairly simple**, a little harder than The Climb | The owner's preference |
| **Once the platform has risen, you can't go back down** | Each level is complete in itself |
| **The model is only the heart**, for bolting pieces onto. To be tried in the next prototype | The owner solved The Climb without needing to look at the model |
| **The next prototype, The Ascent, includes the reveal of the rows, and no story** | To judge scale and feeling first. See the [puzzle proposal](act-two-puzzles.md) |
| **Each pour of metal has its own tank.** One on the first level, two on the second, three on the third | The owner couldn't tell from the flowing metal how many bridges were possible, and the limit seemed to change |
| **No switching which side the metal flows to** | It was confusing. A bridge should melt from anywhere, and with switching that could leave you stranded |
| **A carriage on rails takes you from the last lever to the production line** (29 December 2026). The lever is on board. The rails form just ahead of it and melt behind | It replaced a bridge that moved along with you, which a sprinting player outran. The carriage can go anywhere, so the line can be moved by changing its path. Also considered: a bridge of much smaller sections, and a carriage on finished rails, which would have lost the idea that there is only enough metal for a short stretch |
| **A wheel spot is always beside the door it opens, and the wheel stays there** | When they were at opposite ends of a level, nothing showed that they belonged together. See the [puzzles](act-two-puzzles.md) |
| **Levers stand on platforms, and only where they are some use** | Some stood between platforms, which looked odd, and one did nothing helpful |
| **The platforms hang from an open shaft** that the rising platform climbs | Beams from the chest walls looked wrong, and floating would look odd |
| **The production line can't be seen until the hall goes dark** | From lower down it was a confusing shape in the air |
| **The act ends on a production line** (being tried in The Ascent) | Hooded figures lined up facing you felt like a council watching your progress. Hung on hooks, facing along the line, they look made. Also considered: plain storage racks, and the player's last pour making one, which would be a story decision |
| **Figures are life-size nearby and larger far away** | Life-size felt right close by but was only smudges on the far walls |
| **The puzzles in The Ascent are settled** | The owner is happy with how they play out in the third version. *Being reconsidered since 31 December 2026: several playtesters found them too simple and the wheels confusing. See [playtests](playtests.md#act-twos-puzzles-one-redesign-for-three-problems)* |
| No beams of light in this act | Kept for a later one |
| **The Ascent is act two of the game** (29 December 2026) | The owner had no more notes on the fourth version. The prototype stays as it was, for reference |
| **Two looks, as in act one:** the simple one is the prototype, the realistic one uses scanned surfaces | Asked for by the owner. F2 and the saved setting are shared with act one |
| **The way in from act one is a walk and a ride,** and act one has no end card. The player walks out onto the open hand, pulls a lever in the ring of stones, and is carried to the torso | Asked for by the owner. See the [design](transition-design.md). It replaces the **Go on** button |
| **The hand stays half closed after the reveal,** and turns only 90 degrees to face the torso | The owner's choices after playing the first version, where it opened flat, turned 180 degrees and no longer felt like a hand |
| **It goes dark evenly, from the moment the hand starts to enter the opening** until it is black, and the ride is no longer for it | The owner wanted the fade to start earlier, in line with the shadow falling on the hand |
| **The ride never slows down at the end.** The hand is carried in through the opening and it goes black while still moving | The owner felt it hover outside the chest. Claude's suggestion, built for the owner to judge |
| **The opening is pitch black inside,** with a broken line of amber light round it and pathways of light across the chest that pulse inwards | The owner's idea, after hoops of ribs inside it looked wrong. The colour, the lighting up and the direction were Claude's, and agreed |
| **The head shows only as a shape in the cloud,** with no features | The owner is happy for it to stay a mystery for now, but a torso with no hint of a head looked odd |
| The console rises through round doors that fold inwards, and sinks back once the lever is pulled | The owner's choice. Square sliding doors didn't match the round well |
| The torso stays hidden until the ride, "for now and see how it looks". It is overgrown, with bare masonry and iron round the opening | The owner's choices |
| The world turns round a still hand, but it must look as if the hand moves. The light comes up out of the ground, and railings keep the player in the ring | The owner's choices. Fenced in as in act two's last ride |
| **Act two has no end card.** The picture and the sounds fade out together, it stays black and silent for two seconds, and the start menu fades in over one (31 December 2026) | Asked for by the owner, who found going straight to the menu abrupt. The card also showed how many times the metal was worked and the fewest possible; that is no longer shown |

Still open: how the bridges become a puzzle, the design of the wheel, whether the bridges and the model join into one loop, the heart, and how the act unfolds. Proposals are in [story](story.md#act-two-the-forge-and-the-hall).

## Act three (being explored, January 2027)

| Decision | Why |
|---|---|
| **Act three is at the head** | The owner's choice. See [ideas](ideas.md#act-three-the-head) |
| **It should play more like act one than act two:** roaming freely over the land, puzzles built into the land in service of a bigger goal, and a big reveal at the end | The owner, and it seems the playtesters too, liked act one's free movement and moving landscape most |
| **Try some options first,** to run around in and see how they feel | Act two was found the same way |
| **No way in from act two for now** | It can wait until the act feels right |
| **No need to hide that it is a giant robot** | The player knows by then. Act one's words to avoid don't apply |

## Look and sound

- **Two graphics presets, Low and High** (30 December 2026). Low is the original look with cheaper shadows, edges and shade, drawn at no more than 1080 lines. High is the realistic look. This replaced the realistic look being the default.
  - **The game asks once,** before the first world loads, and marks one as recommended: Low unless there is a separate graphics card. It can't tell how powerful the card is, so the player chooses. Rejected: only a settings page, which people on a weak computer would miss, and choosing automatically, which would guess wrong for old cards.
  - **Low is light enough as it is.** The owner is confident of this after a playtester played act one on an M1 Mac.
  - **If the game never got through loading on High,** it goes to Low at the next start and says so.
  - Settings, on the start menu, changes it later. F2 still switches while playing, and changes the preset too.
- It uses 20 free scanned assets from Poly Haven, six of them for act two. Anything new to download gets agreed first.
- Realism must not cost the mood. Mystery was the first thing praised.
- Smoothing stays on, although turning it off is 10-20 frames a second faster, because without it fine detail shimmers.
- The falling rocks are fine as they are for now.
- The cellar note under the tally marks reads: *"I do not remember making these marks. I have added mine. The stairs are behind you. Begin with the table."* Chosen by the owner from three proposals.
- Notes are pale paper on a dark board, so they stand out from any wall.
- Cables, lines and pipes always visibly end in something. The underground should read as one machine.
- Small moments stay subtle and natural. Ripples, drops and dripping sounds on the table were tried and dropped as cartoonish.
- Weighty movement sounds set the standard. All sound is generated by code.
- The game is silent while another window is in front.
- **The start menu looks out over the lake, turning slowly** (30 December 2026). The owner's idea, after Minecraft's, and the owner chose the spot from seven: 15 m above the middle of the lake.
  - It is six ready-made pictures, not the live valley, so that a weak computer can show it. If they can't be loaded, the plain dark background is used.
  - Rejected: the live valley (far too heavy), and a video (large for its quality).
  - The closed hand can be seen in the distance. The owner doesn't mind, because it is prominent in the game anyway.

## How we work

- Playtester feedback has its own document, [playtests](playtests.md) (31 December 2026).
- Play, list notes, fix, and check with the automated player before the next playthrough.
- Tests are silent unless the sounds themselves are being worked on (`SOUND=1`).
- Test windows stay hidden and never take the keyboard or mouse, so work can go on in front of them. `SHOW=1` shows them.
- Ask before downloading anything, and before committing or pushing.
- The repository is public, so no personal details go in it.
- Heavy calculations run as one low-priority process with pauses, never on every core.
- Tests run one copy of the game at a time, with limits the scripts enforce. Four at once crashed the computer.
- Before every playthrough, `act_one:full` must pass. It has caught faults the smaller checks missed.
- The game is one Godot project, `game/`, with a folder for each act (29 December 2026). It used to be called `act-one`, from when that was all there was. Godot cannot load files from outside a project, so the acts have to share one. Each act keeps its own surfaces; the sounds stay together because the acts share them. The prototypes stay a separate project. Renaming the project moved the save folder, which the owner accepted.
