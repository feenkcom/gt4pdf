"""Reference computation of the facts on whole thousandths (WRITER.md §W7.2, §W7.3, §W7.5) for a face whose unitsPerEm is not 1000.

The face is Source Sans Pro Regular with the unitsPerEm field of its head table set to 2048, in memory only: no modified font
file is written. Run from the folder spec/writer:

    python -I -B check/check_whole_thousandths.py [<fonts folder>]

It prints the Markdown of the section "Whole thousandths" of EXPECTED-FACTS.md.
"""
import os
import struct
import sys
from fractions import Fraction

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)

from ref_writer import DEFAULT_FONTS, GlyphRun, TrueTypeFile, real_str  # noqa: E402

TEXT = 'Hello, World'


def patched_face(fonts):
    data = bytearray(open(os.path.join(fonts, 'Source_Sans_Pro', 'Source Sans Pro regular.ttf'), 'rb').read())
    head = TrueTypeFile(bytes(data)).tables['head'][1]
    struct.pack_into('>H', data, head + 18, 2048)
    return TrueTypeFile(bytes(data))


def main():
    fonts = sys.argv[1] if len(sys.argv) > 1 else DEFAULT_FONTS
    face = patched_face(fonts)
    run = GlyphRun(face, TEXT, 12)
    codes = []
    for glyph, text, _, _ in run.entries:
        if (glyph, text) not in codes:
            codes.append((glyph, text))
    print('Source Sans Pro Regular with unitsPerEm 2048 (head patched in memory), `%s` at size 12. Exact thousandths'
          % TEXT)
    print('`advance * 1000 / 2048`, whole thousandths rounded half up (§W7.2). Computed by: check_whole_thousandths.py:')
    print()
    print('| character | glyph | advance (font units) | exact thousandths | whole thousandths |')
    print('|---|---|---|---|---|')
    for glyph, text, advance, _ in run.entries:
        print('| `%s` | %d | %d | %s | %d |' % (text, glyph, advance, real_str(Fraction(advance * 1000, 2048)),
                                              face.th(advance)))
    print()
    print('- run width at 12: %s (the sum of the whole thousandths × 12 / 1000)' % real_str(run.width()))
    print('- `/DW` %d; `/W [1 [%s]]` for the codes in first-use order (%s)'
          % (face.th(face.advances[0]), ' '.join(str(face.th(face.advances[g])) for g, _ in codes),
             ' '.join('`%s`' % t for _, t in codes)))
    print('- descriptor: `/FontBBox [%s]`, `/Ascent %d`, `/Descent %d`, `/CapHeight %d`'
          % (' '.join(str(face.th(v)) for v in face.bbox), face.th(face.ascender), face.th(face.descender),
             face.th(face.capHeight)))

    def truncated(value):
        return (value * 1000) // 2048

    widths = [truncated(advance) for _, _, advance, _ in run.entries]
    print('- with `GtPdfwTruncatedWidths` (`(value * 1000 / unitsPerEm) floor`, §W7.2): widths %s; run width at 12: %s;'
          % (' '.join(str(w) for w in widths), real_str(Fraction(sum(widths) * 12, 1000))))
    print('  `/DW` %d; `/W [1 [%s]]`; `/FontBBox [%s]`, `/Ascent %d`, `/Descent %d`, `/CapHeight %d`'
          % (truncated(face.advances[0]), ' '.join(str(truncated(face.advances[g])) for g, _ in codes),
             ' '.join(str(truncated(v)) for v in face.bbox), truncated(face.ascender), truncated(face.descender),
             truncated(face.capHeight)))


if __name__ == '__main__':
    main()
