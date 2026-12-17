# FPARL visual notes

## Scope and intent

This build is a first-person Unicode raycaster over the existing seeded tile world. It adds mouse-driven look while retaining grid movement, the heath, the small underwatch, the survey map, combat, and local saves. The brief calls for a substantially larger 3D adventure and a structure and semantic matching renderer; neither is implemented by this prototype. The captures below document the actual current build, including the intentional switch to the map view.

## Rendering rules in this build

- One bundled DejaVu Sans Mono font (`assets/fonts/DejaVuSansMono.ttf`), one fixed 16 px size, one 1280 × 720 viewport, white foreground, black clear color, and font antialiasing disabled.
- Title, raycast scene, cave, map, pause, and run-ended screens are drawn as text and actual font glyphs on the same mono baseline. There are no colored sprites, sound, font fallback requests, or per-object font sizes.
- Terrain motifs encode material and purpose: heath uses sparse dots and strokes; the road uses continuous horizontal rules; pine crowns use branching silhouettes; the ruin uses broken masonry; ridge cells use angular peaks; the stair uses a distinct square mark. Seed and world coordinates anchor the small variations.
- The title uses a spare ruin-and-ridge vignette, generous black space, and field-note headings. The first-person view raycasts the existing map and renders pines, ruins, ridges, heath, road ruts, and an underwatch with deterministic Unicode textures. The map remains a top-down survey with a symbol key. The cave uses fractured stone boundaries and columns.
- Mouse movement rotates the view; W/S move along the nearest cardinal direction and A/D strafe. Esc pauses and releases the cursor, M opens the survey, and F12 saves a PNG. Interface text is English and uses the same fixed-size font.

## Font and measured glyph evidence

The font is distributed under the Bitstream Vera license; the full notice is at `assets/fonts/DEJAVU-LICENSE.txt`. Its SHA256 is recorded in [`assets/glyph-coverage.json`](assets/glyph-coverage.json). Rebuild the glyph census and contact sheet with `python3 tools/glyph_audit.py`.

At a 16 px render into a 14 × 20 binary probe cell, the audit found 3,322 cmap codepoints, 3,178 passing the documented generic filters, 2,802 distinct raster masks, and 2,802 distinct non-Braille masks. The selected font has no Braille block glyphs; the game avoids Braille and the audit checks every non-ASCII character literal in `src/main.gd` against that one font. Generic Unicode properties and a pixel census do not prove semantic readability or correct target-platform shaping. The audit is an offline inventory, not evidence that all 2,802 forms are used in play.

The contact sheet is generated from measured glyph masks. Codepoints that the font cannot represent, full-width forms, control/format/private-use codepoints, combining-only marks, and empty masks are excluded; their counts and filter labels are in the JSON report. Do not treat missing-glyph boxes from other system fonts as part of the accepted set.

## Captures and visual review

These are real 1280 × 720 game captures from the running Godot 4.7.2 Compatibility build, seed 3805201158. The first-person frame was captured facing 000° in the heath with health 5/5; the map is the same run in survey mode. The game was launched in the visible Linux desktop. Mouse movement was observed changing the HUD heading from 000° to 196° while the scene turned.

![First-person heath capture](screenshots/heath.png)

![Survey map capture](screenshots/FPARL-3805201158-survey.png)

The earlier horizon fallback drew a dense patterned strip when a ray reached its depth limit. That fallback now leaves non-solid far cells blank and the world depth is extended so distant blocking terrain can form the horizon. This is a practical visual correction, not the brief's proposed material-aware pen-and-ink renderer. No 1080p, performance, Windows desktop visual check, full state gallery, or visual acceptance matrix is claimed.

## Research references supplied with the brief

These are relevant starting points provided by the project brief; their current page revisions and reuse terms have not been independently re-checked for this pass. Principles applied here are original composition, character silhouettes, monochrome negative space, purposeful line rhythm, and actual font coverage checks. No art, maps, code, or character designs were copied from these works.

- Xu, Zhang, Wong, *Structure-based ASCII Art* (SIGGRAPH 2010): <https://ttwong12.github.io/papers/asciiart/asciiart.html>
- Winkenbach and Salesin, *Computer-Generated Pen-and-Ink Illustration* (1994): <https://www.cs.ucdavis.edu/~ma/SIGGRAPH02/course23/notes/papers/Winkenbach.pdf>
- Salisbury et al., *Orientable Textures for Image-Based Pen-and-Ink Illustration* (1997): <https://cs.brown.edu/people/jhughes/papers/Salisbury-OTF-1997/main.htm>
- Praun et al., *Real-Time Hatching* (2001): <https://gfx.cs.princeton.edu/pubs/Praun_2001_RH/index.php>
- Unicode Standard, chapter 22: <https://unicode.org/versions/Unicode16.0.0/core-spec/chapter-22/>; East Asian Width: <https://unicode.org/reports/tr11/>
- DejaVu Fonts source and license information: <https://dejavu-fonts.github.io/>
