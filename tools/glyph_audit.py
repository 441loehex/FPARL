#!/usr/bin/env python3
"""Rebuild the DejaVu Sans Mono glyph coverage, mask, and contact-sheet report."""
from collections import Counter, defaultdict
from pathlib import Path
import hashlib
import json
import re
import unicodedata as ud

from fontTools.ttLib import TTFont
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
FONT_PATH = ROOT / "assets/fonts/DejaVuSansMono.ttf"
OUT = ROOT / "docs/assets"
SOURCE = ROOT / "src/main.gd"
FONT_SIZE = 16
MASK_SIZE = (14, 20)
font = TTFont(FONT_PATH)
charmap = {}
for table in font["cmap"].tables:
    if table.isUnicode():
        charmap.update(table.cmap)
metrics = font["hmtx"].metrics
cmap_count = len(charmap)
rejected = Counter()
accepted = []
unique_by_mask = {}
nominal_advance = font["hmtx"].metrics[font.getBestCmap().get(0x20, "space")][0]
pil_font = ImageFont.truetype(str(FONT_PATH), FONT_SIZE)

def raster(char: str) -> bytes:
    tile = Image.new("L", MASK_SIZE, 0)
    ImageDraw.Draw(tile).text((1, 0), char, font=pil_font, fill=255, anchor="lt", stroke_width=0)
    return bytes(1 if p >= 128 else 0 for p in tile.tobytes())

def family(mask: bytes) -> str:
    w, h = MASK_SIZE
    pts = [(i % w, i // w) for i, v in enumerate(mask) if v]
    if not pts:
        return "blank"
    ink = len(pts) / len(mask)
    xs = [p[0] for p in pts]
    ys = [p[1] for p in pts]
    if ink < 0.11:
        return "sparse"
    if ink > 0.68:
        return "dense"
    if max(xs) - min(xs) <= 1 or max(ys) - min(ys) <= 1:
        return "linear"
    return "contoured"

for cp, glyph_name in sorted(charmap.items()):
    ch = chr(cp)
    category = ud.category(ch)
    if category in {"Cc", "Cf", "Cs", "Co", "Cn", "Mn", "Mc", "Me", "Zl", "Zp"} or (category == "Zs" and cp != 0x20):
        rejected["control_private_unassigned_mark_or_separator"] += 1
        continue
    if ud.east_asian_width(ch) in {"F", "W"}:
        rejected["full_or_wide_east_asian"] += 1
        continue
    if metrics.get(glyph_name, (0, 0))[0] != nominal_advance:
        rejected["advance_mismatch"] += 1
        continue
    mask = raster(ch)
    if not any(mask) and cp != 0x20:
        rejected["blank_nonspace_mask"] += 1
        continue
    accepted.append((cp, ch, glyph_name, mask))
    unique_by_mask.setdefault(mask, (cp, ch, glyph_name))

unique_masks = list(unique_by_mask)
braille_masks = {mask for cp, ch, _, mask in accepted if 0x2800 <= cp <= 0x28FF}
non_braille_masks = {mask for cp, ch, _, mask in accepted if not (0x2800 <= cp <= 0x28FF)}
family_counts = Counter(family(mask) for mask in unique_masks)

# A fixed selection spanning the measured glyph ranges; each tile shows the
# Unicode value, its actual rendered character, and its measured mask family.
unique_items = sorted(unique_by_mask.values())
step = max(1, len(unique_items) // 176)
samples = unique_items[::step][:176]
cols, tile_w, tile_h = 8, 118, 68
rows = (len(samples) + cols - 1) // cols
sheet = Image.new("RGB", (cols * tile_w, rows * tile_h), "black")
draw = ImageDraw.Draw(sheet)
label_font = ImageFont.truetype(str(FONT_PATH), 10)
glyph_font = ImageFont.truetype(str(FONT_PATH), 22)
for i, (cp, ch, _) in enumerate(samples):
    x, y = (i % cols) * tile_w, (i // cols) * tile_h
    label = f"U+{cp:04X}  {family(raster(ch))}"
    draw.text((x + 4, y + 3), label, font=label_font, fill="white")
    draw.text((x + 12, y + 23), ch, font=glyph_font, fill="white", anchor="lt")
    draw.rectangle((x, y, x + tile_w - 1, y + tile_h - 1), outline="#777777")
sheet_path = OUT / "glyph-contact-sheet.png"
sheet.save(sheet_path)

source = SOURCE.read_text()
literal_strings = re.findall(r'"((?:\\.|[^"\\])*)"|\'((?:\\.|[^\'\\])*)\'', source)
game_literals = {ch for double, single in literal_strings for ch in (double or single) if ord(ch) > 127}
missing_runtime = sorted(ch for ch in game_literals if ord(ch) not in charmap)
report = {
    "font_file": "assets/fonts/DejaVuSansMono.ttf",
    "font_sha256": hashlib.sha256(FONT_PATH.read_bytes()).hexdigest(),
    "font_size_px_for_mask_probe": FONT_SIZE,
    "mask_probe_px": list(MASK_SIZE),
    "nominal_advance_units": nominal_advance,
    "discovered_cmap_codepoints": cmap_count,
    "accepted_codepoints_after_filters": len(accepted),
    "unique_raster_masks_at_probe_size": len(unique_masks),
    "unique_non_braille_masks": len(non_braille_masks),
    "unique_braille_masks": len(braille_masks),
    "glyph_families_from_raster_features": dict(sorted(family_counts.items())),
    "rejected_codepoints_by_reason": dict(sorted(rejected.items())),
    "rendered_engine_glyphs": sorted(game_literals),
    "missing_in_game_glyphs": [f"U+{ord(ch):04X}" for ch in missing_runtime],
    "contact_sheet": "docs/assets/glyph-contact-sheet.png",
    "contact_sheet_samples": len(samples),
    "notes": "Mask counts are a font and raster-size inventory, not gameplay usage. Generic Unicode properties are filters, not proof of semantic suitability. Runtime, non-fallback rendering, kerning and visible-use coverage remain separate checks.",
}
report["runtime_glyph_coverage"] = {
    f"U+{ord(ch):04X}": {"present": ord(ch) in charmap, "glyph_index_name": charmap.get(ord(ch)), "category": ud.category(ch), "raster_family": family(raster(ch)) if ord(ch) in charmap else None}
    for ch in sorted(game_literals)
}
(OUT / "glyph-coverage.json").write_text(json.dumps(report, indent=2, ensure_ascii=False) + "\n")
if missing_runtime:
    raise SystemExit("The game uses glyphs missing from its only bundled font: " + ", ".join(f"U+{ord(ch):04X}" for ch in missing_runtime))
print(json.dumps({k: report[k] for k in ("font_sha256", "discovered_cmap_codepoints", "accepted_codepoints_after_filters", "unique_raster_masks_at_probe_size", "unique_non_braille_masks", "unique_braille_masks", "contact_sheet_samples")}, indent=2))
