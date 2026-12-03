"""Generates the GtPdfi corpus (spec/corpus/*.pdf).

Usage: python make_corpus.py [name ...]      (no names: every document)
       python make_corpus.py --check         (regenerates in memory and compares with the PDFs on disk)

Every PDF is written byte by byte from Python (no PDF library), with fixed dates, fixed /ID values and no randomness, so running
this script again regenerates every file byte-identically. Flate data comes from corpuslib.deflate, not from zlib.compress.
Texts are neutral English sentences written for this corpus. Fonts: the standard 14 by name, and subsets of Source Sans Pro and
Source Code Pro (SIL Open Font License 1.1, fonts/OFL-*.txt), made in memory by subset_fonts.py from the unmodified fonts in
fonts/. Images are generated (gradients, shapes).
See COVERAGE.md for what each document exercises.
"""
import math
import os
import sys

sys.dont_write_bytecode = True

from corpuslib import (N, Raw, Ref, Stream, PdfFile, ascii85, ascii_hex, ccitt_g3_1d, ccitt_g4, deflate, document_id, flate,
                       icc_rgb_profile, info, jpeg, literal, lzw, object_stream, png_predict, run_length, ser, std14_widths,
                       text_width, tiff_predict, to_unicode_cmap, xmp, TrueTypeFont)
from subset_fonts import subset_font

HERE = os.path.dirname(os.path.abspath(__file__))

CREATED = "D:20260105093000Z"


class Objects:
    def __init__(self, first=1):
        self.table, self.next = {}, first

    def add(self, value=None):
        num = self.next
        self.next += 1
        self.table[num] = value
        return Ref(num)

    def set(self, ref, value):
        self.table[ref.num] = value


def s(text):
    """A PDF literal string for a content stream (WinAnsi bytes as latin-1 characters)."""
    return literal(text).decode("latin1")


def content(*lines):
    return "\n".join(lines).encode("latin1") + b"\n"


def std_font(name, widths=True, encoding=True):
    font = {"Type": N("Font"), "Subtype": N("Type1"), "BaseFont": N(name)}
    if encoding:
        font["Encoding"] = N("WinAnsiEncoding")
    if widths:
        font.update({"FirstChar": 32, "LastChar": 255, "Widths": std14_widths(name)})
    return font


def classic(objs, root, version="1.4", info_ref=None, ident=None, eol=b"\n", row_eol=b"\r\n"):
    f = PdfFile(version, eol)
    f.objects(objs.table)
    trailer = {"Size": max(objs.table) + 1, "Root": root}
    if info_ref:
        trailer["Info"] = info_ref
    if ident:
        trailer["ID"] = [ident, ident]
    f.xref_table(list(objs.table), trailer, row_eol=row_eol)
    return f


def wrap(font, text, size, width):
    lines, current = [], ""
    for word in text.split():
        candidate = (current + " " + word).strip()
        if current and text_width(font, candidate, size) > width:
            lines.append(current)
            current = word
        else:
            current = candidate
    if current:
        lines.append(current)
    return lines


PARAGRAPHS = [
    "The morning train left the station a few minutes late, and most of the passengers spent the first part of the journey "
    "looking out at the fields, which were still covered with a thin layer of frost. Nobody seemed to mind the delay very much.",
    "Near the river the path becomes narrow, so walkers usually stop at the old stone bridge to let others pass. From there "
    "one can see the mill, the orchard behind it and, on a clear day, the hills that mark the end of the valley.",
    "A good soup needs little more than patience: onions cooked slowly until they are soft, a handful of vegetables cut into "
    "small pieces, water or stock, and an hour on a low flame. Salt and pepper are added at the very end.",
]


# ------------------------------------------------------------------------------------------------------------- c01 graphics

def c01_graphics():
    o = Objects()
    catalog, pages, page = o.add(), o.add(), o.add()
    icc = o.add(flate({"N": 3, "Alternate": N("DeviceRGB")}, icc_rgb_profile("GtPdfi corpus RGB")))
    contents = o.add()
    resources = {
        "ExtGState": {"GS1": {"Type": N("ExtGState"), "LW": 3, "LC": 1, "LJ": 2, "ML": 5, "RI": N("Saturation"), "FL": 2},
                      "GS2": {"Type": N("ExtGState"), "CA": 0.6, "ca": 0.5, "BM": N("Multiply"), "SMask": N("None"),
                              "SA": True, "OP": False, "OPM": 1}},
        "ColorSpace": {"CS0": [N("ICCBased"), icc],
                       "CS1": [N("Separation"), N("SpotGreen"), N("DeviceCMYK"),
                               {"FunctionType": 2, "Domain": [0, 1], "C0": [0, 0, 0, 0], "C1": [0.8, 0, 0.9, 0.1], "N": 1}],
                       "CS2": [N("Lab"), {"WhitePoint": [0.9505, 1, 1.089], "Range": [-100, 100, -100, 100]}],
                       "CS3": [N("CalGray"), {"WhitePoint": [0.9505, 1, 1.089], "Gamma": 2.2}]},
        "Shading": {"Sh1": {"ShadingType": 2, "ColorSpace": N("DeviceRGB"), "Coords": [80, 0, 140, 0],
                            "Function": {"FunctionType": 2, "Domain": [0, 1], "C0": [1, 0.9, 0.2], "C1": [0.1, 0.3, 0.9], "N": 1},
                            "Extend": [True, True]},
                    "Sh2": {"ShadingType": 3, "ColorSpace": N("DeviceRGB"), "Coords": [190, 290, 0, 190, 290, 35],
                            "Function": {"FunctionType": 2, "Domain": [0, 1], "C0": [1, 1, 1], "C1": [0.8, 0.2, 0.2], "N": 1},
                            "Extend": [False, True]}},
        "Properties": {"MC0": {"Purpose": "a property list for DP"}},
    }
    o.set(contents, flate({}, content(
        "q",
        "2 w 0 J 0 j 10 M [] 0 d",
        "0 0 1 RG 20 20 m 120 20 l 120 70 l h S",
        "1 0 0 rg 140 20 m 240 20 l 190 70 l f",
        "0 0.5 0 rg 0 0 0 RG 260 20 80 50 re B",
        "1 J 1 j 3 w 20 100 m 50 160 90 160 120 100 c S",
        "140 100 m 170 160 190 160 v 230 160 240 100 y s",
        "0.5 g 0 G 260 100 m 340 100 l 300 170 l b",
        "q 0.2 0.4 0.6 0.1 k 0 0 0 1 K [4 2] 1 d 2 J 20 190 100 50 re 40 200 60 30 re f* Q",
        "q 0.9 0.1 0.1 rg 140 190 100 50 re 160 200 60 30 re B* Q",
        "q 0 0 1 rg 260 190 m 340 190 l 340 240 l 260 240 l b* Q",
        "q 0.1 0.6 0.3 rg 20 260 40 40 re F Q",
        "q 80 260 60 60 re W n /Sh1 sh Q",
        "q 160 260 m 220 260 l 190 320 l h W* n /Sh2 sh Q",
        "q /CS0 cs 0.2 0.7 0.4 sc /CS0 CS 0.8 0.1 0.1 SC 4 w 240 262 36 36 re B Q",
        "q /CS1 cs 0.6 scn /CS2 CS 50 20 -30 SCN 300 262 36 36 re B Q",
        "q /CS3 cs 0.3 sc 20 330 40 40 re f Q",
        "q /GS1 gs 0 0 1 RG 80 330 80 40 re S Q",
        "q /GS2 gs 1 0 0 rg 0 1 0 RG 170 330 60 40 re B Q",
        "q /RelativeColorimetric ri 50 i 6 M 2 j 240 330 m 280 370 l 320 330 l S Q",
        "q 0.866 0.5 -0.5 0.866 350 330 cm 0 0 30 20 re f Q",
        "/Figure MP",
        "/Figure /MC0 DP",
        "/Artifact BMC 0.3 g 10 385 380 5 re f EMC",
        "/Span << /MCID 0 >> BDC 0.6 g 10 393 380 3 re f EMC",
        "BX /Unused 1 gtpdfiunknown EX",
        "Q")))
    o.set(page, {"Type": N("Page"), "Parent": pages, "MediaBox": [0, 0, 400, 400], "Resources": resources, "Contents": contents})
    o.set(pages, {"Type": N("Pages"), "Kids": [page], "Count": 1})
    o.set(catalog, {"Type": N("Catalog"), "Pages": pages})
    return classic(o, catalog, "1.4").out


# ------------------------------------------------------------------------------------------------------------- c02 text

def c02_text():
    o = Objects()
    catalog, pages, page = o.add(), o.add(), o.add()
    square = o.add(Stream({}, b"600 0 0 0 500 500 d1\n0 0 500 500 re f\n"))
    triangle = o.add(Stream({}, b"600 0 d0\n0.2 0.5 0.8 rg 0 0 m 500 0 l 250 500 l f\n"))
    type3 = o.add({"Type": N("Font"), "Subtype": N("Type3"), "FontBBox": [0, 0, 500, 500],
                   "FontMatrix": [0.001, 0, 0, 0.001, 0, 0], "CharProcs": {"square": square, "triangle": triangle},
                   "Encoding": {"Type": N("Encoding"), "Differences": [65, N("square"), N("triangle")]},
                   "FirstChar": 65, "LastChar": 66, "Widths": [600, 600], "Resources": {}})
    fonts = {"F1": o.add(std_font("Helvetica")), "F2": o.add(std_font("Times-Roman", widths=False)),
             "F3": o.add(std_font("Courier-Bold", widths=False)), "F4": o.add(std_font("Helvetica-Bold")),
             "F5": o.add(std_font("Symbol", widths=False, encoding=False)), "F6": type3}
    contents = o.add(Stream({}, content(
        "BT",
        "/F1 12 Tf 14 TL",
        "1 0 0 1 30 460 Tm",
        "(Plain text shown with Tj, then a new line.) Tj",
        "T* (This line was started with T*.) Tj",
        "(A line shown with the single quote operator.) '",
        "3 Tw 1 Tc (Word spacing 3 and character spacing 1.) '",
        "0 Tw 0 Tc",
        "0 -20 Td (Td moves the start of the line.) Tj",
        "0 -14 TD (TD moves it and sets the leading.) Tj",
        "T* [(Kerned) -250 (TJ) 120 (array) -500 (with) 80 ( offsets.)] TJ",
        "ET",
        "BT /F2 12 Tf 30 340 Td 150 Tz (Horizontal scaling of 150 percent.) Tj 100 Tz ET",
        "BT /F2 12 Tf 30 320 Td (Text rise: ) Tj 5 Ts (up) Tj -3 Ts (down) Tj 0 Ts ET",
        "BT /F3 11 Tf 2 Tc 30 300 Td (Courier with Tc 2.) Tj 0 Tc ET",
        "BT 0.8 0.8 0.8 rg 0 0 1 RG 0.6 w 1 Tr /F4 28 Tf 30 255 Td (Outline) Tj 0 Tr 0 g ET",
        "BT 3 Tr /F1 12 Tf 30 235 Td (Invisible text in render mode 3.) Tj 0 Tr ET",
        "q BT 7 Tr /F4 40 Tf 30 180 Td (CLIP) Tj ET 0 0.4 0.8 rg 30 170 160 50 re f Q",
        "BT /F5 14 Tf 30 150 Td (abgd) Tj ET",
        "BT /F6 20 Tf 30 120 Td (ABBA) Tj ET",
        "BT /F1 10 Tf 0.866 0.5 -0.5 0.866 250 100 Tm (Rotated text.) Tj ET",
        "/Span << /ActualText (marked) >> BDC BT /F1 10 Tf 30 90 Td (Marked content with an ActualText.) Tj ET EMC")))
    o.set(page, {"Type": N("Page"), "Parent": pages, "MediaBox": [0, 0, 400, 500], "Resources": {"Font": fonts},
                 "Contents": contents})
    o.set(pages, {"Type": N("Pages"), "Kids": [page], "Count": 1})
    o.set(catalog, {"Type": N("Catalog"), "Pages": pages})
    return classic(o, catalog, "1.4").out


def c13_double_quote():
    """The `"` operator. The extractor cannot report it (installing op_dquote makes mutool 1.25 throw), so operatorNames never
    contains `"` and the cross-check expects nothing for it (INSTRUCTIONS.md 4.3, 7.6)."""
    o = Objects()
    catalog, pages, page = o.add(), o.add(), o.add()
    contents = o.add(Stream({}, content("BT /F1 12 Tf 14 TL 30 160 Td (A first line.) Tj",
                                        "3 1 (Word and character spacing set by the double quote.) \"",
                                        "0 0 (Both set back to zero by the next one.) \"", "ET")))
    o.set(page, {"Type": N("Page"), "Parent": pages, "MediaBox": [0, 0, 400, 200],
                 "Resources": {"Font": {"F1": o.add(std_font("Helvetica"))}}, "Contents": contents})
    o.set(pages, {"Type": N("Pages"), "Kids": [page], "Count": 1})
    o.set(catalog, {"Type": N("Catalog"), "Pages": pages})
    return classic(o, catalog, "1.4").out


def c14_extgstate():
    """ExtGStates and the operators mutool reports for them: /D (a two-item array) makes it report a `d`; /LW, /LC, /LJ,
    /ML, /RI, /FL (c01) and /Font report nothing (INSTRUCTIONS.md 7.6)."""
    o = Objects()
    catalog, pages, page = o.add(), o.add(), o.add()
    helvetica, bold = o.add(std_font("Helvetica")), o.add(std_font("Helvetica-Bold"))
    contents = o.add(Stream({}, content("q /Dash gs 0 0 1 RG 20 20 160 30 re S Q",
                                        "q /Font gs BT /F1 12 Tf 20 80 Td (A font set by an ExtGState, then by Tf.) Tj ET Q",
                                        "q /Both gs 0.6 0 0 RG 20 120 m 180 120 l S Q")))
    o.set(page, {"Type": N("Page"), "Parent": pages, "MediaBox": [0, 0, 300, 150], "Contents": contents,
                 "Resources": {"Font": {"F1": helvetica},
                               "ExtGState": {"Dash": {"Type": N("ExtGState"), "LW": 3, "D": [[6, 3], 0]},
                                             "Font": {"Type": N("ExtGState"), "Font": [bold, 14]},
                                             "Both": {"Type": N("ExtGState"), "LW": 2, "D": [[2, 2], 1], "Font": [bold, 10]}}}})
    o.set(pages, {"Type": N("Pages"), "Kids": [page], "Count": 1})
    o.set(catalog, {"Type": N("Catalog"), "Pages": pages})
    return classic(o, catalog, "1.4").out


# ------------------------------------------------------------------------------------------------------------- c03 pages

def c03_pages():
    o = Objects()
    catalog, root_pages, pages_a, pages_b = o.add(), o.add(), o.add(), o.add()
    p1, p2, p3, p4, p5, p6 = (o.add() for _ in range(6))
    helvetica, times = o.add(std_font("Helvetica")), o.add(std_font("Times-Roman"))
    o.set(p1, {"Type": N("Page"), "Parent": pages_a, "Contents": o.add(flate({}, content(
        "BT /F1 18 Tf 30 350 Td (Page one) Tj ET",
        "BT /F1 10 Tf 30 320 Td (A link to page four, a web link and a named destination.) Tj ET",
        "q 0 0 1 RG 30 300 m 270 300 l S Q"))),
        "Annots": [o.add({"Type": N("Annot"), "Subtype": N("Link"), "Rect": [30, 280, 120, 295], "Border": [0, 0, 0],
                          "Dest": [p4, N("Fit")]}),
                   o.add({"Type": N("Annot"), "Subtype": N("Link"), "Rect": [130, 280, 220, 295], "Border": [0, 0, 1],
                          "A": {"S": N("URI"), "URI": "https://example.com/gtpdfi"}}),
                   o.add({"Type": N("Annot"), "Subtype": N("Link"), "Rect": [30, 260, 120, 275], "Border": [0, 0, 0],
                          "Dest": "cropped"})]})
    first, second, third = (o.add(Stream({}, part)) for part in (
        b"q 0.9 0.5 0.1 rg 30 30 240",
        b"50 re f Q BT /F1 12 Tf 30 300 Td (The contents of this page are three streams.) Tj ET",
        b"BT /F1 12 Tf 30 280 Td (The rectangle operands span two of them.) Tj ET\n"))
    o.set(p2, {"Type": N("Page"), "Parent": pages_a, "Contents": [first, second, third]})
    o.set(p3, {"Type": N("Page"), "Parent": root_pages, "MediaBox": [0, 0, 400, 300], "Rotate": 90,
               "Contents": o.add(Stream({"Filter": [N("FlateDecode")]}, deflate(content(
                   "BT /F1 14 Tf 30 250 Td (A landscape page, rotated by 90 degrees.) Tj ET",
                   "q 0.2 0.6 0.2 rg 30 30 340 40 re f Q"))))})
    o.set(p4, {"Type": N("Page"), "Parent": pages_b, "Contents": o.add(flate({}, content(
        "q 0.85 g 0 0 300 400 re f Q",
        "BT /F2 14 Tf 30 340 Td (Pages four to six inherit a CropBox.) Tj ET",
        "BT /F2 11 Tf 30 320 Td (The grey rectangle covers the whole MediaBox.) Tj ET")))})
    o.set(p5, {"Type": N("Page"), "Parent": pages_b})
    o.set(p6, {"Type": N("Page"), "Parent": pages_b, "CropBox": [0, 0, 150, 200], "Contents": o.add(Stream({}, b""))})
    o.set(pages_a, {"Type": N("Pages"), "Parent": root_pages, "Kids": [p1, p2], "Count": 2})
    o.set(pages_b, {"Type": N("Pages"), "Parent": root_pages, "Kids": [p4, p5, p6], "Count": 3, "CropBox": [20, 20, 280, 380],
                    "Resources": {"Font": {"F2": times}}})
    o.set(root_pages, {"Type": N("Pages"), "Kids": [pages_a, p3, pages_b], "Count": 6, "MediaBox": [0, 0, 300, 400],
                       "Resources": {"Font": {"F1": helvetica}, "ProcSet": [N("PDF"), N("Text")]}})
    outlines = o.add()
    item1, item2, item3 = o.add(), o.add(), o.add()
    o.set(item1, {"Title": "Introduction", "Parent": outlines, "Next": item2, "Dest": [p1, N("Fit")]})
    o.set(item2, {"Title": "Rotated page", "Parent": outlines, "Prev": item1, "Next": item3,
                  "Dest": [p3, N("XYZ"), 0, 300, 0]})
    o.set(item3, {"Title": "Cropped pages", "Parent": outlines, "Prev": item2, "A": {"S": N("GoTo"), "D": "cropped"}})
    o.set(outlines, {"Type": N("Outlines"), "First": item1, "Last": item3, "Count": 3})
    icc = o.add(flate({"N": 3}, icc_rgb_profile("GtPdfi corpus output intent")))
    metadata = o.add(Stream({"Type": N("Metadata"), "Subtype": N("XML")},
                            xmp("Page tree and document structure", "2026-01-05T09:30:00Z", "2026-01-05T09:30:00Z")))
    info_ref = o.add(info("Page tree and document structure", CREATED, CREATED, Subject="GtPdfi corpus document",
                          Keywords="page tree, CropBox, outlines, links"))
    o.set(catalog, {"Type": N("Catalog"), "Pages": root_pages, "Outlines": outlines, "PageMode": N("UseOutlines"),
                    "PageLabels": {"Nums": [0, {"S": N("r")}, 3, {"S": N("D"), "P": "A-", "St": 1}]},
                    "Names": {"Dests": {"Names": ["cropped", [p4, N("FitH"), 380]]}},
                    "ViewerPreferences": {"DisplayDocTitle": True}, "Lang": "en", "Metadata": metadata,
                    "OutputIntents": [{"Type": N("OutputIntent"), "S": N("GTS_PDFA1"), "OutputConditionIdentifier": "Custom",
                                       "Info": "generated RGB profile", "DestOutputProfile": icc}]})
    return classic(o, catalog, "1.6", info_ref, document_id("c03-pages")).out


# ------------------------------------------------------------------------------------------------------------- c04 fonts

MIXED_EXTRA = "éèàçüöäß°±×–—‘’“”•…€"


def mixed_width_cmap():
    """The embedded CMap of the Type0 font: codespaces <20>-<7F> (1 byte) and <0000>-<1FFF> (2 bytes).
    1-byte codes 0x20-0x7E -> CID = code; 2-byte codes 0x0041-0x005A -> CID 65-90 (the same capitals);
    2-byte codes 0x0100 + i -> CID 256 + i for the characters of MIXED_EXTRA."""
    lines = ["/CIDInit /ProcSet findresource begin", "12 dict begin", "begincmap",
             "/CIDSystemInfo << /Registry (GtPdfi) /Ordering (Corpus) /Supplement 0 >> def",
             "/CMapName /GtPdfi-Corpus-Mixed def", "/CMapType 1 def",
             "1 begincodespacerange", "<20> <7F>", "endcodespacerange",
             "1 begincodespacerange", "<0000> <1FFF>", "endcodespacerange",
             "2 begincidrange", "<20> <7E> 32", "<0041> <005A> 65", "endcidrange",
             "%d begincidchar" % len(MIXED_EXTRA)]
    for i in range(len(MIXED_EXTRA)):
        lines.append("<%04X> %d" % (0x0100 + i, 256 + i))
    lines += ["endcidchar", "endcmap", "CMapName currentdict /CMap defineresource pop", "end", "end"]
    return ("\n".join(lines) + "\n").encode("ascii")


def mixed_codes(text):
    """Encodes text for the Type0 font: ASCII as 1-byte codes, capitals after '|' as 2-byte codes, MIXED_EXTRA as 0x01xx."""
    out, two_byte = bytearray(), False
    for char in text:
        if char == "|":
            two_byte = not two_byte
        elif char in MIXED_EXTRA:
            out += (0x0100 + MIXED_EXTRA.index(char)).to_bytes(2, "big")
        elif two_byte and "A" <= char <= "Z":
            out += ord(char).to_bytes(2, "big")
        else:
            out.append(ord(char))
    return "<" + out.hex().upper() + ">"


def c04_fonts():
    sans = TrueTypeFont(subset_font("Source Sans Pro regular.ttf"))
    mono = TrueTypeFont(subset_font("Source Code Pro regular.ttf"))
    o = Objects()
    catalog, pages, page = o.add(), o.add(), o.add()
    sans_name = "GTPDFA+" + sans.postscript_name
    widths = []
    unicode_map = {}
    for code in range(32, 256):
        try:
            char = bytes([code]).decode("cp1252")
        except UnicodeDecodeError:
            char = None
        if char is not None and ord(char) in sans.cmap:
            widths.append(sans.width(char))
            unicode_map[bytes([code])] = char
        else:
            widths.append(0)
    sans_file = o.add(sans.font_file())
    truetype = o.add({"Type": N("Font"), "Subtype": N("TrueType"), "BaseFont": N(sans_name), "FirstChar": 32, "LastChar": 255,
                      "Widths": widths, "Encoding": N("WinAnsiEncoding"),
                      "FontDescriptor": o.add(sans.descriptor(sans_name, sans_file)),
                      "ToUnicode": o.add(flate({}, to_unicode_cmap("GtPdfi-Sans-UCS", [(b"\x00", b"\xff")], unicode_map)))})
    mono_name = "GTPDFB+" + mono.postscript_name
    cids = {code: chr(code) for code in range(32, 127)}
    cids.update({256 + i: char for i, char in enumerate(MIXED_EXTRA)})
    cid_to_gid = bytearray(2 * (max(cids) + 1))
    for cid, char in cids.items():
        cid_to_gid[2 * cid:2 * cid + 2] = mono.gid(char).to_bytes(2, "big")
    mono_file = o.add(mono.font_file())
    cid_font = o.add({"Type": N("Font"), "Subtype": N("CIDFontType2"), "BaseFont": N(mono_name),
                      "CIDSystemInfo": {"Registry": "GtPdfi", "Ordering": "Corpus", "Supplement": 0},
                      "FontDescriptor": o.add(mono.descriptor(mono_name, mono_file, flags=33)), "DW": 600,
                      "W": [32, 126, mono.width("a"), 256, [mono.width(c) for c in MIXED_EXTRA]],
                      "CIDToGIDMap": o.add(flate({}, bytes(cid_to_gid)))})
    cmap = o.add(flate({"Type": N("CMap"), "CMapName": N("GtPdfi-Corpus-Mixed"),
                        "CIDSystemInfo": {"Registry": "GtPdfi", "Ordering": "Corpus", "Supplement": 0}, "WMode": 0},
                       mixed_width_cmap()))
    unicode_map = {bytes([c]): chr(c) for c in range(32, 127)}
    unicode_map.update({c.to_bytes(2, "big"): chr(c) for c in range(0x41, 0x5B)})
    unicode_map.update({(0x0100 + i).to_bytes(2, "big"): ch for i, ch in enumerate(MIXED_EXTRA)})
    type0 = o.add({"Type": N("Font"), "Subtype": N("Type0"), "BaseFont": N(mono_name), "Encoding": cmap,
                   "DescendantFonts": [cid_font],
                   "ToUnicode": o.add(flate({}, to_unicode_cmap("GtPdfi-Mixed-UCS", [(b"\x20", b"\x7f"), (b"\x00\x00", b"\x1f\xff")],
                                                                unicode_map)))})
    substituted = o.add({"Type": N("Font"), "Subtype": N("Type1"), "BaseFont": N("GtPdfiGrotesk-Light"), "FirstChar": 32,
                         "LastChar": 126, "Widths": std14_widths("Helvetica", 32, 126), "Encoding": N("WinAnsiEncoding"),
                         "FontDescriptor": o.add({"Type": N("FontDescriptor"), "FontName": N("GtPdfiGrotesk-Light"), "Flags": 32,
                                                  "FontBBox": [-166, -225, 1000, 931], "ItalicAngle": 0, "Ascent": 718,
                                                  "Descent": -207, "CapHeight": 718, "StemV": 88})})
    identity_text = "Identity-H: two-byte glyph ids, CIDToGIDMap /Identity."
    gids = sorted(set(sans.gid(c) for c in identity_text))

    def identity_codes(text):
        return "<" + "".join("%04X" % sans.gid(c) for c in text) + ">"

    identity_name = "GTPDFC+" + sans.postscript_name
    identity_cid = o.add({"Type": N("Font"), "Subtype": N("CIDFontType2"), "BaseFont": N(identity_name),
                          "CIDSystemInfo": {"Registry": "Adobe", "Ordering": "Identity", "Supplement": 0},
                          "FontDescriptor": o.add(sans.descriptor(identity_name, sans_file)), "DW": 500,
                          "W": [x for gid in gids for x in (gid, [sans.width(next(c for c in identity_text if sans.gid(c) == gid))])],
                          "CIDToGIDMap": N("Identity")})
    identity = o.add({"Type": N("Font"), "Subtype": N("Type0"), "BaseFont": N(identity_name), "Encoding": N("Identity-H"),
                      "DescendantFonts": [identity_cid],
                      "ToUnicode": o.add(flate({}, to_unicode_cmap("GtPdfi-Identity-UCS", [(b"\x00\x00", b"\xff\xff")],
                                                                   {sans.gid(c).to_bytes(2, "big"): c for c in identity_text})))})
    lines = ["BT /F1 16 Tf 18 TL 30 450 Td",
             "(An embedded TrueType font: Source Sans Pro.) Tj",
             "/F1 11 Tf 14 TL T*",
             "(Simple font with /Widths, WinAnsiEncoding and a ToUnicode CMap.) Tj",
             "T* " + s("Accents and signs: café, crème, à, ç, ü, ö, ä, ß, 20° ± 3 × 4.") + " Tj",
             "T* [(Kerning ) -80 (with ) -60 (TJ: ) -300 (A) 90 (V A) 70 (T) 80 (y)] TJ",
             "T* " + s("Quotes: ‘single’, “double”, a dash – and — a longer one… costs 5 €.") + " Tj",
             "ET",
             "BT /F2 12 Tf 15 TL 30 340 Td",
             mixed_codes("A Type0 font with a mixed-width CMap.") + " Tj",
             "T* " + mixed_codes("1-byte codes <20>-<7F>, 2-byte <0000>-<1FFF>.") + " Tj",
             "T* " + mixed_codes("Same capitals, two widths: ABC |ABC|.") + " Tj",
             "T* [" + mixed_codes("Mixed in TJ: ") + " -200 " + mixed_codes("|XYZ| and ") + " 150 " + mixed_codes("éèà çü–€") + "] TJ",
             "T* " + mixed_codes("“Quoted” and ‘quoted’ • 20° ± 3 × 4 …") + " Tj",
             "ET",
             "BT /F3 12 Tf 30 240 Td (A font that is not embedded and has no standard name.) Tj ET",
             "BT /F3 12 Tf 30 222 Td (The viewer substitutes it and uses its /Widths.) Tj ET",
             "BT /F4 12 Tf 30 190 Td " + identity_codes("Identity-H: two-byte glyph ids, CIDToGIDMap /Identity.") + " Tj ET"]
    contents = o.add(flate({}, content(*lines)))
    o.set(page, {"Type": N("Page"), "Parent": pages, "MediaBox": [0, 0, 420, 500],
                 "Resources": {"Font": {"F1": truetype, "F2": type0, "F3": substituted, "F4": identity}}, "Contents": contents})
    o.set(pages, {"Type": N("Pages"), "Kids": [page], "Count": 1})
    o.set(catalog, {"Type": N("Catalog"), "Pages": pages})
    return classic(o, catalog, "1.4").out


# ------------------------------------------------------------------------------------------------------------- c05 images

def rgb_gradient(width, height):
    return bytes(v for y in range(height) for x in range(width)
                 for v in (255 * x // (width - 1), 255 * y // (height - 1), 255 - 255 * x // (width - 1)))


def gray_radial(width, height):
    cx, cy = (width - 1) / 2, (height - 1) / 2
    radius = math.hypot(cx, cy)
    return bytes(int(255 - 255 * min(1, math.hypot(x - cx, y - cy) / radius)) for y in range(height) for x in range(width))


def stencil(width, height, inside):
    """1-bit rows (MSB first); a bit is 1 where inside(x, y)."""
    out = bytearray()
    for y in range(height):
        row = 0
        for x in range(width):
            row = (row << 1) | (1 if inside(x, y) else 0)
        row <<= (-width) % 8
        out += row.to_bytes((width + 7) // 8, "big")
    return bytes(out)


def c05_images():
    o = Objects()
    catalog, pages, page = o.add(), o.add(), o.add()
    image = {"Type": N("XObject"), "Subtype": N("Image")}

    def img(width, height, space, bits=8, **extra):
        entries = dict(image, Width=width, Height=height, BitsPerComponent=bits)
        if space is not None:
            entries["ColorSpace"] = space
        entries.update(extra)
        return entries

    im1 = o.add(flate(img(16, 16, N("DeviceRGB")), png_predict(rgb_gradient(16, 16), 16, 3),
                      {"Predictor": 15, "Colors": 3, "BitsPerComponent": 8, "Columns": 16}))
    im2 = o.add(Stream(dict(img(16, 16, N("DeviceRGB")), Filter=N("DCTDecode")),
                       jpeg(16, 16, 3, lambda x, y: (40 + 12 * x, 128 + 6 * (y - 8), 128 - 5 * (x - 8)))))
    gray_jpeg = jpeg(24, 16, 1, lambda x, y: (255 - 10 * x if (x // 8 + y // 8) % 2 else 30 + 8 * y,))
    im3 = o.add(Stream(dict(img(24, 16, N("DeviceGray")), Filter=[N("ASCII85Decode"), N("DCTDecode")]), ascii85(gray_jpeg)))
    palette = bytes([230, 60, 40, 250, 200, 40, 40, 160, 90, 40, 90, 200])
    indexed_pixels = bytes(((x // 2 + y // 2) % 4) for y in range(8) for x in range(8))
    packed = bytes((indexed_pixels[i] << 6) | (indexed_pixels[i + 1] << 4) | (indexed_pixels[i + 2] << 2) | indexed_pixels[i + 3]
                   for i in range(0, 64, 4))
    lookup = o.add(Stream({}, palette))
    im4 = o.add(Stream(dict(img(8, 8, [N("Indexed"), N("DeviceRGB"), 3, lookup], bits=2),
                            Filter=[N("ASCII85Decode"), N("FlateDecode")]), ascii85(deflate(packed))))
    alpha = o.add(flate(img(16, 16, N("DeviceGray")), gray_radial(16, 16)))
    im5 = o.add(flate(img(16, 16, N("DeviceRGB"), SMask=alpha), rgb_gradient(16, 16)))
    mask = o.add(Stream(dict(image, Width=16, Height=16, ImageMask=True, Filter=N("RunLengthDecode")),
                        run_length(stencil(16, 16, lambda x, y: (x - 7.5) ** 2 + (y - 7.5) ** 2 < 56))))
    im6 = o.add(flate(img(16, 16, N("DeviceRGB"), Mask=mask), bytes(v for y in range(16) for x in range(16) for v in (40, 90 + 8 * y, 200))))
    keyed = bytes(v for y in range(8) for x in range(8) for v in ((255, 0, 0) if (x + y) % 3 == 0 else (20, 20 + 25 * x, 120)))
    im7 = o.add(Stream(dict(img(8, 8, N("DeviceRGB"), Mask=[250, 255, 0, 10, 0, 10]), Filter=N("ASCIIHexDecode")), ascii_hex(keyed)))
    im8 = o.add(Stream(dict(image, Width=16, Height=16, ImageMask=True, Decode=[1, 0],
                            Filter=[N("ASCII85Decode"), N("LZWDecode")]),
                       ascii85(lzw(stencil(16, 16, lambda x, y: abs(x - 7.5) + abs(y - 7.5) > 6)))))
    fax_rows = [[1 if (x // (1 + y % 4)) % 2 else 0 for x in range(16)] for y in range(8)]
    im9 = o.add(Stream(dict(img(16, 8, N("DeviceGray"), bits=1), Filter=N("CCITTFaxDecode"),
                            DecodeParms={"K": 0, "Columns": 16, "Rows": 8, "BlackIs1": True}), ccitt_g3_1d(fax_rows)))
    im10 = o.add(flate(img(16, 16, N("DeviceGray")), tiff_predict(gray_radial(16, 16), 16, 1),
                       {"Predictor": 2, "Colors": 1, "BitsPerComponent": 8, "Columns": 16}))
    nibbles = [(x + y) % 16 for y in range(8) for x in range(8)]
    im11 = o.add(Stream(dict(img(8, 8, N("DeviceGray"), bits=4), Filter=N("LZWDecode")),
                        lzw(bytes((nibbles[i] << 4) | nibbles[i + 1] for i in range(0, 64, 2)))))
    stripes = [[1 if 3 <= x < 6 or 9 <= x < 14 else 0 for x in range(16)] for _ in range(8)]
    im12 = o.add(Stream(dict(img(16, 8, N("DeviceGray"), bits=1), Filter=N("CCITTFaxDecode"),
                             DecodeParms={"K": -1, "Columns": 16, "Rows": 8, "EndOfBlock": True}), ccitt_g4(stripes)))
    xobjects = {"Im1": im1, "Im2": im2, "Im3": im3, "Im4": im4, "Im5": im5, "Im6": im6, "Im7": im7, "Im8": im8, "Im9": im9,
                "Im10": im10, "Im11": im11, "Im12": im12}
    placements = []
    for index, name in enumerate(sorted(xobjects, key=lambda n: int(n[2:]))):
        x, y = 20 + 90 * (index % 4), 300 - 80 * (index // 4)
        size = "64 0 0 32" if name in ("Im3", "Im9", "Im12") else "64 0 0 64"
        fill = "0.8 0.1 0.4 rg " if name == "Im8" else ""
        placements.append("q %s%s %d %d cm /%s Do Q" % (fill, size, x, y, name))
    placements.append("q 32 0 0 32 200 85 cm /Im1 Do Q")
    inline_rgb = bytes(v for y in range(4) for x in range(4) for v in (60 * x, 60 * y, 200))
    inline_gray = bytes(((2 * x + 3 * y) % 16) << 4 | ((2 * x + 1 + 3 * y) % 16) for y in range(4) for x in range(2))
    inline_flate = deflate(bytes(range(0, 256, 16)))
    assert b"EI" not in inline_flate
    predicted_inline = ascii85(deflate(png_predict(bytes(range(0, 256, 16)), 4, types=(2,))))
    assert b"EI" not in predicted_inline
    inline = (b"q 48 0 0 48 20 20 cm BI /W 4 /H 4 /CS /RGB /BPC 8 /F /AHx ID " + ascii_hex(inline_rgb, wrap=200) + b" EI Q\n"
              b"q 0.1 0.5 0.1 rg 64 0 0 16 90 36 cm BI /W 8 /H 2 /IM true ID \xaa\x55 EI Q\n"
              b"q 48 0 0 48 180 20 cm BI /W 4 /H 4 /CS /G /BPC 4 /F /A85 /I true ID " + ascii85(inline_gray) + b" EI Q\n"
              b"q 48 0 0 48 330 90 cm BI /W 4 /H 4 /CS /G /BPC 8 /F /Fl ID " + inline_flate + b"\nEI Q\n"
              b"q 48 0 0 48 260 20 cm BI /W 2 /H 2 /CS /Pal /BPC 8 ID \x00\x01\x02\x03 EI Q\n"
              b"q 0.6 0.1 0.1 rg 64 0 0 16 90 58 cm BI /W 8 /H 2 /IM true /D [1 0] ID \xaa\x55 EI Q\n"
              b"q 40 0 0 40 330 30 cm BI /W 4 /H 4 /CS /G /BPC 8 /F [/A85 /Fl] /DP [null << /Predictor 12 /Columns 4 >>] ID " +
              predicted_inline + b" EI Q\n"
              b"q 40 0 0 20 260 80 cm BI /W 2 /H 1 /CS [/I /RGB 1 <E0402020A0E0>] /BPC 8 ID \x00\x01 EI Q\n")
    contents = o.add(flate({}, content(*placements) + inline))
    o.set(page, {"Type": N("Page"), "Parent": pages, "MediaBox": [0, 0, 380, 380],
                 "Resources": {"XObject": xobjects, "ColorSpace": {"Pal": [N("Indexed"), N("DeviceRGB"), 3, palette]}},
                 "Contents": contents})
    o.set(pages, {"Type": N("Pages"), "Kids": [page], "Count": 1})
    o.set(catalog, {"Type": N("Catalog"), "Pages": pages})
    return classic(o, catalog, "1.4").out


# ------------------------------------------------------------------------------------------------------------- c06 forms

def c06_forms():
    o = Objects()
    catalog, pages, page = o.add(), o.add(), o.add()
    helvetica, times = o.add(std_font("Helvetica")), o.add(std_font("Times-Roman"))
    form = {"Type": N("XObject"), "Subtype": N("Form")}
    fm1 = o.add(flate(dict(form, BBox=[0, 0, 100, 60], Matrix=[1, 0, 0, 1, 0, 0], Resources={"Font": {"F1": helvetica}}),
                      content("0.95 0.9 0.6 rg 0 0 100 60 re f", "BT /F1 10 Tf 8 25 Td (Form one) Tj ET")))
    fm2 = o.add(flate(dict(form, BBox=[0, 0, 80, 40], Matrix=[0.8, 0, 0, 0.8, 0, 0]),
                      content("0 0 0.7 RG 2 w 5 5 70 30 re S", "BT /F2 9 Tf 10 15 Td (inherited) Tj ET")))
    picture = o.add(flate({"Type": N("XObject"), "Subtype": N("Image"), "Width": 8, "Height": 8, "ColorSpace": N("DeviceRGB"),
                           "BitsPerComponent": 8}, rgb_gradient(8, 8)))
    fm3 = o.add(flate(dict(form, BBox=[0, 0, 120, 60], Resources={"XObject": {"Inner": fm1, "Img": picture}}),
                      content("q 0.5 0 0 0.5 5 15 cm /Inner Do Q", "q 30 0 0 30 70 15 cm /Img Do Q",
                              "0.3 G 0 0 120 60 re S")))
    fm4 = o.add(flate(dict(form, BBox=[0, 0, 100, 80], Group={"Type": N("Group"), "S": N("Transparency"),
                                                               "CS": N("DeviceRGB"), "I": True, "K": False},
                           Resources={"ExtGState": {"Half": {"Type": N("ExtGState"), "ca": 0.5}}}),
                      content("/Half gs 1 0 0 rg 0 0 60 60 re f", "0 0 1 rg 30 20 60 60 re f")))
    contents = o.add(flate({}, content(
        "BT /F2 14 Tf 20 260 Td (Form XObjects) Tj ET",
        "q 1 0 0 1 20 150 cm /Fm1 Do Q",
        "q 1.5 0 0 1.5 140 150 cm /Fm1 Do Q",
        "q 1 0 0 1 20 80 cm /Fm2 Do Q",
        "q 1 0 0 1 140 70 cm /Fm3 Do Q",
        "q 1 0 0 1 280 150 cm /Fm4 Do Q",
        "0 0 0 RG 0.5 w 10 10 380 270 re S")))
    o.set(page, {"Type": N("Page"), "Parent": pages, "MediaBox": [0, 0, 400, 290],
                 "Resources": {"Font": {"F2": times}, "XObject": {"Fm1": fm1, "Fm2": fm2, "Fm3": fm3, "Fm4": fm4}},
                 "Contents": contents})
    o.set(pages, {"Type": N("Pages"), "Kids": [page], "Count": 1})
    o.set(catalog, {"Type": N("Catalog"), "Pages": pages})
    return classic(o, catalog, "1.4").out


# ------------------------------------------------------------------------------------------------------------- c07 annotations

def c07_annotations():
    o = Objects()
    catalog, pages, page = o.add(), o.add(), o.add()
    helv = o.add({"Type": N("Font"), "Subtype": N("Type1"), "BaseFont": N("Helvetica"), "Encoding": N("WinAnsiEncoding")})
    zadb = o.add({"Type": N("Font"), "Subtype": N("Type1"), "BaseFont": N("ZapfDingbats")})
    ap_resources = {"Font": {"Helv": helv}}

    def appearance(width, height, text, stream_eol=b"\n"):
        stream = Stream({"Type": N("XObject"), "Subtype": N("Form"), "BBox": [0, 0, width, height], "Resources": ap_resources},
                        text.encode("latin1"), stream_eol=stream_eol)
        return o.add(stream)

    def field_text(text, width, height):
        return ("/Tx BMC q 1 1 %d %d re W n BT /Helv 10 Tf 0 g 2 %d Td %s Tj ET Q EMC\n"
                % (width - 2, height - 2, (height - 7) // 2, s(text)))

    widgets, fields = [], []

    def widget(rect, flags, **entries):
        annotation = {"Type": N("Annot"), "Subtype": N("Widget"), "Rect": rect, "F": flags, "P": page}
        annotation.update(entries)
        ref = o.add(annotation)
        widgets.append(ref)
        return ref

    def text_field(name, rect, value, flags=4, ap=None, **entries):
        ref = widget(rect, flags, FT=N("Tx"), T=name, V=value, DA="/Helv 10 Tf 0 g", **entries)
        if ap is not None:
            o.table[ref.num]["AP"] = {"N": ap}
        fields.append(ref)
        return ref

    person = o.add()
    first_name = widget([150, 440, 300, 460], 4, Parent=person, T="first", V="Example text", DA="/Helv 10 Tf 0 g",
                        AP={"N": appearance(150, 20, field_text("Example text", 150, 20))})
    o.set(person, {"FT": N("Tx"), "T": "person", "Kids": [first_name]})
    fields.append(person)
    text_field("hiddenWithAppearance", [150, 410, 300, 430], "hidden one", flags=6,
               ap=appearance(150, 20, field_text("hidden one", 150, 20)))
    text_field("hiddenWithoutAppearance", [150, 380, 300, 400], "hidden two", flags=6)
    text_field("noView", [150, 350, 300, 370], "not viewed", flags=32, ap=appearance(150, 20, field_text("not viewed", 150, 20)))
    text_field("synthesized", [150, 320, 300, 340], "Shown without /AP")
    text_field("crossedBlocks", [150, 290, 300, 310], "Crossed blocks",
               ap=appearance(150, 20, "q 1 1 1 rg 0 0 150 20 re f /Tx BMC 1 1 148 18 re W n 0 g BT /Helv 10 Tf 2 6 Td "
                                      "(Crossed blocks) Tj ET Q EMC\n", stream_eol=b"\r"))
    text_field("openSave", [150, 260, 300, 280], "Open save",
               ap=appearance(150, 20, "q 0.92 g 0 0 150 20 re f q 1 1 148 18 re W n BT /Helv 10 Tf 0 g 2 6 Td "
                                      "(Open save) Tj ET Q\n", stream_eol=b"\r"))
    text_field("strayRestore", [150, 230, 300, 250], "Stray restore",
               ap=appearance(150, 20, "Q 0 0 1 RG 0.5 0.5 149 19 re S BT /Helv 10 Tf 0 g 2 6 Td (Stray restore) Tj ET\n"))
    on = appearance(14, 14, "0 0 0.6 rg 2 2 10 10 re f\n")
    off = appearance(14, 14, "0.5 G 1 1 12 12 re S\n")
    check = widget([150, 200, 164, 214], 4, FT=N("Btn"), T="agree", V=N("Yes"), AS=N("Yes"),
                   MK={"CA": "4"}, DA="/ZaDb 0 Tf 0 g", AP={"N": {"Yes": on, "Off": off}})
    fields.append(check)
    signature = widget([150, 150, 300, 190], 4, FT=N("Sig"), T="signature")
    fields.append(signature)
    signed = o.add({"Type": N("Sig"), "Filter": N("Adobe.PPKLite"), "SubFilter": N("adbe.pkcs7.detached"),
                    "M": "D:20260105093000Z", "ByteRange": [0, 0, 0, 0], "Contents": bytes(64)})
    invisible = widget([0, 0, 0, 0], 4, FT=N("Sig"), T="invisibleSignature", V=signed)
    fields.append(invisible)
    square = o.add({"Type": N("Annot"), "Subtype": N("Square"), "Rect": [320, 150, 380, 190], "F": 4, "C": [0, 0.5, 0],
                    "Contents": "A square annotation with an appearance stream", "P": page,
                    "AP": {"N": o.add(Stream({"Type": N("XObject"), "Subtype": N("Form"), "BBox": [0, 0, 60, 40]},
                                             b"0 0.5 0 RG 2 w 1 1 58 38 re S\n"))}})
    link = o.add({"Type": N("Annot"), "Subtype": N("Link"), "Rect": [30, 100, 200, 115], "Border": [0, 0, 0],
                  "A": {"S": N("URI"), "URI": "https://example.org/forms"}})
    labels = ["First name (kid of a field)", "Hidden, with /AP", "Hidden, without /AP", "NoView", "No /AP: synthesized",
              "Crossed q/BMC, stream+CR", "Unclosed q, stream+CR", "Stray Q", "Check box (/AS)",
              "Signature, no /AP (and an invisible one)"]
    y_positions = [446, 416, 386, 356, 326, 296, 266, 236, 203, 166]
    lines = ["BT /F1 8 Tf %d %d Td %s Tj ET" % (20, y, s(label)) for label, y in zip(labels, y_positions)]
    lines.append("BT /F1 8 Tf 30 104 Td (A link annotation without appearance.) Tj ET")
    o.set(page, {"Type": N("Page"), "Parent": pages, "MediaBox": [0, 0, 400, 480], "Resources": {"Font": {"F1": helv}},
                 "Contents": o.add(Stream({}, content(*lines))), "Annots": [square, link] + widgets})
    o.set(pages, {"Type": N("Pages"), "Kids": [page], "Count": 1})
    o.set(catalog, {"Type": N("Catalog"), "Pages": pages,
                    "AcroForm": {"Fields": fields, "SigFlags": 3, "DA": "/Helv 10 Tf 0 g",
                                 "DR": {"Font": {"Helv": helv, "ZaDb": zadb}}}})
    return classic(o, catalog, "1.6").out


# ------------------------------------------------------------------------------------------------------------- c08 xref streams

def c08_xref_streams():
    f = PdfFile("1.5")
    helvetica = std_font("Helvetica")
    times = std_font("Times-Roman")
    page_one = {"Type": N("Page"), "Parent": Ref(2), "MediaBox": [0, 0, 300, 200], "Resources": {"Font": {"F1": Ref(5)}},
                "Contents": Ref(4)}
    page_two = {"Type": N("Page"), "Parent": Ref(2), "MediaBox": [0, 0, 300, 200],
                "Resources": {"Font": {"F2": Ref(10)}, "ExtGState": {"G1": Ref(11)}}, "Contents": Ref(9)}
    first_members = [(1, {"Type": N("Catalog"), "Pages": Ref(2)}), (2, {"Type": N("Pages"), "Kids": [Ref(3), Ref(8)], "Count": 2}),
                     (3, page_one), (5, helvetica)]
    second_members = [(8, page_two), (10, times), (11, {"Type": N("ExtGState"), "LW": 2})]
    f.obj(4, flate({}, content("BT /F1 14 Tf 20 160 Td (Objects in object streams.) Tj ET", "0 0 1 rg 20 40 260 60 re f")))
    f.obj(6, info("Xref streams and object streams", CREATED))
    data, first = object_stream(first_members)
    f.obj(7, flate({"Type": N("ObjStm"), "N": len(first_members), "First": first}, data))
    f.obj(9, flate({}, content("q /G1 gs 0 0 1 RG 20 40 260 60 re S Q", "BT /F2 14 Tf 20 160 Td (Revision one, page two.) Tj ET")))
    data, first = object_stream(second_members)
    f.obj(12, flate({"Type": N("ObjStm"), "N": len(second_members), "First": first}, data))
    entries = {0: (0, 0, 255)}
    for index, (num, _) in enumerate(first_members):
        entries[num] = (2, 7, index)
    for index, (num, _) in enumerate(second_members):
        entries[num] = (2, 12, index)
    for num in (4, 6, 7, 9, 12):
        entries[num] = (1, f.offsets[num][0], 0)
    ident = document_id("c08-xref-streams")
    first_xref = f.xref_stream(15, entries, {"Size": 16, "Root": Ref(1), "Info": Ref(6), "ID": [ident, ident]})
    f.obj(16, flate({}, content("BT /F2 14 Tf 20 160 Td (Revision two replaced this page.) Tj ET", "0.8 0.2 0.2 rg 20 40 260 60 re f")))
    page_two_updated = dict(page_two, Resources={"Font": {"F2": Ref(10)}}, Contents=Ref(16))
    data, first = object_stream([(8, page_two_updated)])
    f.obj(17, flate({"Type": N("ObjStm"), "N": 1, "First": first}, data))
    entries = {8: (2, 17, 0), 11: (0, 0, 1), 16: (1, f.offsets[16][0], 0), 17: (1, f.offsets[17][0], 0)}
    f.xref_stream(18, entries, {"Size": 19, "Root": Ref(1), "Info": Ref(6), "ID": [ident, document_id("c08-xref-streams r2")],
                                "Prev": first_xref})
    return f.out


# ------------------------------------------------------------------------------------------------------------- c09 CR only

def crlf(text):
    return text.replace(b"\r\n", b"\n").replace(b"\n", b"\r\n")


def c09_cr_line_endings():
    """An incremental update written with CRLF line endings, then every CRLF and LF replaced by CR: xref offsets drift,
    startxref and /Prev point into the wrong place, xref rows become 19 bytes, streams start after `stream` CR and streams
    with line breaks inside get a /Length that is too long."""
    f = PdfFile("1.3", eol=b"\r\n")
    picture = bytes(v for y in range(8) for x in range(8) for v in (30 * x, 200 - 20 * y, 120))
    f.obj(1, {"Type": N("Catalog"), "Pages": Ref(2)})
    f.obj(2, {"Type": N("Pages"), "Kids": [Ref(3)], "Count": 1})
    f.obj(3, {"Type": N("Page"), "Parent": Ref(2), "MediaBox": [0, 0, 300, 300],
              "Resources": {"Font": {"F1": Ref(5)}, "XObject": {"Im1": Ref(6)}}, "Contents": Ref(4)})
    f.obj(4, Stream({}, crlf(content("BT", "/F1 14 Tf", "20 260 Td", "(Line endings replaced with CR.) Tj", "ET",
                                     "q 64 0 0 64 20 150 cm /Im1 Do Q")), end_eol=b"\r\n", stream_eol=b"\r\n"))
    f.obj(5, std_font("Helvetica"))
    f.obj(6, Stream({"Type": N("XObject"), "Subtype": N("Image"), "Width": 8, "Height": 8, "ColorSpace": N("DeviceRGB"),
                     "BitsPerComponent": 8, "Filter": [N("ASCII85Decode"), N("FlateDecode")]},
                    crlf(ascii85(deflate(picture))), stream_eol=b"\r\n", end_eol=b"\r\n"))
    f.obj(7, info("CR line endings", CREATED))
    first = f.xref_table(range(1, 8), {"Size": 8, "Root": Ref(1), "Info": Ref(7)}, row_eol=b"\r\n")
    f.obj(2, {"Type": N("Pages"), "Kids": [Ref(3), Ref(8)], "Count": 2})
    f.obj(8, {"Type": N("Page"), "Parent": Ref(2), "MediaBox": [0, 0, 300, 300], "Resources": {"Font": {"F1": Ref(5)}},
              "Contents": Ref(9)})
    f.obj(9, Stream({}, crlf(content("BT /F1 14 Tf 20 260 Td (A page added by an update.) Tj ET",
                                     "0 0 0.8 RG 2 w", "20 200 m 280 200 l S")), stream_eol=b"\r\n", end_eol=b"\r\n"))
    f.obj(10, Stream({}, b"% one line only\r\n0 g\r\n", stream_eol=b"\r\n", end_eol=b"\r\n"))
    f.obj(3, {"Type": N("Page"), "Parent": Ref(2), "MediaBox": [0, 0, 300, 300],
              "Resources": {"Font": {"F1": Ref(5)}, "XObject": {"Im1": Ref(6)}}, "Contents": [Ref(10), Ref(4)]})
    f.xref_table([2, 3, 8, 9, 10], {"Size": 11, "Root": Ref(1), "Info": Ref(7), "Prev": first}, row_eol=b"\r\n", free_head=False)
    data = bytes(f.out)
    assert b"\r\n" in data
    return data.replace(b"\r\n", b"\r").replace(b"\n", b"\r")


# ------------------------------------------------------------------------------------------------------------- c10 scan anomalies

def c10_scan_anomalies():
    """Each of the byte-scan checks once, on purpose: indirect /Length (defined before and after the stream), /Length too
    short, too long and missing, `stream` + CR, 19-byte and 21-byte xref rows, an xref offset that drifts, a startxref
    that points to the wrong place."""
    f = PdfFile("1.2")
    f.obj(1, {"Type": N("Catalog"), "Pages": Ref(2)})
    f.obj(2, {"Type": N("Pages"), "Kids": [Ref(3)], "Count": 1})
    f.obj(3, {"Type": N("Page"), "Parent": Ref(2), "MediaBox": [0, 0, 300, 200], "Resources": {"Font": {"F1": Ref(4)}},
              "Contents": [Ref(6), Ref(7), Ref(9), Ref(12)]})
    f.obj(4, std_font("Helvetica"))
    first_part = content("BT /F1 12 Tf 20 170 Td (Indirect /Length defined before the stream.) Tj ET")
    f.obj(5, len(first_part))
    f.obj(6, Stream({}, first_part, length=Raw(b"5 0 R")))
    second_part = content("BT /F1 12 Tf 20 150 Td (Indirect /Length defined after it.) Tj ET")
    f.obj(7, Stream({}, second_part, length=Raw(b"8 0 R")))
    f.obj(8, len(second_part))
    short = content("0 0 1 rg 20 40 80 60 re f") + b"% the declared /Length stops before this comment\n"
    f.obj(9, Stream({}, short, length=len(content("0 0 1 rg 20 40 80 60 re f"))))
    f.obj(10, Stream({"Type": N("Metadata"), "Subtype": N("XML")}, b"<x>declared /Length too long</x>", length=80))
    f.obj(11, Stream({"Type": N("Metadata"), "Subtype": N("XML")}, b"<x>no /Length at all</x>", length=False))
    f.obj(12, Stream({}, content("1 0 0 rg 120 40 80 60 re f"), stream_eol=b"\r"))
    f.offsets[7] = (f.offsets[7][0] + 3, 0)
    first = f.xref_table(range(1, 13), {"Size": 13, "Root": Ref(1)}, row_eol=b"\n")
    f.obj(3, {"Type": N("Page"), "Parent": Ref(2), "MediaBox": [0, 0, 300, 200], "Resources": {"Font": {"F1": Ref(4)}},
              "Contents": [Ref(6), Ref(7), Ref(9), Ref(12), Ref(13)]})
    f.obj(13, Stream({}, content("0 0.6 0 rg 220 40 60 60 re f")))
    start = len(f.out)
    f.out += b"xref\n3 1\n%010d 00000 n \r\n13 1\n%010d 00000 n \r\n" % (f.offsets[3][0], f.offsets[13][0])
    f.out += b"trailer\n" + ser({"Size": 14, "Root": Ref(1), "Prev": first}) + b"\n"
    f.startxref(start + 2)
    return f.out


# ------------------------------------------------------------------------------------------------------------- c11 optional content

def c11_optional_content():
    o = Objects()
    catalog, pages, page = o.add(), o.add(), o.add()
    shapes = o.add({"Type": N("OCG"), "Name": "Shapes", "Intent": N("View"),
                    "Usage": {"Print": {"PrintState": N("ON")}, "View": {"ViewState": N("ON")}}})
    labels = o.add({"Type": N("OCG"), "Name": "Labels"})
    background = o.add({"Type": N("OCG"), "Name": "Background", "Usage": {"PageElement": {"Subtype": N("BG")},
                                                                           "Export": {"ExportState": N("ON")}}})
    both = o.add({"Type": N("OCMD"), "OCGs": [shapes, labels], "P": N("AllOn")})
    helvetica = o.add(std_font("Helvetica"))
    stripes = o.add(flate({"Type": N("XObject"), "Subtype": N("Form"), "BBox": [0, 0, 300, 200], "OC": background},
                          content("0.93 0.95 1 rg", *["0 %d 300 10 re f" % y for y in range(0, 200, 20)])))
    dot = o.add(flate({"Type": N("XObject"), "Subtype": N("Image"), "Width": 4, "Height": 4, "ColorSpace": N("DeviceGray"),
                       "BitsPerComponent": 8, "OC": shapes}, bytes([0, 80, 160, 240] * 4)))
    contents = o.add(flate({}, content(
        "/Fm0 Do",
        "/OC /oc1 BDC 0.2 0.5 0.8 rg 30 100 80 60 re f 0 0 0 RG 140 100 m 200 160 l S EMC",
        "/OC /oc2 BDC BT /F1 10 Tf 30 80 Td (Labels in their own layer.) Tj ET EMC",
        "/OC /md1 BDC 0.8 0.3 0.2 rg 220 100 50 60 re f EMC",
        "q 30 0 0 30 230 40 cm /Im0 Do Q",
        "BT /F1 10 Tf 30 180 Td (Optional content: layers and a membership dictionary.) Tj ET")))
    o.set(page, {"Type": N("Page"), "Parent": pages, "MediaBox": [0, 0, 300, 200], "Contents": contents,
                 "Resources": {"Font": {"F1": helvetica}, "XObject": {"Fm0": stripes, "Im0": dot},
                               "Properties": {"oc1": shapes, "oc2": labels, "md1": both}}})
    o.set(pages, {"Type": N("Pages"), "Kids": [page], "Count": 1})
    o.set(catalog, {"Type": N("Catalog"), "Pages": pages,
                    "OCProperties": {"OCGs": [shapes, labels, background],
                                     "D": {"Name": "Default", "Order": [shapes, labels, background], "ON": [shapes, labels, background],
                                           "OFF": [], "RBGroups": [],
                                           "AS": [{"Event": N("Print"), "OCGs": [background], "Category": [N("Print")]}]}}})
    return classic(o, catalog, "1.5").out


# ------------------------------------------------------------------------------------------------------------- c12 table

ITEMS = ["Garden hose", "Paper clips", "Desk lamp", "Tea kettle", "Rain boots", "Bird feeder", "Wool socks", "Map case",
         "Pencil box", "Water jug", "Door mat", "Seed tray", "Kite string", "Flower pot", "Bread tin", "Note pad"]
REGIONS = ["North", "South", "East", "West", "Centre"]


def table_rows(count, offset):
    rows = []
    for i in range(offset, offset + count):
        units = (i * 37) % 97 + 3
        cents = 125 + (i * 13 % 40) * 50
        rows.append(["%03d" % (i + 1), ITEMS[i % len(ITEMS)], REGIONS[(i * 3) % len(REGIONS)], "Q%d" % (i % 4 + 1),
                     str(units), "%d.%02d" % divmod(cents, 100), "%d.%02d" % divmod(units * cents, 100)])
    return rows


COLUMNS = [("No.", 40, "l"), ("Item", 110, "l"), ("Region", 70, "l"), ("Qtr", 40, "l"), ("Units", 55, "r"),
           ("Price", 65, "r"), ("Amount", 85, "r")]


def table_page(rows, title):
    left, top, row_height = 40, 780, 14.5
    lines = ["BT /F2 14 Tf %d %d Td %s Tj ET" % (left, top + 22, s(title))]
    total_width = sum(width for _, width, _ in COLUMNS)
    lines.append("q 0.2 0.3 0.5 rg %d %.1f %d %.1f re f Q" % (left, top - row_height, total_width, row_height))
    for index in range(len(rows)):
        if index % 2 == 1:
            lines.append("q 0.93 0.95 0.98 rg %d %.1f %d %.1f re f Q" % (left, top - (index + 2) * row_height, total_width, row_height))
    lines.append("q 0.6 G 0.4 w")
    for index in range(len(rows) + 2):
        y = top - index * row_height
        lines.append("%d %.1f m %d %.1f l S" % (left, y, left + total_width, y))
    x = left
    bottom = top - (len(rows) + 1) * row_height
    for _, width, _ in COLUMNS + [("", 0, "")]:
        lines.append("%d %.1f m %d %.1f l S" % (x, top, x, bottom))
        x += width
    lines.append("Q")
    for row_index, row in enumerate([[name for name, _, _ in COLUMNS]] + rows):
        font_name = "Helvetica-Bold" if row_index == 0 else "Helvetica"
        if row_index == 0:
            lines.append("q BT /F2 9 Tf 1 g")
        elif row_index == 1:
            lines.append("BT /F1 9 Tf 0 g")
        x = left
        baseline = top - (row_index + 1) * row_height + 4
        for (name, width, align), cell in zip(COLUMNS, row):
            cell_x = x + 4 if align == "l" else x + width - 4 - text_width(font_name, cell, 9)
            lines.append("1 0 0 1 %.2f %.1f Tm %s Tj" % (cell_x, baseline, s(cell)))
            x += width
        if row_index == 0:
            lines.append("ET Q")
    lines.append("ET")
    return content(*lines)


def c12_table():
    o = Objects()
    catalog, pages = o.add(), o.add()
    fonts = {"F1": o.add(std_font("Helvetica")), "F2": o.add(std_font("Helvetica-Bold"))}
    kids = []
    for rows, title in ((table_rows(50, 0), "Quarterly orders by item and region"), (table_rows(16, 50), "Quarterly orders (continued)")):
        kids.append(o.add({"Type": N("Page"), "Parent": pages, "MediaBox": [0, 0, 595, 842], "Resources": {"Font": fonts},
                           "Contents": o.add(flate({}, table_page(rows, title)))}))
    o.set(pages, {"Type": N("Pages"), "Kids": kids, "Count": len(kids)})
    o.set(catalog, {"Type": N("Catalog"), "Pages": pages})
    info_ref = o.add(info("Quarterly orders", CREATED))
    return classic(o, catalog, "1.4", info_ref, document_id("c12-table")).out


# ------------------------------------------------------------------------------------------------------------- p1 justified text

def paragraph_page(justified):
    o = Objects()
    catalog, pages, page = o.add(), o.add(), o.add()
    fonts = {"F1": o.add(std_font("Helvetica")), "F2": o.add(std_font("Helvetica-Bold"))}
    lines = ["BT /F2 14 Tf 50 540 Td (Three short paragraphs) Tj ET"]
    top, width, size, leading = 510, 300, 10, 13
    for paragraph in PARAGRAPHS:
        wrapped = wrap("Helvetica", paragraph, size, width)
        if justified:
            lines.append("BT /F1 %d Tf 50 %d Td" % (size, top))
            for index, line in enumerate(wrapped):
                spaces = line.count(" ")
                last = index == len(wrapped) - 1
                spacing = 0 if last or not spaces else (width - text_width("Helvetica", line, size)) / spaces
                if index:
                    lines.append("0 -%d Td" % leading)
                lines.append("%.3f Tw %s Tj" % (spacing, s(line)))
            lines.append("0 Tw ET")
        else:
            lines.append("BT /F1 %d Tf %d TL 1 0 0 1 50 %d Tm" % (size, leading, top))
            lines.append("%s Tj" % s(wrapped[0]))
            lines += ["%s '" % s(line) for line in wrapped[1:]]
            lines.append("ET")
        top -= leading * len(wrapped) + 16
    lines.append("q 0.5 G 0.5 w 50 %d m 350 %d l S Q" % (top + 6, top + 6))
    o.set(page, {"Type": N("Page"), "Parent": pages, "MediaBox": [0, 0, 400, 580], "Resources": {"Font": fonts},
                 "Contents": o.add(flate({}, content(*lines)))})
    o.set(pages, {"Type": N("Pages"), "Kids": [page], "Count": 1})
    o.set(catalog, {"Type": N("Catalog"), "Pages": pages})
    label = "p1-justified" if justified else "p1-ragged"
    info_ref = o.add(info("Three short paragraphs", "D:20260105100000Z" if justified else CREATED))
    return classic(o, catalog, "1.4", info_ref, document_id(label)).out


# ------------------------------------------------------------------------------------------------------------- p2 watermark

def watermark_page(foreground):
    watermark = "q 0.86 g BT /F2 60 Tf 0.7071 0.7071 -0.7071 0.7071 90 110 Tm (SAMPLE) Tj ET Q"
    body = ["BT /F2 16 Tf 40 440 Td (A page with a watermark) Tj ET",
            "BT /F1 10 Tf 13 TL 40 410 Td"]
    for index, line in enumerate(wrap("Helvetica", PARAGRAPHS[1] + " " + PARAGRAPHS[0], 10, 310)):
        body.append(("%s Tj" if index == 0 else "T* %s Tj") % s(line))
    body.append("ET")
    body.append("q 0 0 0.6 RG 1 w 40 60 m 360 60 l S Q")
    lines = body + [watermark] if foreground else [watermark] + body
    f = PdfFile("1.5")
    members = [(1, {"Type": N("Catalog"), "Pages": Ref(2)}), (2, {"Type": N("Pages"), "Kids": [Ref(3)], "Count": 1}),
               (3, {"Type": N("Page"), "Parent": Ref(2), "MediaBox": [0, 0, 400, 500], "CropBox": [10, 10, 390, 490],
                    "Resources": {"Font": {"F1": Ref(4), "F2": Ref(5)}}, "Contents": Ref(6)}),
               (4, std_font("Helvetica")), (5, std_font("Helvetica-Bold")),
               (8, info("Watermark", "D:20260105110000Z" if foreground else CREATED))]
    f.obj(6, flate({}, content(*lines)))
    data, first = object_stream(members)
    f.obj(7, flate({"Type": N("ObjStm"), "N": len(members), "First": first}, data))
    entries = {0: (0, 0, 255), 6: (1, f.offsets[6][0], 0), 7: (1, f.offsets[7][0], 0)}
    for index, (num, _) in enumerate(members):
        entries[num] = (2, 7, index)
    ident = document_id("p2-watermark-foreground" if foreground else "p2-watermark-background")
    f.xref_stream(9, entries, {"Size": 10, "Root": Ref(1), "Info": Ref(8), "ID": [ident, ident]})
    return f.out


# ------------------------------------------------------------------------------------------------------------- p3 incremental pages

def updated_document(updates):
    f = PdfFile("1.4")
    original = document_id("p3-update")
    f.obj(1, {"Type": N("Catalog"), "Pages": Ref(2)})
    f.obj(2, {"Type": N("Pages"), "Kids": [Ref(3)], "Count": 1, "MediaBox": [0, 0, 300, 200], "Resources": {"Font": {"F1": Ref(5)}}})
    f.obj(3, {"Type": N("Page"), "Parent": Ref(2), "Contents": Ref(4)})
    f.obj(4, flate({}, content("BT /F1 16 Tf 20 160 Td (Page 1 of the original document) Tj ET")))
    f.obj(5, std_font("Helvetica"))
    f.obj(6, info("Incremental updates", CREATED))
    previous = f.xref_table(range(1, 7), {"Size": 7, "Root": Ref(1), "Info": Ref(6), "ID": [original, original]})
    kids, size = [Ref(3)], 7
    for update in range(1, updates + 1):
        page, stream = size, size + 1
        kids.append(Ref(page))
        f.obj(stream, flate({}, content("BT /F1 16 Tf 20 160 Td (Page %d, added by update %d) Tj ET" % (update + 1, update),
                                        "0 0 0.7 rg 20 40 %d 30 re f" % (60 * update))))
        f.obj(page, {"Type": N("Page"), "Parent": Ref(2), "Contents": Ref(stream)})
        f.obj(2, {"Type": N("Pages"), "Kids": list(kids), "Count": len(kids), "MediaBox": [0, 0, 300, 200],
                  "Resources": {"Font": {"F1": Ref(5)}}})
        f.obj(6, info("Incremental updates", CREATED, "D:2026010%d120000Z" % (5 + update)))
        size += 2
        previous = f.xref_table([2, 6, page, stream], {"Size": size, "Root": Ref(1), "Info": Ref(6),
                                                        "ID": [original, document_id("p3-update %d" % update)], "Prev": previous},
                                free_head=False)
    return f.out


# ------------------------------------------------------------------------------------------------------------- p4 letter

def letter(revised):
    o = Objects()
    catalog, pages, page = o.add(), o.add(), o.add()
    fonts = {"F1": o.add(std_font("Helvetica")), "F2": o.add(std_font("Helvetica-Bold"))}
    body_one = ("Thank you for your note about the spring meeting. The room on the first floor is free on both evenings, "
                "so we can choose the date that suits most members.")
    body_two = ("Please bring the list of plants for the exchange table. If you cannot come, send the list by post "
                "and we will add it to the folder.")
    if revised:
        body_one = body_one.replace("both evenings", "all three evenings")
    lines = ["q %s rg 0 555 420 40 re f Q" % ("0.15 0.35 0.6" if not revised else "0.1 0.45 0.4"),
             "q BT /F2 16 Tf 1 g 30 568 Td (Riverside Reading Circle) Tj ET Q",
             "BT /F1 9 Tf 11 TL %s Td (12 Example Road) Tj T* (Sampletown) Tj ET" % ("30 520" if not revised else "30 512"),
             "BT /F1 9 Tf 300 520 Td %s Tj ET" % s("3 March 2026" if not revised else "10 March 2026"),
             "BT /F2 %d Tf 30 470 Td (Subject: the spring meeting) Tj ET" % (11 if not revised else 12)]
    top = 440
    for paragraph in (body_one, body_two):
        wrapped = wrap("Helvetica", paragraph, 10, 360)
        lines.append("BT /F1 10 Tf 13 TL 30 %d Td %s Tj" % (top, s(wrapped[0])))
        lines += ["T* %s Tj" % s(line) for line in wrapped[1:]]
        lines.append("ET")
        top -= 13 * len(wrapped) + 12
    if not revised:
        lines.append("BT /F1 8 Tf 30 %d Td (Reference: RC-2026-07) Tj ET" % top)
    lines.append("q 0.85 g 30 %d 360 %d re f Q" % (top - 70, 16 if not revised else 18))
    rows = [("Evening", "Room", "Seats"), ("Tuesday", "First floor", "24"), ("Thursday", "First floor", "24")]
    lines.append("BT /F1 9 Tf")
    for index, row in enumerate(rows):
        y = top - 66 - 16 * index
        for column, cell in zip((36, 150, 300), row):
            lines.append("1 0 0 1 %d %d Tm %s Tj" % (column, y, s(cell)))
    lines.append("ET")
    lines.append("q 0.4 G %s w 30 60 m 390 60 l S Q" % ("1" if not revised else "1.5"))
    lines.append("BT /F1 8 Tf 30 45 Td (Riverside Reading Circle, 12 Example Road, Sampletown) Tj ET")
    if revised:
        lines.append("BT /F1 9 Tf 30 90 Td (P.S. Tea and biscuits will be provided.) Tj ET")
        lines.append("q 0.8 0.2 0.2 RG 1.5 w 300 80 80 26 re S Q")
    o.set(page, {"Type": N("Page"), "Parent": pages, "MediaBox": [0, 0, 420, 595], "Resources": {"Font": fonts},
                 "Contents": o.add(flate({}, content(*lines)))})
    o.set(pages, {"Type": N("Pages"), "Kids": [page], "Count": 1})
    o.set(catalog, {"Type": N("Catalog"), "Pages": pages})
    metadata = o.add(Stream({"Type": N("Metadata"), "Subtype": N("XML")},
                            xmp("A letter", "2026-01-05T09:30:00Z", "2026-01-06T09:30:00Z" if revised else "2026-01-05T09:30:00Z")))
    o.table[catalog.num]["Metadata"] = metadata
    info_ref = o.add(info("A letter", CREATED, "D:20260106093000Z" if revised else CREATED))
    return classic(o, catalog, "1.4", info_ref, document_id("p4-letter-b" if revised else "p4-letter-a")).out


DOCUMENTS = {
    "c01-graphics": c01_graphics,
    "c02-text": c02_text,
    "c03-pages": c03_pages,
    "c04-fonts": c04_fonts,
    "c05-images": c05_images,
    "c06-forms": c06_forms,
    "c07-annotations": c07_annotations,
    "c08-xref-streams": c08_xref_streams,
    "c09-cr-line-endings": c09_cr_line_endings,
    "c10-scan-anomalies": c10_scan_anomalies,
    "c11-optional-content": c11_optional_content,
    "c12-table": c12_table,
    "p1-ragged": lambda: paragraph_page(False),
    "p1-justified": lambda: paragraph_page(True),
    "p2-watermark-background": lambda: watermark_page(False),
    "p2-watermark-foreground": lambda: watermark_page(True),
    "p3-update-once": lambda: updated_document(1),
    "p3-update-twice": lambda: updated_document(2),
    "p4-letter-a": lambda: letter(False),
    "p4-letter-b": lambda: letter(True),
    "c13-double-quote": c13_double_quote,
    "c14-extgstate": c14_extgstate,
}

if __name__ == "__main__":
    if sys.argv[1:] == ["--check"]:
        different = [name for name, build in DOCUMENTS.items()
                     if bytes(build()) != open(os.path.join(HERE, name + ".pdf"), "rb").read()]
        print("%d documents, %d differ from the files on disk %s" % (len(DOCUMENTS), len(different), different))
        sys.exit(1 if different else 0)
    selected = sys.argv[1:] or list(DOCUMENTS)
    for name in selected:
        data = bytes(DOCUMENTS[name]())
        with open(os.path.join(HERE, name + ".pdf"), "wb") as handle:
            handle.write(data)
        print("%-26s %7d bytes" % (name + ".pdf", len(data)))
