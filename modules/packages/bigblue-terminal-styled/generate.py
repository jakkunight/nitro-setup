import fontforge
import math
import os
import psMat
import re
import sys

THIN_STROKE = -25
BOLD_STROKE = 15
ITALIC_ANGLE = -10
TEXT_RANGES = ((0x0000, 0x2FFF), (0xFB00, 0xFB06))


def select_text(font):
    font.selection.none()
    first = True
    for start, end in TEXT_RANGES:
        font.selection.select(("ranges", None if first else "more"), start, end)
        first = False


def shear_font(font):
    # Shear to the right so glyphs stay inside their cell (no terminal
    # clipping). Box-drawing and block/shade glyphs (U+2500..U+259F, also
    # powerline) are left upright so they still tile seamlessly; sheared
    # glyphs are squeezed horizontally just enough to fit the cell.
    # Point edits through contour/layer objects do not persist; glyph.transform
    # is the reliable way to mutate outline geometry.
    t = math.tan(math.radians(abs(ITALIC_ANGLE)))
    ups = [g.glyphname for g in font.glyphs()
           if g.unicode is not None
           and (0x2500 <= g.unicode <= 0x259F or 0xE0B0 <= g.unicode <= 0xE0BF)]
    excl = set(ups)
    adv = None
    for g in font.glyphs():
        if g.unicode == 0x0020 or g.glyphname == "I":
            adv = max(adv or 0, g.width)
    if adv is None:
        return
    for gname in [g.glyphname for g in font.glyphs()
                  if g.unicode is not None
                  and (0x0000 <= g.unicode <= 0x2FFF or 0xFB00 <= g.unicode <= 0xFB06)
                  and g.glyphname not in excl]:
        g = font[gname]
        g.transform(psMat.skew(t))
        # Per-glyph fit: squeeze the widest sheared glyph just enough to stay
        # in its cell instead of compressing everything for one outlier.
        bb = g.boundingBox()
        if bb[2] > adv:
            scale = adv / bb[2]
            if scale < 1.0:
                g.transform(psMat.scale(scale, 1))


def set_names(font, family, psbase, style, bold, italic):
    font.familyname = family
    font.fullname = family if style == "Regular" else f"{family} {style}"
    font.fontname = f"{psbase}-{style.replace(' ', '')}"
    font.appendSFNTName("English (US)", "SubFamily", style)
    font.appendSFNTName("English (US)", "Preferred Family", family)
    font.appendSFNTName("English (US)", "Preferred Styles", style)
    font.os2_weight = 700 if bold else 400
    font.macstyle = (1 if bold else 0) | (2 if italic else 0)
    font.os2_stylemap = (32 if bold else 0) | (1 if italic else 0)
    font.italicangle = ITALIC_ANGLE if italic else 0


def make_style(src, family, psbase, style, bold, italic, outdir):
    font = fontforge.open(src)
    src_widths = {g.glyphname: g.width for g in font.glyphs()}
    font.layers[1].is_quadratic = False
    select_text(font)
    if bold:
        font.changeWeight(BOLD_STROKE - THIN_STROKE, "LCG", 0, 0, "auto")
    else:
        font.changeWeight(THIN_STROKE, "LCG", 0, 0, "auto")
    if italic:
        shear_font(font)
    for gname in [g.glyphname for g in font.glyphs()]:
        width = src_widths.get(gname)
        if width is not None:
            font[gname].width = width
    font.layers[1].is_quadratic = True
    set_names(font, family, psbase, style, bold, italic)
    out = os.path.join(outdir, f"{psbase}-{style.replace(' ', '')}.ttf")
    font.generate(out)
    font.close()
    print(out)


def process(src, outdir):
    font = fontforge.open(src)
    family = font.familyname
    psbase = re.sub(r"-Regular$", "", font.fontname)
    font.close()

    for style, bold, italic in (
        ("Regular", False, False),
        ("Bold", True, False),
        ("Italic", False, True),
        ("Bold Italic", True, True),
    ):
        make_style(src, family, psbase, style, bold, italic, outdir)


def main():
    inputs = os.environ["BIGBLUE_INPUTS"].split()
    outdir = os.environ["BIGBLUE_OUT"]
    os.makedirs(outdir, exist_ok=True)
    for src in inputs:
        process(src, outdir)
    print(f"generated {len(inputs) * 4} font files", file=sys.stderr)


if __name__ == "__main__":
    main()
