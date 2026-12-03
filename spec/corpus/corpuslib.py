"""Building blocks for make_corpus.py: PDF values and files, stream encoders, images, ICC profile, fonts.

Everything is deterministic and depends only on the Python standard library. Flate data is produced by the deflate encoder below
(fixed Huffman codes, greedy LZ77), not by zlib.compress, whose output depends on the zlib build (zlib versus zlib-ng).
"""
import base64
import hashlib
import json
import math
import os
import struct
import zlib

HERE = os.path.dirname(os.path.abspath(__file__))


# ---------------------------------------------------------------------------------------------------------------- deflate

def _reverse(code, length):
    result = 0
    for _ in range(length):
        result = (result << 1) | (code & 1)
        code >>= 1
    return result


class _Bits:
    def __init__(self):
        self.out, self.value, self.count = bytearray(), 0, 0

    def put(self, value, length):
        self.value |= value << self.count
        self.count += length
        while self.count >= 8:
            self.out.append(self.value & 255)
            self.value >>= 8
            self.count -= 8

    def flush(self):
        if self.count:
            self.out.append(self.value & 255)
        self.value, self.count = 0, 0
        return bytes(self.out)


_LENGTH_BASE = [3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 15, 17, 19, 23, 27, 31, 35, 43, 51, 59, 67, 83, 99, 115, 131, 163, 195, 227, 258]
_LENGTH_EXTRA = [0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5, 0]
_DIST_BASE = [1, 2, 3, 4, 5, 7, 9, 13, 17, 25, 33, 49, 65, 97, 129, 193, 257, 385, 513, 769, 1025, 1537, 2049, 3073, 4097, 6145,
              8193, 12289, 16385, 24577]
_DIST_EXTRA = [0, 0, 0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 8, 8, 9, 9, 10, 10, 11, 11, 12, 12, 13, 13]


def _literal(bits, symbol):
    if symbol < 144:
        bits.put(_reverse(0x30 + symbol, 8), 8)
    elif symbol < 256:
        bits.put(_reverse(0x190 + symbol - 144, 9), 9)
    elif symbol < 280:
        bits.put(_reverse(symbol - 256, 7), 7)
    else:
        bits.put(_reverse(0xC0 + symbol - 280, 8), 8)


def _index(bases, value):
    index = 0
    while index + 1 < len(bases) and bases[index + 1] <= value:
        index += 1
    return index


def deflate(data):
    """A zlib stream (RFC 1950/1951): one fixed-Huffman block, greedy LZ77 with hash chains."""
    bits = _Bits()
    bits.put(1, 1)
    bits.put(1, 2)
    chains, position, size = {}, 0, len(data)
    while position < size:
        best_length, best_distance = 0, 0
        if position + 3 <= size:
            key = data[position:position + 3]
            for candidate in reversed(chains.get(key, [])[-48:]):
                distance = position - candidate
                if distance > 32768:
                    break
                length = 3
                while length < 258 and position + length < size and data[candidate + length] == data[position + length]:
                    length += 1
                if length > best_length:
                    best_length, best_distance = length, distance
                    if length == 258:
                        break
        step = best_length if best_length >= 3 else 1
        for offset in range(position, min(position + step, size - 2)):
            chains.setdefault(data[offset:offset + 3], []).append(offset)
        if best_length >= 3:
            code = _index(_LENGTH_BASE, best_length)
            _literal(bits, 257 + code)
            bits.put(best_length - _LENGTH_BASE[code], _LENGTH_EXTRA[code])
            code = _index(_DIST_BASE, best_distance)
            bits.put(_reverse(code, 5), 5)
            bits.put(best_distance - _DIST_BASE[code], _DIST_EXTRA[code])
        else:
            _literal(bits, data[position])
        position += step
    _literal(bits, 256)
    body = bits.flush()
    result = b"\x78\x01" + body + struct.pack(">I", zlib.adler32(data) & 0xFFFFFFFF)
    assert zlib.decompress(result) == data
    return result


# ---------------------------------------------------------------------------------------------------------------- other filters

def png_predict(data, columns, colors=1, bits_per_component=8, types=(0, 1, 2, 3, 4)):
    """PNG prediction (Predictor 10-15): row i uses filter type types[i % len(types)], so every filter type occurs."""
    bpp = max(1, colors * bits_per_component // 8)
    row_length = (columns * colors * bits_per_component + 7) // 8
    previous, out = bytes(row_length), bytearray()
    for row_index in range(len(data) // row_length):
        row = data[row_index * row_length:(row_index + 1) * row_length]
        kind = types[row_index % len(types)]
        out.append(kind)
        for i in range(row_length):
            left = row[i - bpp] if i >= bpp else 0
            up = previous[i]
            up_left = previous[i - bpp] if i >= bpp else 0
            if kind == 0:
                predicted = 0
            elif kind == 1:
                predicted = left
            elif kind == 2:
                predicted = up
            elif kind == 3:
                predicted = (left + up) // 2
            else:
                p = left + up - up_left
                pa, pb, pc = abs(p - left), abs(p - up), abs(p - up_left)
                predicted = left if pa <= pb and pa <= pc else (up if pb <= pc else up_left)
            out.append((row[i] - predicted) & 255)
        previous = row
    return bytes(out)


def tiff_predict(data, columns, colors):
    """TIFF predictor 2 for 8-bit components: horizontal differencing per row."""
    out, row_length = bytearray(), columns * colors
    for start in range(0, len(data), row_length):
        row = data[start:start + row_length]
        for i in range(len(row)):
            out.append((row[i] - (row[i - colors] if i >= colors else 0)) & 255)
    return bytes(out)


def ascii85(data):
    encoded = base64.a85encode(data, wrapcol=72)
    return encoded + b"~>"


def ascii_hex(data, wrap=64):
    text = data.hex().upper().encode()
    return b"\n".join(text[i:i + wrap] for i in range(0, len(text), wrap)) + b">"


def run_length(data):
    out, i = bytearray(), 0
    while i < len(data):
        run = 1
        while i + run < len(data) and run < 128 and data[i + run] == data[i]:
            run += 1
        if run >= 2:
            out += bytes([257 - run, data[i]])
            i += run
            continue
        start = i
        while i < len(data) and i - start < 128 and not (i + 1 < len(data) and data[i + 1] == data[i]):
            i += 1
        if i == start:
            i += 1
        out += bytes([i - start - 1]) + data[start:i]
    return bytes(out) + b"\x80"


def lzw(data):
    """LZWDecode data (9-bit codes only: a clear code is emitted before the table needs 10 bits)."""
    out, value, count = bytearray(), 0, 0

    def emit(code):
        nonlocal value, count
        value = (value << 9) | code
        count += 9
        while count >= 8:
            out.append((value >> (count - 8)) & 255)
            count -= 8

    table, next_code, current = {bytes([i]): i for i in range(256)}, 258, b""
    emit(256)
    for byte in data:
        candidate = current + bytes([byte])
        if candidate in table:
            current = candidate
            continue
        emit(table[current])
        table[candidate] = next_code
        next_code += 1
        current = bytes([byte])
        if next_code >= 500:
            emit(256)
            table, next_code = {bytes([i]): i for i in range(256)}, 258
    if current:
        emit(table[current])
    emit(257)
    if count:
        out.append((value << (8 - count)) & 255)
    return bytes(out)


_WHITE = ["00110101", "000111", "0111", "1000", "1011", "1100", "1110", "1111", "10011", "10100", "00111", "01000", "001000",
          "000011", "110100", "110101", "101010"]
_BLACK = ["0000110111", "010", "11", "10", "011", "0011", "0010", "00011", "000101", "000100", "0000100", "0000101", "0000111",
          "00000100", "00000111", "000011000", "0000010111"]


def ccitt_g3_1d(rows):
    """CCITTFaxDecode /K 0 data (modified Huffman, no EOLs, no byte alignment) for rows of 0 (white) / 1 (black) pixels.
    Runs are at most 16 pixels long, so only terminating codes are needed."""
    bits = ""
    for row in rows:
        colour, index = 0, 0
        while index < len(row):
            run = 0
            while index < len(row) and row[index] == colour:
                run += 1
                index += 1
            bits += (_WHITE if colour == 0 else _BLACK)[run]
            colour = 1 - colour
    bits += "0" * (-len(bits) % 8)
    return bytes(int(bits[i:i + 8], 2) for i in range(0, len(bits), 8))


def ccitt_g4(rows):
    """CCITTFaxDecode /K -1 data (T.6) for rows that are all equal: the first row in horizontal mode against the imaginary
    white reference line, every later row in vertical mode V0 only, then EOFB. Runs are at most 16 pixels long."""
    first = rows[0]
    assert all(row == first for row in rows)
    width = len(first)
    runs, colour, index = [], 0, 0
    while index < width:
        run = 0
        while index < width and first[index] == colour:
            run += 1
            index += 1
        runs.append(run)
        colour = 1 - colour
    bits = ""
    for pair in range(0, len(runs), 2):
        if pair + 1 < len(runs):
            bits += "001" + _WHITE[runs[pair]] + _BLACK[runs[pair + 1]]
        else:
            bits += "1"
    changes = sum(1 for x in range(1, width) if first[x] != first[x - 1]) + (1 if first[0] == 1 else 0)
    bits += ("1" * (changes + 1)) * (len(rows) - 1)
    bits += "000000000001" * 2
    bits += "0" * (-len(bits) % 8)
    return bytes(int(bits[i:i + 8], 2) for i in range(0, len(bits), 8))


# ---------------------------------------------------------------------------------------------------------------- JPEG

_ZIGZAG = [0, 1, 8, 16, 9, 2, 3, 10, 17, 24, 32, 25, 18, 11, 4, 5, 12, 19, 26, 33, 40, 48, 41, 34, 27, 20, 13, 6, 7, 14, 21, 28,
           35, 42, 49, 56, 57, 50, 43, 36, 29, 22, 15, 23, 30, 37, 44, 51, 58, 59, 52, 45, 38, 31, 39, 46, 53, 60, 61, 54, 47, 55,
           62, 63]


def _category(value):
    value = abs(value)
    size = 0
    while value:
        size += 1
        value >>= 1
    return size


def _amplitude(value, size):
    return value if value >= 0 else value + (1 << size) - 1


def jpeg(width, height, components, pixel):
    """A baseline JPEG (4:4:4, one quantization table of 8 per coefficient, Huffman tables of fixed-length codes built from
    the symbols that occur). pixel(x, y) answers a tuple of `components` values 0..255 (Y or Y Cb Cr)."""
    cosines = [[math.cos((2 * x + 1) * u * math.pi / 16) for x in range(8)] for u in range(8)]
    blocks = []
    for by in range(0, height, 8):
        for bx in range(0, width, 8):
            for c in range(components):
                samples = [[pixel(min(bx + x, width - 1), min(by + y, height - 1))[c] - 128 for x in range(8)] for y in range(8)]
                coefficients = [0] * 64
                for v in range(8):
                    for u in range(8):
                        total = sum(samples[y][x] * cosines[u][x] * cosines[v][y] for y in range(8) for x in range(8))
                        scale = (math.sqrt(0.5) if u == 0 else 1) * (math.sqrt(0.5) if v == 0 else 1) / 4
                        coefficients[v * 8 + u] = int(round(total * scale / 8))
                blocks.append((c, [coefficients[z] for z in _ZIGZAG]))
    symbols, previous = [], [0] * components
    for c, zz in blocks:
        diff = zz[0] - previous[c]
        previous[c] = zz[0]
        symbols.append(("dc", _category(diff), diff))
        run = 0
        last = max([i for i in range(1, 64) if zz[i]] or [0])
        for i in range(1, last + 1):
            if zz[i] == 0:
                run += 1
                if run == 16:
                    symbols.append(("ac", 0xF0, None))
                    run = 0
                continue
            symbols.append(("ac", (run << 4) | _category(zz[i]), zz[i]))
            run = 0
        if last < 63:
            symbols.append(("ac", 0x00, None))
    tables = {}
    for kind in ("dc", "ac"):
        values = sorted(set(s for k, s, _ in symbols if k == kind))
        length = max(1, (len(values)).bit_length())
        tables[kind] = (length, values, {v: i for i, v in enumerate(values)})
    out = bytearray(b"\xff\xd8")
    out += b"\xff\xe0" + struct.pack(">H5sBBBHHBB", 16, b"JFIF\0", 1, 1, 0, 1, 1, 0, 0)
    out += b"\xff\xdb" + struct.pack(">HB", 67, 0) + bytes([8] * 64)
    out += b"\xff\xc0" + struct.pack(">HBHHB", 8 + 3 * components, 8, height, width, components)
    for c in range(components):
        out += bytes([c + 1, 0x11, 0])
    for table_class, kind in ((0, "dc"), (1, "ac")):
        length, values, _ = tables[kind]
        counts = [0] * 16
        counts[length - 1] = len(values)
        out += b"\xff\xc4" + struct.pack(">HB", 2 + 1 + 16 + len(values), table_class << 4) + bytes(counts) + bytes(values)
    out += b"\xff\xda" + struct.pack(">HB", 6 + 2 * components, components)
    for c in range(components):
        out += bytes([c + 1, 0x00])
    out += bytes([0, 63, 0])
    bitstring = []
    for kind, symbol, value in symbols:
        length, _, codes = tables[kind]
        bitstring.append(format(codes[symbol], "0%db" % length))
        size = symbol if kind == "dc" else symbol & 15
        if size:
            bitstring.append(format(_amplitude(value, size), "0%db" % size))
    bitstring = "".join(bitstring)
    bitstring += "1" * (-len(bitstring) % 8)
    for i in range(0, len(bitstring), 8):
        byte = int(bitstring[i:i + 8], 2)
        out.append(byte)
        if byte == 0xFF:
            out.append(0)
    out += b"\xff\xd9"
    return bytes(out)


# ---------------------------------------------------------------------------------------------------------------- ICC

def _s15(value):
    return struct.pack(">i", int(round(value * 65536)))


def icc_rgb_profile(description):
    """A minimal ICC v2 RGB display profile: sRGB primaries (D50-adapted), gamma 2.2 curves."""
    def xyz(x, y, z):
        return b"XYZ " + b"\0" * 4 + _s15(x) + _s15(y) + _s15(z)

    def text_description(text):
        ascii_text = text.encode("ascii") + b"\0"
        return b"desc" + b"\0" * 4 + struct.pack(">I", len(ascii_text)) + ascii_text + b"\0" * 4 + b"\0" * 4 + b"\0" * 3 + b"\0" * 67

    curve = b"curv" + b"\0" * 4 + struct.pack(">IH", 1, 0x0233) + b"\0\0"
    tags = [(b"desc", text_description(description)), (b"cprt", b"text" + b"\0" * 4 + b"No copyright, generated test data\0"),
            (b"wtpt", xyz(0.9642, 1.0, 0.8249)), (b"rXYZ", xyz(0.4361, 0.2225, 0.0139)), (b"gXYZ", xyz(0.3851, 0.7169, 0.0971)),
            (b"bXYZ", xyz(0.1431, 0.0606, 0.7141)), (b"rTRC", curve), (b"gTRC", curve), (b"bTRC", curve)]
    table_size = 4 + 12 * len(tags)
    offset, directory, data, placed = 128 + table_size, b"", b"", {}
    for signature, body in tags:
        if body in placed:
            directory += signature + struct.pack(">II", placed[body], len(body))
            continue
        placed[body] = offset + len(data)
        directory += signature + struct.pack(">II", offset + len(data), len(body))
        data += body + b"\0" * (-len(body) % 4)
    total = 128 + table_size + len(data)
    header = (struct.pack(">I", total) + b"\0" * 4 + struct.pack(">I", 0x02100000) + b"mntrRGB XYZ "
              + struct.pack(">6H", 2026, 1, 1, 12, 0, 0) + b"acsp" + b"\0" * 4 + b"\0" * 4 + b"\0" * 4 + b"\0" * 4 + b"\0" * 8
              + struct.pack(">I", 0) + _s15(0.9642) + _s15(1.0) + _s15(0.8249) + b"\0" * 4 + b"\0" * 16 + b"\0" * 28)
    assert len(header) == 128
    return header + struct.pack(">I", len(tags)) + directory + data


# ---------------------------------------------------------------------------------------------------------------- PDF values

class Name(str):
    pass


class Ref:
    def __init__(self, num, gen=0):
        self.num, self.gen = num, gen


class Raw(bytes):
    """Bytes written as they are (e.g. a hand-formatted value)."""


def _number(value):
    if isinstance(value, bool):
        raise TypeError(value)
    if isinstance(value, int):
        return b"%d" % value
    text = ("%.4f" % value).rstrip("0").rstrip(".")
    return (text if text not in ("-0", "") else "0").encode()


def _name(value):
    out = b"/"
    for byte in value.encode("latin1"):
        out += bytes([byte]) if 33 <= byte <= 126 and byte not in b"()<>[]{}/%#" else b"#%02X" % byte
    return out


def literal(text):
    data = text.encode("cp1252") if isinstance(text, str) else text
    return b"(" + data.replace(b"\\", b"\\\\").replace(b"(", b"\\(").replace(b")", b"\\)").replace(b"\r", b"\\r") + b")"


def ser(value):
    if isinstance(value, Raw):
        return bytes(value)
    if value is None:
        return b"null"
    if value is True:
        return b"true"
    if value is False:
        return b"false"
    if isinstance(value, Name):
        return _name(value)
    if isinstance(value, Ref):
        return b"%d %d R" % (value.num, value.gen)
    if isinstance(value, (int, float)):
        return _number(value)
    if isinstance(value, str):
        return literal(value)
    if isinstance(value, bytes):
        return b"<" + value.hex().upper().encode() + b">"
    if isinstance(value, (list, tuple)):
        return b"[" + b" ".join(ser(v) for v in value) + b"]"
    if isinstance(value, dict):
        return b"<< " + b" ".join(_name(k) + b" " + ser(v) for k, v in value.items()) + b" >>"
    raise TypeError(value)


N = Name


class Stream:
    """A stream object: dictionary (without /Length), data as written, and optional overrides for broken-file cases."""

    def __init__(self, dictionary, data, length=None, stream_eol=b"\n", end_eol=b"\n"):
        self.dictionary, self.data, self.length = dictionary, data, length
        self.stream_eol, self.end_eol = stream_eol, end_eol


def flate(dictionary, data, predictor=None):
    entries = dict(dictionary)
    if predictor:
        entries["DecodeParms"] = predictor
    entries["Filter"] = N("FlateDecode")
    return Stream(entries, deflate(data))


# ---------------------------------------------------------------------------------------------------------------- PDF files

class PdfFile:
    """Writes a PDF file sequentially. offsets keeps, per object number, the offset of its latest definition."""

    def __init__(self, version="1.7", eol=b"\n"):
        self.eol = eol
        self.out = bytearray(b"%PDF-" + version.encode() + eol + b"%\xe2\xe3\xcf\xd3" + eol)
        self.offsets = {}

    def write(self, data):
        self.out += data

    def obj(self, num, value, gen=0):
        self.offsets[num] = (len(self.out), gen)
        eol = self.eol
        if isinstance(value, Stream):
            entries = dict(value.dictionary)
            length = value.length if value.length is not None else len(value.data)
            if length is not False:
                entries["Length"] = length
            body = ser(entries) + eol + b"stream" + value.stream_eol + value.data + value.end_eol + b"endstream"
        else:
            body = ser(value)
        self.out += b"%d %d obj" % (num, gen) + eol + body + eol + b"endobj" + eol

    def objects(self, table, nums=None):
        for num in sorted(table) if nums is None else nums:
            self.obj(num, table[num])

    def xref_table(self, nums, trailer, row_eol=b"\r\n", free_head=True):
        """A classic xref table for nums (object 0 is added as the free list head when free_head)."""
        start = len(self.out)
        eol = self.eol
        self.out += b"xref" + eol
        rows = sorted(set(nums) | ({0} if free_head else set()))
        groups, current = [], []
        for n in rows:
            if current and n != current[-1] + 1:
                groups.append(current)
                current = []
            current.append(n)
        if current:
            groups.append(current)
        for group in groups:
            self.out += b"%d %d" % (group[0], len(group)) + eol
            for n in group:
                if n == 0:
                    self.out += b"0000000000 65535 f" + row_eol
                elif n in self.offsets:
                    offset, gen = self.offsets[n]
                    self.out += b"%010d %05d n" % (offset, gen) + row_eol
                else:
                    self.out += b"0000000000 00001 f" + row_eol
        self.out += b"trailer" + eol + ser(trailer) + eol
        self.startxref(start)
        return start

    def startxref(self, offset):
        self.out += b"startxref" + self.eol + b"%d" % offset + self.eol + b"%%EOF" + self.eol

    def xref_stream(self, num, entries, trailer, index_groups=True):
        """An xref stream object num. entries: object number -> (type, field 2, field 3); the xref stream's own entry is added."""
        start = len(self.out)
        entries = dict(entries)
        entries[num] = (1, start, 0)
        width2 = max(1, (max(f for _, f, _ in entries.values()).bit_length() + 7) // 8)
        width3 = max(1, (max(g for _, _, g in entries.values()).bit_length() + 7) // 8)
        nums = sorted(entries)
        groups, current = [], []
        for n in nums:
            if current and n != current[-1] + 1:
                groups.append(current)
                current = []
            current.append(n)
        groups.append(current)
        rows = b""
        for group in groups:
            for n in group:
                kind, field2, field3 = entries[n]
                rows += bytes([kind]) + field2.to_bytes(width2, "big") + field3.to_bytes(width3, "big")
        dictionary = {"Type": N("XRef")}
        dictionary.update(trailer)
        dictionary["W"] = [1, width2, width3]
        if index_groups:
            dictionary["Index"] = [x for g in groups for x in (g[0], len(g))]
        stream = Stream(dictionary, deflate(png_predict(rows, 1 + width2 + width3, types=(2,))))
        stream.dictionary["Filter"] = N("FlateDecode")
        stream.dictionary["DecodeParms"] = {"Predictor": 12, "Columns": 1 + width2 + width3}
        self.obj(num, stream)
        self.startxref(start)
        return start


def object_stream(members):
    """members: list of (num, value). Answers (stream data, /First)."""
    header, body = b"", b""
    for num, value in members:
        header += b"%d %d " % (num, len(body))
        body += ser(value) + b"\n"
    return header + body, len(header)


def document_id(label):
    digest = hashlib.md5(label.encode()).digest()
    return digest


def xmp(title, created, modified):
    return ('<?xpacket begin="\ufeff" id="W5M0MpCehiHzreSzNTczkc9d"?>\n'
            '<x:xmpmeta xmlns:x="adobe:ns:meta/">\n'
            ' <rdf:RDF xmlns:rdf="http://www.w3.org/1999/02/22-rdf-syntax-ns#">\n'
            '  <rdf:Description rdf:about="" xmlns:dc="http://purl.org/dc/elements/1.1/" xmlns:xmp="http://ns.adobe.com/xap/1.0/"'
            ' xmlns:pdf="http://ns.adobe.com/pdf/1.3/">\n'
            '   <dc:title><rdf:Alt><rdf:li xml:lang="x-default">%s</rdf:li></rdf:Alt></dc:title>\n'
            '   <dc:creator><rdf:Seq><rdf:li>GtPdfi corpus generator</rdf:li></rdf:Seq></dc:creator>\n'
            '   <xmp:CreateDate>%s</xmp:CreateDate>\n'
            '   <xmp:ModifyDate>%s</xmp:ModifyDate>\n'
            '   <xmp:CreatorTool>GtPdfi corpus generator</xmp:CreatorTool>\n'
            '   <pdf:Producer>GtPdfi corpus generator (make_corpus.py)</pdf:Producer>\n'
            '  </rdf:Description>\n'
            ' </rdf:RDF>\n'
            '</x:xmpmeta>\n'
            '<?xpacket end="w"?>' % (title, created, modified)).encode("utf-8")


def info(title, created, modified=None, **extra):
    entries = {"Title": title, "Author": "GtPdfi corpus generator", "Creator": "GtPdfi corpus generator",
               "Producer": "GtPdfi corpus generator (make_corpus.py)", "CreationDate": created}
    if modified:
        entries["ModDate"] = modified
    entries.update(extra)
    return entries


# ---------------------------------------------------------------------------------------------------------------- fonts

STD14 = json.load(open(os.path.join(HERE, "std14-widths.json"), encoding="utf-8"))


def std14_widths(font, first=32, last=255):
    """/Widths of a standard-14 font for WinAnsiEncoding codes first..last (MuPDF's built-in metrics, equal to the Adobe AFMs)."""
    return STD14[font][first - 32:last - 32 + 1]


def text_width(font, text, size):
    """Width in points of a WinAnsi text in a standard-14 font."""
    return sum(STD14[font][b - 32] for b in text.encode("cp1252")) * size / 1000


class TrueTypeFont:
    def __init__(self, data):
        import subset_fonts
        self.data = data
        self.tables = subset_fonts.read_tables(self.data)
        self.cmap = subset_fonts.cmap_lookup(self.tables["cmap"])
        head, hhea = self.tables["head"], self.tables["hhea"]
        self.units = struct.unpack(">H", head[18:20])[0]
        self.bbox = struct.unpack(">4h", head[36:44])
        self.ascent, self.descent = struct.unpack(">hh", hhea[4:8])
        metrics = struct.unpack(">H", hhea[34:36])[0]
        hmtx = self.tables["hmtx"]
        self.advances = [struct.unpack(">H", hmtx[4 * i:4 * i + 2])[0] for i in range(metrics)]
        name = self.tables["name"]
        count, string_offset = struct.unpack(">HH", name[2:6])
        self.postscript_name = None
        for i in range(count):
            platform, encoding, language, name_id, length, offset = struct.unpack(">6H", name[6 + 12 * i:18 + 12 * i])
            if name_id == 6 and platform == 3:
                self.postscript_name = name[string_offset + offset:string_offset + offset + length].decode("utf-16-be")

    def gid(self, char):
        return self.cmap[ord(char)]

    def width(self, char):
        """Advance in 1/1000 em."""
        gid = self.gid(char)
        advance = self.advances[min(gid, len(self.advances) - 1)]
        return int(round(advance * 1000 / self.units))

    def descriptor(self, name, font_file_ref, flags=32):
        scale = 1000 / self.units
        return {"Type": N("FontDescriptor"), "FontName": N(name), "Flags": flags,
                "FontBBox": [int(round(v * scale)) for v in self.bbox], "ItalicAngle": 0,
                "Ascent": int(round(self.ascent * scale)), "Descent": int(round(self.descent * scale)),
                "CapHeight": int(round(self.ascent * scale * 0.68)), "StemV": 80, "FontFile2": font_file_ref}

    def font_file(self):
        stream = flate({"Length1": len(self.data)}, self.data)
        return stream


def to_unicode_cmap(name, codespaces, mapping):
    """A ToUnicode CMap. codespaces: list of (low bytes, high bytes); mapping: code bytes -> unicode text."""
    lines = ["/CIDInit /ProcSet findresource begin", "12 dict begin", "begincmap",
             "/CIDSystemInfo << /Registry (GtPdfi) /Ordering (UCS) /Supplement 0 >> def",
             "/CMapName /%s def" % name, "/CMapType 2 def"]
    lines.append("%d begincodespacerange" % len(codespaces))
    for low, high in codespaces:
        lines.append("<%s> <%s>" % (low.hex().upper(), high.hex().upper()))
    lines.append("endcodespacerange")
    items = sorted(mapping.items())
    for start in range(0, len(items), 100):
        chunk = items[start:start + 100]
        lines.append("%d beginbfchar" % len(chunk))
        for code, text in chunk:
            lines.append("<%s> <%s>" % (code.hex().upper(), text.encode("utf-16-be").hex().upper()))
        lines.append("endbfchar")
    lines += ["endcmap", "CMapName currentdict /CMap defineresource pop", "end", "end"]
    return ("\n".join(lines) + "\n").encode("ascii")
