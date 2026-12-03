"""Generates the GtPdfi showcase pairs: realistic A/B documents whose differences GtPdfi can explain.

Usage: python make_showcases.py [--mutool <mutool.exe>] [name ...]   (no names: every pair)
       python make_showcases.py [--mutool <mutool.exe>] --check     (regenerates in memory and compares with the files on disk)
Pair 16 needs mutool: --mutool, else the environment variable GTPDFI_MUTOOL, else mutool on the PATH (in a plain GT install:
<image directory>/libraries-extra/mutool-1.24.2/mutool.exe).

Every PDF is written byte by byte (spec/corpus/corpuslib.py: values, deflate, fonts), with fixed dates and IDs and no randomness.
Pair 16 is laid out by MuPDF (mutool run story_writer.js), which is deterministic too. Texts, names, images and logos are invented
for these files; the fonts are the standard 14 by name and subsets of Source Sans Pro (SIL Open Font License 1.1), made in
memory by spec/corpus/subset_fonts.py from the unmodified fonts in spec/corpus/fonts/.
"""
import math
import os
import shutil
import subprocess
import sys
import tempfile

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "spec", "corpus"))
import subset_fonts
from corpuslib import (N, Ref, Stream, PdfFile, deflate, flate, info, xmp, document_id, std14_widths, text_width, literal,
                       object_stream, icc_rgb_profile, TrueTypeFont, to_unicode_cmap)

MUTOOL = os.environ.get("GTPDFI_MUTOOL") or shutil.which("mutool")
SHOWCASE_CHARACTERS = ("".join(chr(c) for c in range(0x20, 0x7F)) + "".join(chr(c) for c in range(0xA0, 0x100)) +
                       "‘’‚“”„–—…•€œŒ")
SANS = TrueTypeFont(subset_fonts.subset_font("Source Sans Pro regular.ttf", SHOWCASE_CHARACTERS))
SANS_BOLD = TrueTypeFont(subset_fonts.subset_font("Source Sans Pro 700.ttf", SHOWCASE_CHARACTERS))
A5 = [0, 0, 420, 595]
PRODUCER = "Office Writer 4.2"


# ------------------------------------------------------------------------------------------------------------- building blocks

class Objects:
    def __init__(self):
        self.table, self.next = {}, 1

    def add(self, value=None):
        num = self.next
        self.next += 1
        self.table[num] = value
        return Ref(num)

    def set(self, ref, value):
        self.table[ref.num] = value


def s(text):
    return literal(text).decode("latin1")


def content(lines):
    return "\n".join(lines).encode("latin1") + b"\n"


class Doc:
    """One document: pages with their content and resources, written with a classic xref or with object streams."""

    def __init__(self, label, title, created, modified=None, producer=PRODUCER):
        self.o, self.label = Objects(), label
        self.catalog, self.pages, self.kids = self.o.add(), self.o.add(), []
        self.std_fonts = {}
        self.info = info(title, created, modified or created, Producer=producer)
        self.metadata = None

    def std(self, name):
        if name not in self.std_fonts:
            self.std_fonts[name] = self.o.add({"Type": N("Font"), "Subtype": N("Type1"), "BaseFont": N(name),
                                               "Encoding": N("WinAnsiEncoding"), "FirstChar": 32, "LastChar": 255,
                                               "Widths": std14_widths(name)})
        return self.std_fonts[name]

    def add(self, value):
        return self.o.add(value)

    def page(self, lines, resources, mediabox=A5, compress=True):
        data = content(lines)
        stream = flate({}, data) if compress else Stream({}, data)
        self.kids.append(self.o.add({"Type": N("Page"), "Parent": self.pages, "MediaBox": mediabox, "Resources": resources,
                                     "Contents": self.o.add(stream)}))

    def with_xmp(self, created, modified, producer=PRODUCER):
        self.metadata = (created, modified, producer)

    def finish(self, object_streams=False, ident=None):
        o = self.o
        o.set(self.pages, {"Type": N("Pages"), "Kids": self.kids, "Count": len(self.kids)})
        catalog = {"Type": N("Catalog"), "Pages": self.pages}
        if self.metadata:
            created, modified, producer = self.metadata
            packet = xmp(self.info["Title"], created, modified).replace(b"GtPdfi corpus generator (make_corpus.py)",
                                                                        producer.encode()).replace(b"GtPdfi corpus generator",
                                                                                                   b"Showcase author")
            catalog["Metadata"] = o.add(Stream({"Type": N("Metadata"), "Subtype": N("XML")}, packet))
        o.set(self.catalog, catalog)
        entries = dict(self.info)
        entries["Author"] = "Showcase author"
        entries["Creator"] = PRODUCER.split(" ")[0] + " " + PRODUCER.split(" ")[1]
        info_ref = o.add(entries)
        identifier = ident or document_id(self.label)
        trailer = {"Size": o.next, "Root": self.catalog, "Info": info_ref, "ID": [document_id(self.label.rsplit("-", 1)[0]),
                                                                                    identifier]}
        if not object_streams:
            f = PdfFile("1.6")
            f.objects(o.table)
            f.xref_table(list(o.table), trailer)
            return bytes(f.out)
        f = PdfFile("1.6")
        members = [(num, value) for num, value in sorted(o.table.items()) if not isinstance(value, Stream)]
        stream_num, xref_num = o.next, o.next + 1
        entries = {0: (0, 0, 255)}
        for num, value in sorted(o.table.items()):
            if isinstance(value, Stream):
                f.obj(num, value)
                entries[num] = (1, f.offsets[num][0], 0)
        data, first = object_stream(members)
        f.obj(stream_num, flate({"Type": N("ObjStm"), "N": len(members), "First": first}, data))
        entries[stream_num] = (1, f.offsets[stream_num][0], 0)
        for index, (num, _) in enumerate(members):
            entries[num] = (2, stream_num, index)
        trailer["Size"] = xref_num + 1
        f.xref_stream(xref_num, entries, trailer)
        return bytes(f.out)


class Type0:
    """An embedded Source Sans Pro subset as a Type0 font with Identity-H (2-byte glyph ids), /W and a ToUnicode CMap."""

    def __init__(self, doc, ttf, tag, texts):
        self.ttf = ttf
        chars = sorted(set("".join(texts)))
        gids = sorted({ttf.gid(c) for c in chars})
        name = tag + "+" + ttf.postscript_name
        widths, groups = {ttf.gid(c): ttf.width(c) for c in chars}, []
        for gid in gids:
            if groups and groups[-1][0] + len(groups[-1][1]) == gid:
                groups[-1][1].append(widths[gid])
            else:
                groups.append((gid, [widths[gid]]))
        font_file = doc.add(ttf.font_file())
        descendant = doc.add({"Type": N("Font"), "Subtype": N("CIDFontType2"), "BaseFont": N(name),
                              "CIDSystemInfo": {"Registry": "Adobe", "Ordering": "Identity", "Supplement": 0},
                              "FontDescriptor": doc.add(ttf.descriptor(name, font_file)), "DW": 1000,
                              "W": [x for first, ws in groups for x in (first, ws)], "CIDToGIDMap": N("Identity")})
        self.ref = doc.add({"Type": N("Font"), "Subtype": N("Type0"), "BaseFont": N(name), "Encoding": N("Identity-H"),
                            "DescendantFonts": [descendant],
                            "ToUnicode": doc.add(flate({}, to_unicode_cmap("Identity-UCS", [(b"\x00\x00", b"\xff\xff")],
                                                                           {ttf.gid(c).to_bytes(2, "big"): c for c in chars})))})

    def code(self, text):
        return "<" + "".join("%04X" % self.ttf.gid(c) for c in text) + ">"

    def width(self, text, size):
        return sum(self.ttf.width(c) for c in text) * size / 1000


def simple_truetype(doc, ttf, name):
    widths = []
    for code in range(32, 256):
        try:
            char = bytes([code]).decode("cp1252")
        except UnicodeDecodeError:
            char = None
        widths.append(ttf.width(char) if char is not None and ord(char) in ttf.cmap else 0)
    font_file = doc.add(ttf.font_file())
    return doc.add({"Type": N("Font"), "Subtype": N("TrueType"), "BaseFont": N(name), "FirstChar": 32, "LastChar": 255,
                    "Widths": widths, "Encoding": N("WinAnsiEncoding"), "FontDescriptor": doc.add(ttf.descriptor(name, font_file))})


def truetype_width(ttf, text, size):
    return sum(ttf.width(c) for c in text) * size / 1000


def wrap(measure, words, line_width, space):
    lines, current, current_width = [], [], 0
    for word in words:
        width = measure(word)
        if current and current_width + space + width > line_width:
            lines.append(current)
            current, current_width = [], 0
        current_width += (space if current else 0) + width
        current.append(word)
    if current:
        lines.append(current)
    return lines


def paragraph_lines(font, text, size, line_width):
    return [" ".join(line) for line in wrap(lambda w: text_width(font, w, size), text.split(), line_width,
                                            text_width(font, " ", size))]


def text_block(font_resource, size, leading, x, y, lines, colour=None):
    out = ["BT /%s %s Tf %s TL" % (font_resource, fmt(size), fmt(leading))]
    if colour:
        out.append(colour)
    out.append("%s %s Td %s Tj" % (fmt(x), fmt(y), s(lines[0])))
    out += ["T* %s Tj" % s(line) for line in lines[1:]]
    out.append("ET")
    return out


def fmt(value, digits=3):
    text = ("%." + str(digits) + "f") % value
    text = text.rstrip("0").rstrip(".") if "." in text else text
    return "0" if text in ("-0", "") else text


# ------------------------------------------------------------------------------------------------------------- images

def stamp_curve(width, height, points, radius):
    ink = [[0.0] * width for _ in range(height)]
    for px, py, r in points:
        px, py = round(px * 64) / 64, round(py * 64) / 64
        for y in range(max(0, int(py - r - 2)), min(height, int(py + r + 3))):
            for x in range(max(0, int(px - r - 2)), min(width, int(px + r + 3))):
                coverage = min(1.0, max(0.0, r + 0.5 - math.hypot(x + 0.5 - px, y + 0.5 - py)))
                if coverage > ink[y][x]:
                    ink[y][x] = coverage
    return ink


def signature(width, height, loops, slant, flourish, levels, ink_rgb):
    """A synthetic hand-written signature: a looping pen stroke (prolate cycloid) with varying pen width and an underline
    flourish, quantized to `levels` shades of one ink colour. Answers (index bytes, palette bytes)."""
    points, steps = [], 2400
    for i in range(steps):
        t = i / steps
        x = width * (0.06 + 0.80 * t) + height * 0.16 * math.cos(2 * math.pi * loops * t) - slant * height * 0.2 * math.sin(math.pi * t)
        y = height * (0.42 - 0.22 * math.sin(2 * math.pi * loops * t) * (0.6 + 0.4 * math.sin(3 * math.pi * t)) - 0.08 * t)
        points.append((x, y, 1.0 + 0.6 * abs(math.sin(5 * math.pi * t))))
    for i in range(700):
        t = i / 700
        x = width * (0.10 + 0.84 * t)
        y = height * (0.80 + flourish * math.sin(math.pi * t) - 0.05 * t)
        points.append((x, y, 0.7 + 0.5 * math.sin(math.pi * t)))
    ink = stamp_curve(width, height, points, 2)
    pixels = bytes(int(round(ink[y][x] * (levels - 1))) for y in range(height) for x in range(width))
    palette = bytes(int(round(255 + (c - 255) * k / (levels - 1))) for k in range(levels) for c in ink_rgb)
    return pixels, palette


def logo(width, height, shape, rgb):
    """A generated logo: a filled shape in `rgb` with a white motif, as RGB bytes."""
    out = bytearray()
    for y in range(height):
        for x in range(width):
            u, v = (x + 0.5) / width, (y + 0.5) / height
            if shape == "circle":
                inside = (u - 0.5) ** 2 + (v - 0.5) ** 2 < 0.22
                motif = abs(v - 0.5 - 0.18 * math.sin(6 * u)) < 0.07
            else:
                inside = 0.06 < u < 0.94 and 0.08 < v < 0.92
                motif = abs(v - 0.55 - 0.15 * math.sin(9 * u)) < 0.06 or (u - 0.25) ** 2 + (v - 0.3) ** 2 < 0.01
            out += bytes(rgb) if inside and not motif else b"\xff\xff\xff"
    return bytes(out)


# ------------------------------------------------------------------------------------------------------------- 01 signature

LETTER_BODY = [
    "Thank you for your letter of 12 January about the use of the community hall for the spring concert.",
    "We are glad to confirm the booking for Saturday, 14 March, from 2 pm to 10 pm. The hall will be heated from noon, the "
    "piano has been tuned and the stage lights were checked last week.",
    "Please return the keys to the caretaker by Sunday at 11 am. If you need extra chairs, let us know by 7 March so that we "
    "can bring them from the storage room.",
]


def letter_head(doc):
    return {"Font": {"F1": doc.std("Helvetica"), "F2": doc.std("Helvetica-Bold")}}


def letter_lines(body=LETTER_BODY, date="20 January 2026", recipient=("Ms R. Lindqvist", "4 Orchard Lane", "Millbrook"),
                 recipient_at=(50, 470), sender_lines=("Hillside Community Hall", "1 Market Street, Millbrook")):
    lines = text_block("F2", 12, 14, 50, 540, [sender_lines[0]]) + text_block("F1", 8, 10, 50, 526, [sender_lines[1]])
    lines += text_block("F1", 10, 12.5, recipient_at[0], recipient_at[1], list(recipient))
    lines += text_block("F1", 10, 12.5, 290, 420, [date])
    y = 390
    lines += text_block("F1", 10, 13, 50, y, ["Dear Ms Lindqvist,"])
    y -= 24
    for paragraph in body:
        wrapped = paragraph_lines("Helvetica", paragraph, 10, 320)
        lines += text_block("F1", 10, 13, 50, y, wrapped)
        y -= 13 * len(wrapped) + 8
    lines += text_block("F1", 10, 13, 50, y - 4, ["Kind regards,"])
    return lines, y - 4


def signature_letter(variant):
    doc = Doc("01-signature-replaced-" + variant, "Booking confirmation", "D:20260120101500Z",
              "D:20260120101500Z" if variant == "a" else "D:20260121083000Z")
    if variant == "a":
        width, height, loops, slant, flourish, levels, ink, place = 160, 56, 5, 0.6, 0.05, 16, (20, 40, 120), (120, 42)
    else:
        width, height, loops, slant, flourish, levels, ink, place = 210, 64, 7, 1.0, -0.06, 12, (10, 30, 90), (150, 46)
    pixels, palette = signature(width, height, loops, slant, flourish, levels, ink)
    lookup = doc.add(Stream({}, palette))
    image = doc.add(flate({"Type": N("XObject"), "Subtype": N("Image"), "Width": width, "Height": height,
                           "ColorSpace": [N("Indexed"), N("DeviceRGB"), levels - 1, lookup], "BitsPerComponent": 8}, pixels))
    lines, y = letter_lines()
    lines.append("q %s 0 0 %s 50 %s cm /Sig Do Q" % (fmt(place[0]), fmt(place[1]), fmt(y - 52)))
    lines += text_block("F1", 10, 13, 50, y - 66, ["Anna Berglund", "Bookings"])
    resources = letter_head(doc)
    resources["XObject"] = {"Sig": image}
    doc.page(lines, resources)
    return doc.finish()


# ------------------------------------------------------------------------------------------------------------- 02, 03 per-word layout

def per_word_layout(font, size, leading, x0, y0, line_width, paragraphs, tj, measure, extras=None):
    """Each word placed by its own Tm and shown by its own TJ; lines justified (the last line of a paragraph is not).
    tj(word) answers the TJ array, measure(word) its width; extras maps a word to operations emitted after it."""
    ops, y = [], y0
    space = font.width(" ", size)
    for paragraph in paragraphs:
        lines = wrap(measure, paragraph, line_width, space)
        for index, line in enumerate(lines):
            widths = [measure(word) for word in line]
            last = index == len(lines) - 1
            gap = space if last or len(line) == 1 else (line_width - sum(widths)) / (len(line) - 1)
            x = x0
            for word, width in zip(line, widths):
                ops.append("1 0 0 1 %s %s Tm %s TJ" % (fmt(x), fmt(y), tj(word)))
                ops += (extras or {}).get(word, [])
                x += width + gap
            y -= leading
        y -= leading * 0.6
    return ops


FRENCH = [
    "L'association du jardin partagé informe ses membres qu'elle organise, samedi prochain, une journée d'entretien des "
    "parcelles. Chacun est invité à apporter ses outils, mais l'association prêtera aussi des gants et des arrosoirs à ceux "
    "qui n'en ont pas.",
    "L'après-midi, nous installerons l'abri à outils qu'un voisin nous a offert. Il s'agit d'un petit chalet en bois qu'il "
    "faudra monter avec soin ; c'est pourquoi l'aide de quelques bénévoles expérimentés serait la bienvenue.",
    "En cas de pluie, l'entretien sera reporté d'une semaine. N'oubliez pas qu'aujourd'hui encore, l'eau du puits n'est pas "
    "potable : elle sert uniquement à l'arrosage. Pour toute question, adressez-vous à l'accueil de la maison de quartier "
    "jusqu'à vendredi.",
]

APOSTROPHE_KERN = {"left": 14, "right": 32}


def apostrophe_document(variant):
    doc = Doc("02-typographic-apostrophe-" + variant, "Journée d'entretien", "D:20260302090000Z",
              "D:20260302090000Z" if variant == "a" else "D:20260302114500Z")
    paragraphs = [p if variant == "a" else p.replace("'", "\u2019") for p in FRENCH]
    words = [p.split() for p in paragraphs]
    heading = "Journée d'entretien du jardin" if variant == "a" else "Journée d\u2019entretien du jardin"
    font = Type0(doc, SANS, "QFXAPM", FRENCH + [heading, " ", "’"])
    bold = Type0(doc, SANS_BOLD, "QFXAPN", [heading, "'’"])
    size = 10.5

    def tj(word):
        if "\u2019" not in word:
            return "[" + font.code(word) + "]"
        parts, index = [], word.index("\u2019")
        parts.append(font.code(word[:index]))
        parts.append(str(APOSTROPHE_KERN["left"]))
        parts.append(font.code("\u2019"))
        parts.append(str(APOSTROPHE_KERN["right"]))
        if word[index + 1:]:
            parts.append(font.code(word[index + 1:]))
        return "[" + " ".join(parts) + "]"

    def measure(word):
        kern = APOSTROPHE_KERN["left"] + APOSTROPHE_KERN["right"] if "\u2019" in word else 0
        return font.width(word, size) - kern * size / 1000

    lines = ["BT /F2 15 Tf 1 0 0 1 50 530 Tm [" + bold.code(heading) + "] TJ ET",
             "BT /F1 %s Tf" % fmt(size)]
    lines += per_word_layout(font, size, 14, 50, 500, 320, words, tj, measure)
    lines.append("ET")
    doc.page(lines, {"Font": {"F1": font.ref, "F2": bold.ref}})
    return doc.finish()


GERMAN = [
    "Ab dem 1. April stehen im Innenhof zwölf neue Fahrradbügel zur Verfügung. Nach §\u00a012 der Hausordnung dürfen "
    "Fahrräder von diesem Tag an nicht mehr im Treppenhaus oder im Kellergang abgestellt werden, weil sie dort die "
    "Fluchtwege versperren.",
    "Fahrräder, die nach dem 15. April noch im Treppenhaus stehen, werden markiert und nach zwei Wochen in den Abstellraum "
    "neben der Waschküche gebracht. Anhänger und Lastenräder finden unter dem Vordach an der Nordseite Platz.",
    "Fragen zu den neuen Stellplätzen beantwortet die Hausverwaltung in ihrer Sprechstunde am Donnerstag zwischen 17 und 19 Uhr.",
]


def no_break_space_document(variant):
    doc = Doc("03-no-break-space-" + variant, "Neue Fahrradstellplätze", "D:20260310080000Z",
              "D:20260310080000Z" if variant == "b" else "D:20260311151000Z")
    paragraphs = [p.split(" ") for p in GERMAN]
    if variant == "a":
        paragraphs = [[part for word in p for part in word.split("\u00a0")] for p in paragraphs]
    heading = "Neue Fahrradstellplätze im Hof"
    font = Type0(doc, SANS, "DEBRKA", GERMAN + [" ", heading])
    bold = Type0(doc, SANS_BOLD, "DEBRKB", [heading])
    size = 10.5
    extras = {"§": ["[] TJ", "<> '"]} if variant == "a" else {}
    lines = ["BT /F2 15 Tf 14 TL 1 0 0 1 50 530 Tm [" + bold.code(heading) + "] TJ ET", "BT /F1 %s Tf 14 TL" % fmt(size)]
    lines += per_word_layout(font, size, 14, 50, 500, 320, paragraphs, lambda w: "[" + font.code(w) + "]",
                             lambda w: font.width(w, size), extras)
    lines.append("ET")
    doc.page(lines, {"Font": {"F1": font.ref, "F2": bold.ref}})
    return doc.finish()


# ------------------------------------------------------------------------------------------------------------- 04 typo, 09 address

def typo_letter(variant):
    doc = Doc("04-typo-fix-" + variant, "Booking confirmation", "D:20260120101500Z",
              "D:20260120101500Z" if variant == "a" else "D:20260120103000Z")
    body = list(LETTER_BODY)
    if variant == "a":
        body[2] = body[2].replace("caretaker", "caretkaer")
    lines, y = letter_lines(body)
    lines += text_block("F1", 10, 13, 50, y - 60, ["Anna Berglund", "Bookings"])
    doc.page(lines, letter_head(doc))
    return doc.finish()


def address_letter(variant):
    doc = Doc("09-address-moved-" + variant, "Booking confirmation", "D:20260120101500Z",
              "D:20260120101500Z" if variant == "a" else "D:20260122090000Z")
    lines, y = letter_lines(recipient_at=(50, 470) if variant == "a" else (250, 482))
    lines += text_block("F1", 10, 13, 50, y - 60, ["Anna Berglund", "Bookings"])
    footer = ["q 0.6 G 0.5 w 50 40 m 370 40 l S Q"] + text_block("F1", 7, 9, 50, 30, [
        "Hillside Community Hall, 1 Market Street, Millbrook. Open Monday to Friday, 9 am to 5 pm."])
    lines = lines + footer if variant == "a" else footer + lines
    doc.page(lines, letter_head(doc))
    return doc.finish()


# ------------------------------------------------------------------------------------------------------------- 05 statement

STATEMENT_A = [("02.02.2026", "Opening balance", "", "1,250.00"), ("05.02.2026", "Membership fees", "+ 480.00", "1,730.00"),
               ("09.02.2026", "Hall heating", "- 96.40", "1,633.60"), ("16.02.2026", "Printing of programmes", "- 58.00", "1,575.60"),
               ("23.02.2026", "Donation", "+ 150.00", "1,725.60"), ("27.02.2026", "Piano tuning", "- 85.00", "1,640.60")]
STATEMENT_B = [("02.03.2026", "Opening balance", "", "1,640.60"), ("04.03.2026", "Membership fees", "+ 1,120.00", "2,760.60"),
               ("09.03.2026", "Hall heating", "- 104.75", "2,655.85"), ("16.03.2026", "Printing of programmes", "- 58.00", "2,597.85"),
               ("23.03.2026", "Donation", "+ 75.00", "2,672.85"), ("30.03.2026", "Piano tuning", "- 85.00", "2,587.85")]


def statement(variant):
    rows = STATEMENT_A if variant == "a" else STATEMENT_B
    month = "February 2026" if variant == "a" else "March 2026"
    doc = Doc("05-statement-figures-" + variant, "Monthly statement", "D:20260301070000Z" if variant == "a" else "D:20260401070000Z")
    lines = text_block("F2", 13, 15, 50, 540, ["Monthly statement, " + month])
    lines += text_block("F1", 9, 11, 50, 522, ["Hillside Community Hall, account 2041-77"])
    lines.append("q 0.2 0.3 0.5 rg 50 480 320 18 re f Q")
    columns = [(50, "l", "Date"), (112, "l", "Description"), (300, "r", "Amount"), (366, "r", "Balance")]
    lines.append("BT /F2 9 Tf 1 g")
    for x, align, title in columns:
        lines.append("1 0 0 1 %s 486 Tm %s Tj" % (fmt(x if align == "l" else x - text_width("Helvetica-Bold", title, 9)), s(title)))
    lines.append("ET")
    lines.append("BT /F1 9 Tf 0 g")
    for index, row in enumerate(rows):
        y = 466 - 18 * index
        for (x, align, _), cell in zip(columns, row):
            if cell:
                lines.append("1 0 0 1 %s %s Tm %s Tj" % (fmt(x if align == "l" else x - text_width("Helvetica", cell, 9)), fmt(y), s(cell)))
    lines.append("ET")
    lines.append("q 0.6 G 0.5 w 50 %s m 370 %s l S Q" % (fmt(456 - 18 * (len(rows) - 1)), fmt(456 - 18 * (len(rows) - 1))))
    closing = rows[-1][3]
    lines.append("BT /F2 9 Tf 1 0 0 1 %s %s Tm %s Tj ET" % (fmt(366 - text_width("Helvetica-Bold", "Closing balance " + closing, 9)),
                                                           fmt(440 - 18 * (len(rows) - 1)), s("Closing balance " + closing)))
    doc.page(lines, letter_head(doc))
    return doc.finish()


# ------------------------------------------------------------------------------------------------------------- 06 new page

GUIDE = [
    "The community hall can be booked by members and by local groups for meetings, rehearsals, courses and family "
    "celebrations. Bookings are confirmed in writing; a booking is only valid once the confirmation has been sent.",
    "The main room seats up to eighty people. Tables and chairs are stored in the room behind the stage and must be put back "
    "after use. The kitchen may be used for preparing light meals and drinks.",
    "Noise must be kept to a reasonable level after 10 pm, and the windows facing the street must be closed during music "
    "rehearsals. Smoking is not allowed anywhere in the building or on the terrace.",
    "Please report any damage to the caretaker on the day it happens. Small repairs are carried out by the hall's volunteers; "
    "larger repairs are charged at cost.",
    "The hall is cleaned every Monday morning. Groups that use the hall during the week are asked to sweep the floor and "
    "take their rubbish with them.",
    "Keys are handed out by the caretaker against a signature and must be returned by noon on the day after the booking.",
    "Groups that want to hang posters or decorations may use the rails along the walls; tape and pins must not be used on "
    "the painted surfaces.",
]
GUIDE_INSERT = ("Since January, a portable induction loop is available for events with speakers. It can be borrowed free of "
                "charge from the caretaker and is connected to the sound system in a few minutes; please ask for it when "
                "you book the hall.")


def guide(variant):
    paragraphs = list(GUIDE)
    if variant == "b":
        paragraphs.insert(2, GUIDE_INSERT)
    doc = Doc("06-paragraph-new-page-" + variant, "Using the community hall", "D:20260105090000Z",
              "D:20260105090000Z" if variant == "a" else "D:20260210160000Z")
    pages, lines, y = [], text_block("F2", 14, 16, 50, 540, ["Using the community hall"]), 510
    for paragraph in paragraphs:
        wrapped = paragraph_lines("Helvetica", paragraph, 11, 320)
        height = 15 * len(wrapped)
        if y - height < 70:
            pages.append(lines)
            lines, y = [], 545
        lines += text_block("F1", 11, 15, 50, y, wrapped)
        y -= height + 10
    pages.append(lines)
    for number, page_lines in enumerate(pages, 1):
        footer = text_block("F1", 8, 10, 330, 30, ["Page %d of %d" % (number, len(pages))])
        doc.page(page_lines + footer, letter_head(doc))
    return doc.finish()


# ------------------------------------------------------------------------------------------------------------- 07 list item removed

CHECKLIST = ["Switch off the stage lights and the sound system.", "Close all windows, including the ones in the kitchen.",
             "Empty the coffee machine and rinse the jugs.", "Put the tables and chairs back into the storage room.",
             "Check that the emergency exits are not blocked.", "Lock the front door and drop the keys at the caretaker's."]


def checklist(variant):
    items = list(CHECKLIST) if variant == "a" else CHECKLIST[:2] + CHECKLIST[3:]
    doc = Doc("07-list-item-removed-" + variant, "Before you leave", "D:20260115090000Z",
              "D:20260115090000Z" if variant == "a" else "D:20260301100000Z")
    lines = text_block("F2", 14, 16, 50, 540, ["Before you leave the hall"])
    lines += text_block("F1", 10, 13, 50, 515, ["Please go through this list at the end of every booking."])
    for index, item in enumerate(items):
        y = 485 - 22 * index
        lines += ["BT /F2 10 Tf 60 %s Td %s Tj ET" % (fmt(y), s("%d." % (index + 1))),
                  "BT /F1 10 Tf 78 %s Td %s Tj ET" % (fmt(y), s(item))]
    doc.page(lines, letter_head(doc))
    return doc.finish()


# ------------------------------------------------------------------------------------------------------------- 08 rebranding

def rebranded(variant):
    doc = Doc("08-rebranding-" + variant, "Spring programme", "D:20260201090000Z",
              "D:20260201090000Z" if variant == "a" else "D:20260315090000Z")
    resources = letter_head(doc)
    if variant == "a":
        width, height, pixels = 64, 64, logo(64, 64, "circle", (30, 70, 160))
        place, heading_font, heading_size, colour = "48 0 0 48 50 520 cm", "F2", 16, "0.12 0.27 0.63 rg"
    else:
        width, height, pixels = 96, 60, logo(96, 60, "banner", (20, 120, 90))
        place, heading_font, heading_size, colour = "72 0 0 45 50 522 cm", "F3", 19, "0.08 0.47 0.35 rg"
        resources["Font"]["F3"] = simple_truetype(doc, SANS_BOLD, SANS_BOLD.postscript_name)
    resources["XObject"] = {"Logo": doc.add(flate({"Type": N("XObject"), "Subtype": N("Image"), "Width": width, "Height": height,
                                                  "ColorSpace": N("DeviceRGB"), "BitsPerComponent": 8}, pixels))}
    lines = ["q %s /Logo Do Q" % place]
    lines += ["q"] + text_block(heading_font, heading_size, 18, 140, 538, ["Spring programme"], colour) + ["Q"]
    lines += text_block("F1", 9, 11, 140, 524, ["Hillside Community Hall"])
    events = [("14 March", "Spring concert of the town choir"), ("28 March", "Repair café: bring a broken lamp or toaster"),
              ("4 April", "Children's theatre afternoon"), ("18 April", "Seed swap and gardening talk")]
    for index, (date, title) in enumerate(events):
        y = 470 - 30 * index
        lines += ["q"] + text_block(heading_font if variant == "b" else "F2", 11, 13, 50, y, [date], colour) + ["Q"]
        lines += text_block("F1", 11, 13, 130, y, [title])
    doc.page(lines, resources)
    return doc.finish()


# ------------------------------------------------------------------------------------------------------------- technical pairs

NOTICE = [
    "The reading room on the first floor will be closed from 6 to 10 April while the floor is being renewed. During these "
    "days, newspapers and magazines can be read in the café on the ground floor.",
    "Books reserved before 6 April can be collected at the main desk as usual. The study tables will be available again on "
    "Saturday, 11 April, from 9 am.",
]


def notice_lines(digits=3):
    lines = text_block("F2", 14, 16, 50, 540, ["Reading room closed for renovation"])
    y = 510
    for paragraph in NOTICE:
        wrapped = paragraph_lines("Helvetica", paragraph, 10.5, 320)
        lines += text_block("F1", 10.5, 14, 50, y, wrapped)
        y -= 14 * len(wrapped) + 10
    lines += ["q 0.5 G 0.5 w 50 %s m 370 %s l S Q" % (fmt(y, digits), fmt(y, digits))]
    lines += text_block("F1", 9, 11, 50, y - 16, ["Town library, 3 Bridge Road"])
    return lines


def resaved(variant):
    doc = Doc("10-resaved-compressed-" + variant, "Reading room closed", "D:20260320090000Z", "D:20260320090000Z")
    doc.page(notice_lines(), letter_head(doc), compress=variant == "b")
    return doc.finish(object_streams=variant == "b", ident=document_id("10-resaved-compressed-a"))


KERNING = {"AV": 70, "AW": 60, "AT": 90, "Av": 40, "Te": 70, "To": 80, "Ta": 80, "Tr": 50, "Va": 70, "Vo": 80, "Wa": 50,
           "Yo": 100, "LT": 110, "ry": 20, "y,": 50, "r.": 40, "y.": 50, "We": 40, "Fo": 30}
KERNED_TEXT = ["Today: AVA Workshop at the Town Hall", "Tomorrow: Yoga, Waltz and Volleyball for all ages",
               "Wednesday: LTA Tennis taster, Fox Trot and Tea dance", "Venue: Avon Valley Park, entry free."]


def kerned(variant):
    doc = Doc("11-kerning-tj-" + variant, "Week programme", "D:20260402090000Z", "D:20260402090000Z",
              producer=PRODUCER if variant == "a" else "Office Writer 5.0")
    lines = ["BT /F2 13 Tf 50 540 Td (Week programme) Tj ET", "BT /F1 11 Tf 16 TL 50 510 Td"]
    for index, text in enumerate(KERNED_TEXT):
        prefix = "" if index == 0 else "T* "
        if variant == "a":
            lines.append(prefix + s(text) + " Tj")
            continue
        parts, start = [], 0
        for i in range(1, len(text)):
            if text[i - 1:i + 1] in KERNING:
                parts += [s(text[start:i]), str(KERNING[text[i - 1:i + 1]])]
                start = i
        parts.append(s(text[start:]))
        lines.append(prefix + "[" + " ".join(parts) + "] TJ")
    lines.append("ET")
    doc.page(lines, letter_head(doc))
    return doc.finish(ident=document_id("11-kerning-tj-a"))


def font_embedding(variant):
    doc = Doc("12-font-subset-" + variant, "Reading room closed", "D:20260320090000Z", "D:20260320090000Z",
              producer=PRODUCER if variant == "a" else "Office Writer 5.0")
    texts = ["Reading room closed for renovation"] + NOTICE
    size = 10.5
    if variant == "a":
        regular = simple_truetype(doc, SANS, SANS.postscript_name)
        code = s
    else:
        data, _ = subset_fonts.subset(SANS.data, "".join(sorted(set("".join(texts) + " "))))
        minimal = TrueTypeFont(data)
        type0 = Type0(doc, minimal, "KQWRTZ", texts + [" "])
        regular = type0.ref
        code = type0.code
    lines = ["BT /F1 14 Tf 50 540 Td %s Tj ET" % code(texts[0])]
    y = 510
    for paragraph in NOTICE:
        wrapped = [" ".join(line) for line in wrap(lambda w: truetype_width(SANS, w, size), paragraph.split(), 320,
                                                   truetype_width(SANS, " ", size))]
        lines.append("BT /F1 %s Tf 14 TL 50 %s Td %s Tj" % (fmt(size), fmt(y), code(wrapped[0])))
        lines += ["T* %s Tj" % code(line) for line in wrapped[1:]]
        lines.append("ET")
        y -= 14 * len(wrapped) + 10
    doc.page(lines, {"Font": {"F1": regular}})
    return doc.finish(ident=document_id("12-font-subset-a"))


def metadata_only(variant):
    created, modified = ("D:20260320090000Z", "D:20260320090000Z") if variant == "a" else ("D:20260327141500Z", "D:20260327141500Z")
    producer = PRODUCER if variant == "a" else "Print Server 2.1 (PDF export)"
    doc = Doc("14-metadata-only-" + variant, "Reading room closed", created, modified, producer=producer)
    doc.with_xmp(created[2:6] + "-" + created[6:8] + "-" + created[8:10] + "T09:00:00Z",
                 modified[2:6] + "-" + modified[6:8] + "-" + modified[8:10] + "T09:00:00Z", producer)
    doc.page(notice_lines(), letter_head(doc))
    return doc.finish()


def precision(variant):
    digits = 2 if variant == "a" else 4
    doc = Doc("13-number-precision-" + variant, "Opening hours", "D:20260320090000Z", "D:20260320090000Z",
              producer=PRODUCER if variant == "a" else "Office Writer 5.0")
    lines = []
    title = "Opening hours from 1 April"
    lines.append("BT /F2 15 Tf %s 540 Td %s Tj ET" % (fmt(210 - text_width("Helvetica-Bold", title, 15) / 2, digits), s(title)))
    rows = [("Monday", "closed"), ("Tuesday to Friday", "10 am to 7 pm"), ("Saturday", "10 am to 4 pm"), ("Sunday", "noon to 4 pm")]
    for index, (day, hours) in enumerate(rows):
        y = 500 - 19.37 * index
        lines.append("BT /F1 11 Tf 80 %s Td %s Tj %s 0 Td %s Tj ET" % (
            fmt(y, digits), s(day), fmt(260 - text_width("Helvetica", hours, 11) - 80, digits), s(hours)))
    text = ("During the school holidays the library also opens on Monday afternoons, from 1 pm to 5 pm, for the reading club "
            "and for returning books.")
    wrapped = paragraph_lines("Helvetica", text, 10.5, 300)
    lines.append("BT /F1 10.5 Tf 14.2 TL 60 400 Td")
    for index, line in enumerate(wrapped):
        spaces = line.count(" ")
        spacing = 0 if index == len(wrapped) - 1 else (300 - text_width("Helvetica", line, 10.5)) / spaces
        lines.append("%s%s Tw %s Tj" % ("T* " if index else "", fmt(spacing, digits), s(line)))
    lines.append("0 Tw ET")
    lines.append("q 0.4 G 0.75 w 60 %s 300 %s re S Q" % (fmt(540 - 64.333, digits), fmt(-19.37 * 4 - 8.6667, digits)))
    doc.page(lines, letter_head(doc))
    return doc.finish(ident=document_id("13-number-precision-a"))


def colour_space(variant):
    doc = Doc("15-colour-space-" + variant, "Reading room closed", "D:20260320090000Z", "D:20260320090000Z",
              producer=PRODUCER if variant == "a" else "Print Server 2.1 (PDF export)")
    resources = letter_head(doc)
    lines = notice_lines()
    if variant == "a":
        lines = [line.replace("BT /F", "BT 0 0 0 rg /F").replace("q 0.5 G", "q 0 0 0 RG") for line in lines]
    else:
        resources["ColorSpace"] = {"CS0": [N("ICCBased"), doc.add(flate({"N": 3, "Alternate": N("DeviceRGB")},
                                                                         icc_rgb_profile("Showcase RGB")))]}
        lines = [line.replace("BT /F2", "BT /CS0 cs 0 0 0 sc /F2").replace("BT /F1", "BT 0 g /F1").replace("q 0.5 G", "q 0 G")
                 for line in lines]
    doc.page(lines, resources)
    return doc.finish(ident=document_id("15-colour-space-a"))


STORY_PARAGRAPHS = ["The reading room on the first floor will be closed from 6 to 10 April while the floor is being renewed. "
                    "During these days, newspapers and magazines can be read in the café on the ground floor.",
                    "Books reserved before 6 April can be collected at the main desk as usual. The study tables will be "
                    "available again on Saturday, 11 April, from 9 am."]


def other_writer(variant, mutool):
    title = "Reading room closed for renovation"
    if variant == "b":
        if not mutool:
            sys.exit("pair 16 needs mutool: pass --mutool <mutool.exe>, set GTPDFI_MUTOOL or put mutool on the PATH")
        html = ("<html><body><h1>%s</h1>%s</body></html>" % (title, "".join("<p>%s</p>" % p for p in STORY_PARAGRAPHS)))
        folder = tempfile.mkdtemp(prefix="showcase-story-")
        try:
            source, target = os.path.join(folder, "notice.html"), os.path.join(folder, "notice.pdf")
            with open(source, "w", encoding="utf-8") as handle:
                handle.write(html)
            for name, font in (("SourceSansPro-Regular.showcase.ttf", SANS), ("SourceSansPro-Bold.showcase.ttf", SANS_BOLD)):
                with open(os.path.join(folder, name), "wb") as handle:
                    handle.write(font.data)
            subprocess.run([mutool, "run", os.path.join(HERE, "story_writer.js"), source, target, "420", "595", "50", folder],
                           check=True, capture_output=True)
            return open(target, "rb").read()
        finally:
            for name in os.listdir(folder):
                os.remove(os.path.join(folder, name))
            os.rmdir(folder)
    doc = Doc("16-other-writer-a", title, "D:20260320090000Z")
    regular, bold = simple_truetype(doc, SANS, SANS.postscript_name), simple_truetype(doc, SANS_BOLD, SANS_BOLD.postscript_name)
    lines = ["BT /F2 15 Tf 50 530 Td %s Tj ET" % s(title)]
    y = 505
    for paragraph in STORY_PARAGRAPHS:
        wrapped = [" ".join(line) for line in wrap(lambda w: truetype_width(SANS, w, 10), paragraph.split(), 320,
                                                   truetype_width(SANS, " ", 10))]
        lines.append("BT /F1 10 Tf 12.5 TL 50 %s Td" % fmt(y))
        for index, line in enumerate(wrapped):
            spacing = 0 if index == len(wrapped) - 1 else (320 - truetype_width(SANS, line, 10)) / line.count(" ")
            lines.append("%s%s Tw %s Tj" % ("T* " if index else "", fmt(spacing), s(line)))
        lines.append("0 Tw ET")
        y -= 12.5 * len(wrapped) + 6
    doc.page(lines, {"Font": {"F1": regular, "F2": bold}})
    return doc.finish()


PAIRS = {
    "01-signature-replaced": signature_letter,
    "02-typographic-apostrophe": apostrophe_document,
    "03-no-break-space": no_break_space_document,
    "04-typo-fix": typo_letter,
    "05-statement-figures": statement,
    "06-paragraph-new-page": guide,
    "07-list-item-removed": checklist,
    "08-rebranding": rebranded,
    "09-address-moved": address_letter,
    "10-resaved-compressed": resaved,
    "11-kerning-tj": kerned,
    "12-font-subset": font_embedding,
    "13-number-precision": precision,
    "14-metadata-only": metadata_only,
    "15-colour-space": colour_space,
    "16-other-writer": other_writer,
}


def build(name, variant, mutool):
    builder = PAIRS[name]
    return builder(variant, mutool) if name == "16-other-writer" else builder(variant)


if __name__ == "__main__":
    arguments = sys.argv[1:]
    mutool = MUTOOL
    if arguments[:1] == ["--mutool"]:
        mutool, arguments = arguments[1], arguments[2:]
    if arguments == ["--check"]:
        different = [name + "-" + v for name in PAIRS for v in "ab"
                     if build(name, v, mutool) != open(os.path.join(HERE, "%s-%s.pdf" % (name, v)), "rb").read()]
        print("%d pairs, %d files differ from the files on disk %s" % (len(PAIRS), len(different), different))
        sys.exit(1 if different else 0)
    for name in arguments or list(PAIRS):
        for variant in "ab":
            data = build(name, variant, mutool)
            with open(os.path.join(HERE, "%s-%s.pdf" % (name, variant)), "wb") as handle:
                handle.write(data)
            print("%-34s %7d bytes" % ("%s-%s.pdf" % (name, variant), len(data)))
