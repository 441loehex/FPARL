# FPARL visual notes

## Scope and intent

The working checkout is an early 2D character-map game. This pass gives that existing game a coherent monochrome field-journal look while preserving its map movement, seed, cave transition, combat, and save behavior. It does not claim to implement the brief's first-person 3D renderer, camera, world systems, or full production game.

## Rendering rules in this build

- One bundled DejaVu Sans Mono font (`assets/fonts/DejaVuSansMono.ttf`), one fixed 16 px size, one 1280 × 720 viewport, white foreground, black clear color, and font antialiasing disabled.
- Title, heath, cave, map, pause, and run-ended screens are drawn as text and actual font glyphs on the same mono baseline. There are no colored sprites, sound, font fallback requests, or per-object font sizes.
- Terrain motifs encode material and purpose: heath uses sparse dots and strokes; the road uses continuous horizontal rules; pine crowns use branching silhouettes; the ruin uses broken masonry; ridge cells use angular peaks; the stair uses a distinct square mark. Seed and world coordinates anchor the small variations.
- The title uses a spare ruin-and-ridge vignette, generous black space, and field-note headings. The map uses a symbol key. The cave uses denser fractured stone edges, roof strata, columns, and separated crawler/stair glyphs.
- Interface text is English and uses the same fixed-size font. The world remains the original top-down character map.

## Font and measured glyph evidence

The font is distributed under the Bitstream Vera license; the full notice is at `assets/fonts/DEJAVU-LICENSE.txt`. Its SHA256 is recorded in [`assets/glyph-coverage.json`](assets/glyph-coverage.json). Rebuild the glyph census and contact sheet with `python3 tools/glyph_audit.py`.

At a 16 px render into a 14 × 20 binary probe cell, the audit found 3,322 cmap codepoints, 3,178 passing the documented generic filters, 2,802 distinct raster masks, and 2,802 distinct non-Braille masks. The selected font has no Braille block glyphs; the game avoids Braille and the audit checks every non-ASCII character literal in `src/main.gd` against that one font. Generic Unicode properties and a pixel census do not prove semantic readability or correct target-platform shaping. The audit is an offline inventory, not evidence that all 2,802 forms are used in play.

The contact sheet is generated from measured glyph masks. Codepoints that the font cannot represent, full-width forms, control/format/private-use codepoints, combining-only marks, and empty masks are excluded; their counts and filter labels are in the JSON report. Do not treat missing-glyph boxes from other system fonts as part of the accepted set.

## Visual review notes

The title, map, world, cave, and run-ended states have not yet received a pixel screenshot comparison at 720p and 1080p. A headless game boot is verified, but this machine's headless dummy renderer crashes when asked to capture a movie, and its shell process cannot connect to the visible X server. No visual acceptance or benchmark is claimed. The glyph sheet is font-audit evidence, not a game screenshot.

## Research references supplied with the brief

These are relevant starting points provided by the project brief; their current page revisions and reuse terms have not been independently re-checked for this pass. Principles applied here are original composition, character silhouettes, monochrome negative space, purposeful line rhythm, and actual font coverage checks. No art, maps, code, or character designs were copied from these works.

- Xu, Zhang, Wong, *Structure-based ASCII Art* (SIGGRAPH 2010): <https://ttwong12.github.io/papers/asciiart/asciiart.html>
- Winkenbach and Salesin, *Computer-Generated Pen-and-Ink Illustration* (1994): <https://www.cs.ucdavis.edu/~ma/SIGGRAPH02/course23/notes/papers/Winkenbach.pdf>
- Salisbury et al., *Orientable Textures for Image-Based Pen-and-Ink Illustration* (1997): <https://cs.brown.edu/people/jhughes/papers/Salisbury-OTF-1997/main.htm>
- Praun et al., *Real-Time Hatching* (2001): <https://gfx.cs.princeton.edu/pubs/Praun_2001_RH/index.php>
- Unicode Standard, chapter 22: <https://unicode.org/versions/Unicode16.0.0/core-spec/chapter-22/>; East Asian Width: <https://unicode.org/reports/tr11/>
- DejaVu Fonts source and license information: <https://dejavu-fonts.github.io/>
