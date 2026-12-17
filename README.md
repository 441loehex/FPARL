# FPARL

**FPARL** (First-Person ASCII Roguelike) is a silent, seed-based exploration prototype about a road across the heath and the buried watch beneath it. The game uses one bundled mono font and a monochrome Unicode grid. Its heath and underwatch now render as a first-person raycast view; the survey map remains available in-game.

## Download for Windows

[**Download the Windows 64-bit installer — FPARL 0.1.2 candidate**](https://github.com/441loehex/FPARL/releases/download/v0.1.2-candidate/FPARL-Setup.exe) · [Browse releases and checksums](https://github.com/441loehex/FPARL/releases)

The installer uses the same Windows application ID and install folder as 0.1.1, so running 0.1.2 over the existing install updates it in place. To remove it cleanly, close the game, open **Windows Settings → Apps → Installed apps → FPARL → Uninstall** (or run **Uninstall FPARL** from the Start Menu), and choose **No** when asked about saved runs to keep them. Choose **Yes** to remove the local save data too. Candidate 0.1.2 passed GitHub Actions install, file-version, headless launch, and uninstall checks. Installer SHA256: `bf5e3f65cd2f993732701af1d29ed90b5aaf72f0eea7bc73089713c7abe16da3`.

## In-game screenshots

These are real 1280 × 720 captures from the running game (seed 3805201158), not mockups.

![First-person heath view](docs/screenshots/heath.png)

*First-person heath view, looking east along the road toward the pine line.*

![Survey map](docs/screenshots/FPARL-3805201158-survey.png)

*The same run's survey map, available with M during play.*

## Play from source

Install Godot 4.7.2 and open this folder, or run `godot --path .`. Press **N** to begin. Mouse movement looks around; **W/S** move forward and back, **A/D** strafe, **E** inspects or uses the stair, **Space** strikes, **M** opens the survey map, and **Esc** pauses and releases the cursor. Press **F12** to save a PNG screenshot. The prototype is silent.

## What this build contains

- Seeded heath map, road, pines, ridge, ruined watch, and underground passage.
- Movement, inspection, map view, local save/resume, crawler encounter, health, melee, and a permanent run-ended record.
- DejaVu Sans Mono bundled with its redistribution license. The game draws its title, world, status, map, and menus using this font at one fixed size in monochrome.
- A Windows x64 export preset, Inno Setup installer recipe, and a GitHub Actions workflow that exports, packages, hashes, and attaches the installer to version-tagged releases.

## Current scope

This remains an early prototype. Its first-person renderer raycasts the existing seeded tile world and draws Unicode characters; it is not the brief's complete geometric 3D scene, semantic glyph matching pipeline, or expanded adventure. Broad biomes and settlements, many game systems, and full visual acceptance remain incomplete. See [the visual notes](docs/VISUAL_BIBLE.md) and [verified status](docs/STATUS.md).
