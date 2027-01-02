# Testing and rebuilding

> **Spoilers.**

Run these in Git Bash from the project folder, after `setup.cmd`. The automated player walks with real collisions and uses things by aiming at them, so a pass means the act can really be finished. It can't judge difficulty, sound or awe.

```bash
EXTRA=--look=new SPEED=2 LIMIT=420 bash scripts/test.sh act_one:full      # the whole act, a few minutes
EXTRA=--look=new bash scripts/test.sh input:1 menu:1                   # real keyboard, mouse and menus
bash scripts/test.sh settings:1 crash:1 crash:2                        # the graphics question, Settings, and a crash while loading
NOWINDOW=1 SPEED=2 bash scripts/test.sh act_one:fist act_one:lock            # checks that need no window
```

Everything named in one command runs **one after another**, with a rest between. Hidden runs are held to 30 frames a second, two processor cores and a low priority, because four copies loading the realistic look at once crashed the computer. **Never run two of these commands at the same time**, and allow for them taking longer. `SHOW=1` and `--big` lift the limits, so use those for one test at a time. Pictures and logs go to `shots/game`.

| Setting | Means |
|---|---|
| `EXTRA=--look=new` or `--look=old` | Which look to test: High or Low graphics. It wins over the saved preset |
| `SPEED=2` | Game speed |
| `REST=5` | Seconds of rest after each run |
| `LIMIT=110` | Seconds before a run is stopped. A run that shows FAILED with no failed check probably hit this, but look before assuming so |
| `NOWINDOW=1` | No window. Not for checks that take pictures |
| `SOUND=1` | Let the sound be heard. Silent otherwise |
| `SHOW=1` | Show the window. Otherwise it is kept out of sight |

**Test windows stay out of the way.** They open on a second Windows desktop that is never shown, so they can't cover anything or take the keyboard or mouse, and they still draw real pictures. They use their own user folder, `tools/test-user`, so your saves and settings are not touched. Every runner starts itself through `scripts/hidden.sh`, which works for any other command too. `EXTRA=--big` always shows the window, because it measures full screen.

## The checks

| Name (`act_one:` first) | Checks |
|---|---|
| `full` | Everything from waking to arriving in act two |
| `walk` | After the reveal, from the workshop to the lever on foot |
| `fall` | Stepping off the edge brings you back, and nobody can walk in under the raised ridges and drop through |
| `ride` | The lever, running and jumping at the railings all the way, never slowing down, the arm never stretching, going dark evenly as the hand goes in, fitting through the opening, and arriving in act two. Pictures every 3 seconds |
| `smooth` | How smoothly the ride runs, with no pictures taken. Run it with `SPEED=1`, and read the `PACE` lines in its log. The tests are capped at 30 frames a second |
| `hidden` | Pictures looking south from high places: neither the torso nor the arm's end may show |
| `views`, `views_menu` | Pictures all round from places the start menu could look out from, or only from the chosen one. They don't judge anything |
| `body` | Pictures of the torso by itself without haze, for judging its shape, and four of one pulse of light on its way in |
| `1` to `5`, `7` to `9` | The same journey in parts. `5` is the reveal |
| `6`, `10`, `topple` | The west trip; falling, water and saved games; the bell tower |
| `lock` | The ridges stop responding after the ride down |
| `fist` | In the reveal nothing passes through anything, and it moves as one |
| `hop0` to `hop3`, `riding`, `sill0`, `sill1` | Lifts: stepping on and off early, jumping, the floor staying visible |
| `slip0`, `slip1` | Falling off the west ridge or the rim is only a fall: it returns you, and the ridges still answer |
| `ghost` | The preview of where a piece will go |
| `flooded` | The middle of the table under water: the prompts, hints, splash and glow, and that the piece goes in once it is dry |
| `crossing` | Only the first part of `early`: to the East House and back with the water in |
| `stranded0`, `stranded1` | From the far shore with the water in, every way back leads home or on to the west ridge |
| `early` | The whole act by someone who crosses the water first and leaves the west ridge until last. Needs `LIMIT=560`. Its pictures go to `shots/game/early` |
| `holes`, `escape`, `climb0` to `climb3` | No way out of the world, or up a ridge without the stair. `escape` also finds surfaces that would flicker |
| `carry`, `spools`, `clues`, `litter` | Carried cables, spools, clues, loose stones |
| `switch` | Changing looks and back leaves both unchanged |
| `steady_home`, `_north`, `_nw`, `_between`, `_ridge`, `_west` | Light stays put as you walk. `_west` fails narrowly |
| `eaves`, `pop`, `noise`, `flick` | Chimney shadows, things popping in, shimmer. `flick` is a known failure |
| `bench` | Frame rate. Run it alone, with `EXTRA="--look=new --big"` |
| `under0`, `under1` | Dropped anywhere round the western end of the lake, the player never sees it from below |
| `brink`, `seam` | Pictures of where the water ends in the west, on the table and in the valley. `seam` is close up, from everywhere a player can look down at it |
| `tumble` | The boulders at the western end fall as the lake drains, come to rest on the ground, and stay there in a saved game |
| `pile0`, `pile1` | Dropped in among the fallen boulders, there is always a way out |
| `marks` | From the start, the note under the tally marks can be reached and read |
| `joins`, `notes`, `cog`, `ropes`, `beam`, `thumb`, `meadow`, `peaks`, `home`, `flanks`, `craft` | Pictures to look at. They don't judge anything |

**Act two** has the same names here as in its prototype. Put `act_two:` first:

| Name | Checks |
|---|---|
| `1` | The search for dead ends |
| `2`, `3`, `4` | The three levels, played for real |
| `5`, `6` | The last lever and the ride, running and jumping at the fences all the way; the production line and the racks. `6` ends with the fade to black and the start menu |
| `7`, `8` | Running and jumping at the end of every bridge, round the last stop and on the waiting carriage |
| `9` | What must be refused |
| `all` | The whole act by the levers alone, at four times the speed |
| `resume` | Into act two, and Continue from every saved place |
| `switch` | F2 partway up, there and back |
| `look` | Pictures of the shaft, heart, breastbone, spine, moulds, gates, barred doors and the carriage |
| `bench` | Frame rate with every figure lit. Run it alone |

`bash scripts/sheet.sh NAME shot,shot` joins pictures into `shots/game/NAME.png`. Give the full names, such as `act_one_menu`. The prototypes have their own runner, `scripts/test_prototypes.sh`.

**The act two tests** are prototypes too, and share the hall in `prototypes/forge`:

| Name | Checks |
|---|---|
| `rows:1`, `rows:2` | The reveal; then the empty place, the three figures and the end |
| `rows:bench` | Frame rate. Run it alone |
| `ribs:1` | Counts every way of solving it (four) |
| `ribs:2`, `ribs:4` | A wrong pour that can be tried again; the winning one |
| `ribs:3` | Every gap on the table can be aimed at |
| `pour:1` | No position leaves the player stuck, and the fewest moves is 6 |
| `pour:2`, `pour:4`, `pour:3` | The first half, the second half, and falling through an empty mould |
| `heart:1` | No position leaves the player stuck, and the fewest moves is 10. It uses the game's own rules |
| `heart:2`, `heart:3`, `heart:4`, `heart:5` | The dark opening; out to the pipe; back again and the end; falling, and being put back on the same deck |
| `climb:1` to `climb:8` | The Climb: 1 the search for dead ends, 2 the opening, 3 out to the pipe, 4 home and the ride up, 5 and 8 running and jumping at the end of every bridge (8 is after the ride), 6 the end, 7 switching between the three sizes. All but 7 use the largest size |
| `climb:bench` | Frame rate with every rib lit. Run it alone |
| `ascent:1` to `ascent:9` | The Ascent: 1 the search for dead ends, 2 to 4 the three levels played for real, 5 the last lever and the bridge that moves with you, 6 the production line and the racks, 7 and 8 running and jumping at the end of every bridge and round the last stop, 9 what must be refused |
| `ascent:all` | The whole act in one go, by the levers alone, at four times the speed |
| `ascent:look` | Pictures of the shaft, the heart, the breastbone, the spine and the wheel mould, some from where nobody can stand |
| `ascent:bench` | Frame rate with every figure lit. Run it alone |
| `rings:1` | Act three's The Rings: searches every position for dead ends |
| `rings:2`, `rings:6`, `rings:7` | The whole of it, in that order, at four times the speed |
| `rings:3`, `rings:4`, `rings:5` | The reveal; pictures from above; running about on each ring while it turns |
| `cube:1` | Act three's The Cube: its rules, that it starts three turns from solved, and that no fallen block can fly through it on its way home |
| `cube:2`, `cube:7`, `cube:6` | The first two pieces; the third; solving it until it is in the skull. At four times the speed |
| `cube:3`, `cube:4`, `cube:8`, `cube:5` | The reveal and the walk to the chin; pictures from outside; pictures of slices turning; falling in, turning at random and putting it back |
| `rings:bench`, `cube:bench` | How long the graphics card takes over a frame, on a wide screen, before and after the reveal |
| `input:rings`, `input:cube` | Real keys and mouse |
| `input:new`, `input:old`, `input:heart`, `input:climb`, `input:ascent` | Real keys and mouse, for the act two tests, the first three prototypes, or one alone |

One check runs by itself, for the sound switching off behind another window:

```bash
tools/godot/Godot_v4.8-stable_win64_console.exe --headless --path game res://tests/quiet.tscn
```

**The graphics checks** have no act in front. `settings:1` answers the question with Low, checks what was built, then uses the Settings page. `crash:1` is killed on purpose while loading on High, and `crash:2` checks that the next start notices, so name both in one command, in that order. They set the save and settings aside and put them back.

## Rebuilding things

The results are stored in Git, so you only need these after changing how something is made.

| What | How |
|---|---|
| Sounds | `node game/gen_audio.mjs game/audio`. It also writes five that only the prototypes use; delete those |
| The original scans, including the 74 MB fir left out of Git | `node scripts/get_assets.mjs` |
| The boom in The Cube | `node prototypes/gen_dock.mjs prototypes/audio/dock.wav` |
| Trees, grass and sky | Get the scans, then `node scripts/slim_trees.mjs`, then run the scene `res://tests/bake.tscn` |
| Mountains | Run `res://tests/bake_mountains.tscn` after changing `Outside.mountains()` |
| The start menu's view | `EXTRA="--look=new --size=2048x2048" bash scripts/test.sh act_one:views_menu`, then join the pictures as below. Do it again if the valley changes noticeably |
| The painting and handwriting | Run `res://tests/paint.tscn` |

Run a scene like this, which keeps its window hidden too:

```bash
bash scripts/hidden.sh tools/godot/Godot_v4.8-stable_win64_console.exe --path game res://tests/bake.tscn
```

Join the start menu's pictures like this:

```bash
tools/godot/Godot_v4.8-stable_win64_console.exe --headless --path game -s tests/bake_menu.gd -- "$(cygpath -m "$PWD/shots/game")"
```

## Changing the reveal's movement

`scripts/pose/` holds a quick model of the hand, for trying things without starting the game: `hand.mjs check` (overlaps in the current pose), `search.mjs` (looks for a pose that touches nothing) and `timing.mjs` (compares timings). It only approximates, so finish with `fist` and `5`.

## Traps we fell into

- **Moving assets makes Godot import them all again,** and so does deleting `game/.godot`. The computer crashed during one such import, on a hot day. Do it a folder at a time instead: put an empty `.gdignore` in every asset folder, then take them away one by one, running `--headless --import` on one low-priority core after each, with a rest between. Leave no `.gdignore` behind.
- **Waiting for a tween that has already finished waits forever.** If anything else is awaited first, check `is_running()`.
- **The reveal's timing** is in `CLENCH`, `close_at` and `open_at` in `act_one/act_one.gd`. Run `fist` and `5` after touching it.
- **Two surfaces in exactly the same plane flicker.** `Kit.proud()` avoids it.
- **Depth is not a place.** Falling off the valley gets as low as the Deep Works. Ask `Works.holds()` whether someone is underground, never `y` alone.
- **Godot's own settings can't keep a window out of the way.** `--windowed` still opens full screen for a moment, an off-screen `--position` is moved back, and `no_focus` still takes focus sometimes as the game opens. Hence the second desktop.
- **A mesh without colours is white alone, but black once joined to one that has them.** In act two only robes may use `COLOR.r`. The spine went dark because of this.
- **`:=` needs a typed right-hand side** in GDScript.
- **A script that fails to load can look like a pass**, so the runner fails on any script error.
- **The table, the valley and the far hill are one `Valley` class** built three times. A change to one changes all of them.
- **Using something after it has been deleted can crash the game much later.** Without a debugger attached, Godot doesn't report it, and memory is scrambled instead. Check `is_instance_valid` for anything whose parent can be freed, like the piece markers on The Cube's hills.
- **Every `class_name` is shared by the whole prototypes project.** A second one with the same name breaks the older script as well as the new one.
