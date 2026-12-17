# Development status

## Repository and baseline

- The workspace contains a fresh, uncommitted `work` branch with no commits; `origin` is `https://github.com/441loehex/FPARL.git` and advertises no refs. No remote release or installer is available.
- Project: Godot 4.7.2, Compatibility renderer, original prototype is a 2D seeded map with movement, inspect/map/pause, save/resume, a cave, rudimentary crawler combat, health, stairs, and a run-ended state.
- The previous rendering used `ThemeDB.fallback_font`, mixed sizes, and mostly ASCII placeholder marks. Its first-person 3D promise, free camera, full Unicode pipeline, broad content, and installer did not exist.

## Implemented in this visual pass

- Replaced fallback font drawing with a bundled DejaVu Sans Mono font at one 16 px size; included the license.
- Redesigned the title, field header, heath map, survey key, underground passage, pause overlay, and run-ended screen using a fixed white-on-black character grid.
- Added distinct deterministic glyph families for road, pine, masonry, ridge, stair, open heath, and cave structure. Retained existing input/gameplay routes.
- Added a font cmap/advance/raster-mask census and a contact sheet. See `assets/glyph-coverage.json` and `assets/glyph-contact-sheet.png`.
- Added a 64-bit Windows export preset, Inno Setup install/uninstall script, direct installer download CTA in README and the Pages source, and GitHub Actions for Windows export, setup executable, SHA256, tagged release assets, and Pages deployment from `main`.

## Verified here

- `HOME=/tmp/fparl-home godot --headless --path . --editor --import` — exited 0; imported the bundled font.
- `HOME=/tmp/fparl-home godot --headless --path . --quit-after 3` — exited 0.
- Gameplay smoke harness — new run and movement, enter the underwatch, strike the crawler, return to the heath, take the fatal hit, and replay after death all passed.
- `python3 tools/glyph_audit.py` — exited 0; 3,322 cmap entries, 3,178 filtered codepoints, 2,802 distinct 16 px probe masks, no missing game glyph literals in the bundled font.
- `godot --headless --path . --export-release 'Windows Desktop' ...` recognized the preset but could not export because no Windows export templates are installed in this Linux workspace. The workflow downloads them on a Windows runner.
- `git diff --check` — see final review below.

## Not verified / not complete

- No actual in-game screenshot, visual A/B, 720p/1080p review, target-hardware performance, or Windows install/uninstall run has been observed. The headless dummy renderer crashed on movie capture; the visible X server is not accessible to shell-launched Godot.
- The Windows x64 export and Inno Setup compilation have not run here. The GitHub Actions workflow includes a Windows install, launch, and uninstall smoke step, but it has not run yet. `docs/index.html` is a Pages source and GitHub Actions deployment is configured; the initial commit has not been pushed yet, so there is no live page. No version tag exists, so the prominently linked release asset does not exist yet.
- The brief's full first-person 3D adventure, free-look camera, broad regions/content, fully data-driven structure/semantic renderer, complete Unicode atlas, complete UI/gameplay systems, deterministic visual gallery, QA suite, and release are not complete. This checkout is explicitly an early 2D prototype; this pass does not mislabel it as a finished game.
