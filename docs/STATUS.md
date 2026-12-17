# Development status

## Repository and baseline

- The workspace started as a fresh, uncommitted `work` branch; the first project commit is now on `main` at `e10b593`. `origin` is `https://github.com/441loehex/FPARL.git`.
- Project: Godot 4.7.2, Compatibility renderer, original prototype is a 2D seeded map with movement, inspect/map/pause, save/resume, a cave, rudimentary crawler combat, health, stairs, and a run-ended state.
- The previous rendering used `ThemeDB.fallback_font`, mixed sizes, and mostly ASCII placeholder marks. Its first-person 3D promise, free camera, full Unicode pipeline, broad content, and installer did not exist.

## Implemented so far

- Replaced fallback font drawing with a bundled DejaVu Sans Mono font at one 16 px size; included the license.
- Redesigned the title, field header, heath map, survey key, underground passage, pause overlay, and run-ended screen using a fixed white-on-black character grid.
- Added distinct deterministic glyph families for road, pine, masonry, ridge, stair, open heath, and cave structure. Retained existing input/gameplay routes. Font antialiasing is disabled for crisp monochrome raster output.
- Added a font cmap/advance/raster-mask census and a contact sheet. See `assets/glyph-coverage.json` and `assets/glyph-contact-sheet.png`.
- Added a 64-bit Windows export preset, Inno Setup install/uninstall script, direct installer download CTA in README and the Pages source, and GitHub Actions for Windows export, setup executable, SHA256, tagged release assets, and Pages deployment from `main`.
- Added a raycast first-person view over the existing seeded grid; mouse look changes yaw and pitch, WASD movement is camera-relative, the map and pause release the cursor, and F12 captures PNGs. The ray depth/horizon fallback was adjusted after a visible session showed an unwanted patterned strip.
- Captured the actual 1280 × 720 heath view and same-run survey map at seed 3805201158 in `docs/screenshots/`. Mouse motion visibly turned the view from 000° to 196°.
- Bumped the Windows app/installer version to 0.1.2 and updated the README and Pages source for the new candidate. The same Inno Setup AppId and install directory support in-place upgrades; the uninstaller retains its explicit prompt for save deletion.

## Verified here

- `HOME=/tmp/fparl-home godot --headless --path . --editor --import` — exited 0; imported the bundled font.
- `HOME=/tmp/fparl-home godot --headless --path . --quit-after 3` — exited 0.
- Gameplay smoke harness — new run and movement, enter the underwatch, strike the crawler, return to the heath, take the fatal hit, and replay after death all passed.
- `python3 tools/glyph_audit.py` — exited 0; 3,322 cmap entries, 3,178 filtered codepoints, 2,802 distinct 16 px probe masks, no missing game glyph literals in the bundled font.
- GitHub Actions run `50174484657` exported the Windows x64 game, built the Inno Setup installer, installed it, launched it headlessly, uninstalled it, verified the install directory disappeared, and uploaded the installer and SHA256 file. This run's separate Pages job failed during first-time site creation.
- Candidate run `50175685248` passed all Windows steps and published `v0.1.1-candidate`; the release includes `FPARL-Setup.exe` and `SHA256SUMS.txt`. Downloaded the release asset and verified its SHA256 against the published checksum: `6f03dc39f70879b13ff30f7f109247e2bef583e151c044a1bcc5028f26be61c6`.
- Candidate run `50182736224` passed Windows export, setup build, install, 0.1.2 file-version assertion, headless launch, uninstall, artifact upload, and release publish. The `v0.1.2-candidate` release includes the updated `FPARL-Setup.exe` and `SHA256SUMS.txt`; downloaded the asset and verified SHA256 `bf5e3f65cd2f993732701af1d29ed90b5aaf72f0eea7bc73089713c7abe16da3` against the published checksum.
- `godot --headless --path . --export-release 'Windows Desktop' ...` recognized the preset but could not export because no Windows export templates are installed in this Linux workspace. The workflow downloads them on a Windows runner.
- `git diff --check` — passed for the published code and documentation changes.

## Not verified / not complete

- Headless Godot import and launch completed under Godot 4.7.2; the camera/raycast smoke harness passed yaw, pitch, and ray hit checks. The Windows workflow verified a clean install and uninstall of 0.1.2, but did not test installation over an existing 0.1.1 copy. No 1080p review, visual A/B, target-hardware performance, Windows visual session, or full brief acceptance matrix is complete.
- The Windows installer workflow passed its checks on a GitHub-hosted Windows runner; it has not been run on a user's target machine. GitHub Actions could not enable Pages: repository settings returned HTTP 403 (`Resource not accessible by integration`). Until Pages is enabled at **Settings → Pages → Build and deployment → GitHub Actions**, `docs/index.html` is source only. The repository README page has the screenshots and working candidate installer link. This is a prerelease, not a finished game release.
- The brief's geometric 3D scene, semantic/structure-matching renderer, material registry, broad regions/content, full UI/gameplay systems, deterministic visual gallery, QA suite, and complete acceptance matrix are not complete. This is a raycast view of a small existing tile map and remains a prototype.
