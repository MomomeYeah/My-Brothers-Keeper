# My Brother's Keeper

A first-person puzzle game in Godot 4.8 (GDScript). Act one is playable. Everything under `docs/` contains spoilers.

**If the person you're helping hasn't played it yet, don't reveal anything about the story, puzzles or ending.** Ask if you're not sure. The rest of this file is for people working on the game.

## Read first

- `docs/ideas.md`: what's next, what was put off, known problems
- `docs/decisions.md`: what was chosen and dropped, and why. Don't reopen these without a reason
- `docs/story.md`: the hidden truth, and what is agreed, proposed or open
- `docs/testing.md`: the checks, rebuilding assets, and traps
- `docs/act-one-design.md`: the full history. Later sections replace earlier ones

When something is decided or put off, record it in these files.

## Rules

- **Words the player must never read before the reveal:** hand, finger, thumb, wrist, palm, fist, body, giant, sleep, wake.
- **The repository is public.** No personal details about anyone, and no local paths.
- **Ask before** downloading anything (give its name, source and size), committing or pushing.
- **Tests stay silent.** Use `scripts/test.sh`. `SOUND=1` is only for work on the sounds.
- **Tests stay out of sight.** Never start a game window directly: use the test scripts, or put `bash scripts/hidden.sh` in front of the command (see `docs/testing.md`). `SHOW=1` only when the owner wants to watch.
- **Go light on heavy calculation:** one low-priority process with pauses, never every core. Run two to four game tests at once.
- **Before handing over a build to play,** `game:full` must pass. Look at the pictures too. Say plainly what wasn't checked.
- The story is the owner's to decide. Offer ideas, and mark them as proposals.

## Commands (Git Bash)

```bash
cmd //c '.\setup.cmd' nopause                                        # get Godot and import
EXTRA=--look=new SPEED=2 LIMIT=420 bash scripts/test.sh game:full    # the whole act
NOWINDOW=1 SPEED=2 bash scripts/test.sh game:fist game:lock          # quick checks
```

## How it's built

- Scene files hold one node and a script. The world is built in code when the game starts.
- One `Valley` class (`act-one/land/valley.gd`) is built three times: the real valley, the table model and the far hill.
- There are two looks, switched with F2. Check both when changing surfaces or light.
- Saves are in Godot's user folder under the project name "Act One". Renaming the project loses them.
