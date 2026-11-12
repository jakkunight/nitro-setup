import fontforge
import math
import os
import psMat
import re
import sys

THIN_STROKE = -25
BOLD_STROKE = 15
ITALIC_ANGLE = -10

# Unicode blocks covered by BigBlue Terminal:
#   Basic Latin, Latin Extended-A/B, IPA Extensions
#   Combining Diacritical Marks (for accented chars)
#   Greek & Coptic, Cyrillic, Hebrew, Arabic
#   Block Elements, Geometric Shapes, Box Drawing
#   Supplemental Arrows, Dingbats, Misc Technical
#   Enclosed Alphanumerics, Braille Patterns
#   Mathematical Operators (partial)
TEXT_RANGES = (
    (0x0000, 0x007F),      # Basic Latin
    (0x0080, 0x00FF),      # Latin-1 Supplement
    (0x0100, 0x017F),      # Latin Extended-A
    (0x0180, 0x024F),      # Latin Extended-B
    (0x0250, 0x02AF),      # IPA Extensions
    (0x0300, 0x036F),      # Combining Diacritical Marks
    (0x0370, 0x03FF),      # Greek & Coptic
    (0x0400, 0x04FF),      # Cyrillic
    (0x0590, 0x05FF),      # Hebrew
    (0x0600, 0x06FF),      # Arabic
    (0x2010, 0x2027),      # Punctuation (includes dashes, quotes)
    (0x2030, 0x203F),      # General Punctuation extensions
    (0x2040, 0x2055),      # Punctuation extensions
    (0x2070, 0x209F),      # Superscripts & Subscripts
    (0x2150, 0x2189),      # Numbers
    (0x2200, 0x22FF),      # Mathematical Operators (partial)
    (0x2300, 0x230F),      # Mechanical Parts (arrows/symbols)
    (0x2320, 0x2329),      # Misc symbols
    (0x2500, 0x257F),      # Box Drawing + Block Elements
    (0x2580, 0x259F),      # Block Elements continued
    (0x25A0, 0x25FF),      # Geometric Shapes + Misc Symbols
    (0x2600, 0x26FF),      # Misc Symbols (includes weather, astro)
    (0x2700, 0x274F),      # Dingbats
    (0x2750, 0x27BF),      # More Dingbats + Misc Technical
    (0x2800, 0x28FF),      # Braille Patterns
    (0xFB00, 0xFB06),      # Arabic Ligatures (limited)
)


def is_text_glyph(g):
    return g.unicode is not None and any(
        start <= g.unicode <= end for start, end in TEXT_RANGES
    )


def select_text(font):
    font.selection.none()
    first = True
    for start, end in TEXT_RANGES:
        font.selection.select(("ranges", None if first else "more"), start, end)
        first = False


def shear_font(font):
    # Shear to the right so glyphs stay inside their cell (no terminal
    # clipping). Block drawing, box-drawing, geometric shapes, braille,
    # mathematical operators, and powerline symbols are left upright so they
    # still tile seamlessly; sheared glyphs are squeezed horizontally just
    # enough to fit the cell.
    # Point edits through contour/layer objects do not persist; glyph.transform
    # is the reliable way to mutate outline geometry.
    t = math.tan(math.radians(abs(ITALIC_ANGLE)))

    # Glyphs that should NOT be sheared (must remain upright for terminal)
    NO_SHEAR_RANGES = (
        (0x2500, 0x257F),  # Box Drawing + Block Elements
        (0x2580, 0x259F),  # Block Elements continued
        (0x25A0, 0x25FF),  # Geometric Shapes + Misc Symbols
        (0x2600, 0x26FF),  # Misc Symbols (weather, astro, etc.)
        (0x2700, 0x274F),  # Dingbats
        (0x2800, 0x28FF),  # Braille Patterns
        (0xE000, 0xE0AA),  # Nerd Font Powerline symbols
        (0xE0B0, 0xE0BF),  # Nerd Font symbols part 2
    )
    excl = set(g.glyphname for g in font.glyphs()
               if g.unicode is not None
               and any(start <= g.unicode <= end for start, end in NO_SHEAR_RANGES))

    # Find full-width cell advance width
    adv = None
    for g in font.glyphs():
        if g.unicode == 0x0020 or g.glyphname == "I":
            adv = max(adv or 0, g.width)
    if adv is None:
        return

    # Shear only text glyphs that aren't excluded
    for gname in [g.glyphname for g in font.glyphs()
                  if is_text_glyph(g) and g.glyphname not in excl]:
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
