# Ideas and what's next

> **Spoilers.**

**The story is open.** Where this document compares an idea with the story so far, that is only to show what would change. It is never a reason to turn the idea down. See [story](story.md).

## Next up

**Act three, at the head.** Some options to try out, before any of it is final. See [below](#act-three-the-head).

**Changes from playtester feedback.** The list is in [playtests](playtests.md#to-do). The biggest is a redesign of act two's pieces, wheels and puzzles.

**Walking on the clenched hand, and the way into act two (built, being tuned).** Played six times. The owner is happy with the last change, an earlier, even fade to black as the hand goes in. See the [design](transition-design.md) and the first thoughts [below](#walking-on-the-clenched-hand-and-the-way-into-act-two).

**More to discover under the water (idea).** See [below](#something-under-the-water-and-more-to-find).

**A medium graphics setting (likely next).** It would sit between Low and High in `shared/graphics.gd`, the question and Settings. Keep the realistic surfaces but cut the heaviest effects and plants, for computers like an M1 Mac. The realistic look draws 40-57 million triangles a frame outdoors. Not started, and it may still not be enough for an M1.

- **Measure before and after each change**, with `bench` for act one (see [testing](testing.md)) and the same views each time. None of the gains below has been measured.
- **Things to try (Claude's suggestions, best first).** Culling to the view already works, and the grass, trees and stones are split into pieces for it.
  1. **Stop drawing invisible trees.** Full-detail trees fade out by 28 m but are still sent to the graphics card until about 52 m, and the middle level (95 m) until about 119 m. The spare 24 m is in `_trees` in `act_one/land/look.gd`. Tightening it shouldn't change the picture, so it could help every setting. It must still cover the tallest trees, because Godot may measure from a tree's middle and the shader measures from its foot.
  2. **Occlusion culling**, which is off. It could help in the Deep Works, which draws 26 million triangles underground, and less outdoors. The moving land makes it harder to set up.
  3. **Draw at a lower resolution and scale up** (Godot has FSR). Probably the simplest big gain, at some cost in sharpness.
  4. **Cheaper effects:** bounced light, reflections, shadow detail and edge smoothing. These change the look.

**Someone who doesn't know the twist.** Watch them play without helping. You get only one first playthrough per person. Things to find out:

- When did they first suspect? Ask in person: act one no longer has an end card.
- Did they understand within a few minutes that the table moves the valley?
- Where did they get stuck, or try things at random?
- Did the reveal feel awe-inspiring?
- Did they notice the bell tower fall? From the table it is small and off to the left.
- How long did it take?
- Where did they stop just to look?

## Walking on the clenched hand, and the way into act two

*29 December 2026. The owner's idea, as first noted. The [design](transition-design.md) replaces this where they differ.*

- **Explore the hand once it has clenched into a fist**, as the final reveal of act one. The player walks around on it a little. The landscape they know would now be completely different.
- **It could be part of the move from act one to act two**, which hasn't been explored yet. For example, a console of some kind rises from the middle of the now-empty pool, and the player presses a button or pulls a lever to be taken to act two.

**The owner's picture so far (open to discussion, not settled):**

- The hand stays partly unfurled, just as act one leaves it now.
- If there is a console, using it could be what makes the hand carry the player to the next act.
- Step on, pull a lever and be carried could become a pattern between acts, like the carriage at the end of act two (the owner's idea). Claude's proposal: let the hand do the carrying here and keep rails for inside the chest, so that each journey feels different.

**To settle when it's designed:**

- Where the player starts from, and what is still reachable, or still recognisable, once the ridges have folded over the valley. The pool may be covered.
- How it fits with the [hand carrying the player](#ideas-from-the-owner-after-the-first-outside-playtest) from place to place, and with the [open question](story.md#act-two-the-forge-and-the-hall) of how the keeper first got from the forge to the workshop.

This is the hand the valley lies in. [Visiting the closed hand](#two-story-beats-to-come-back-to-after-act-two) is about the other one, far off, and is still for after act two.

## Act three: the head

*The owner's ideas, 2 January 2027. What has been chosen so far is in [decisions](decisions.md#act-three-being-explored-january-2027).*

- **The reveal.** The head is above the clouds, with little more than mountaintops and the robot's hands showing. Powering it up makes the clouds dissolve or blow away, and uncovers the devastated land for miles and miles, and the whole robot. The land nearest the robot is the most devastated, and further away it has healed somewhat.
- **The moving land.** Parts of the head could move and turn in segments, like a giant Rubik's cube.
- **The puzzles.** Collecting pieces works well, but it needs to serve a bigger goal, as getting the ridges to the right heights did in act one.

**Two rough tests to compare (2 January 2027).** As first built; they have been [reworked since](#the-second-version-of-both-tests). Both are in `play-prototypes.cmd`. Neither is the design yet, and nothing in them about the story is decided.

- **The Rings.** The face is cut into three rings, one inside another, that turn like a dial. You ride the one you are turning. Ramps, gaps and bridges meet in different places, and lead to pieces that free the next ring in. The goal is to put the face back together, so that the light runs from the chin to the middle. Six turns at the fewest.
- **The Cube.** The middle of the face is a cube 210 m across, standing in a pit. You turn slabs of it from the edge, and cliffs become floors. Two pieces hang on the cliffs, and free two more slabs. Four turns at the fewest.
- **The pose is new, for the tests only:** the robot leans back with its face to the sky, so the face is the land you walk on, and its hands rise out of the cloud on either side. This doesn't match acts one and two, which the owner was happy with for now. The size is the same as before.
- **Both end the same way:** the eyes light, the ground under the last lever rises 170 m, and the cloud is blown away from the head outwards. The rise was added because the face itself hides the body: from ground level nothing below the chin can be seen.

**Footprints (possible idea).** Suggested by Claude, and the owner likes it: huge, overgrown footprints leading off into the distance, to be seen in the reveal. Not built.

**On the back burner: a head in pieces.** Parts of the head have blown apart or come away, and are held loosely in formation by energy beams or some kind of shielding. The player has to bring them all together.

### After playing both tests (the owner, 2 January 2027)

Both are "very cool in their own way". The Cube made much the stronger impression, and set off a stream of new ideas. Both were [reworked](#the-second-version-of-both-tests) to answer this.

**Both**

- Group the prototypes by act in their menu, like the chapter select.
- **The hands are on the wrong arms:** the left arm has the right hand, and the other way round.
- **It was hard to know where to go and what to do,** most of all in The Rings, where the paths were also hard to find. Use the beams of light more: they look cool, and could mark the tables and other parts of the puzzle.
- The reveal is pretty cool but will depend heavily on how it looks. Keep the idea for now and go on improving it.

**The Rings**

- **Turning feels as if the world revolves around the player,** not as if the player is being carried. The model adds to it: the ring you are on seems to stay still while the rest revolves. Changing that might be enough.
- **Too much running about.** The rings have to be turned once to reach the pieces and again to get further in, which meant a lot of backtracking before that became clear.
- **The model doesn't show clearly where the line of light and the bridges are,** so there was a lot of frustrating trial and error.
- The table on the outermost part can't turn anything, which was a touch confusing. Letting it might make the aim clear from the start.

**The Cube**

- **The turning is extremely cool.**
- **Too confusing as it is.** It was hard to know where to begin, and to see the line of light and the other consoles on the model. With more turns to undo, running round to each side would be arduous.
- **Perhaps the cube is the robot's brain.** It could float above the skull, and come down into it once solved, which leads into the clouds being blown away.
- **Collect pieces of the cube itself first,** and then have a single model to work with. It could highlight the upright or level slice you look at, and let you turn it.
- **All electronics, covered in land at the start.** Solving it could uncover the circuits.

**Proposed (Claude).** The two could be one act: the rings are the skull, which opens, and the cube is the brain inside it. **The owner likes this** (2 January 2027): unlock the skull by way of The Rings, then solve The Cube. To be developed more fully later.

### The second version of both tests

*2 January 2027. Still rough tests, and still not the design.*

- **Both:** tall beams of light mark what matters now: amber for a piece, blue for a table, white for the last lever. You turn things by looking at them on the model, with no separate lever. The hands are on the right arms, and the menu is grouped by act.
- **The Rings:** any table turns any ring that is free, and picking up a piece frees its ring at once. There is a working table at the start. The model is a plain map: pale bars are the ways across, dark red rings are stuck, and a red pin is you. It stays still while your own ring turns on it; F4 makes it lie the same way round as the land instead. Five turns at the fewest.
- **The Cube:** the owner chose this from three options. The cube is the brain, floating over the open skull with three blocks missing, each now a hill with ruins on it. Fitting a hill's piece at the one table makes the whole hill tear loose and fly home. Then you turn slices of the model, upright or level, until every line joins up. It starts three turns from solved, and a small lever puts it back. Each time it comes nearer to right, land falls off and the circuits show. Solved, it sinks into the skull, and the clouds are blown away.
  - **Dropped:** walking on the cube. Also considered: blocks that simply appear (the land would never move), and one table but still crossing the cube on foot (much of the confusion and running about would stay).

### After playing the second version (the owner, 2 January 2027)

**The Cube is the focus for now,** as the stronger idea. The Rings is clearer with the beams of light, and is set aside for the combined act [above](#after-playing-both-tests-the-owner-2-january-2027). These notes led to the [third version](#the-third-version-of-the-cube-built-not-yet-played).

- **The hands look turned half round.** The thumbs should be nearest the head.
- **Turning the slices on the model** is much better, and much more intuitive. Keep it.
- **A deep boom** is needed when a piece slots into place.
- **The hill on the far right flies through the cube** on its way in. It needs to go round.
- **The inside needs a look of its own:** the surfaces that show for a moment while a slice turns, and the inside of the skull. Perhaps mechanical as well as electronic, with gears and cogs beside the circuit boards. Perhaps the blocks are held together by beams of energy, not built like a real Rubik's cube.
- **The platform needn't rise at the end.** The land and the robot can be seen well enough already.
- **The holes the hills leave are wavy inside,** and should look more real in the final version. The blocks may also sit too neatly in the land: they could look as if they fell off and were driven into it.
- **The turning felt more epic when you were closer to it,** probably because it was bigger. Now it feels a bit detached.
- **Bring back pieces that start out of reach** on the cube, if there is a way, so that it has to be turned to get at them.

### The third version of The Cube (built, not yet played)

*2 January 2027. The owner approved all of it from suggestions. Still a rough test, and still not the design.*

- **Closer:** the table is at the edge of the skull, about 55 m from the cube's face (it was about 150 m). The cube sits part-way down in the opening, so its top is about 140 m above the table.
- **The gaps are doorways.** The first piece is on a fallen block. The other two float inside the gaps in the cube. Once the first block is home, slices can be turned. A gap that faces the table, level with it, gets a bridge of light, and you walk in and take the piece. One upright turn reaches the second, and one level turn the third. Blue tabs on the model show where the bridges are.
- **Machinery inside, electronics outside.** Every hidden side has cogs that mesh, pipes and a glowing socket, and so do the walls of the skull. There is no axle: the cube parts by 9 m, beams of energy stretch between the sockets as the slice goes round, and it slams shut. Lights come on further down the skull with each step.
- **Fallen blocks** lean in craters, with earth and plates of the skull thrown up round them. They go round the cube on their way home, and a check makes sure of it. For a low gap the cube lifts itself out of the skull to let the block in.
- **A new boom** for anything that locks home. The old one was nearly all below 60 Hz, which most speakers can hardly play.
- **The end:** nothing rises. The brain sinks, clamps close on it and the cloud blows away. A white beam then marks a lookout at the chin, where the whole robot can be seen.
- **The hands** now have their thumbs nearest the head, in The Rings too.

**To look at next time:** the floors of the craters are still spiky, and a turned cube is not always three turns from solved by the time all three blocks are home. The small lever puts it back to that.

### The robot shifts as each part is powered up (possible idea)

*The owner, 2 January 2027.* The robot isn't in the same pose here as in act one. That needn't be a problem: powering up each section could make it move a little.

### Ruins all over the robot (story ideas, undecided)

*The owner, 2 January 2027. Vague on purpose.* The owner loves having ruins on different parts of the body. Act one has them, and so do both act three tests.

- **Why are they everywhere,** if the survivors are in the robot's right hand? Perhaps people have been able to live in various places from time to time, but never reliably, for some reason.
- **Ruins could differ from place to place.** Those inside the torso, for example, might look different from those outside.
- **Signs of people trying to hide or save themselves:** tunnels that lead nowhere, notes left behind, and so on. This goes with the signs of fear suggested [below](#something-under-the-water-and-more-to-find).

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

### The catastrophe can't be avoided (possible twist, undecided)

*Added 25 December 2026.*

In the [story so far](story.md), the Sleeper prevents an apocalypse but causes a smaller catastrophe that the next keepers must recover from, and the good ending comes from calibrating it so that the catastrophe never happens.

**The idea:** it turns out that causing a catastrophe is inevitable, and part of the keeper's work is to reset things for the next iteration.

**The doubt:** it may be too close to the ending of *The Entropy Centre*. Kept for later, not chosen.

**What it would affect, if chosen:**

- The good ending, which currently breaks the cycle and keeps the closed hand safe.
- The idea that this run is the culmination of the cycle, not one more turn of it. The player's actions would still need to matter.
- **The message of the game.** It would be about realisation and acceptance, not about being able to break the cycle.

**A way to keep the player's actions meaningful (suggested by Claude, not agreed):** the catastrophe is inevitable, but its *cost* isn't. The keeper can't stop the Sleeper's rising from destroying things, but can change who survives and what the next keeper inherits. That would fit the theme of gentleness, and might set the game apart from *The Entropy Centre*.

**Why it could work:** acceptance could feed the sense of awe, if it's done well. It needs a lot more thought before it's chosen.

### Survivors on the radio, and a choice to let it end (undecided)

*The owner's idea, 31 December 2026. How the story progresses is still unsure.*

**The choice.** The two endings discussed so far are to carry on the cycle, in which the robot saves the world but causes devastation of its own, or to somehow fix that collateral damage. Another approach is to carry on the cycle or **end it**, by allowing the apocalypse to happen. The player chooses: save the world amidst the destruction, or let it end.

**Why anyone would let it end.** Perhaps what is left of humanity *wants* it to. Their existence may be miserable, dangerous and terrifying, and the collateral damage too much to bear.

**The radio.** The player receives transmissions from the survivors in the other hand. They are garbled and indistinct at first, and get clearer as the game goes on. That gives the player a reason to go to the hand, meet the survivors and hear their story.

**How it fits what is already written (Claude's notes):**

- **It helps with [visiting the closed hand](#two-story-beats-to-come-back-to-after-act-two).** That visit was put off until more of the story had been drip-fed, and the radio could do that. It could also be the survivors' voice in the [two kinds of notes](#ideas-from-the-owner-after-the-first-outside-playtest).
- **It would change the [story so far](story.md).** There the Sleeper always rises, the task is to make it gentle, and what changes is whether the closed hand stays safe.
- **It would change how an ending is reached.** So far an ending is [earned by what you noticed and repaired](story.md#endings-and-new-game-plus-ideas-both-sides-liked-not-designed), not by a last A-or-B choice, and nothing can be changed once the Sleeper rises.
- **Anything heard before act one's reveal** must follow the [words to avoid](story.md#rules-for-anything-the-player-reads).

**To settle if it's chosen:**

- Is fixing the damage still possible, as a third ending, or does this replace it?
- Do all the survivors want it to end, or do they disagree?
- When does the radio start, and where does the player hear it?

#### Answering the caller, and a caller who changes sides (undecided)

*The owner's ideas, later the same day. They build on the radio idea above.*

- **The signal clears as the robot is powered up.** Each repair makes the transmissions easier to understand.
- **The player can reply.** Different replies could drive the story in different directions.
- **The caller's agenda.** At first they support powering up the robot, because it makes the radio more reliable. Later they push back against going further. Their real aim might be to prevent full power, and so end the cycle.

**What needs a solid answer first:**

- **Why would a survivor want to end the cycle?** Perhaps its continuing is extremely hard on the people who are left, as in the idea above. This needs more thought.
- **Why did earlier keepers choose to continue it?**

**Possible answers (the owner's ideas, undecided):**

- **Only a fixed number can survive**, so the survivors are forced to choose among themselves who is saved.
- **The survivors couldn't call until now.** They were left with very little technology, or very little understanding of what they had. Over many generations they have been building up the ability to repair their equipment and try to contact the player.
- *Dropped: that the hand has held survivors only since the last rising (Claude's proposal). It raises the question of why the survivors of the rising before didn't survive.*

**More possible answers (Claude's proposals, not agreed):**

- **They didn't know there was a choice.** Each one woke with no memory, found notes saying to finish the work, and learned the cost too late.
- **At least one did try to stop.** The keeper who [hid the pieces](story.md#why-must-the-pieces-be-collected-open) may have been doing what the caller now asks for.

**The survivors could be the ones who reset the world (undecided).** This needs more thought. To settle: what a reset is, how they do it, and why they would if some of them want the cycle to end. An [earlier idea](#the-catastrophe-cant-be-avoided-possible-twist-undecided) makes resetting things part of the keeper's work instead.

**How it fits what is already written (Claude's notes):**

- The [story so far](story.md#the-truth-at-the-centre) says the Sleeper always rises. Preventing full power would mean that it might not.
- The owner's two answers work together. Having to choose who is saved, every time, is a strong reason to want the cycle to end, and the slow repairs explain why no earlier keeper heard a caller.
- Replies made through the game could count towards the ending, which suits an ending that is earned better than one last choice does.
- The rule against [conversation with the Sleeper](decisions.md#story) still holds, because the caller is a person. The one question to the Sleeper should still feel special.

### Ideas from the owner, after the first outside playtest

*December 2026. For later; none is designed.*

- **Different parts of the robot as different environments.** The insides could be a lava area, the top of the head could be in the clouds, and so on. *The lava area has become act two's forge.*
- **How the player travels between them.** The obvious idea is that the newly unveiled hand carries them from place to place.
- **Why putting things in the map changes the world.** One idea: the robot was made by an advanced, ancient scientific society that is now extinct. Nobody fully understands its upkeep any more, so it has become a kind of religion.
- **Two kinds of notes.** It is confusing that some notes urge the player on and others warn them. There could be two groups of writers: fixers or maintainers, who leave hints about how to go on, and survivors, who express fear and caution.

**To settle if the two kinds of notes are chosen:** the [story so far](story.md#the-truth-at-the-centre) says the notes came from the keeper's own earlier runs, and the demo has two notes in the *same* handwriting that disagree on purpose. The slate beside the pebbles is already a survivor's voice in different writing. A possible fit (Claude's proposal): survivors' notes look and read differently from the start, and the keeper's own change of mind stays as one rare, deliberate exception.

### New abilities, act three at the head, and going back (undecided)

*The owner's ideas, 31 December 2026. None is designed.*

- **Items that give new abilities**, such as walking on water or flying, and so open up different environments.
- **Act three could move on to the head.** Finishing it could let the player choose from a range of destinations, including ones they have already visited.
- **A reason to go back.** With new abilities, the player could reach areas they couldn't before. What they find there could be either:
  - **needed**: items for upcoming quests; or
  - **optional**: a bonus, like the hard-to-find items in many puzzle games. It could have a story element, as in the first *Talos Principle*, where collecting all the stars unlocks a hidden ending.

**How it fits what is already written (Claude's notes):**

- The head is already a [story beat to come back to](#two-story-beats-to-come-back-to-after-act-two), and the hand could [carry the player](#ideas-from-the-owner-after-the-first-outside-playtest) between destinations.
- **Going back needs somewhere to go back to.** After act one the lake is drained and the ridges have folded over the valley. In act two you [can't go back down](decisions.md#act-two-being-designed-december-2026) once the platform has risen.
- **Abilities could break existing puzzles**, so each place would need checking against them. Flying gets round act two's bridges, for example.
- **Abilities could be parts fitted to the keeper's own body** (Claude's proposal). That only works once the player knows what they are, at the end of act two.

**To settle:**

- Is act three still the last act? In the [early outline](story.md#the-three-acts) it is, but a choice of destinations suggests more to come after it.
- Are the items to go back for needed or optional?

### Two story beats to come back to, after act two

*December 2026. The owner wants both in the game at some stage, but not in act two. Neither is designed or placed yet.*

- **Raised to the head.** The player is lifted up to the head and sees a series of ruins, left by one rising after another.
- **Visiting the closed hand.** It has to happen at some stage, because it is the elephant in the room from act one. Why not in act two:
  - Going straight to the survivors risks being a come-down after act one's reveal. The intensity needs to stay up.
  - More of the story should be drip-fed first, so that meeting them isn't too dense with story and too short of gameplay.

### The keeper's colleagues (from the first version of the backstory)

Before the [current version](story.md#the-truth-at-the-centre) of the hidden truth, the first idea was that a disaster broke the robot, wiped out the keeper's colleagues and took the keeper's memory, and that the keeper had seen it coming and left themselves notes. The notes and the lost memory survive in the [story](story.md). The colleagues don't, and could still be used.

## Act two: notes from playing The Heart

*December 2026. From the owner:*

- Starting with only a faint heart in the dark felt cool. Keep it.
- **The pipes and channels should show what can be used.** Levers work where the metal physically is. For example, metal always runs along the left channel, and the lever siphons it off to make the bridge. Melting a bridge drains it into another channel, which runs back to the heart and refills the first.
- **The heartbeat should be deeper, slower and more of a thud**, like a real one, perhaps with a little metal in it.
- **Footsteps sound unnatural.** They should be quiet and subtle, perhaps slightly metallic.
- **The model's ribs are confusing**, because nothing in the hall obviously matches them. Either remove them, or make them obvious in the hall.

*Proposals from Claude, not agreed:*

- The level of metal in the channel shows how much is left, instead of the glowing bars on the lever posts.
- Keep the ribs, and make the hall match the model. In the prototype their shape and spacing really are different.
- An ordinary heartbeat stays in the background, and the heavy ones are kept for big moments.
- The model rides up with you on a central platform, lifted by the metal, so nobody has to climb back down to it.
- For the final reveal, the figures stand in rings between the ribs, all the way down. You have climbed past them in the dark the whole time.

The Climb has all of these except the figures. The Ascent has changed some of them since: tanks now show how much metal is left.

**The Ascent is now act two of the main game**, with a simple look and a realistic one. The owner has played it and is very happy with the realistic look. Still to come: the story, the real way in from act one, what the model is finally for, and how the figures finally look. See the [puzzles](act-two-puzzles.md).

### Act two: how big (decided: 300 m)

In The Climb, keys 1, 2 and 3 switch the heart between about 45, 150 and 300 m tall. The chest grows with it (about 190, 510 and 820 m wide) and the lift goes further (18, 80 and 100 m). Walkways, ladders and lamps on the heart and ribs stay the size of a person. The puzzle and the platforms don't change.

- Moving the heart back as it grows makes every size look the same. It has to stay close and tower over you.
- **What is the model for?** (the owner chose to try only the heart) It is to scale, so at 300 m its bridges and platforms are too small to read. The owner solved the prototype without needing to look at it. The options:
  - **Only the heart** (the owner's idea): no ribs or platforms. The model exists for bolting pieces onto the heart, and each piece moves you on.
  - The whole chest, as now.
  - The chest, with a second, closer model of just the platforms. Only worth it if later puzzles are too big to read by looking around.
- Frame rate isn't a limit: about 600 fps with everything lit, at 4587 x 1920 on the development PC.

## Put off until later

- **The endings and new game plus.**
- **Smaller Sleepers in puzzles.** Small versions of the robot as clues that make sense on a second playthrough.
- **Standing on what you move.** Raise something from the table, then cross it.
- **Permanent consequences** for optional secrets, used rarely.
- **Collectibles.** See [going back](#new-abilities-act-three-at-the-head-and-going-back-undecided) for how they might work.
- **A speedrun timer** (the owner's idea, 29 December 2026). Not designed.
  - A setting with three choices: off, shown only when an act is finished, or always on screen.
  - Two times: **total time** by the clock on the wall, and **in-game time**, which leaves out things like loading and cutscenes.
  - To settle: whether pausing counts, which moments count as cutscenes when the player can still move, and that starting from a chapter shouldn't count as a full run.
- **A start menu that follows the player's progress** (the owner's idea, 30 December 2026). The scene behind the start menu comes from whichever act the player is currently on. The first version shows only act one.
  - It could go further, with a scene for each checkpoint (the owner's idea). For example, once act one is finished but act two has not been reached, the background could show the curled fist.
- **Gamepad support.**
- **Light-beam puzzles**, from Behind the Wall. Considered for act two and kept for a later act.
- **Humour.** Behind the Wall's was liked. Whether it fits this game is undecided.
- **Birds and falling rocks.** Both are simple shapes. The rocks are fine for now, and the birds went unnoticed.
- **Hand-made models** (with Blender), if code-built scenery stops being enough.

## Watch out for

- **The twist may be too visible.** The ridges' rounder ends look a bit more like fingertips from the window than they used to. If testers guess early, make them blunter.
- **Realism can make a place feel ordinary.** Keep checking that it still feels mysterious.
- **Similar games.** *Maquette* also has a small model that changes the full-size world. Repeated keepers recall *Talos Principle 1*: there you know early on that you're a robot, while here it is a secret, and this keeper is the culmination and not one more try. *The Entropy Centre* also has a recurring catastrophe.

## Known rough edges

- **Act two's speed:** 80-93 frames a second in the realistic look with every figure lit, at 4587x1920 on an RTX 5080. About 400 in the simple look.
- **Speed:** 84-97 frames a second outdoors at 3440x1440 on an RTX 5080, below the original target of 120.
- **Shimmer:** fine detail shimmers slightly from the top of the ridges.
- **Light near the west gap:** the `steady_west` check fails narrowly (4.4% of points change, and the limit is 4%).
- **`flick` check:** already failed in the original look before the later changes, and hasn't been looked into.
- **The reveal from the window:** the thumb crosses in front early and hides some of the fingers. Left as it is unless it bothers a player.
