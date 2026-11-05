# Turtle Time — Project Handoff

**Updated:** 2026-11-05  
**Current source of truth:** Godot v5, on GitHub  
**Repository:** https://github.com/iceflaretechstudios/Turtle-Time  
**Godot project folder:** `TurtleTime_Godot5_Game/`  
**Engine:** Godot 4.7.2 Standard (Godot 4.x, GDScript; **no C# build required**)  
**Target:** Windows, with an eventual Steam release

## 1. What we did

1. Developed several iterations of a family-friendly, tropical turtle-themed idle game called **Turtle Time — Shells Idle Adventure**.
2. Established the **Godot v5** version as the game to continue developing. A separate JavaScript/Electron starter was produced as an experiment for Steam distribution, but the user explicitly chose to **return to Godot v5**. Do not replace the Godot game with the JavaScript starter without a new request.
3. Packaged the Godot v5 project, including GDScript, scenes, artwork, animated turtle sprites, time wheels, buttons, and audio. Several download attempts were troublesome; the user eventually uploaded the files to GitHub manually through the website, without GitHub Desktop.
4. Connected and checked the GitHub account **iceflaretechstudios**, and confirmed the repository **iceflaretechstudios/Turtle-Time** exists.
5. Verified the uploaded game files on the `main` branch under `TurtleTime_Godot5_Game/`. In particular, we fetched `project.godot`, `README.md`, `scripts/main.gd`, and `scripts/loading.gd`, and checked the directory listings for `assets/` and `scripts/`.
6. Created this handoff file to preserve project decisions and next steps.

## 2. Confirmed repository layout

```text
Turtle-Time/
├── handoff.md                 # This handoff, at repository root
└── TurtleTime_Godot5_Game/
    ├── README.md
    ├── project.godot
    ├── loading.tscn
    ├── main.tscn
    ├── scripts/
    │   ├── loading.gd
    │   └── main.gd
    └── assets/
        ├── background_1.png
        ├── loading_screen.png
        ├── audio/
        ├── sprites/
        └── ui/
```

The Godot project **does not need to be moved to the repository root**. Import the nested `TurtleTime_Godot5_Game/project.godot` file in Godot. The project configuration sets `res://loading.tscn` as the starting scene, a 1672 × 941 viewport, and the GL Compatibility renderer.

## 3. Implemented gameplay (per uploaded README and GDScript)

- Five stations: **Scout**, **Cool**, **Flower**, **Bucket**, and **Bandana**. Scout starts unlocked.
- Animated turtle sprite sheets and animated 24-frame production wheels; original tropical Background 1.
- Passive shell earnings, unlockable turtles, and station-specific income multiplier upgrades.
- Clicking an unlocked turtle advances its production timer by **1.5 seconds**.
- Top-right shell and gem displays; gem shop is **not implemented**.
- Minimum **3.4-second** loading splash.
- Settings overlay with master volume control and an exit-game action.
- Local auto-save and offline shell earnings, capped at **2 hours**. Save path: `user://turtle_time_stations.cfg`.
- Game UI is built largely in `scripts/main.gd`; splash logic is in `scripts/loading.gd`.

### Starting economy

| Turtle | Unlock cost | Shells per cycle | Cycle | First multiplier upgrade |
|---|---:|---:|---:|---:|
| Scout | Free | 1 | 10 sec | 15 |
| Cool | 10 | 3 | 15 sec | 35 |
| Flower | 45 | 6 | 20 sec | 90 |
| Bucket | 140 | 12 | 25 sec | 200 |
| Bandana | 400 | 25 | 30 sec | 500 |

Upgrade multipliers double income per level; costs scale upward.

## 4. Verification and outstanding limitations

**Verified:** The repository and the nested project files are accessible via the connected GitHub integration. The contents of `project.godot`, the README, and the two main GDScript files were retrieved successfully.

**Not verified:** The game has **not** been run in a Godot engine in this environment, so successful runtime startup, visual layout, saving, and exports remain to be tested on the user's Windows computer.

**Steam:** This is a prototype intended for a future Steam release, **not** a Steam-ready published build. Steamworks integration, Steam achievements, cloud saves, store setup, release testing, and SteamPipe publishing have not been completed.

**GitHub:** The repository was observed as **public** during setup. Review visibility if keeping development private is preferred. GitHub metadata briefly reported zero size even after the files were accessible; direct file reads confirmed the actual uploaded content.

**README note:** The existing README mentions importing `project.godot` at the repository root and older GitHub Desktop setup instructions. In the actual repository, the Godot project is in `TurtleTime_Godot5_Game/`, and the user does not have GitHub Desktop. Update the README when convenient.

## 5. How to continue development

1. Use the connected GitHub repository `iceflaretechstudios/Turtle-Time` as the current source of truth.
2. Work inside `TurtleTime_Godot5_Game/`, not the separate JavaScript conversion.
3. In Godot 4.7.2 Standard: Project Manager → **Import** → select `TurtleTime_Godot5_Game/project.godot` → allow imports → press **F5** to launch the game.
4. Check for GDScript parser errors, missing asset references, UI overlap, timer correctness, saves, and offline earnings before expanding features.
5. For future edits, modify the existing GitHub files carefully, preserve original artwork and relative `res://` paths, and commit changes with descriptive messages. Avoid committing `.godot/` cache, local saves, or exported binaries.
6. For Steam later: plan Windows export, release packaging, Steamworks SDK/SteamPipe integration, achievements/cloud decisions, QA, and store publishing.

## 6. User preferences and project decisions

- Keep the **Godot v5** version as the active Turtle Time game.
- Use **Godot 4.7.2 Standard** and GDScript.
- Preserve the original Background 1, the five turtle characters, and the current idle economy unless changes are requested.
- Favor concrete working source changes and detailed Windows/Godot instructions.
- GitHub is the preferred project storage; the user does **not** have GitHub Desktop.
- Do not imply that the JavaScript/Electron prototype is the active game or that Steam integration is already complete.

## 7. Key links

- Repository: https://github.com/iceflaretechstudios/Turtle-Time
- Godot v5 project: https://github.com/iceflaretechstudios/Turtle-Time/tree/main/TurtleTime_Godot5_Game
- Project entry point: https://github.com/iceflaretechstudios/Turtle-Time/blob/main/TurtleTime_Godot5_Game/project.godot
- Gameplay code: https://github.com/iceflaretechstudios/Turtle-Time/blob/main/TurtleTime_Godot5_Game/scripts/main.gd
- Project README: https://github.com/iceflaretechstudios/Turtle-Time/blob/main/TurtleTime_Godot5_Game/README.md
