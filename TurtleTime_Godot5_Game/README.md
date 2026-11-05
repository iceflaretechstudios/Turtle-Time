# Turtle Time — Godot v5 🐢

A family-friendly tropical turtle-themed idle game made in **Godot 4.x with GDScript**, designed for Windows development and eventual Steam release. This is the **Godot v5** game, not the separate JavaScript conversion.

## Launch in Godot 4.7.2 Standard

1. Clone or download this repository to your Windows computer.
2. Open Godot's Project Manager → **Import** → select **`project.godot` at the repository root**.
3. Let Godot finish importing assets, then press **F5** to play.

No C#/.NET build step is required.

## Game features

- Original tropical Background 1, with separately editable 2D turtle sprites, wheels and wooden upgrade button graphics.
- A minimum 3.4-second loading screen.
- **Scout** starts unlocked and earns **1 shell every 10 seconds** automatically.
- Tap an unlocked turtle to remove **1.5 seconds** from its current production timer.
- Unlock Cool, Flower, Bucket and Bandana with shells; each station earns shells on its own timer.
- Upgrade station income multipliers with in-game shells.
- Upper-right shells and gem displays; the gem shop is not implemented yet.
- Settings menu with a master volume slider and Exit Game button.
- Automatic saves, and offline shell earning (capped at two hours).

## Starting economy

| Turtle | Unlock cost (shells) | Shells per cycle | Cycle time | First upgrade cost |
|---|---:|---:|---:|---:|
| Scout | Free | 1 | 10 sec | 15 |
| Cool | 10 | 3 | 15 sec | 35 |
| Flower | 45 | 6 | 20 sec | 90 |
| Bucket | 140 | 12 | 25 sec | 200 |
| Bandana | 400 | 25 | 30 sec | 500 |

## File layout

- `project.godot` — Godot project entry point
- `loading.tscn`, `main.tscn` — loading and game scenes
- `scripts/loading.gd`, `scripts/main.gd` — splash and gameplay logic
- `assets/background_1.png` — approved unchanged original backdrop
- `assets/sprites/` — animation sheets
- `assets/ui/` — animated wheels, buttons, currency panels
- `assets/audio/` — original UI sound effects
- `docs/` — illustrated design previews, **not screenshots captured from a running Godot game**

Game progress is saved locally by Godot in `user://turtle_time_stations.cfg`. Saves, the `.godot/` cache and exported builds are not committed.

## Put this on GitHub (GitHub Desktop)

1. Sign in to your GitHub account and create a **private, empty** repository named `Turtle-Time` (without auto-generating a README, .gitignore or license).
2. Open **GitHub Desktop → File → Add local repository** and choose this extracted folder. If prompted that it isn't a Git repository, choose **Create a Repository**.
3. Commit the new files locally with a message like `Initial Turtle Time Godot v5 source`.
4. Use **Publish repository** from GitHub Desktop, select **Private**, and ensure you don't accidentally create a second repository if the empty one already exists. If you've already created an empty remote repository on GitHub, use **Repository → Repository Settings → Remote** to set its URL (`https://github.com/iceflaretechstudios/Turtle-Time.git`), then select **Push origin**. GitHub Desktop's exact menus may vary by version.

For a command-line alternative after creating an empty GitHub repo:

```powershell
git init -b main
git add .
git commit -m "Initial Turtle Time Godot v5 source"
git remote add origin https://github.com/iceflaretechstudios/Turtle-Time.git
git push -u origin main
```

If GitHub reports the remote already has a README or initial commit, reconcile the histories rather than force-pushing.

## Development notes

This is a prototype, **not yet a certified Steam build**. No Steamworks/achievements/cloud integration is present. The files and asset references were checked, but no engine-executed gameplay test could be performed in the creation environment. Verify the project in Godot before shipping.

These game assets are included for the Turtle Time project. No third-party music or external branding is included. Evaluate licenses for anything added later.
