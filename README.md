# FPARL

**FPARL** (First-Person ASCII Roguelike) is a silent, seed-based exploration prototype about a road across the heath and the buried watch beneath it. The game uses a bundled mono font and a single white-on-black character grid for its title, world, cave, map, and status text.

## Download for Windows

[**Download the Windows candidate installer**](https://github.com/441loehex/FPARL/releases/download/v0.1.1-candidate/FPARL-Setup.exe) · [Browse releases and checksums](https://github.com/441loehex/FPARL/releases)

The candidate installer creates Start Menu shortcuts and offers an optional desktop shortcut. Windows Settings → Apps → Installed apps → FPARL (or the Start Menu uninstaller) removes the installed game and shortcuts. During uninstall, choose whether to also remove local saved runs. Candidate 0.1.1 passed the GitHub Actions install, headless launch, and uninstall smoke steps. It remains an early 2D prototype and has not passed the brief's visual or full-game acceptance checks.

## Play from source

Install Godot 4.7.2 and open this folder, or run `godot --path .`. Press **N** to begin. Use **WASD** to move, **E** to inspect or use the stair, **Space** to strike, **M** to survey the map, and **Esc** to pause. The prototype is silent.

## What this build contains

- Seeded heath map, road, pines, ridge, ruined watch, and underground passage.
- Movement, inspection, map view, local save/resume, crawler encounter, health, melee, and a permanent run-ended record.
- DejaVu Sans Mono bundled with its redistribution license. The game draws its title, world, status, map, and menus using this font at one fixed size in monochrome.
- A Windows x64 export preset, Inno Setup installer recipe, and a GitHub Actions workflow that exports, packages, hashes, and attaches the installer to version-tagged releases.

## Current scope

This remains a small 2D character-map prototype. It is not a first-person 3D RPG and does not yet include a free-look camera, broad biomes or settlements, a complete Unicode atlas pipeline, material matching renderer, Windows-tested export, or published release. The visual pass improves the current game without presenting those missing systems as complete. See [the visual notes](docs/VISUAL_BIBLE.md) and [verified status](docs/STATUS.md).
