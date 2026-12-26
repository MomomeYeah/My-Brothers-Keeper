# Testing and rebuilding

> **Spoilers.**

Run these in Git Bash from the project folder, after `setup.cmd`. The automated player walks with real collisions and uses things by aiming at them, so a pass means the act can really be finished. It can't judge difficulty, sound or awe.

```bash
EXTRA=--look=new SPEED=2 LIMIT=420 bash scripts/test.sh game:full      # the whole act, a few minutes
EXTRA=--look=new bash scripts/test.sh input:1 menu:1                   # real keyboard, mouse and menus
NOWINDOW=1 SPEED=2 bash scripts/test.sh game:fist game:lock            # checks that need no window
```

Everything named in one command runs **at the same time**. Two to four is comfortable; more slows the frames enough to upset the timing. Pictures and logs go to `shots/act-one`.

| Setting | Means |
|---|---|
| `EXTRA=--look=new` or `--look=old` | Which look to test |
| `SPEED=2` | Game speed |
| `LIMIT=110` | Seconds before a run is stopped. A run that shows FAILED with no failed check probably hit this, but look before assuming so |
| `NOWINDOW=1` | No window. Not for checks that take pictures |
| `SOUND=1` | Let the sound be heard. Silent otherwise |

## The checks

| Name (`game:` first) | Checks |
|---|---|
| `full` | Everything from waking to the end card |
| `1` to `5`, `7` to `9` | The same journey in parts. `5` is the reveal |
| `6`, `10`, `topple` | The west trip; falling, water and saved games; the bell tower |
| `lock` | The ridges stop responding after the ride down |
| `fist` | In the reveal nothing passes through anything, and it moves as one |
| `hop0` to `hop3`, `riding`, `sill0`, `sill1` | Lifts: stepping on and off early, jumping, the floor staying visible |
| `holes`, `escape`, `climb0` to `climb3` | No way out of the world, or up a ridge without the stair. `escape` also finds surfaces that would flicker |
| `carry`, `spools`, `clues`, `litter` | Carried cables, spools, clues, loose stones |
| `switch` | Changing looks and back leaves both unchanged |
| `steady_home`, `_north`, `_nw`, `_between`, `_ridge`, `_west` | Light stays put as you walk. `_west` fails narrowly |
| `eaves`, `pop`, `noise`, `flick` | Chimney shadows, things popping in, shimmer. `flick` is a known failure |
| `bench` | Frame rate. Run it alone, with `EXTRA="--look=new --big"` |
| `ropes`, `beam`, `thumb`, `meadow`, `peaks`, `home`, `flanks`, `craft` | Pictures to look at. They don't judge anything |

`bash scripts/sheet.sh NAME shot,shot` joins pictures into `shots/act-one/NAME.png`. Leave `game_` off the shot names. The prototypes have their own runner, `scripts/test_prototypes.sh`.

One check runs by itself, for the sound switching off behind another window:

```bash
tools/godot/Godot_v4.8-stable_win64_console.exe --headless --path act-one res://tests/quiet.tscn
```

## Rebuilding things

The results are stored in Git, so you only need these after changing how something is made.

| What | How |
|---|---|
| Sounds | `node act-one/gen_audio.mjs act-one/audio`. It also writes six that only the prototypes use; delete those |
| The original scans, including the 74 MB fir left out of Git | `node scripts/get_assets.mjs` |
| Trees, grass and sky | Get the scans, then `node scripts/slim_trees.mjs`, then run the scene `res://tests/bake.tscn` |
| Mountains | Run `res://tests/bake_mountains.tscn` after changing `Outside.mountains()` |
| The painting and handwriting | Run `res://tests/paint.tscn` |

Run a scene like this:

```bash
tools/godot/Godot_v4.8-stable_win64_console.exe --path act-one res://tests/bake.tscn
```

## Changing the reveal's movement

`scripts/pose/` holds a quick model of the hand, for trying things without starting the game: `hand.mjs check` (overlaps in the current pose), `search.mjs` (looks for a pose that touches nothing) and `timing.mjs` (compares timings). It only approximates, so finish with `fist` and `5`.

## Traps we fell into

- **Waiting for a tween that has already finished waits forever.** If anything else is awaited first, check `is_running()`.
- **The reveal's timing** is in `Game.CLENCH`, `close_at` and `open_at`. Run `fist` and `5` after touching it.
- **Two surfaces in exactly the same plane flicker.** `Kit.proud()` avoids it.
- **`:=` needs a typed right-hand side** in GDScript.
- **A script that fails to load can look like a pass**, so the runner fails on any script error.
- **The table, the valley and the far hill are one `Valley` class** built three times. A change to one changes all of them.
