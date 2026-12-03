import os
import zlib

FIXTURES = os.path.join(os.path.dirname(os.path.abspath(__file__)), "fixtures")

HELVETICA = b"<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica /Encoding /WinAnsiEncoding >>"


def stream(dictionary, data):
    return b"<< " + dictionary + b" /Length %d >>\nstream\n" % len(data) + data + b"\nendstream"


class Writer:
    def __init__(self, version=b"1.4"):
        self.out = bytearray(b"%PDF-" + version + b"\n%\xe2\xe3\xcf\xd3\n")
        self.offsets = {}

    def obj(self, num, body):
        self.offsets[num] = len(self.out)
        self.out += b"%d 0 obj\n" % num + body + b"\nendobj\n"

    def xref(self, nums, trailer, shift=0):
        start = len(self.out)
        self.out += b"xref\n"
        if 0 in nums:
            ranges = [(0, sorted(nums))]
        else:
            ranges = [(n, [n]) for n in sorted(nums)]
        for first, members in self._subsections(sorted(nums)):
            self.out += b"%d %d\n" % (first, len(members))
            for n in members:
                if n == 0:
                    self.out += b"0000000000 65535 f\r\n"
                else:
                    self.out += b"%010d 00000 n\r\n" % (self.offsets[n] + shift)
        self.out += b"trailer\n" + trailer + b"\nstartxref\n%d\n%%%%EOF\n" % (start + shift)
        return start

    @staticmethod
    def _subsections(nums):
        groups, current = [], []
        for n in nums:
            if current and n != current[-1] + 1:
                groups.append(current)
                current = []
            current.append(n)
        if current:
            groups.append(current)
        return [(g[0], g) for g in groups]


def page_tree(w, contents_ref, resources, annots=b""):
    w.obj(1, b"<< /Type /Catalog /Pages 2 0 R >>")
    w.obj(2, b"<< /Type /Pages /Kids [3 0 R] /Count 1 >>")
    w.obj(3, b"<< /Type /Page /Parent 2 0 R /MediaBox [0 0 200 200] /Resources " + resources +
          b" /Contents " + contents_ref + annots + b" >>")


def minimal():
    w = Writer()
    page_tree(w, b"4 0 R", b"<< >>")
    w.obj(4, stream(b"", b""))
    w.xref([0, 1, 2, 3, 4], b"<< /Size 5 /Root 1 0 R >>")
    return bytes(w.out)


SHAPES_CONTENT = b"q 1 0 0 rg 0 0 1 RG 2 w 20 20 100 50 re b Q\nBT /F1 12 Tf 20 150 Td (Hi) Tj ET"


def shapes_and_text(shift=0):
    w = Writer()
    page_tree(w, b"4 0 R", b"<< /Font << /F1 5 0 R >> >>")
    w.obj(4, stream(b"", SHAPES_CONTENT))
    w.obj(5, HELVETICA)
    w.xref([0, 1, 2, 3, 4, 5], b"<< /Size 6 /Root 1 0 R >>", shift=shift)
    return bytes(w.out)


def incremental_update():
    w = Writer()
    page_tree(w, b"4 0 R", b"<< /Font << /F1 5 0 R >> >>")
    w.obj(4, stream(b"", SHAPES_CONTENT))
    w.obj(5, HELVETICA)
    first_xref = w.xref([0, 1, 2, 3, 4, 5], b"<< /Size 6 /Root 1 0 R >>")
    w.obj(3, b"<< /Type /Page /Parent 2 0 R /MediaBox [0 0 200 200] /Resources << /Font << /F1 5 0 R >> >> /Contents [4 0 R 6 0 R] >>")
    w.obj(6, stream(b"", b"0 g 150 150 30 30 re f"))
    w.xref([3, 6], b"<< /Size 7 /Root 1 0 R /Prev %d >>" % first_xref)
    return bytes(w.out)


def form_and_widget():
    w = Writer()
    w.obj(1, b"<< /Type /Catalog /Pages 2 0 R /AcroForm << /Fields [7 0 R] /DA (/F1 10 Tf 0 g) /DR << /Font << /F1 5 0 R >> >> >> >>")
    w.obj(2, b"<< /Type /Pages /Kids [3 0 R] /Count 1 >>")
    w.obj(3, b"<< /Type /Page /Parent 2 0 R /MediaBox [0 0 200 200] /Resources << /XObject << /Fm1 6 0 R >> >> /Contents 4 0 R /Annots [7 0 R] >>")
    w.obj(4, stream(b"", b"q 1 0 0 1 100 100 cm /Fm1 Do Q"))
    w.obj(5, HELVETICA)
    w.obj(6, stream(b"/Type /XObject /Subtype /Form /BBox [0 0 50 50]", b"0 0 1 rg 0 0 50 50 re f"))
    w.obj(7, b"<< /Type /Annot /Subtype /Widget /FT /Tx /T (name) /V (Ann) /Rect [20 20 100 40] /F 4 /P 3 0 R /DA (/F1 10 Tf 0 g) /AP << /N 8 0 R >> >>")
    w.obj(8, stream(b"/Type /XObject /Subtype /Form /BBox [0 0 80 20] /Resources << /Font << /F1 5 0 R >> >>",
                    b"0 g 0.5 0.5 79 19 re S /Tx BMC BT /F1 10 Tf 2 6 Td (Ann) Tj ET EMC"))
    w.xref([0, 1, 2, 3, 4, 5, 6, 7, 8], b"<< /Size 9 /Root 1 0 R >>")
    return bytes(w.out)


def object_streams():
    w = Writer(b"1.5")
    w.obj(1, b"<< /Type /Catalog /Pages 2 0 R >>")
    content = zlib.compress(b"0 0 1 rg 10 10 50 50 re f")
    w.obj(4, stream(b"/Filter /FlateDecode", content))
    packed = [(2, b"<< /Type /Pages /Kids [3 0 R] /Count 1 >>"),
              (3, b"<< /Type /Page /Parent 2 0 R /MediaBox [0 0 200 200] /Resources << >> /Contents 4 0 R >>")]
    header, body = b"", b""
    for num, data in packed:
        header += b"%d %d " % (num, len(body))
        body += data + b" "
    objstm = zlib.compress(header + body)
    w.obj(5, stream(b"/Type /ObjStm /N 2 /First %d /Filter /FlateDecode" % len(header), objstm))
    xref_offset = len(w.out)
    entries = [(0, 0, 255), (1, w.offsets[1], 0), (2, 5, 0), (2, 5, 1), (1, w.offsets[4], 0), (1, w.offsets[5], 0), (1, xref_offset, 0)]
    rows = b"".join(bytes([t]) + f.to_bytes(4, "big") + bytes([g]) for t, f, g in entries)
    w.obj(6, stream(b"/Type /XRef /Size 7 /W [1 4 1] /Root 1 0 R /Filter /FlateDecode", zlib.compress(rows)))
    w.out += b"startxref\n%d\n%%%%EOF\n" % xref_offset
    return bytes(w.out)


def predictor_and_filters():
    w = Writer(b"1.5")
    w.obj(1, b"<< /Type /Catalog /Pages 2 0 R >>")
    w.obj(2, b"<< /Type /Pages /Kids [3 0 R] /Count 1 >>")
    w.obj(3, b"<< /Type /Page /Parent 2 0 R /MediaBox [0 0 200 200] /Resources << >> /Contents 4 0 R >>")
    w.obj(4, stream(b"/Filter [/FlateDecode]", zlib.compress(b"0 1 0 rg 20 20 40 40 re f")))
    w.obj(5, stream(b"/Filter /FlateDecode", b"this is not zlib data"))
    xref_offset = len(w.out)
    entries = [(0, 0, 255), (1, w.offsets[1], 0), (1, w.offsets[2], 0), (1, w.offsets[3], 0),
               (1, w.offsets[4], 0), (1, w.offsets[5], 0), (1, xref_offset, 0)]
    rows = [bytes([t]) + f.to_bytes(4, "big") + bytes([g]) for t, f, g in entries]
    previous, predicted = bytes(6), b""
    for row in rows:
        predicted += b"\x02" + bytes((row[i] - previous[i]) & 255 for i in range(6))
        previous = row
    w.obj(6, stream(b"/Type /XRef /Size 7 /W [1 4 1] /Root 1 0 R /Filter /FlateDecode /DecodeParms << /Predictor 12 /Columns 6 >>",
                    zlib.compress(predicted)))
    w.out += b"startxref\n%d\n%%%%EOF\n" % xref_offset
    return bytes(w.out)


def single_stream_page(content):
    w = Writer()
    page_tree(w, b"4 0 R", b"<< >>")
    w.obj(4, stream(b"", content))
    w.xref([0, 1, 2, 3, 4], b"<< /Size 5 /Root 1 0 R >>")
    return bytes(w.out)


RED_BLOCK = b"q 1 0 0 rg 10 10 50 50 re f Q\n"
BLUE_BLOCK = b"q 0 0 1 rg 100 100 50 50 re f Q\n"

TYPED_RESOURCES = (b"<< /Font << /F1 5 0 R /F2 6 0 R >> /XObject << /Im1 7 0 R /Im2 8 0 R >>"
                   b" /ExtGState << /GS1 9 0 R /GS2 10 0 R >> /Shading << /Sh1 11 0 R >> >>")

TYPED_CONTENT_A = (b"q 1 0 0 1 10 10 cm 2 w [2 1] 0 d 0 0 1 RG 1 0 0 rg 10 10 60 40 re B Q\n"
                   b"BT /F1 12 Tf 0 Tc 20 150 Td (Hello) Tj 0 -16 Td (world) Tj ET\n"
                   b"q /GS1 gs 100 20 40 40 re S Q\n"
                   b"q 30 0 0 30 150 150 cm /Im1 Do Q\n"
                   b"q 120 100 60 40 re W n /Sh1 sh Q\n"
                   b"/Span << /MCID 0 >> BDC BT /F1 8 Tf 150 70 Td (tag) Tj ET EMC\n")

TYPED_CONTENT_B = (b"q 1 0 0 1 15 10 cm 3 w 0 0 1 RG 0 1 0 rg 10 10 70 40 re B Q\n"
                   b"BT /F2 14 Tf 1 Tc 20 150 Td (Hallo) Tj 0 -18 Td 0.2 g (world) Tj ET\n"
                   b"q /GS2 gs 100 20 40 40 re S Q\n"
                   b"q 30 0 0 30 150 150 cm /Im2 Do Q\n"
                   b"q 120 100 60 40 re W n /Sh1 sh Q\n"
                   b"/Span << /MCID 1 >> BDC BT /F1 8 Tf 150 70 Td (tag) Tj ET EMC\n"
                   b"BT /F1 10 Tf 100 180 Td (new) Tj ET\n")


def typed_operations(content):
    """f11: one changed operation for every operation type with a typed changed view (INSTRUCTIONS §14)."""
    w = Writer()
    page_tree(w, b"4 0 R", TYPED_RESOURCES)
    w.obj(4, stream(b"", content))
    w.obj(5, HELVETICA)
    w.obj(6, b"<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica-Bold /Encoding /WinAnsiEncoding >>")
    w.obj(7, stream(b"/Type /XObject /Subtype /Image /Width 1 /Height 1 /ColorSpace /DeviceGray /BitsPerComponent 8", b"\x40"))
    w.obj(8, stream(b"/Type /XObject /Subtype /Image /Width 1 /Height 1 /ColorSpace /DeviceGray /BitsPerComponent 8", b"\xc0"))
    w.obj(9, b"<< /Type /ExtGState /LW 1 >>")
    w.obj(10, b"<< /Type /ExtGState /LW 4 >>")
    w.obj(11, b"<< /ShadingType 2 /ColorSpace /DeviceRGB /Coords [120 100 180 100]"
              b" /Function << /FunctionType 2 /Domain [0 1] /C0 [1 0 0] /C1 [0 0 1] /N 1 >> /Extend [true true] >>")
    w.xref(list(range(12)), b"<< /Size 12 /Root 1 0 R >>")
    return bytes(w.out)

LIGATURE_TOUNICODE = (b"/CIDInit /ProcSet findresource begin 12 dict begin begincmap\n"
                      b"/CIDSystemInfo << /Registry (Adobe) /Ordering (UCS) /Supplement 0 >> def\n"
                      b"/CMapName /Adobe-Identity-UCS def /CMapType 2 def\n"
                      b"1 begincodespacerange <00> <FF> endcodespacerange\n"
                      b"2 beginbfchar <AE> <00660069> <AF> <0066006C> endbfchar\n"
                      b"endcmap CMapName currentdict /CMap defineresource pop end end")

LIGATURE_CONTENT = b"BT /F1 12 Tf 20 150 Td (of\\256ce) Tj 0 -16 Td [(\\257) 50 (ow)] TJ ET"


def ligatures():
    """f12: two ligature codes whose /ToUnicode maps one code to two characters (MuPDF adds a gid -1 glyph, INSTRUCTIONS §7.5)."""
    w = Writer()
    page_tree(w, b"4 0 R", b"<< /Font << /F1 5 0 R >> >>")
    w.obj(4, stream(b"", LIGATURE_CONTENT))
    w.obj(5, b"<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica"
             b" /Encoding << /Type /Encoding /BaseEncoding /WinAnsiEncoding /Differences [174 /fi 175 /fl] >> /ToUnicode 6 0 R >>")
    w.obj(6, stream(b"", LIGATURE_TOUNICODE))
    w.xref([0, 1, 2, 3, 4, 5, 6], b"<< /Size 7 /Root 1 0 R >>")
    return bytes(w.out)


def linearized():
    """f13: a linearized file (ISO 32000-1 Annex F): linearization dictionary, first-page xref and trailer ending with
    `startxref 0`, the first-page objects with a hint stream, then the other objects and the main xref, whose `startxref`
    points back to the first-page xref (INSTRUCTIONS §6.8, §6.9)."""
    def build(values):
        w = Writer()
        w.obj(4, b"<< /Linearized 1 /L %010d /H [ %010d %010d ] /O 6 /E %010d /N 1 /T %010d >>" % (
            values["L"], values["H0"], values["H1"], values["E"], values["T"]))
        first_xref = len(w.out)
        w.out += b"xref\n4 5\n"
        for num in range(4, 9):
            w.out += b"%010d 00000 n\r\n" % values.get(num, 0)
        w.out += (b"trailer\n<< /Size 9 /Prev %010d /Root 5 0 R /Info 3 0 R >>\nstartxref\n0\n%%%%EOF\n" % values["main"])
        w.obj(5, b"<< /Type /Catalog /Pages 1 0 R >>")
        hint_start = len(w.out)
        w.obj(8, stream(b"/S 16", bytes(32)))
        hint_stop = len(w.out)
        w.obj(6, b"<< /Type /Page /Parent 1 0 R /MediaBox [0 0 200 200] /Resources << /Font << /F1 2 0 R >> >> /Contents 7 0 R >>")
        w.obj(7, stream(b"", b"BT /F1 12 Tf 20 150 Td (First page) Tj ET"))
        end_of_first_page = len(w.out)
        w.obj(1, b"<< /Type /Pages /Kids [6 0 R] /Count 1 >>")
        w.obj(2, HELVETICA)
        w.obj(3, b"<< /Producer (make_fixtures.py) >>")
        main = len(w.out)
        w.out += b"xref\n0 4\n"
        first_entry = len(w.out)
        w.out += b"0000000000 65535 f\r\n"
        for num in (1, 2, 3):
            w.out += b"%010d 00000 n\r\n" % w.offsets[num]
        w.out += b"trailer\n<< /Size 4 >>\nstartxref\n%d\n%%%%EOF\n" % first_xref
        found = {num: w.offsets[num] for num in range(4, 9)}
        found.update(L=len(w.out), H0=hint_start, H1=hint_stop - hint_start, E=end_of_first_page, T=first_entry, main=main)
        return bytes(w.out), found
    placeholder = dict(L=0, H0=0, H1=0, E=0, T=0, main=0)
    _, values = build(placeholder)
    data, check = build(values)
    assert check == values
    return data


def links():
    """f14: two Link annotations without appearance streams, which MuPDF neither lists nor draws (INSTRUCTIONS §5.5)."""
    w = Writer()
    page_tree(w, b"4 0 R", b"<< /Font << /F1 5 0 R >> >>", annots=b" /Annots [6 0 R 7 0 R]")
    w.obj(4, stream(b"", b"BT /F1 12 Tf 20 150 Td (Read more) Tj 0 -20 Td (Back to top) Tj ET"))
    w.obj(5, HELVETICA)
    w.obj(6, b"<< /Type /Annot /Subtype /Link /Rect [18 146 80 162] /Border [0 0 0]"
             b" /A << /S /URI /URI (https://example.org/more) >> >>")
    w.obj(7, b"<< /Type /Annot /Subtype /Link /Rect [18 126 90 142] /Border [0 0 1] /Dest [3 0 R /XYZ 0 200 0] >>")
    w.xref([0, 1, 2, 3, 4, 5, 6, 7], b"<< /Size 8 /Root 1 0 R >>")
    return bytes(w.out)


RENDER_MODES_CONTENT = (b"BT /F1 20 Tf 2 Tr 20 170 Td (AB) Tj (C) Tj 1 0 0 rg (D) Tj ET\n"
                        b"BT /F1 20 Tf 0 0 0 rg 0 Tr 20 140 Td (E) Tj 1 Tr (F) Tj 0 Tr (G) Tj ET\n"
                        b"q BT /F1 20 Tf 6 Tr 20 110 Td (H) Tj 0 0 1 rg (I) Tj ET 0 0 200 200 re f Q\n"
                        b"BT /F1 20 Tf 3 Tr 20 80 Td (J) Tj ET")


def render_modes():
    """f15: text render modes 0-3 and 6; MuPDF draws a run of glyphs once per paint of the mode (INSTRUCTIONS §7.5)."""
    return single_font_page(RENDER_MODES_CONTENT)


LITERAL_EOLS_CONTENT = b"BT /F1 12 Tf 20 150 Td (a\r\nb) Tj 0 -16 Td (c\rd) Tj 0 -16 Td (e\nf) Tj 0 -16 Td (g\\\r\nh) Tj ET"


def literal_eols():
    """f16: unescaped CR LF, CR and LF inside literal strings, and an escaped line break (INSTRUCTIONS §7.1)."""
    return single_font_page(LITERAL_EOLS_CONTENT)


def single_font_page(content):
    w = Writer()
    page_tree(w, b"4 0 R", b"<< /Font << /F1 5 0 R >> >>")
    w.obj(4, stream(b"", content))
    w.obj(5, HELVETICA)
    w.xref([0, 1, 2, 3, 4, 5], b"<< /Size 6 /Root 1 0 R >>")
    return bytes(w.out)


def direct_annotations():
    """f17: /Annots holding annotation dictionaries directly, next to a referenced one (INSTRUCTIONS §5.5)."""
    w = Writer()
    page_tree(w, b"4 0 R", b"<< /Font << /F1 5 0 R >> >>",
              annots=b" /Annots [<< /Type /Annot /Subtype /Link /Rect [18 146 80 162] /Border [0 0 0]"
                     b" /A << /S /URI /URI (https://example.org/first) >> >>"
                     b" << /Type /Annot /Subtype /Square /Rect [120 20 180 60] /C [1 0 0] /AP << /N 7 0 R >> >> 6 0 R]")
    w.obj(4, stream(b"", b"BT /F1 12 Tf 20 150 Td (First link) Tj 0 -20 Td (Second link) Tj ET"))
    w.obj(5, HELVETICA)
    w.obj(6, b"<< /Type /Annot /Subtype /Link /Rect [18 126 90 142] /Border [0 0 0] /Dest [3 0 R /XYZ 0 200 0] >>")
    w.obj(7, stream(b"/Type /XObject /Subtype /Form /BBox [0 0 60 40]", b"1 0 0 RG 2 w 1 1 58 38 re S"))
    w.xref([0, 1, 2, 3, 4, 5, 6, 7], b"<< /Size 8 /Root 1 0 R >>")
    return bytes(w.out)


def object_gaps():
    """f18: object number 5 is in no xref section although /Size is 7 (INSTRUCTIONS §4.4: the extractor's walk makes MuPDF warn)."""
    w = Writer()
    page_tree(w, b"4 0 R", b"<< /Font << /F1 6 0 R >> >>")
    w.obj(4, stream(b"", SHAPES_CONTENT))
    w.obj(6, HELVETICA)
    w.xref([0, 1, 2, 3, 4, 6], b"<< /Size 7 /Root 1 0 R >>")
    return bytes(w.out)


def deleted_rows():
    """f19: two xref rows for deleted objects written as in use with offset 0 and generation 65536, as iText 2 writes them
    (INSTRUCTIONS §6 rule 9)."""
    w = Writer()
    page_tree(w, b"4 0 R", b"<< /Font << /F1 5 0 R >> >>")
    w.obj(4, stream(b"", SHAPES_CONTENT))
    w.obj(5, HELVETICA)
    start = len(w.out)
    w.out += b"xref\n0 8\n0000000000 65535 f\r\n"
    for num in (1, 2, 3, 4, 5):
        w.out += b"%010d 00000 n\r\n" % w.offsets[num]
    w.out += b"0000000000 65536 n\r\n0000000000 65536 n\r\n"
    w.out += b"trailer\n<< /Size 8 /Root 1 0 R >>\nstartxref\n%d\n%%%%EOF\n" % start
    return bytes(w.out)


TO_UNICODE_SIMPLE = (b"/CIDInit /ProcSet findresource begin 12 dict begin begincmap\n"
                     b"/CIDSystemInfo << /Registry (Adobe) /Ordering (UCS) /Supplement 0 >> def\n"
                     b"/CMapName /Fixture-Simple-UCS def /CMapType 2 def\n"
                     b"1 begincodespacerange <00> <FF> endcodespacerange\n"
                     b"5 beginbfchar <41> <0058> <42> <00660069> <43> <D83DDE00> <44> <> <41> <0059> endbfchar\n"
                     b"3 beginbfrange <50> <53> <0061> <60> <62> [<0031> <00320033> <0034>] <70> <72> <00FE> endbfrange\n"
                     b"1 beginbfchar <0045> <005A> endbfchar\n"
                     b"endcmap CMapName currentdict /CMap defineresource pop end end")

TO_UNICODE_TYPE0 = (b"/CIDInit /ProcSet findresource begin 12 dict begin begincmap\n"
                    b"/CIDSystemInfo << /Registry (Adobe) /Ordering (UCS) /Supplement 0 >> def\n"
                    b"/CMapName /Fixture-Type0-UCS def /CMapType 2 def\n"
                    b"1 begincodespacerange <0000> <FFFF> endcodespacerange\n"
                    b"2 beginbfchar <0003> <0020> <0024> <0041> endbfchar\n"
                    b"1 beginbfrange <0044> <0046> <0061> endbfrange\n"
                    b"endcmap CMapName currentdict /CMap defineresource pop end end")

TO_UNICODE_CONTENT = (b"BT /F1 12 Tf 20 170 Td (ABCDEF) Tj 0 -16 Td (PQRS) Tj 0 -16 Td (`ab) Tj 0 -16 Td (pqr\\222) Tj\n"
                      b"/F2 12 Tf 0 -16 Td <000300240044004500460047> Tj ET")


def to_unicode():
    """f20: /ToUnicode CMaps of a simple and a Type0 font: bfchar, both bfrange forms, a later entry replacing an earlier one,
    several characters, a surrogate pair, an empty destination, and codes the CMap does not map (INSTRUCTIONS §7.8)."""
    w = Writer()
    page_tree(w, b"4 0 R", b"<< /Font << /F1 5 0 R /F2 7 0 R >> >>")
    w.obj(4, stream(b"", TO_UNICODE_CONTENT))
    w.obj(5, b"<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica /Encoding /WinAnsiEncoding /ToUnicode 6 0 R >>")
    w.obj(6, stream(b"", TO_UNICODE_SIMPLE))
    w.obj(7, b"<< /Type /Font /Subtype /Type0 /BaseFont /Helvetica /Encoding /Identity-H /DescendantFonts [8 0 R] /ToUnicode 10 0 R >>")
    w.obj(8, b"<< /Type /Font /Subtype /CIDFontType2 /BaseFont /Helvetica"
             b" /CIDSystemInfo << /Registry (Adobe) /Ordering (Identity) /Supplement 0 >> /FontDescriptor 9 0 R /DW 500 >>")
    w.obj(9, b"<< /Type /FontDescriptor /FontName /Helvetica /Flags 32 /FontBBox [0 0 1000 1000] /ItalicAngle 0"
             b" /Ascent 800 /Descent -200 /CapHeight 700 /StemV 80 >>")
    w.obj(10, stream(b"", TO_UNICODE_TYPE0))
    w.xref(list(range(11)), b"<< /Size 11 /Root 1 0 R >>")
    return bytes(w.out)


SIMPLE_ENCODINGS_CONTENT = (b"BT /F1 10 Tf 20 180 Td (\\222\\200\\177\\240\\255\\351\\037) Tj\n"
                            b"/F2 10 Tf 0 -14 Td (\\325\\333\\312\\216\\255\\360) Tj\n"
                            b"/F3 10 Tf 0 -14 Td (\\047\\140\\256\\350) Tj\n"
                            b"/F4 10 Tf 0 -14 Td (\\222\\310\\311\\312\\313\\314\\315A) Tj\n"
                            b"/F5 10 Tf 0 -14 Td (A) Tj /F6 10 Tf (a) Tj /F7 10 Tf 0 -14 Td (AB') Tj ET")


def simple_encodings():
    """f21: simple fonts without /ToUnicode: WinAnsi, MacRoman, no /Encoding, /Differences over a base encoding and without one,
    a TrueType font and Symbol without /Encoding (INSTRUCTIONS §7.8)."""
    w = Writer()
    page_tree(w, b"4 0 R", b"<< /Font << /F1 5 0 R /F2 6 0 R /F3 7 0 R /F4 8 0 R /F5 9 0 R /F6 10 0 R /F7 11 0 R >> >>")
    w.obj(4, stream(b"", SIMPLE_ENCODINGS_CONTENT))
    w.obj(5, b"<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica /Encoding /WinAnsiEncoding >>")
    w.obj(6, b"<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica /Encoding /MacRomanEncoding >>")
    w.obj(7, b"<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>")
    w.obj(8, b"<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica /Encoding << /Type /Encoding /BaseEncoding /WinAnsiEncoding"
             b" /Differences [146 /quoteright 200 /uni2019 /eacute.sc /f_i /square /u2019 /Euro] >> >>")
    w.obj(9, b"<< /Type /Font /Subtype /TrueType /BaseFont /Arial >>")
    w.obj(10, b"<< /Type /Font /Subtype /Type1 /BaseFont /Symbol >>")
    w.obj(11, b"<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica /Encoding << /Type /Encoding /Differences [65 /Eacute] >> >>")
    w.xref(list(range(12)), b"<< /Size 12 /Root 1 0 R >>")
    return bytes(w.out)


def apostrophe(apostrophe_code, second_word_x):
    """f22: one apostrophe replaced by a typographic one; the next word moves a little, as justified text does (INSTRUCTIONS §7.8)."""
    return single_font_page(b"BT /F1 12 Tf 1 0 0 1 20 150 Tm (l" + apostrophe_code + b"ami) Tj 1 0 0 1 " + second_word_x
                            + b" 150 Tm (d" + apostrophe_code + b"Anne) Tj ET")


FIXTURE_BUILDERS = {
    "f1-minimal": minimal,
    "f2-shapes-and-text": shapes_and_text,
    "f3-incremental-update": incremental_update,
    "f4-broken-xref-offsets": lambda: shapes_and_text(shift=7),
    "f5-form-and-widget": form_and_widget,
    "f6-object-streams": object_streams,
    "f7-moved-a": lambda: single_stream_page(RED_BLOCK + BLUE_BLOCK),
    "f7-moved-b": lambda: single_stream_page(BLUE_BLOCK + RED_BLOCK),
    "f8-changed-a": lambda: single_stream_page(b"0 0 1 rg 10 10 50 50 re f"),
    "f8-changed-b": lambda: single_stream_page(b"1 0 0 rg 10 10 50 50 re f"),
    "f9-predictor-and-filters": predictor_and_filters,
    "f10-inline-images": lambda: single_stream_page(
        b"q 40 0 0 40 20 20 cm BI /W 2 /H 2 /CS /G /BPC 8 ID \x00\x80\xc0\xff EI Q\n"
        b"q 0 0 1 rg 80 0 0 10 100 100 cm BI /W 8 /H 1 /IM true ID \xaa EI Q"),
    "f11-typed-a": lambda: typed_operations(TYPED_CONTENT_A),
    "f11-typed-b": lambda: typed_operations(TYPED_CONTENT_B),
    "f12-ligatures": ligatures,
    "f13-linearized": linearized,
    "f14-links": links,
    "f15-render-modes": render_modes,
    "f16-literal-eols": literal_eols,
    "f17-direct-annotations": direct_annotations,
    "f18-object-gaps": object_gaps,
    "f19-deleted-rows": deleted_rows,
    "f20-to-unicode": to_unicode,
    "f21-simple-encodings": simple_encodings,
    "f22-apostrophe-a": lambda: apostrophe(b"'", b"60.2"),
    "f22-apostrophe-b": lambda: apostrophe(b"\\222", b"60.3"),
}

if __name__ == "__main__":
    import sys
    selected = sys.argv[1:] or list(FIXTURE_BUILDERS)
    for name in selected:
        builder = FIXTURE_BUILDERS[name]
        directory = os.path.join(FIXTURES, name)
        os.makedirs(directory, exist_ok=True)
        with open(os.path.join(directory, "source.pdf"), "wb") as handle:
            handle.write(builder())
        print(name, os.path.getsize(os.path.join(directory, "source.pdf")), "bytes")
