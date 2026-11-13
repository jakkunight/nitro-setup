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

# Terminal graphics must stay upright and tile seamlessly, so they are not
# sheared even in the italic faces.
NO_SHEAR_RANGES = (
    (0x2500, 0x27BF),  # Box drawing, blocks, shapes, symbols, dingbats
    (0x2800, 0x28FF),  # Braille patterns
    (0xE0B0, 0xE0BF),  # Powerline symbols
)


def select_text(font):
    font.selection.none()
    first = True
    for start, end in TEXT_RANGES:
        font.selection.select(("ranges", None if first else "more"), start, end)
        first = False


def check_shear(font, adv):
    # FontForge's italicize() can corrupt outlines when combined with
    # changeWeight() (glyph 'p' was pushed two cells to the right and far below
    # the baseline). Shearing is done with glyph.transform() instead, but keep
    # a guard so this regression can never ship silently again.
    if not adv:
        return
    for g in font.glyphs():
        if g.unicode is None or not (0x0020 <= g.unicode <= 0x007E):
            continue
        bb = g.boundingBox()
        if bb[0] < -1 or bb[2] > adv + 1 or bb[1] < -2 * adv or bb[3] > 2 * adv:
            raise RuntimeError(
                f"glyph {g.glyphname!r} (U+{g.unicode:04X}) does not fit its "
                f"cell after italic shear: {bb}"
            )


def is_no_shear(g):
    return g.unicode is not None and any(
        start <= g.unicode <= end for start, end in NO_SHEAR_RANGES
    )


def fit_in_cell(g, adv):
    # The right-leaning shear pushes outlines past the advance width, which
    # terminals clip. Squeeze only glyphs that are too wide, then nudge the
    # result back inside the cell without changing its vertical metrics.
    bb = g.boundingBox()
    width = bb[2] - bb[0]
    if width > adv:
        g.transform(psMat.scale(adv / width, 1))
        bb = g.boundingBox()
        dx = (adv - (bb[2] - bb[0])) / 2 - bb[0]
    elif bb[0] < 0:
        dx = -bb[0]
    elif bb[2] > adv:
        dx = adv - bb[2]
    else:
        dx = 0
    if dx:
        g.transform(psMat.translate(dx, 0))


def shear_font(font, adv):
    # Italic shear. Do not use font.italicize() here: in FontForge it corrupts
    # glyph 'p' when the weight has been changed.
    t = math.tan(math.radians(abs(ITALIC_ANGLE)))

    for gname in [
        g.glyphname
        for g in font.glyphs()
        if g.unicode is not None
        and (0x0000 <= g.unicode <= 0x2FFF or 0xFB00 <= g.unicode <= 0xFB06)
        and not is_no_shear(g)
    ]:
        g = font[gname]

        # Decompose references into independent contours.
        g.unlinkRef()

        # Lean to the right ('/'), then keep the ink inside its cell.
        g.transform(psMat.skew(t), ("partialRefs",))
        if adv:
            fit_in_cell(g, adv)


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
    if italic:
        adv = src_widths.get("space") or max(src_widths.values(), default=0)
        shear_font(font, adv)
        check_shear(font, adv)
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
