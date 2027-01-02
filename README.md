# My Brother's Keeper

A first-person exploration and puzzle game, made with Godot 4.8. What's here is a playable demo of acts one and two. Act one takes about 15-20 minutes (an estimate). Act two is newer and has no story in it yet.

You wake in a workshop above a strange valley. On the bench is a broken tabletop landscape. Repair it, and see what happens outside.

> **Spoiler warning.** Play the demo before opening `docs/` or the code. Both give away the ending.

"My Brother's Keeper" is the working title.

## Play it (Windows)

You need Windows 10 or 11, a graphics card that supports Vulkan, about 1 GB of free space and, the first time, an internet connection.

1. Get the project. Either use **Code > Download ZIP** on GitHub and unpack it, or:

   ```powershell
   git clone https://github.com/MomomeYeah/My-Brothers-Keeper.git
   ```

2. Double-click **`setup.cmd`**. It downloads Godot 4.8 (67 MB) from Godot's official releases, checks the file, and prepares the game. You only do this once.
3. Double-click **`play.cmd`**.

Windows may warn about the `.cmd` files because they came from the internet. Choose **More info > Run anyway** if you trust this copy.

| Control | Does |
|---|---|
| WASD, mouse | Walk and look |
| Shift / Space | Run / jump |
| E or left click | Use |
| Q or right click | Second action, or next carried piece |
| Esc | Pause: hint, volume, mouse speed, screen shake |
| F11 | Full screen or window |
| F2 | Switch between Low and High graphics while playing |

- **Chapters** on the main menu is for testing. It replaces your saved progress and spoils what comes before.
- The game goes silent while another window is in front.
- The first time you play, it asks for **Low** or **High** graphics. High is tuned for a powerful graphics card. Change it later under **Settings** on the main menu. If the game closes while loading on High, it goes to Low by itself the next time.
- Your save and settings are in `%APPDATA%\Godot\app_userdata\My Brother's Keeper`, not in this folder. Renaming the project in `project.godot` would move that location and lose existing saves.

## Play it (Mac)

These steps are for Apple chips (M1 or later) and **have not been confirmed on a Mac yet**. For an Intel Mac, use the `x86_64` file from the [4.8 release page](https://github.com/godotengine/godot-builds/releases/tag/4.8-stable).

1. Download [Godot 4.8 for Apple chips](https://github.com/godotengine/godot-builds/releases/download/4.8-stable/Godot_v4.8-stable_macos.arm64.zip) (66 MB), unzip it, move **Godot.app** to Applications and open it once. If macOS asks, confirm that you want to open it, then quit it.
2. In Terminal, get the game and prepare it. This may take a few minutes:

   ```bash
   git clone https://github.com/MomomeYeah/My-Brothers-Keeper.git
   cd My-Brothers-Keeper
   /Applications/Godot.app/Contents/MacOS/Godot --headless --path game --import
   ```

3. Start it. This uses Low graphics in a small window:

   ```bash
   /Applications/Godot.app/Contents/MacOS/Godot --path game --windowed --resolution 1280x720 -- --look=old
   ```

If that runs smoothly, press F2 (perhaps Fn+F2) for High graphics, which are much heavier. The controls are the same as on Windows, above.

If Claude is helping you and you haven't played yet, tell it not to mention the story, puzzles or ending, even if it reads them in the files.

## Work on it

**What you need**

| Tool | For | Get it |
|---|---|---|
| Godot 4.8 (standard, not .NET) | Everything | `setup.cmd`, or [the 4.8 release page](https://github.com/godotengine/godot-builds/releases/tag/4.8-stable) |
| Git for Windows | Version control, and Git Bash for the test scripts | [git-scm.com](https://git-scm.com/downloads) |
| Node.js 20.11 or later | Only to regenerate sounds or fetch the original assets | [nodejs.org](https://nodejs.org) |

To open the project in the Godot editor, from this folder:

```powershell
.\tools\godot\Godot_v4.8-stable_win64.exe --path game -e
```

There is no build step. Godot runs the project directly, and `F5` in the editor starts it. If you change or add an image, sound or model, the editor imports it for you. Running `setup.cmd` again does the same.

**Almost nothing is in the scene files.** The `.tscn` files hold one node and a script. The world is built by code when the game starts, so look in the `.gd` files.

| Folder | Holds |
|---|---|
| `game/` | The game: one Godot project |
| `game/act_one/act_one.gd` | Act one's rules, progress and reveal |
| `game/act_one/land/` | The valley, ridges, stonework, plants, and both looks |
| `game/act_one/places/` | The workshop, buildings outside, Deep Works, lifts and cables |
| `game/act_two/` | Act two: its rules, places and both looks |
| `game/shared/` | For every act: player, menus and prompts, saving, sound, building helpers |
| `game/audio/` | Every sound, all made by `gen_audio.mjs` |
| `game/tests/` | The automated player and its checks |
| `assets/` in each act | Scanned surfaces and plants, and in act one lighter versions in `baked/` |
| `prototypes/` | A separate Godot project: the first experiments, and rough tests for later acts (`play-prototypes.cmd`) |
| `scripts/` | Test runners and asset tools |
| `docs/` | Design, story, decisions, ideas and testing (**spoilers**) |

`tools/`, `shots/` and `.godot/` are created on your computer and are not stored in Git.

**Test it.** An automated player can finish the whole of act one, and each part of act two. In Git Bash:

```bash
EXTRA=--look=new SPEED=2 LIMIT=420 bash scripts/test.sh act_one:full
```

Tests are silent and take a few minutes. [docs/testing.md](docs/testing.md) lists the rest, and how to rebuild sounds and assets.

## Give it to someone else

There is no packaged version yet. For now, another Windows player can follow **Play it** above. Mac players can follow **Play it (Mac)**.

To package it yourself, open the project in the editor, then:

1. **Editor > Manage Export Templates** and download the 4.8 templates (1.35 GB, once).
2. **Project > Export > Add**, choose a platform, then **Export Project**.

This has not been tried yet. Keep `game/tests/bot.gd` in the export: the game refers to it even when no test is running.

## Documents

All of these contain spoilers.

- [Story](docs/story.md): the story ideas so far, none of them final: the hidden truth, the acts and the story beats
- [Decisions](docs/decisions.md): what we chose, what we dropped, and why
- [Ideas](docs/ideas.md): what's next, and what we put off until later
- [Playtests](docs/playtests.md): what playtesters said, and what came of it
- [Act one design](docs/act-one-design.md): the approved plan, and the changes after each playthrough
- [Testing](docs/testing.md): every check, and how to rebuild assets

## Credits

Scanned surfaces, plants and sky are from [Poly Haven](https://polyhaven.com) under CC0: see [CREDITS](game/CREDITS.md). Sounds are generated by `gen_audio.mjs`. Made with [Godot](https://godotengine.org), and written with Claude.

No licence has been chosen for the code yet, so by default others may look at it but not reuse it.
