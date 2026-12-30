# From act one to act two: the walk and the ride

> **Spoilers.** *29 December 2026. Approved by the owner. Built and played six times. The owner is happy with the latest version.*

**How it stands:** the body is one sculpted mesh with its own surface (`act_one/land/giant.gdshader`), not made with `Mantle`; the clouds are simple puffs; the sounds are ones the game already had; and the well is a real shaft: the ground's shader leaves out a round piece of it (`well` in both `land` shaders). The path, the times and the places are constants at the top of `act_one/ride.gd`. The closed hand rises out of the cloud as the ride turns, because where it stands in act one the rim of the Hollow hides it from the ring.

## After the fifth playthrough (29 December 2026)

*This replaces anything below that disagrees with it.* The owner found it much better, and asked for one change:

- **It starts to go dark as the hand starts to go in, where the shadow falls on it** (owner). The ride is as long as before. The picture darkens evenly over the last 6.5 seconds, until it is black. `entry()` in `act_one/ride.gd` works out the moment from the path, so it keeps up if the path changes.
- **The shadow's edge reaches the mouth of the opening at that same moment and stays there,** so that the hand slides into it. Before, it swept out over the hand on a timing of its own. It waits far inside until 4.5 seconds before, because it drew a straight line across the chest when it was there earlier.
- The sounds still die away in the last 2.6 seconds.

## After the fourth playthrough (29 December 2026)

*This replaces anything below that disagrees with it.* The owner liked the light and the opening. Built since, from their notes:

- **The console sinks into the ground in one piece.** Before, the part below the ground was a drawing that didn't match the real one.
- **Both arms are jointed:** a forearm and an upper arm of constant length, a shoulder that never moves, and an elbow with a point to it. `_elbow()` in `act_one/ride.gd` works out where each elbow has to be. They are about half as thick again as before, with muscles. The `ride` check fails if our arm stretches or comes away.
- **Our arm stays joined at the wrist,** and rises behind the workshop as a hill. The hand bends a little at the wrist, so that the forearm goes in through the opening and not through the chest.
- **Nothing pops in.** The cloud draws back along each arm from the wrist to the shoulder.
- **A suggestion of a head:** a bowed shape in shadow above the shoulders, with cloud across the neck and no features to be made out. How much to show later is still the owner's to decide.

## After the third playthrough (29 December 2026)

*This replaces anything below that disagrees with it.* The owner found the torso much clearer, but the ribs inside the opening ran in hoops from front to back, which is not what a ribcage looks like. Built since:

- **Pitch black inside** (owner). No beams and no red.
- **A broken line of light round the edge, and pathways of light across the chest,** part circuit board, part spider's web (owner). They follow the ribs, the centre line, the collarbones and the foot of the chest muscles, get finer further out, and are lost where the land has grown over them. Amber, like the light from the well and the molten metal in act two (proposed, agreed).
- **They start dark,** as carved channels. As the hand swings to face the body, light runs in along them to the opening and then round its edge, and after that pulses keep travelling inwards, the way the hand is going (proposed, agreed).
- The pathways are listed in `_tracks()` in `act_one/ride.gd`, and drawn once into a small picture that the body's surface reads. `LIGHT` and `RUN` there set when they light up; `EVERY`, `APART` and `AMBER` in `giant.gdshader` set the pulse and the colour.

## After the second playthrough (29 December 2026)

*This replaces anything below that disagrees with it.* The owner found the shape and path of the hand much better and the wind fine, and called the pose and angle "good for now". Built since, for the owner to play next:

- **A round well with doors that fold inwards** (owner). Two half-round leaves hinge down into a round shaft. After the lever is pulled the console sinks back and the leaves fold up over it. (Since changed to a real shaft.)
- **The end of the ride never slows down (proposed).** The owner felt it hovering outside the chest for several seconds. It now gathers speed for 13 seconds and never loses any, so the hand is carried in under the ribs at about 29 m/s and it goes black while still moving. About 53 seconds from the lever to black. The pace is `GATHER` and `GROW` in `act_one/ride.gd`, and the `ride` check fails if it ever slows.
- **The chest is sculpted** (owner): chest muscles, a centre line, collarbones, ribs down either side and rounded shoulders, in worn, fitted stone, with rock and turf in the hollows.
- **The brick arch is gone.** The opening is a tall gap below the ribs, 430 m wide, with an iron edge. (The beams and red light inside it have since gone.) `Ride.clearance()` now measures the room round the hand as it goes in: 57 m.
- **The haze clears sooner,** so the shoulders are seen before the opening fills the view.
- The birds fly off at the first jolt (call). They showed as white streaks against the dark.

## After the first playthrough (29 December 2026)

*This replaces anything below that disagrees with it.* The owner liked the idea and the length of the swing, but lost the sense of standing on a hand.

**Built and played:**

- **The hand stays half closed** (owner's idea) from the reveal through the walk and the ride. It no longer opens flat. The bend is `HALF` in `act_one/act_one.gd`.
- **It turns 90 degrees, not 180** (owner: a real hand can't turn further). The arm turns about its elbow, which moves too. The body arrives over the side of the East House, where there are no fingers; they are to the left of it, the thumb behind and the forearm to the right.
- **The console stays as it was** (owner). The player will look round without help.
- **It goes much closer.** Since replaced: the hand now goes right in.
- **A shadow crosses from the body before the fade.** It is cast by something unseen, because the sun really shines onto the front of the body.
- **The wind was remade,** lower and with no steady beat. The owner had taken it for lapping water.
- **The raised ridges left a gap under their roots,** where the player could walk in and drop through. Unseen walls now close it, and the `fall` check covers it.

Each item says whose it is: **(owner)** for what the owner asked for or chose, **(proposed)** for Claude's suggestions the owner has read and not objected to, and **(call)** for details Claude filled in while writing this.

## What it's for

- **Awe (owner).** The reveal shows the hand from a window. The walk lets the player stand in it. The ride shows how much more there is.
- It replaces act one's end card and its **Go on** button with a real journey into act two.

**It has failed if** the ride feels like scenery sliding past instead of the hand moving, if the player doesn't know where to go, or if the torso can be seen before the ride.

**Not part of this:** new puzzles or notes, how the keeper first got to the workshop, visiting the closed hand, showing the head, and performance work.

## What happens

| | What the player sees | Whose |
|---|---|---|
| 1 | The hand closes and partly opens, as now. While it is dark, a bank of cloud rolls in from the south | owner; cloud: call |
| 2 | The workshop door unlocks. There is no end card | owner; no card: proposed |
| 3 | In the ring of stones in the drained pool, the paving slides apart with a deep sound. Light comes **up** out of the ground, and a console rises into it | owner; ring: proposed |
| 4 | The shaft of light shows from the workshop window, and the same spot glows on the table | proposed |
| 5 | They walk about for as long as they like. To the south the arm runs into cloud | owner |
| 6 | They use the console. Iron railings rise round the paved ring. They can move and look about inside it, but not leave | owner |
| 7 | A jolt and a deep groan. The hand starts to swing, and opens flat as it goes, so the fingers no longer block the view | swing: owner; opening: proposed |
| 8 | The view turns from north, through east, to south. The cloud parts. The closed hand and the right arm pass, then the torso comes out of the cloud and grows until it fills the view | owner |
| 9 | The hand slows. A dark opening gapes in the chest. Darkness comes over the fingers and then the ring, and the view fades to black | owner |
| 10 | Act two starts in the dark, with no card between | owner |

**Timing (call):** about 50 seconds from the console to black. 4 for the railings and the jolt, 36 for the swing, 10 for the approach and the dark. All of it in one place in the code, so that it is easy to change.

**The light is the machinery's own (proposed).** The Deep Works are directly below the ring.

## The torso (owner: overgrown)

- **Overgrown like the hand:** cliffs, turf and trees over the chest and shoulders. At first it could be another mountain.
- **Bare masonry and iron round the opening,** where the land has fallen away.
- **It sits and leans against a mountain.** It fits the giant sitting upright, as already decided.
- **The head is lost in cloud (proposed).** Since changed: its outline shows. Lost in cloud too is everything below the waist (call).
- **About 820 m wide,** to match act two's chest.
- **The opening is low in the chest,** because act two starts at the bottom and climbs. It is about 260 m wide, so that the hand could fit (call).
- **The right arm** joins the closed hand to the right shoulder. The left arm runs from our wrist to the left shoulder.

## Approaches

| | For | Against |
|---|---|---|
| **Turn the world round a still hand**, in act one's scene **(chosen)** | The ground, collisions and shadows under the player stay reliable. No cut before the black | Everything far away has to turn together, sky included |
| Really move the hand | The most literal | Ground, trees and collisions all move under a walking player, and the bounced light smears |
| A separate scene for the ride | Cleaner to work on | A visible join when the console is used |

The owner is happy for the world to move, as long as it **looks as if the hand does**.

## How it's built (call)

**The world.** Everything that isn't the hand goes under one `World` node: the mountains, the sea of cloud, the closed hand, the arms, the torso and the cloud bank. One function takes the time and gives the hand's path. The world gets the exact opposite, so the two can't disagree. It lives in a new file, `game/act_one/ride.gd`.

- The sun and the sky turn by the same amount, so shadows sweep across the palm.
- The hand turns clockwise seen from above, 180 degrees in all, about a point far to the south, as an arm would swing it. It ends about 250 m in front of the chest, and keeps drifting in as the view fades.
- **Feeling of movement:** a jolt, rising wind, low rumbles, and a tilt of up to 3 degrees. The tilt and the shaking are both off when **Screen shake** is off.

**The closed hand's size.** It is built 2.1 times life-size and stands about a kilometre away. When the ride starts it is swapped for a life-size one, 2.1 times nearer along the same line from the player's eye. From there the two look the same size and shape. Only the haze and the cloud round its foot could give it away, so they need checking. Act one's own view of it doesn't change.

**The torso.** One landform made the way the ridges' ground is (`Mantle`), with act one's own surfaces, trees as flat pictures, and stonework and iron from the existing kits round the opening. No new downloads. It is hidden, and costs nothing to draw, until the ride. If working it out slows the game's start, it is stored ready-made like the mountains.

**The cloud bank.** Soft upright layers using the existing mist, thinning as the hand turns.

**The console.** Weathered iron and stone, with one lever, in the style of the levers in act two. It says "Pull the lever". The paving and ground in the middle of the ring get a real opening.

**Finding it.** The pause menu's hint says: *"Something has risen among the stones in the Hollow."*

**Saving.**

- When the door unlocks, the game saves as act one with the centre piece fitted. **Continue** then puts the player in the workshop with the hand already open and the console waiting.
- Quitting during the ride goes back to there. Act two is saved only once the view is black.
- Chapters gets a fifth entry in act one, **The Ring of Stones**. Its name gives nothing away.

**Falling off** the hand during the walk returns the player to safe ground sooner than now. Today they fall 72 m first.

**The old card's question,** "When did you first suspect?", goes with the card. It can be asked in person. The line about the hill that never moved isn't needed once the player rides past it.

## Traps to watch for

- **Surfaces fixed to the world.** The mountains, the sea of cloud and the mist work out their pattern from where they are in the world. If they simply turn, their patterns will slide over them. They need to use their own position instead.
- **The end of the arm.** The arm's land stops at about 355 m south. It has never been visible, and it must not be now.
- **The hand opening flat** is a new pose. Nothing may pass through anything else, so the `fist` check has to cover it.
- **The way from the workshop to the ring** must stay clear under the bent west ridge.
- **Looking from everywhere.** The player can now climb and look south from places nobody could before the reveal, so the torso and the arm's end must stay hidden from all of them.
- **Both looks,** the simple and the realistic. F2 is switched off after the reveal, as now.

## Order of work

1. **A rough version, to judge scale and feeling:** the walk, the console, the turn and a plain torso shape. The owner plays it before any detail is made.
2. The torso, arms, opening and cloud in full.
3. Sound, light and timing.
4. Saves, the chapter list and the checks.

## Checks

- `act_one:walk`: from the workshop to the console on foot, and falling off and coming back.
- `act_one:ride`: running and jumping at the railings all the way, pictures every few seconds, and arriving in act two.
- `act_one:hidden`: pictures looking south from every high place, to show that the torso and the arm's end can't be seen.
- `act_one:fist` also covers opening flat.
- Continue from the walk, from a save quit during the ride, and from older saves.
- `act_one:full` now ends in act two, not at a card. `menu:1` and `act_two:resume` change to match.
- Frame rate during the ride, compared with the view from the window.

The automated player can't judge awe or whether the hand seems to move. That is for the owner.
