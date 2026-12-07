"""Reference computation of the facts of phases W1-W6 of WRITER.md WRITER.md (GtPdfw).

Python 3 standard library only. Run from the folder spec/writer:

    python -I check/ref_writer.py [<fonts folder>]

<fonts folder> holds Source_Sans_Pro/ and Source_Code_Pro/ (the TrueType files GT ships in
feenkcom/Brick/data/fonts). The script writes ../EXPECTED-FACTS.md (next to check/) and the PDFs it
builds into check/out/.

It implements only what the facts need, rule by rule, with the section of WRITER.md next to each
part. The points that the first drafts left open (F-nn) are now rules of WRITER.md; the comments name them.
The prose of WRITER.md wins over this script.

Compression: GtPdfw compresses with ZLibWriteStream (zlib header 78 5E); this script uses Python's
zlib at level 6 (header 78 9C). Compressed bytes therefore differ, and no fact is stated on
compressed bytes: facts on documents that contain a compressed stream are stated on their
uncompressed (decoded) data and object dictionaries only, and whole-file bytes and /ID are given only
for documents without any compressed stream.
"""
import hashlib
import math
import os
import struct
import sys
import zlib
from fractions import Fraction

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, 'out')
FACTS = os.path.join(os.path.dirname(HERE), 'EXPECTED-FACTS.md')
# The repository is cloned as pharo-local/iceberg/feenkcom/gt4pdf, next to feenkcom/Brick
DEFAULT_FONTS = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)),
    '..', '..', '..', '..', 'Brick', 'data', 'fonts'))


class WriterError(Exception):
    pass


class CommandError(Exception):
    pass


class UnsupportedFontError(Exception):
    pass


# ----------------------------------------------------------------------------------------------
# §W4.2 Values
# ----------------------------------------------------------------------------------------------

def round_half_away(q):
    """`rounded` of an exact number: half away from zero (§W4.2 rule 2)."""
    q = Fraction(q)
    n = (abs(q.numerator) * 2 + q.denominator) // (2 * q.denominator)
    return -n if q < 0 else n


def exact(x):
    if isinstance(x, float):
        if math.isnan(x) or math.isinf(x):
            raise WriterError('NaN or infinity')
        return Fraction(x)  # asTrueFraction
    return Fraction(x)


def real_str(x):
    """§W4.2 rule 2."""
    n = round_half_away(exact(x) * 10000)
    if n == 0:
        return '0'
    s = '-' if n < 0 else ''
    a = abs(n)
    s += str(a // 10000)
    r = a % 10000
    if r:
        s += '.' + ('%04d' % r).rstrip('0')
    return s


def rb(x):
    return real_str(x).encode('ascii')


class Value:
    def bytes(self, readable):
        raise NotImplementedError


class Null(Value):
    def bytes(self, readable):
        return b'null'   # §W4.2 rule 12


class Bool(Value):
    def __init__(self, v):
        self.v = v

    def bytes(self, readable):
        return b'true' if self.v else b'false'


class Int(Value):
    def __init__(self, v):
        assert isinstance(v, int)
        self.v = v

    def bytes(self, readable):
        return str(self.v).encode('ascii')


class Real(Value):
    def __init__(self, v):
        exact(v)
        self.v = v

    def bytes(self, readable):
        return rb(self.v)


def name_bytes(s):
    if s == '':
        raise WriterError('empty name')
    out = bytearray(b'/')
    for b in s.encode('utf-8'):
        if b < 0x21 or b > 0x7E or b in b'#()<>[]{}/%':
            out += b'#%02X' % b
        else:
            out.append(b)
    return bytes(out)


class Name(Value):
    def __init__(self, s):
        self.s = s
        name_bytes(s)

    def bytes(self, readable):
        return name_bytes(self.s)


def literal_bytes(data):
    out = bytearray(b'(')
    for b in data:
        if b == 0x5C:
            out += b'\\\\'
        elif b == 0x28:
            out += b'\\('
        elif b == 0x29:
            out += b'\\)'
        elif b < 0x20 or b > 0x7E:
            out += b'\\%03o' % b
        else:
            out.append(b)
    out += b')'
    return bytes(out)


def text_string_data(s):
    """§W4.2 rule 6."""
    if all(0x20 <= ord(c) <= 0x7E for c in s):
        return s.encode('ascii')
    return b'\xfe\xff' + s.encode('utf-16-be')


def percent_encoded(s):
    out = []
    for c in s:
        if 0x21 <= ord(c) <= 0x7E:
            out.append(c)
        else:
            out.append(''.join('%%%02X' % b for b in c.encode('utf-8')))
    return ''.join(out)


class Lit(Value):
    def __init__(self, data):
        self.data = data

    @classmethod
    def text(cls, s):
        return cls(text_string_data(s))

    @classmethod
    def ascii(cls, s):
        return cls(s.encode('latin-1'))

    @classmethod
    def destination(cls, name):
        """§W4.2 rule 4: a destination name is the literal string of its UTF-8 bytes."""
        return cls(name.encode('utf-8'))

    @classmethod
    def uri(cls, s):
        """§W4.2 rule 4: every character outside 21-7E percent-encoded from its UTF-8 bytes."""
        return cls(percent_encoded(s).encode('ascii'))

    def bytes(self, readable):
        return literal_bytes(self.data)


class Hex(Value):
    def __init__(self, data):
        self.data = data

    def bytes(self, readable):
        return b'<' + self.data.hex().upper().encode('ascii') + b'>'


class Arr(Value):
    def __init__(self, items=()):
        self.items = list(items)

    def bytes(self, readable):
        return b'[' + b' '.join(v.bytes(readable) for v in self.items) + b']'


class Dict(Value):
    def __init__(self, entries=()):
        self.entries = []
        for k, v in entries:
            self.set(k, v)

    def set(self, key, value):
        for i, (k, _) in enumerate(self.entries):
            if k == key:
                self.entries[i] = (key, value)
                return
        self.entries.append((key, value))

    def bytes(self, readable):
        if not self.entries:
            return b'<< >>'
        pairs = [name_bytes(k) + b' ' + v.bytes(readable) for k, v in self.entries]
        if readable and len(pairs) > 4:
            return b'<<\n' + b''.join(p + b'\n' for p in pairs) + b'>>'
        return b'<< ' + b' '.join(pairs) + b' >>'


class Ref(Value):
    def __init__(self, n):
        self.n = n

    def bytes(self, readable):
        return b'%d 0 R' % self.n


class Stream:
    """§W4.2 rule 10: the keys listed for the stream, in that order, then /Length, then /Filter
    (/FlateDecode when compressed; /DCTDecode for JPEG data passed through)."""

    def __init__(self, entries, data, compress, filter=None):
        self.entries = list(entries)
        self.data = data
        self.compress = compress
        self.filter = 'FlateDecode' if compress else filter

    def written_data(self):
        return zlib.compress(self.data, 6) if self.compress else self.data

    def dictionary(self, length):
        d = Dict(self.entries)
        d.set('Length', length)
        if self.filter:
            d.set('Filter', Name(self.filter))
        return d

    def bytes(self, readable):
        data = self.written_data()
        return self.dictionary(Int(len(data))).bytes(readable) + b'\nstream\n' + data + b'\nendstream'

    def dict_bytes_uncompressed_length(self, readable):
        """The dictionary as written, with /Length shown as `<compressed length>`."""
        return self.dictionary(Name('LENGTH')).bytes(readable).replace(b'/LENGTH', b'<compressed length>')


def obj_bytes(n, value, readable):
    return b'%d 0 obj\n' % n + value.bytes(readable) + b'\nendobj\n'


# ----------------------------------------------------------------------------------------------
# §W4.3 File writer
# ----------------------------------------------------------------------------------------------

HEADER = b'%PDF-1.7\n%\xe2\xe3\xcf\xd3\n'


class FileWriter:
    def __init__(self, readable=True):
        self.readable = readable
        self.out = bytearray(HEADER)
        self.next = 1
        self.reserved = set()
        self.objects = {}       # n -> (offset, md5, kind)
        self.order = []         # numbers in writing order
        self.compressed = False
        self.object_bytes = {}  # n -> bytes (kept by this script only, to report facts)

    def reserve(self):
        n = self.next
        self.next += 1
        self.reserved.add(n)
        return Ref(n)

    def write(self, value, ref, kind):
        n = ref.n
        if n not in self.reserved or n in self.objects:
            raise WriterError('number %d not reserved or written twice' % n)
        if isinstance(value, Stream) and value.compress:
            self.compressed = True
        data = obj_bytes(n, value, self.readable)
        self.objects[n] = (len(self.out), hashlib.md5(data).digest(), kind)
        self.order.append(n)
        self.object_bytes[n] = data
        self.out += data

    def finish(self, root, info=None):
        missing = sorted(self.reserved - set(self.objects))
        if missing:
            raise WriterError('reserved and not written: %r' % missing)
        size = self.next
        xref = len(self.out)
        self.out += b'xref\n0 %d\n' % size
        self.out += b'0000000000 65535 f \n'
        for n in range(1, size):
            self.out += b'%010d 00000 n \n' % self.objects[n][0]
        self.id = hashlib.md5(b''.join(self.objects[n][1] for n in self.order)).digest()
        idh = Hex(self.id).bytes(True)
        trailer = b'<< /Size %d /Root %d 0 R' % (size, root.n)
        if info is not None:
            trailer += b' /Info %d 0 R' % info.n
        trailer += b' /ID [' + idh + b' ' + idh + b'] >>'
        self.out += b'trailer\n' + trailer + b'\nstartxref\n%d\n%%%%EOF\n' % xref
        self.xref_offset = xref
        return bytes(self.out)


# ----------------------------------------------------------------------------------------------
# §W6.1 Geometry and paint
# ----------------------------------------------------------------------------------------------

def pharo_float_rounded(x):
    t = math.trunc(x)
    if abs(x - t) < 0.5:
        return t
    return t + (1 if x > 0 else -1)


class Color:
    """Pharo Color: 10 bits per component (setRed:green:blue:), alpha as an integer 0-255
    (setAlpha: (255.0 * aFloat) asInteger), answered as alpha / 255.0."""

    def __init__(self, r, g, b, alpha=1.0, label=None):
        self.c10 = tuple(pharo_float_rounded(v * 1023.0) & 1023 for v in (r, g, b))
        self.a8 = max(0, min(255, int(255.0 * alpha)))
        self.label = label

    @property
    def rgb(self):
        return tuple(c / 1023.0 for c in self.c10)

    @property
    def alpha(self):
        return self.a8 / 255.0

    def rgb_str(self):
        return ' '.join(real_str(c) for c in self.rgb)

    def key(self):
        return self.c10


BLACK = Color(0, 0, 0, label='Color black')
BLUE = Color(0, 0, 1, label='Color blue')
RED = Color(1, 0, 0, label='Color red')


def mat_mul(a, b):
    """a * b applies a first, then b: PDF [a] x [b] (§W6.1)."""
    a1, b1, c1, d1, e1, f1 = a
    a2, b2, c2, d2, e2, f2 = b
    return (a1 * a2 + b1 * c2, a1 * b2 + b1 * d2,
            c1 * a2 + d1 * c2, c1 * b2 + d1 * d2,
            e1 * a2 + f1 * c2 + e2, e1 * b2 + f1 * d2 + f2)


IDENTITY = (1, 0, 0, 1, 0, 0)


def translation(x, y):
    return (1, 0, 0, 1, x, y)


def rotation(deg):
    rad = deg * (math.pi / 180.0)   # Pharo: degreesToRadians = self * (Pi / 180.0)
    c, s = math.cos(rad), math.sin(rad)
    return (c, s, -s, c, 0, 0)


def mat_str(m):
    return ' '.join(real_str(v) for v in m)


class Path:
    def __init__(self, segments):
        self.segments = list(segments)

    @classmethod
    def rect(cls, x, y, w, h):
        return cls([('re', x, y, w, h)])

    def description(self):
        if len(self.segments) == 1 and self.segments[0][0] == 're':
            _, x, y, w, h = self.segments[0]
            return 'rect ' + ' '.join(real_str(v) for v in (x, y, w, h))
        return 'path %d segments' % len(self.segments)

    def lines(self):
        """(line, operator) per segment, §W6.4 path segments."""
        out = []
        for s in self.segments:
            k = s[0]
            if k == 'm':
                out.append(('%s %s m' % (real_str(s[1]), real_str(s[2])), 'm'))
            elif k == 'l':
                out.append(('%s %s l' % (real_str(s[1]), real_str(s[2])), 'l'))
            elif k == 'c':   # ('c', end, c1, c2): curveTo: end via: c1 and: c2
                _, end, c1, c2 = s
                out.append((' '.join(real_str(v) for v in (c1[0], c1[1], c2[0], c2[1], end[0], end[1])) + ' c', 'c'))
            elif k == 'h':
                out.append(('h', 'h'))
            elif k == 're':
                out.append((' '.join(real_str(v) for v in s[1:]) + ' re', 're'))
        return out


class StrokeStyle:
    def __init__(self, width=1, cap=0, join=0, dash=((), 0)):
        self.width, self.cap, self.join, self.dash = width, cap, join, dash


# ----------------------------------------------------------------------------------------------
# §W7.1 TrueType files
# ----------------------------------------------------------------------------------------------

def u16(d, o):
    return struct.unpack_from('>H', d, o)[0]


def i16(d, o):
    return struct.unpack_from('>h', d, o)[0]


def u32(d, o):
    return struct.unpack_from('>I', d, o)[0]


def i32(d, o):
    return struct.unpack_from('>i', d, o)[0]


REQUIRED = ['head', 'hhea', 'maxp', 'hmtx', 'loca', 'glyf', 'cmap', 'name', 'post']


class TrueTypeFile:
    def __init__(self, data, subset=False):
        self.data = data
        tag = data[0:4]
        if tag == b'OTTO':
            raise UnsupportedFontError('CFF-based OpenType')
        if tag == b'ttcf':
            raise UnsupportedFontError('collection')
        if tag not in (b'\x00\x01\x00\x00', b'true'):
            raise UnsupportedFontError('not a TrueType file')
        n = u16(data, 4)
        self.tables = {}
        for i in range(n):
            o = 12 + 16 * i
            t = data[o:o + 4].decode('latin-1')
            self.tables[t] = (u32(data, o + 4), u32(data, o + 8), u32(data, o + 12))
        required = [t for t in REQUIRED if not (subset and t == 'cmap')]
        missing = [t for t in required if t not in self.tables]
        if missing:
            raise UnsupportedFontError('missing ' + ' '.join(missing))
        h = self.table('head')
        self.unitsPerEm = u16(h, 18)
        self.bbox = (i16(h, 36), i16(h, 38), i16(h, 40), i16(h, 42))
        self.indexToLocFormat = i16(h, 50)
        hh = self.table('hhea')
        self.ascender, self.descender, self.lineGap = i16(hh, 4), i16(hh, 6), i16(hh, 8)
        self.numberOfHMetrics = u16(hh, 34)
        self.numGlyphs = u16(self.table('maxp'), 4)
        hm = self.table('hmtx')
        self.advances, self.lsbs = [], []
        for g in range(self.numGlyphs):
            if g < self.numberOfHMetrics:
                self.advances.append(u16(hm, 4 * g))
                self.lsbs.append(i16(hm, 4 * g + 2))
            else:
                self.advances.append(self.advances[self.numberOfHMetrics - 1])
                self.lsbs.append(i16(hm, 4 * self.numberOfHMetrics + 2 * (g - self.numberOfHMetrics)))
        p = self.table('post')
        self.postVersion = u32(p, 0)
        self.italicAngle = Fraction(i32(p, 4), 65536)
        self.isFixedPitch = u32(p, 12) != 0
        if 'OS/2' in self.tables:
            o2 = self.table('OS/2')
            self.os2Version = u16(o2, 0)
            self.usWeightClass = u16(o2, 4)
            self.fsType = u16(o2, 8)
            self.capHeight = i16(o2, 88) if self.os2Version >= 2 else self.ascender
        else:
            self.os2Version, self.usWeightClass, self.fsType, self.capHeight = None, None, 0, self.ascender
        if self.fsType & 2:
            raise UnsupportedFontError('restricted embedding (fsType bit 1)')
        self.postScriptName = self.read_ps_name()
        self.cmap = {} if subset else self.read_cmap()
        self.read_loca()
        self.lowest_cp = {}
        for cp in sorted(self.cmap):
            self.lowest_cp.setdefault(self.cmap[cp], cp)

    def table(self, tag):
        _, o, l = self.tables[tag]
        return self.data[o:o + l]

    def names(self):
        d = self.table('name')
        count, storage = u16(d, 2), u16(d, 4)
        out = []
        for i in range(count):
            o = 6 + 12 * i
            pid, eid, lid, nid, ln, off = (u16(d, o + 2 * k) for k in range(6))
            raw = d[storage + off:storage + off + ln]
            out.append((pid, eid, lid, nid, raw))
        return out

    def read_ps_name(self):
        names = self.names()

        def find(pred, enc):
            for pid, eid, lid, nid, raw in names:
                if pred(pid, eid, lid, nid):
                    return raw.decode(enc)
            return None
        v = find(lambda p, e, l, n: n == 6 and p == 3 and e == 1 and l == 0x409, 'utf-16-be')
        v = v or find(lambda p, e, l, n: n == 6 and p == 3 and e == 1, 'utf-16-be')
        v = v or find(lambda p, e, l, n: n == 6 and p == 1 and e == 0, 'latin-1')
        if v:
            return v
        fam = find(lambda p, e, l, n: n == 1 and p == 3 and e == 1, 'utf-16-be') or \
            find(lambda p, e, l, n: n == 1 and p == 1 and e == 0, 'latin-1') or ''
        return fam.replace(' ', '')

    def read_cmap(self):
        d = self.table('cmap')
        n = u16(d, 2)
        subs = {}
        for i in range(n):
            o = 4 + 8 * i
            subs[(u16(d, o), u16(d, o + 2))] = u32(d, o + 4)
        self.cmapChoice = None
        for key, fmt in (((3, 10), 12), ((3, 1), 4), ((0, 4), 12), ((0, 3), 4)):
            if key in subs and u16(d, subs[key]) == fmt:
                self.cmapChoice = (key[0], key[1], fmt)
                return self.read_cmap_format(d, subs[key], fmt)
        raise UnsupportedFontError('no supported cmap')

    @staticmethod
    def read_cmap_format(d, o, fmt):
        m = {}
        if fmt == 4:
            segx2 = u16(d, o + 6)
            seg = segx2 // 2
            ends = o + 14
            starts = ends + segx2 + 2
            deltas = starts + segx2
            ranges = deltas + segx2
            for s in range(seg):
                end, start = u16(d, ends + 2 * s), u16(d, starts + 2 * s)
                delta, ro = i16(d, deltas + 2 * s), u16(d, ranges + 2 * s)
                for c in range(start, end + 1):
                    if c == 0xFFFF:
                        continue
                    if ro == 0:
                        g = (c + delta) & 0xFFFF
                    else:
                        ga = ranges + 2 * s + ro + 2 * (c - start)
                        g = u16(d, ga)
                        if g:
                            g = (g + delta) & 0xFFFF
                    if g:
                        m[c] = g
        else:
            ngroups = u32(d, o + 12)
            for k in range(ngroups):
                go = o + 16 + 12 * k
                s, e, g0 = u32(d, go), u32(d, go + 4), u32(d, go + 8)
                for c in range(s, e + 1):
                    if g0 + c - s:
                        m[c] = g0 + c - s
        return m

    def read_loca(self):
        l = self.table('loca')
        if self.indexToLocFormat == 0:
            self.loca = [2 * u16(l, 2 * i) for i in range(self.numGlyphs + 1)]
        else:
            self.loca = [u32(l, 4 * i) for i in range(self.numGlyphs + 1)]

    def glyph_bytes(self, g):
        _, o, _ = self.tables['glyf']
        return self.data[o + self.loca[g]:o + self.loca[g + 1]]

    def components(self, g):
        """(glyph index, offset of its index field in the glyph, flags) per component."""
        b = self.glyph_bytes(g)
        if len(b) < 10 or i16(b, 0) >= 0:
            return []
        out = []
        o = 10
        while True:
            flags = u16(b, o)
            out.append((u16(b, o + 2), o + 2, flags))
            o += 4 + (4 if flags & 1 else 2)
            if flags & 0x8:
                o += 2
            elif flags & 0x40:
                o += 4
            elif flags & 0x80:
                o += 8
            if not flags & 0x20:
                break
        return out

    def glyph_of(self, ch):
        return self.cmap.get(ord(ch), 0)

    def text_of_glyph(self, g):
        cp = self.lowest_cp.get(g)
        return '' if cp is None else chr(cp)

    def th(self, v):
        """whole thousandths of an em, rounded half up as MuPDF reads widths (§W7.2)."""
        return math.floor(Fraction(v * 1000, self.unitsPerEm) + Fraction(1, 2))


# ----------------------------------------------------------------------------------------------
# §W7.3 glyph runs, §W7.6 subsets, §W7.5 tags and CMaps
# ----------------------------------------------------------------------------------------------

class GlyphRun:
    def __init__(self, face, s, size):
        self.face, self.size, self.string = face, size, s
        self.entries = [(face.glyph_of(c), c, face.advances[face.glyph_of(c)], 0) for c in s]
        self.missing = [c for c in s if face.glyph_of(c) == 0]

    def width(self):
        return sum(Fraction(self.face.th(a) * self.size, 1000) for _, _, a, _ in self.entries)


def checksum(b):
    b = b + b'\0' * (-len(b) % 4)
    return sum(struct.unpack('>%dI' % (len(b) // 4), b)) & 0xFFFFFFFF


def build_subset(face, code_glyphs):
    """§W7.6. code_glyphs: original glyph of code 1..n. Answers (bytes, glyph list, info)."""
    glyphs = [0] + list(code_glyphs)
    before = list(glyphs)
    i = 1
    while i < len(glyphs):
        for comp, _, _ in face.components(glyphs[i]):
            if comp not in glyphs:
                glyphs.append(comp)
        i += 1
    new_index = {}
    for k, g in enumerate(glyphs):
        new_index.setdefault(g, k)
    glyf = bytearray()
    loca = []
    rewritten = {}
    for k, g in enumerate(glyphs):
        loca.append(len(glyf))
        b = bytearray(face.glyph_bytes(g))
        comps = face.components(g)
        if comps:
            # §W7.6: indexes rewritten in every composite, point-matched ones included (point numbers kept)
            for comp, off, flags in comps:
                struct.pack_into('>H', b, off, new_index[comp])
            rewritten[k] = [(comp, new_index[comp]) for comp, _, _ in comps]
        glyf += b      # §W7.6: no padding between glyphs
    loca.append(len(glyf))
    n = len(glyphs)
    t = {}
    t['glyf'] = bytes(glyf)
    t['loca'] = b''.join(struct.pack('>I', v) for v in loca)
    head = bytearray(face.table('head'))
    struct.pack_into('>I', head, 8, 0)
    struct.pack_into('>h', head, 50, 1)
    t['head'] = head
    hhea = bytearray(face.table('hhea'))
    struct.pack_into('>H', hhea, 34, n)
    t['hhea'] = bytes(hhea)
    t['hmtx'] = b''.join(struct.pack('>Hh', face.advances[g], face.lsbs[g]) for g in glyphs)
    maxp = bytearray(face.table('maxp'))
    struct.pack_into('>H', maxp, 4, n)
    t['maxp'] = bytes(maxp)
    post = bytearray(face.table('post')[:32])   # §W7.6: the original 32-byte header, WRITER.md.0
    struct.pack_into('>I', post, 0, 0x00030000)
    t['post'] = bytes(post)
    for tag in ('name', 'OS/2', 'cvt ', 'fpgm', 'prep'):
        if tag in face.tables:
            t[tag] = face.table(tag)
    tags = sorted(t, key=lambda s: s.encode('latin-1'))
    num = len(tags)
    es = int(math.floor(math.log2(num)))
    sr = (2 ** es) * 16
    header = struct.pack('>IHHHH', 0x00010000, num, sr, es, num * 16 - sr)
    offset = 12 + 16 * num
    records, body = bytearray(), bytearray()
    head_offset = None
    for tag in tags:
        data = bytes(t[tag])
        if tag == 'head':
            head_offset = offset
        records += tag.encode('latin-1') + struct.pack('>III', checksum(data), offset, len(data))
        padded = data + b'\0' * (-len(data) % 4)   # §W7.6: every table, the last included, padded
        body += padded
        offset += len(padded)
    font = bytearray(header + records + body)
    adj = (0xB1B0AFBA - checksum(bytes(font))) & 0xFFFFFFFF
    struct.pack_into('>I', font, head_offset + 8, adj)
    info = {'tables': tags, 'numGlyphs': n, 'before': before, 'after': glyphs, 'rewritten': rewritten,
            'checkSumAdjustment': adj,
            'records': [(tag, checksum(bytes(t[tag])), len(t[tag])) for tag in tags]}
    return bytes(font), glyphs, info


def subset_tag(ps, codes):
    m = hashlib.md5()
    m.update(ps.encode('utf-8'))
    for g, text in codes:
        m.update(struct.pack('>H', g) + text.encode('utf-8') + b'\0')
    d = m.digest()
    return ''.join(chr(65 + d[i] % 26) for i in range(6)), d


def tounicode_text(codes):
    listed = [(i + 1, text) for i, (_, text) in enumerate(codes) if text != '']
    lines = ['/CIDInit /ProcSet findresource begin', '12 dict begin', 'begincmap',
             '/CIDSystemInfo << /Registry (Adobe) /Ordering (UCS) /Supplement 0 >> def',
             '/CMapName /Adobe-Identity-UCS def', '/CMapType 2 def', '1 begincodespacerange',
             '<0000> <FFFF>', 'endcodespacerange']
    for k in range(0, len(listed), 100):
        block = listed[k:k + 100]
        lines.append('%d beginbfchar' % len(block))
        for code, text in block:
            lines.append('<%04X> <%s>' % (code, text.encode('utf-16-be').hex().upper()))
        lines.append('endbfchar')
    lines += ['endcmap', 'CMapName currentdict /CIDResource defineresource pop', 'end', 'end']
    return ''.join(l + '\n' for l in lines)   # §W7.5: every line, the last included, ends with LF


class FontResource:
    def __init__(self, face, name, refs):
        self.face, self.name, self.refs = face, name, refs
        self.codes = []          # (glyph, text)
        self.index = {}          # (glyph, text) -> code
        self.first = []          # first command index per code

    def code_of(self, glyph, text, command_index):
        key = (glyph, text)
        if key not in self.index:
            if len(self.codes) >= 65535:
                raise WriterError('more than 65535 codes')
            self.codes.append(key)
            self.index[key] = len(self.codes)
            self.first.append(command_index)
        return self.index[key]

    def objects(self, readable):
        f = self.face
        ps = f.postScriptName
        tag, _ = subset_tag(ps, self.codes)
        base = tag + '+' + ps
        sub, glyphs, info = build_subset(f, [g for g, _ in self.codes])
        self.subset, self.subset_info, self.tag = sub, info, tag
        widths = [Real(f.th(f.advances[g])) for g, _ in self.codes]
        type0 = Dict([('Type', Name('Font')), ('Subtype', Name('Type0')), ('BaseFont', Name(base)),
                      ('Encoding', Name('Identity-H')), ('DescendantFonts', Arr([self.refs[1]])),
                      ('ToUnicode', self.refs[4])])
        cid = Dict([('Type', Name('Font')), ('Subtype', Name('CIDFontType2')), ('BaseFont', Name(base)),
                    ('CIDSystemInfo', Dict([('Registry', Lit.ascii('Adobe')), ('Ordering', Lit.ascii('Identity')),
                                            ('Supplement', Int(0))])),
                    ('FontDescriptor', self.refs[2]), ('DW', Real(f.th(f.advances[0]))),
                    ('W', Arr([Int(1), Arr(widths)])), ('CIDToGIDMap', Name('Identity'))])
        flags = 32 + (64 if f.italicAngle != 0 else 0) + (1 if f.isFixedPitch else 0)
        desc = Dict([('Type', Name('FontDescriptor')), ('FontName', Name(base)), ('Flags', Int(flags)),
                     ('FontBBox', Arr([Real(f.th(v)) for v in f.bbox])), ('ItalicAngle', Real(f.italicAngle)),
                     ('Ascent', Real(f.th(f.ascender))), ('Descent', Real(f.th(f.descender))),
                     ('CapHeight', Real(f.th(f.capHeight))), ('StemV', Int(80)), ('FontFile2', self.refs[3])])
        ff = Stream([('Length1', Int(len(sub)))], sub, True)
        self.cmap_text = tounicode_text(self.codes)
        tu = Stream([], self.cmap_text.encode('ascii'), True)
        return [(type0, 'Font'), (cid, 'CIDFont'), (desc, 'FontDescriptor'), (ff, 'FontFile'), (tu, 'ToUnicode')]


# ----------------------------------------------------------------------------------------------
# §W5.4 JPEG
# ----------------------------------------------------------------------------------------------

def jpeg_info(b):
    if b[0:2] != b'\xff\xd8':
        raise WriterError('not a JPEG')
    o = 2
    while o < len(b):
        if b[o] != 0xFF:
            raise WriterError('bad marker')
        m = b[o + 1]
        if m in (0xD8, 0x01) or 0xD0 <= m <= 0xD7:
            o += 2
            continue
        ln = u16(b, o + 2)
        if m in (0xC0, 0xC1, 0xC2):
            h, w, nc = u16(b, o + 5), u16(b, o + 7), b[o + 9]
            if nc not in (1, 3):
                raise WriterError('component count %d' % nc)
            return w, h, nc
        if m == 0xDA:
            break
        o += 2 + ln
    raise WriterError('no SOF0-SOF2 marker')


def tiny_jpeg():
    """A 1x1 baseline (SOF0) JFIF JPEG, 3 components YCbCr all 128 (a mid gray), built by hand:
    one quantization table of 1s, a DC and an AC Huffman table with the single 1-bit code '0' for
    symbol 0 (DC difference category 0 / AC end-of-block); scan: 3 x (DC '0', EOB '0') = 6 zero bits,
    padded with 1 bits: 0x03."""
    soi = b'\xff\xd8'
    app0 = b'\xff\xe0' + struct.pack('>H', 16) + b'JFIF\x00\x01\x01\x00' + struct.pack('>HH', 1, 1) + b'\x00\x00'
    dqt = b'\xff\xdb' + struct.pack('>H', 67) + b'\x00' + b'\x01' * 64
    sof = b'\xff\xc0' + struct.pack('>HBHHB', 17, 8, 1, 1, 3) + b'\x01\x11\x00\x02\x11\x00\x03\x11\x00'
    counts = b'\x01' + b'\x00' * 15
    dht_dc = b'\xff\xc4' + struct.pack('>H', 20) + b'\x00' + counts + b'\x00'
    dht_ac = b'\xff\xc4' + struct.pack('>H', 20) + b'\x10' + counts + b'\x00'
    sos = b'\xff\xda' + struct.pack('>HB', 12, 3) + b'\x01\x00\x02\x00\x03\x00' + b'\x00\x3f\x00'
    scan = b'\x03'
    eoi = b'\xff\xd9'
    return soi + app0 + dqt + sof + dht_dc + dht_ac + sos + scan + eoi


# ----------------------------------------------------------------------------------------------
# §W6 Commands, the PDF target, the state tracker, execution and records
# ----------------------------------------------------------------------------------------------

def quote_text(s):
    out = []
    for c in s:
        o = ord(c)
        if c in '"\\' or o < 0x20 or o > 0x7E:
            out.append('\\u%04X' % o if o <= 0xFFFF else '\\u%06X' % o)
        else:
            out.append(c)
    return '"' + ''.join(out) + '"'


class Cmd:
    content = True
    builder = ''

    def description(self):
        raise NotImplementedError


class BeginPage(Cmd):
    content = False

    def __init__(self, w, h):
        self.w, self.h = w, h

    def description(self):
        return 'begin page %s %s' % (real_str(self.w), real_str(self.h))


class EndPage(Cmd):
    content = False   # §W6.2: begin page and end page are not content commands: no comment line

    def description(self):
        return 'end page'


class BeginGroup(Cmd):
    def __init__(self, matrix=IDENTITY, clip=None, rule='nonzero'):
        self.matrix, self.clip, self.rule = matrix, clip, rule

    def description(self):
        # rule (F-41, now in WRITER.md): `matrix` is always described, also the identity (the table shows only a translation)
        d = 'group matrix ' + mat_str(self.matrix)
        if self.clip is not None:
            d += ' clip ' + self.clip.description()
            if self.rule == 'evenodd':
                # rule (F-41, now in WRITER.md): `[clip even-odd]` read as ` even-odd` after the clip path
                d += ' even-odd'
        return d


class EndGroup(Cmd):
    def description(self):
        return 'end group'


class Fill(Cmd):
    def __init__(self, path, color, rule='nonzero'):
        self.path, self.color, self.rule = path, color, rule

    def description(self):
        """§W6.2: `[even-odd]` after the path, `[alpha a]` after the colour when alpha < 1."""
        d = 'fill ' + self.path.description()
        if self.rule == 'evenodd':
            d += ' even-odd'
        return d + ' rgb ' + self.color.rgb_str() + alpha_part(self.color)


def alpha_part(color):
    return ' alpha ' + real_str(color.alpha) if color.a8 < 255 else ''


class Stroke(Cmd):
    def __init__(self, path, color, style):
        self.path, self.color, self.style = path, color, style

    def description(self):
        """§W6.2: `[alpha a] [cap round|square] [join round|bevel] [dash [l1 l2 ...] p]` after the width."""
        st = self.style
        d = 'stroke %s rgb %s width %s' % (self.path.description(), self.color.rgb_str(), real_str(st.width))
        d += alpha_part(self.color)
        if st.cap:
            d += ' cap ' + {1: 'round', 2: 'square'}[st.cap]
        if st.join:
            d += ' join ' + {1: 'round', 2: 'bevel'}[st.join]
        if st.dash != ((), 0):
            d += ' dash [%s] %s' % (' '.join(real_str(v) for v in st.dash[0]), real_str(st.dash[1]))
        return d


class Text(Cmd):
    def __init__(self, run, x, y, color=BLACK):
        self.run, self.x, self.y, self.color = run, x, y, color

    def description(self):
        d = 'text %s %s %s at %s %s' % (quote_text(self.run.string), self.run.face.postScriptName,
                                        real_str(self.run.size), real_str(self.x), real_str(self.y))
        if self.color.key() != BLACK.key():
            d += ' rgb ' + self.color.rgb_str() + alpha_part(self.color)
        return d


class Image(Cmd):
    def __init__(self, jpeg, x, y, w, h):
        self.jpeg = jpeg
        self.pw, self.ph, self.nc = jpeg_info(jpeg)
        self.rect = (x, y, w, h)

    def description(self):
        return 'image %dx%d in %s' % (self.pw, self.ph, ' '.join(real_str(v) for v in self.rect))


class UriTarget:
    def __init__(self, uri):
        self.uri = uri

    def description(self):
        # rule (F-42, now in WRITER.md): the description shows the URI percent-encoded as written (descriptions are ASCII)
        return 'to uri ' + percent_encoded(self.uri)

    def entry(self):
        return ('A', Dict([('S', Name('URI')), ('URI', Lit.uri(self.uri))]))


class DestinationTarget:
    def __init__(self, name):
        self.name = name

    def description(self):
        return 'to destination ' + quote_text(self.name)

    def entry(self):
        return ('Dest', Lit.destination(self.name))


class Link(Cmd):
    def __init__(self, x, y, w, h, target):
        self.rect = (x, y, w, h)
        self.target = UriTarget(target) if isinstance(target, str) else target

    def description(self):
        return 'link %s %s' % (' '.join(real_str(v) for v in self.rect), self.target.description())


class Destination(Cmd):
    def __init__(self, name, top):
        self.name, self.top = name, top

    def description(self):
        return 'destination %s top %s' % (quote_text(self.name), real_str(self.top))


class Outline(Cmd):
    content = False

    def __init__(self, title, level, dest):
        self.title, self.level, self.dest = title, level, dest

    def description(self):
        return 'outline %d %s to %s' % (self.level, quote_text(self.title), quote_text(self.dest))


class PageLabel(Cmd):
    content = False

    def __init__(self, style, prefix=None, start=1):
        self.style, self.prefix, self.start = style, prefix, start

    def description(self):
        d = 'page label ' + {'D': 'decimal', 'r': 'lower roman'}[self.style]
        if self.prefix is not None:
            d += ' prefix ' + quote_text(self.prefix)
        if self.start != 1:
            d += ' start %d' % self.start
        return d

    def text_of(self, k):
        """The label of the k-th page (0-based) of this label's range."""
        n = self.start + k
        return (self.prefix or '') + (str(n) if self.style == 'D' else roman(n))


def roman(n):
    out = ''
    for v, s in ((1000, 'm'), (900, 'cm'), (500, 'd'), (400, 'cd'), (100, 'c'), (90, 'xc'), (50, 'l'), (40, 'xl'),
                 (10, 'x'), (9, 'ix'), (5, 'v'), (4, 'iv'), (1, 'i')):
        while n >= v:
            out += s
            n -= v
    return out


class Information(Cmd):
    content = False   # rule (F-43, now in WRITER.md): outline and information write no comment line; the facts keep them outside pages

    def __init__(self, title):
        self.title = title

    def description(self):
        return 'information ' + quote_text(self.title)


class DeferredPages(Cmd):
    """§W5.10: `content(k, context)` answers the content commands of deferred page k."""
    content = False

    def __init__(self, count, size, content):
        self.count, self.size, self.content_of = count, size, content

    def description(self):
        return 'deferred pages %d' % self.count


class ResumeDeferredPage(Cmd):
    content = False

    def __init__(self, k, position):
        self.k, self.position = k, position

    def description(self):
        return 'resume deferred page %d' % self.k


class Tracker:
    """§W6.4 the state tracker: a page starts from the PDF initial state."""

    def __init__(self):
        self.s = {'fill': BLACK.key(), 'stroke': BLACK.key(), 'ca': 1.0, 'CA': 1.0, 'w': 1, 'J': 0, 'j': 0,
                  'd': ((), 0), 'font': None}
        self.stack = []

    def push(self):
        self.stack.append(dict(self.s))

    def pop(self):
        self.s = self.stack.pop()


class Record:
    def __init__(self, index, cmd, start):
        self.index, self.cmd, self.start = index, cmd, start
        self.end = start
        self.operators = []
        self.objects = []


class Page:
    def __init__(self, index, w, h, ref, content_ref):
        self.index, self.w, self.h, self.ref, self.content_ref = index, w, h, ref, content_ref
        self.content = bytearray()
        self.gs_names, self.font_names, self.xobj_names = [], [], []   # (name, ref) in first-use order
        self.first_used = []   # (kind, value, ref) of images and graphics states first used on this page
        self.links = []
        self.depth = 0
        self.records = []
        self.deferred = None   # (resources ref, annotation array ref) of a deferred page


class Document:
    """The document writer and the PDF target together (§W5, §W6.3, §W6.4)."""

    def __init__(self, readable=True):
        self.readable = readable
        self.fw = FileWriter(readable)
        self.catalog = self.fw.reserve()
        self.pages_root = self.fw.reserve()
        self.page_refs = []
        self.page = None
        self.fonts = []            # FontResource in first-use order
        self.font_by_face = {}
        self.gstates = {}          # (op, alpha string) -> ref
        self.images = {}           # md5 identity -> ref
        self.dests = {}
        self.outline = []
        self.labels = {}           # page index (0-based) -> PageLabel
        self.pending_label = None
        self.index = 0
        self.page_records = []
        self.doc_records = []
        self.current = None
        self.deferred = []         # (command, k, page index, page, resources, content, annotation array refs)
        self.information = None
        self.problems = []
        self.link_destinations = []

    # --- execution (§W6.6: after the source, the deferred pages' commands, one step each)
    def run(self, commands):
        for c in commands:
            self.step(c)
        if self.page is not None:
            raise CommandError('end of source while a page is open')
        for i, (cmd, k, *_) in enumerate(list(self.deferred)):
            self.step(ResumeDeferredPage(k, i))
            for each in cmd.content_of(k, self):
                self.step(each)
            self.step(EndPage())
        return self.finish()

    def step(self, c):
        self.index += 1
        before = len(self.fw.order)
        rec = Record(self.index, c, len(self.page.content) if self.page else 0)
        self.current = rec
        if c.content:
            if self.page is None:
                raise CommandError('content command outside a page: ' + c.description())
            if self.readable:
                self.line('%% %d %s' % (self.index, c.description()), None)
        getattr(self, 'exec_' + type(c).__name__)(c)
        rec.objects = [(n, self.fw.objects[n][2]) for n in self.fw.order[before:]]
        if isinstance(c, (BeginPage, ResumeDeferredPage)) or c.content:
            rec.end = len(self.page.content)
            self.page.records.append(rec)
        elif isinstance(c, EndPage):
            # §W6.7: empty interval for end page. rule (F-40, now in WRITER.md): the empty interval at the end of
            # the content, `(size + 1) to: size`; begin page has `1 to: 0`.
            self.last_page.records.append(rec)
            rec.end = rec.start
        else:
            self.doc_records.append(rec)

    def line(self, text, op):
        self.page.content += text.encode('ascii') + b'\n'
        if op:
            self.current.operators.append(op)

    # --- commands
    def exec_BeginPage(self, c):
        if self.page is not None:
            raise CommandError('begin page inside a page')
        ref = self.fw.reserve()
        cref = self.fw.reserve()
        self.page = Page(len(self.page_refs) + 1, c.w, c.h, ref, cref)
        self.current.start = 0
        self.page_refs.append(ref)
        self.tracker = Tracker()
        self.apply_pending_label()

    def exec_EndPage(self, c):
        p = self.page
        if p is None or p.depth != 0:
            raise CommandError('end page outside a page or with open groups')
        annot_refs = [self.fw.reserve() for _ in p.links]
        compress = (not self.readable) and len(p.content) > 0
        self.fw.write(Stream([], bytes(p.content), compress), p.content_ref, 'Content')
        for kind, value, ref in p.first_used:
            self.fw.write(value, ref, kind)
        for (rect, target), ref in zip(p.links, annot_refs):
            x, y, w, h = rect
            a = Dict([('Type', Name('Annot')), ('Subtype', Name('Link')),
                      ('Rect', Arr([Real(x), Real(y), Real(x + w), Real(y + h)])),
                      ('Border', Arr([Int(0), Int(0), Int(0)])), ('F', Int(4)), target.entry()])
            self.fw.write(a, ref, 'Annotation')
        res = Dict()
        for key, names in (('ExtGState', p.gs_names), ('Font', p.font_names), ('XObject', p.xobj_names)):
            if names:
                res.set(key, Dict([(n, r) for n, r in names]))
        if p.deferred is not None:
            # §W4.5 item 6, §W5.10: content, first used objects, links, annotation array, resources
            self.fw.write(Arr(annot_refs), p.deferred[1], 'AnnotationArray')
            self.fw.write(res, p.deferred[0], 'Resources')
        else:
            pd = Dict([('Type', Name('Page')), ('Parent', self.pages_root),
                       ('MediaBox', Arr([Int(0), Int(0), Real(p.w), Real(p.h)])), ('Resources', res),
                       ('Contents', p.content_ref)])
            if p.links:
                pd.set('Annots', Arr(annot_refs))
            self.fw.write(pd, p.ref, 'Page')
        self.page_records.append(p)
        self.last_page = p
        self.page = None

    def exec_DeferredPages(self, c):
        """§W4.5 item 5, §W5.10."""
        if self.page is not None:
            raise CommandError('deferred pages inside a page')
        for k in range(1, c.count + 1):
            ref, res, cont, annots = (self.fw.reserve() for _ in range(4))
            self.page_refs.append(ref)
            self.apply_pending_label()
            w, h = c.size
            self.fw.write(Dict([('Type', Name('Page')), ('Parent', self.pages_root),
                                ('MediaBox', Arr([Int(0), Int(0), Real(w), Real(h)])), ('Resources', res),
                                ('Contents', cont), ('Annots', annots)]), ref, 'Page')
            self.deferred.append((c, k, len(self.page_refs), ref, res, cont, annots))

    def exec_ResumeDeferredPage(self, c):
        cmd, k, index, ref, res, cont, annots = self.deferred[c.position]
        w, h = cmd.size
        self.page = Page(index, w, h, ref, cont)
        self.page.deferred = (res, annots)
        self.tracker = Tracker()

    def exec_Information(self, c):
        self.information = c

    def apply_pending_label(self):
        if self.pending_label is not None:
            self.labels[len(self.page_refs) - 1] = self.pending_label
            self.pending_label = None

    # --- the deferred context (§W5.10)
    def destination_page_index_of(self, name):
        pref = self.dests[name][0]
        return next(i + 1 for i, r in enumerate(self.page_refs) if r is pref)

    def label_text_of_page_index(self, index):
        starts = [i for i in self.labels if i <= index - 1]
        if not self.labels:
            return str(index)
        if not starts:
            return str(index)   # pages before the first label: `0 << /S /D >>` (§W5.8)
        s = max(starts)
        return self.labels[s].text_of(index - 1 - s)

    def gs(self, op, alpha):
        """§W5.3: one graphics state per distinct (kind, alpha), alpha 1 included."""
        t = self.tracker.s
        if t[op] == alpha:
            return
        key = (op, real_str(alpha))
        p = self.page
        if key not in self.gstates:
            ref = self.fw.reserve()
            self.gstates[key] = ref
            p.first_used.append(('ExtGState', Dict([('Type', Name('ExtGState')), (op, Real(alpha))]), ref))
        ref = self.gstates[key]
        names = [n for n, r in p.gs_names if r is ref]
        if names:
            name = names[0]
        else:
            name = 'GS%d' % (len(p.gs_names) + 1)
            p.gs_names.append((name, ref))
        self.line('/%s gs' % name, 'gs')
        t[op] = alpha

    def fill_color(self, color):
        self.gs('ca', color.alpha)
        if self.tracker.s['fill'] != color.key():
            self.line(color.rgb_str() + ' rg', 'rg')
            self.tracker.s['fill'] = color.key()

    def path(self, path):
        for text, op in path.lines():
            self.line(text, op)

    def exec_BeginGroup(self, c):
        self.page.depth += 1
        self.line('q', 'q')
        self.tracker.push()
        if c.matrix != IDENTITY:
            self.line(mat_str(c.matrix) + ' cm', 'cm')
        if c.clip is not None:
            self.path(c.clip)
            self.line('W' if c.rule == 'nonzero' else 'W*', 'W' if c.rule == 'nonzero' else 'W*')
            self.line('n', 'n')   # §W6.4: `W` (or `W*`) and `n` on two lines

    def exec_EndGroup(self, c):
        if self.page.depth == 0:
            raise CommandError('end group without a group')
        self.page.depth -= 1
        self.line('Q', 'Q')
        self.tracker.pop()

    def exec_Fill(self, c):
        self.fill_color(c.color)
        self.path(c.path)
        op = 'f' if c.rule == 'nonzero' else 'f*'
        self.line(op, op)

    def exec_Stroke(self, c):
        t = self.tracker.s
        self.gs('CA', c.color.alpha)
        if t['stroke'] != c.color.key():
            self.line(c.color.rgb_str() + ' RG', 'RG')
            t['stroke'] = c.color.key()
        st = c.style
        if t['w'] != st.width:
            self.line(real_str(st.width) + ' w', 'w')
            t['w'] = st.width
        if t['J'] != st.cap:
            self.line('%d J' % st.cap, 'J')
            t['J'] = st.cap
        if t['j'] != st.join:
            self.line('%d j' % st.join, 'j')
            t['j'] = st.join
        if t['d'] != st.dash:
            self.line('[%s] %s d' % (' '.join(real_str(v) for v in st.dash[0]), real_str(st.dash[1])), 'd')
            t['d'] = st.dash
        self.path(c.path)
        self.line('S', 'S')

    def font_resource(self, face):
        key = id(face)
        if key not in self.font_by_face:
            refs = [self.fw.reserve() for _ in range(5)]
            fr = FontResource(face, 'F%d' % (len(self.fonts) + 1), refs)
            self.fonts.append(fr)
            self.font_by_face[key] = fr
        return self.font_by_face[key]

    def exec_Text(self, c):
        run = c.run
        if not run.entries:
            return
        fr = self.font_resource(run.face)
        p = self.page
        if not any(n == fr.name for n, _ in p.font_names):
            p.font_names.append((fr.name, fr.refs[0]))
        codes = [fr.code_of(g, ch, self.index) for g, ch, _, _ in run.entries]
        self.fill_color(c.color)
        self.line('BT', 'BT')
        if self.tracker.s['font'] != (fr.name, run.size):
            self.line('/%s %s Tf' % (fr.name, real_str(run.size)), 'Tf')
            self.tracker.s['font'] = (fr.name, run.size)
        self.line('1 0 0 1 %s %s Tm' % (real_str(c.x), real_str(c.y)), 'Tm')
        self.line('<%s> Tj' % ''.join('%04X' % k for k in codes), 'Tj')
        self.line('ET', 'ET')

    def exec_Image(self, c):
        ident = hashlib.md5(b'Jpeg' + struct.pack('>II', c.pw, c.ph) + c.jpeg).hexdigest()
        p = self.page
        if ident not in self.images:
            ref = self.fw.reserve()
            self.images[ident] = ref
            cs = {1: 'DeviceGray', 3: 'DeviceRGB'}[c.nc]
            d = Stream([('Type', Name('XObject')), ('Subtype', Name('Image')), ('Width', Int(c.pw)),
                        ('Height', Int(c.ph)), ('ColorSpace', Name(cs)), ('BitsPerComponent', Int(8))],
                       c.jpeg, False, 'DCTDecode')
            p.first_used.append(('Image', d, ref))
        ref = self.images[ident]
        names = [n for n, r in p.xobj_names if r is ref]
        name = names[0] if names else 'Im%d' % (1 + len([n for n, _ in p.xobj_names if n.startswith('Im')]))
        if not names:
            p.xobj_names.append((name, ref))
        x, y, w, h = c.rect
        self.gs('ca', 1.0)   # §W5.3, §W6.4: fill alpha 1 before an image
        self.line('q', 'q')
        self.line('%s 0 0 %s %s %s cm' % (real_str(w), real_str(h), real_str(x), real_str(y)), 'cm')
        self.line('/%s Do' % name, 'Do')
        self.line('Q', 'Q')

    def exec_Link(self, c):
        self.page.links.append((c.rect, c.target))
        if isinstance(c.target, DestinationTarget):
            self.link_destinations.append(c.target.name)

    def exec_Destination(self, c):
        if c.name in self.dests:
            self.problems.append(('GtPdfwDuplicateDestination', c.name))
        else:
            self.dests[c.name] = (self.page.ref, c.top)

    def exec_Outline(self, c):
        self.outline.append(c)

    def exec_PageLabel(self, c):
        if self.page is not None:
            raise CommandError('page label inside a page')
        self.pending_label = c

    # --- finish (§W4.5 item 6; the deferred pages' content ran as steps before, in run)
    def finish(self):
        if self.page is not None:
            raise CommandError('end of source while a page is open')
        if not self.page_refs:
            raise WriterError('a document without pages')
        for name in dict.fromkeys(self.link_destinations):
            if name not in self.dests:
                self.problems.append(('GtPdfwUndefinedDestination', name))
        for fr in self.fonts:
            for (value, kind), ref in zip(fr.objects(self.readable), fr.refs):
                self.fw.write(value, ref, kind)
        self.fw.write(Dict([('Type', Name('Pages')), ('Kids', Arr(self.page_refs)), ('Count', Int(len(self.page_refs)))]),
                      self.pages_root, 'Pages')
        cat = Dict([('Type', Name('Catalog')), ('Pages', self.pages_root)])
        if self.labels:
            nums = []
            if 0 not in self.labels:
                nums += [Int(0), Dict([('S', Name('D'))])]
            for idx in sorted(self.labels):
                l = self.labels[idx]
                d = Dict([('S', Name(l.style))])
                if l.prefix is not None:
                    d.set('P', Lit.text(l.prefix))
                if l.start != 1:
                    d.set('St', Int(l.start))
                nums += [Int(idx), d]
            cat.set('PageLabels', Dict([('Nums', Arr(nums))]))
        if self.outline:
            oref = self.write_outline()
            cat.set('Outlines', oref)
            cat.set('PageMode', Name('UseOutlines'))
        if self.dests:
            nref = self.fw.reserve()   # §W4.5 item 6: reserved and written now
            names = []
            for name in sorted(self.dests, key=lambda s: s.encode('utf-8')):
                pref, top = self.dests[name]
                names += [Lit.destination(name), Arr([pref, Name('XYZ'), Int(0), Real(top), Int(0)])]
            self.fw.write(Dict([('Names', Arr(names))]), nref, 'Names')
            cat.set('Names', Dict([('Dests', nref)]))
        iref = None
        if self.information is not None:
            iref = self.fw.reserve()   # §W4.5 item 6, §W5.9
            self.fw.write(Dict([('Title', Lit.text(self.information.title)), ('Producer', Lit.ascii('GtPdfw'))]),
                          iref, 'Info')
        self.fw.write(cat, self.catalog, 'Catalog')
        return self.fw.finish(self.catalog, iref)

    def write_outline(self):
        roots, last = [], {}
        nodes = []
        for c in self.outline:
            node = {'title': c.title, 'dest': c.dest, 'level': c.level, 'children': []}
            parent = None
            for lv in range(c.level - 1, 0, -1):
                if lv in last:
                    parent = last[lv]
                    break
            (parent['children'] if parent else roots).append(node)
            node['parent'] = parent
            node['open'] = c.level == 1
            last[c.level] = node
            for lv in list(last):
                if lv > c.level:
                    del last[lv]
            nodes.append(node)
        oref = self.fw.reserve()

        def pre(ns):
            for n in ns:
                yield n
                yield from pre(n['children'])
        order = list(pre(roots))
        for n in order:
            n['ref'] = self.fw.reserve()

        def visible(n):
            return len(n['children']) if n['open'] else 0
        total = len(roots) + sum(visible(n) for n in roots)
        self.fw.write(Dict([('Type', Name('Outlines')), ('First', roots[0]['ref']), ('Last', roots[-1]['ref']),
                            ('Count', Int(total))]), oref, 'Outlines')
        self.outline_tree = (roots, order, total)
        for n in order:
            sibs = n['parent']['children'] if n['parent'] else roots
            i = sibs.index(n)
            d = Dict([('Title', Lit.text(n['title'])), ('Parent', n['parent']['ref'] if n['parent'] else oref)])
            if i > 0:
                d.set('Prev', sibs[i - 1]['ref'])
            if i < len(sibs) - 1:
                d.set('Next', sibs[i + 1]['ref'])
            if n['children']:
                d.set('First', n['children'][0]['ref'])
                d.set('Last', n['children'][-1]['ref'])
                n['count'] = visible(n) if n['open'] else -len(n['children'])
                d.set('Count', Int(n['count']))
            d.set('Dest', Lit.destination(n['dest']))
            self.fw.write(d, n['ref'], 'OutlineItem')
        return oref


A4 = (Fraction(5952756, 10000), Fraction(8418898, 10000))   # §W5.1


def page(cmds, size=A4):
    return [BeginPage(*size)] + cmds + [EndPage()]


# ----------------------------------------------------------------------------------------------
# §W8.3 line breaking, §W8.7 table of contents
# ----------------------------------------------------------------------------------------------

def break_lines(text, face, size, avail):
    """The text of each line (trailing spaces removed). Exact arithmetic."""
    avail = Fraction(avail)

    def width(s):
        return sum(Fraction(face.th(face.advances[face.glyph_of(c)]) * size, 1000) for c in s)

    text = text.replace('\t', ' ')
    hard, cur, i = [], '', 0
    while i < len(text):
        c = text[i]
        if c == '\r':
            hard.append(cur)
            cur = ''
            if i + 1 < len(text) and text[i + 1] == '\n':
                i += 1
        elif c == '\n':
            hard.append(cur)
            cur = ''
        elif ord(c) >= 0x20:
            cur += c
        i += 1
    if text == '':
        return []
    if text[-1] not in '\r\n':
        hard.append(cur)   # §W8.3: a line end at the very end of the paragraph adds no line
    lines = []
    for seg in hard:
        if seg == '':
            lines.append('')
            continue
        pieces, p = [], ''
        for k, c in enumerate(seg):
            p += c
            if c == ' ' and (k + 1 == len(seg) or seg[k + 1] != ' '):
                pieces.append(p)
                p = ''
        if p:
            pieces.append(p)
        line = ''
        for piece in pieces:
            if width((line + piece).rstrip(' ')) <= avail:
                line += piece
                continue
            if line:
                # rule (F-44, now in WRITER.md): a line holding only leading spaces also ends before a too-wide piece
                # (an empty line); no fact depends on it
                lines.append(line.rstrip(' '))
                line = ''
            rest = piece
            while width(rest.rstrip(' ')) > avail:
                k = 1
                while k < len(rest) and width(rest[:k + 1]) <= avail:
                    k += 1
                lines.append(rest[:k].rstrip(' '))
                rest = rest[k:]
            line = rest
        lines.append(line.rstrip(' '))
    return lines


A4_W, A4_H = Fraction(5952756, 10000), Fraction(8418898, 10000)   # §W5.1
MARGIN = Fraction(566929, 10000)                                     # §W8.5
FRAME_H = A4_H - 2 * MARGIN


def toc_pages(n, H=FRAME_H):
    """§W8.7, exact."""
    e = math.floor(H / 14)
    e1 = math.floor((H - 40) / 14)
    return 1 + -(-max(0, n - e1) // e), e, e1


def three_chapter_flow(face_regular):
    """§W8.4, §W8.7 for a flow document of three short chapters, each: title, a level-2 heading, one
    one-line paragraph. Only the rules needed for page indexes, tops, labels and the outline."""
    chapters = [('One', 'Section 1.1'), ('Two', 'Section 2.1'), ('Three', 'Section 3.1')]
    n = len(chapters)
    toc, _, _ = toc_pages(n)
    frame_top = A4_H - MARGIN
    title_h, title_after, h2_before, h2_h, h2_after, body_h = 26, 14, 14, 20, 6, 14
    dests, outline = [], []
    for i, (title, heading) in enumerate(chapters, 1):
        page_index = toc + i              # every chapter starts a new page; each chapter fits on one
        heading_top = frame_top - title_h - max(title_after, h2_before)
        body_bottom = heading_top - h2_h - max(h2_after, 0) - body_h
        assert body_bottom >= MARGIN
        dests.append(('chapter-%d' % i, page_index, frame_top))
        dests.append(('chapter-%d/1' % i, page_index, heading_top))
        outline.append((title, 1, 'chapter-%d' % i))
        outline.append((heading, 2, 'chapter-%d/1' % i))
    return {'toc': toc, 'pages': toc + n, 'dests': dests, 'outline': outline, 'chapters': chapters}


# ----------------------------------------------------------------------------------------------
# Facts output
# ----------------------------------------------------------------------------------------------

F = []


def out(s=''):
    F.append(s)


def esc(b):
    s = []
    for ch in b:
        if ch == 0x0A:
            s.append('\n')
        elif ch == 0x5C:
            s.append('\\\\')
        elif 0x20 <= ch <= 0x7E:
            s.append(chr(ch))
        else:
            s.append('\\x%02X' % ch)
    return ''.join(s)


def block(b, note=''):
    """A byte block: lines end with LF (shown as line breaks); `\\xHH` is a byte outside 20-7E; `\\\\` is a backslash."""
    if not b:
        out('(empty: 0 bytes)')
        return
    text = esc(b)
    ends = b.endswith(b'\n')
    out('```')
    out(text[:-1] if ends else text)
    out('```')
    out('%d bytes, MD5 %s%s%s' % (len(b), hashlib.md5(b).hexdigest().upper(),
                                 '' if ends else ', no final LF', ('; ' + note) if note else ''))


def write_pdf(name, data):
    os.makedirs(OUT, exist_ok=True)
    with open(os.path.join(OUT, name), 'wb') as f:
        f.write(data)
    return name


def xref_table(fw):
    out('| object | kind | offset | written as # | object MD5 |')
    out('|---|---|---|---|---|')
    for k, n in enumerate(fw.order):
        o, m, kind = fw.objects[n]
        out('| %d | %s | %d | %d | %s |' % (n, kind, o, k + 1, m.hex().upper()))


def whole_file(name, data, fw):
    out('- File: `check/out/%s` — %d bytes, MD5 %s. Computed by: ref_writer.py.' % (name, len(data), hashlib.md5(data).hexdigest().upper()))
    out('- `/ID`: `<%s>` twice; startxref %d. Computed by: ref_writer.py (§W4.3).' % (fw.id.hex().upper(), fw.xref_offset))
    out()
    xref_table(fw)
    out()
    out('Bytes:')
    out()
    block(data)
    out()


# ----------------------------------------------------------------------------------------------
# Main
# ----------------------------------------------------------------------------------------------

def main():
    fonts = sys.argv[1] if len(sys.argv) > 1 else DEFAULT_FONTS
    sans = os.path.join(fonts, 'Source_Sans_Pro')
    mono = os.path.join(fonts, 'Source_Code_Pro')
    face_files = [('sansRegular', sans, 'Source Sans Pro regular.ttf'),
                  ('sansItalic', sans, 'Source Sans Pro italic.ttf'),
                  ('sansBold', sans, 'Source Sans Pro 700.ttf'),
                  ('sansBoldItalic', sans, 'Source Sans Pro 700italic.ttf'),
                  ('monoRegular', mono, 'Source Code Pro regular.ttf'),
                  ('monoBold', mono, 'Source Code Pro 700.ttf')]
    faces = {}
    face_md5 = {}
    for key, folder, fn in face_files:
        with open(os.path.join(folder, fn), 'rb') as f:
            data = f.read()
        faces[key] = TrueTypeFile(data)
        face_md5[key] = (fn, len(data), hashlib.md5(data).hexdigest().upper())
    pdfs = []

    out('<!-- Generated by check/ref_writer.py (python -I check/ref_writer.py). Do not edit by hand. -->')
    out()
    out('# GtPdfw — expected facts of phases W1–W6')
    out()
    out('Computed from the rules of `WRITER.md` (WRITER.md) by `check/ref_writer.py` (Python 3 standard library), before any')
    out('implementation. Each fact names how it was computed. Where WRITER.md is still silent, the fact says which reading it uses and')
    out('Points the first drafts left open (F-nn) are now rules of WRITER.md.')
    out()
    out('**Conventions**')
    out('- Byte blocks: every line ends with LF (0x0A), shown as a line break; the line after the block gives the byte count and MD5')
    out('  (and says when the last byte is not LF). A byte outside 0x20–0x7E other than LF is shown `\\xHH`; a backslash is shown `\\\\`.')
    out('- File offsets (xref) are 0-based byte offsets. Byte intervals of command records are 1-based Pharo intervals `start to: stop`')
    out('  over the decoded content (§W6.7); an empty interval `(k + 1) to: k` sits at the content size k when the command ran.')
    out('- **Compression.** GtPdfw compresses with `ZLibWriteStream` (header `78 5E`); this script compresses with Python\'s zlib at')
    out('  level 6 (header `78 9C`). Compressed bytes differ between the two, so no fact is stated on compressed bytes. Documents that')
    out('  contain a compressed stream (font files, ToUnicode CMaps, compact-mode content) get facts on their decoded data and on their')
    out('  object dictionaries with `/Length` shown as `<compressed length>`; only documents **without any compressed stream** (readable')
    out('  mode, or compact mode with empty content only) get whole-file bytes, offsets and `/ID`.')
    out('- The PDFs the script writes are in `check/out/`; they were checked with mutool 1.24.2 (`show trailer`, `show xref`, `draw`,')
    out('  `clean -d`, `show outline`): no warning, no repair (see the end of this file).')
    out()

    # ------------------------------------------------------------------ W1
    out('## W1 — values, the file writer, pages and the page tree')
    out()
    out('### W1.1 Values (§W4.2)')
    out()
    out('Computed by: ref_writer.py `real_str`, `name_bytes`, `literal_bytes`, `Hex`, `Arr`, `Dict` — and each checked by hand from the')
    out('rule named in the last column. All bytes are printable ASCII; they are shown between backticks.')
    out()
    out('| expression | bytes | rule |')
    out('|---|---|---|')
    rows = [
        ('GtPdfwInteger value: 0', Int(0)), ('GtPdfwInteger value: 42', Int(42)), ('GtPdfwInteger value: -17', Int(-17)),
    ]
    for e, v in rows:
        out('| `%s` | `%s` | 1 |' % (e, v.bytes(True).decode()))
    reals = [('0.5', 0.5), ('1/3', Fraction(1, 3)), ('2/3', Fraction(2, 3)), ('0.05', 0.05), ('-0.5', -0.5),
             ('-0.00004', -0.00004), ('-0.00005', -0.00005), ('12.0', 12.0), ('-1.25', -1.25),
             ('0', 0), ('0.00005', 0.00005), ('0.00015', 0.00015), ('1.99995', 1.99995), ('595.2756', 595.2756),
             ('841.8898', 841.8898), ('100', 100), ('(1/7) negated', Fraction(-1, 7)),
             ('Color gray: 0.4 → red (409 / 1023.0)', 409 / 1023.0), ('30 degreesToRadians cos', math.cos(30 * (math.pi / 180.0))),
             ('30 degreesToRadians sin (0.49999999999999994)', math.sin(30 * (math.pi / 180.0)))]
    for e, v in reals:
        kind = 'Float' if isinstance(v, float) else ('Fraction' if isinstance(v, Fraction) and v.denominator != 1 else 'Integer')
        out('| `GtPdfwReal value: %s` (%s) | `%s` | 2 |' % (e, kind, real_str(v)))
    out()
    out('Notes on rule 2 (by hand): `0.00005` as a Float is 5.000000000000000409e-05, so ×10000 is just above 0.5 and rounds to 1 →')
    out('`0.0001`; `0.00015` as a Float is 1.4999999999999999e-04, ×10000 just below 1.5 → `0.0001` (not `0.0002`); `1.99995` as a Float is')
    out('1.99994999999999989… → `1.9999`. The exact value decides, not the decimal literal.')
    out()
    out('| expression | bytes | rule |')
    out('|---|---|---|')
    for s in ['A B', 'Type', 'F1', 'a#b', 'x(y)', 'Ä', 'é/%', 'Dash-Name_1.2']:
        out('| `GtPdfwName named: %r` | `%s` | 3 |' % (s, name_bytes(s).decode()))
    out('| `GtPdfwName named: \'\'` | raises `GtPdfwWriterError` | 3 |')
    for e, data in [("'Hello'", b'Hello'), ("'a(b)c\\d' (one backslash)", b'a(b)c\\d'),
                    ("String with: Character cr with: Character tab", b'\r\t'), ("bytes #[0 127 128 255]", bytes([0, 127, 128, 255]))]:
        out('| `GtPdfwLiteralString` on %s | `%s` | 4 |' % (e, literal_bytes(data).decode()))
    for e, data in [('#[0 1 254 255]', bytes([0, 1, 254, 255])), ('#[] (empty)', b''), ('#[171 205]', bytes([171, 205]))]:
        out('| `GtPdfwHexString` on %s | `%s` | 5 |' % (e, Hex(data).bytes(True).decode()))
    for e, s in [("'Start'", 'Start'), ("'Grüße'", 'Grüße'), ("'Ä'", 'Ä'),
                 ('(String with: (Character value: 16r1F600))', '\U0001F600'), ("'tab', (String with: Character tab), 'here'", 'tab\there')]:
        out('| `GtPdfwLiteralString textString: %s` | `%s` | 6, 4 |' % (e, Lit.text(s).bytes(True).decode()))
    out('| `GtPdfwArray` empty | `%s` | 7 |' % Arr().bytes(True).decode())
    out('| array of 1, 0.5, /A, (x), 3 0 R | `%s` | 7 |' % Arr([Int(1), Real(0.5), Name('A'), Lit.ascii('x'), Ref(3)]).bytes(True).decode())
    out('| nested arrays [[1] []] | `%s` | 7 |' % Arr([Arr([Int(1)]), Arr()]).bytes(True).decode())
    out('| `GtPdfwDictionary` empty | `%s` | 7 |' % Dict().bytes(True).decode())
    d1 = Dict([('Type', Name('Page')), ('Count', Int(1))])
    out('| dictionary /Type /Page, /Count 1 | `%s` | 7 |' % d1.bytes(True).decode())
    d2 = Dict([('A', Int(1)), ('B', Int(2)), ('A', Int(3))])
    out('| dictionary /A 1, /B 2, then /A 3 again (replaced in place) | `%s` | 7 |' % d2.bytes(True).decode())
    out('| `GtPdfwReference` 12 | `%s` | 8 |' % Ref(12).bytes(True).decode())
    out('| `GtPdfwNull value`, `GtPdfwBoolean true`, `GtPdfwBoolean false` | `%s`, `%s`, `%s` | 12 |'
        % tuple(v.bytes(True).decode() for v in (Null(), Bool(True), Bool(False))))
    for s in ['start', 'Grüße', 'a (b)']:
        out('| destination name %r (literal string of its UTF-8 bytes) | `%s` | 4 |' % (s, Lit.destination(s).bytes(True).decode()))
    for s in ['https://gtoolkit.com', 'https://gtoolkit.com/a b/Grüße?x=1%']:
        out('| URI %r (percent-encoded, then literal) | `%s` | 4 |' % (s, Lit.uri(s).bytes(True).decode()))
    out()
    d5 = Dict([('A', Int(1)), ('B', Int(2)), ('C', Int(3)), ('D', Int(4)), ('E', Dict([('X', Int(1)), ('Y', Arr([Int(1), Int(2)]))]))])
    out('A dictionary of 5 entries, the 5th a dictionary of 2 entries (rule 7), readable mode:')
    out()
    block(d5.bytes(True))
    out()
    out('The same in compact mode: `%s`. The same 4-entry dictionary /A 1 /B 2 /C 3 /D 4 in readable mode: `%s`. Computed by: ref_writer.py, by hand from rule 7.'
        % (d5.bytes(False).decode(), Dict([('A', Int(1)), ('B', Int(2)), ('C', Int(3)), ('D', Int(4))]).bytes(True).decode()))
    out()
    out('Indirect object 7 holding the integer 42 (rule 9), and a stream object 8 with the data `abc` uncompressed (rule 10):')
    out()
    block(obj_bytes(7, Int(42), True) + obj_bytes(8, Stream([], b'abc', False), True))
    out()
    out('Key order of stream dictionaries (rule 10: the listed keys, then `/Length`, then `/Filter`), computed by ref_writer.py `Stream`:')
    out('font file `%s`; ToUnicode `%s`; JPEG image `%s`; compressed content `%s`.' % (
        Stream([('Length1', Int(1234))], b'', True).dict_bytes_uncompressed_length(False).decode(),
        Stream([], b'', True).dict_bytes_uncompressed_length(False).decode(),
        Stream([('Type', Name('XObject')), ('Subtype', Name('Image')), ('Width', Int(1)), ('Height', Int(1)),
                ('ColorSpace', Name('DeviceRGB')), ('BitsPerComponent', Int(8))], b'x' * 10, False, 'DCTDecode').dictionary(Int(10)).bytes(False).decode(),
        Stream([], b'', True).dict_bytes_uncompressed_length(False).decode()))
    out()
    out('Errors (§W4.2, §W14.3): `GtPdfwReal value: Float nan` and `Float infinity` raise `GtPdfwWriterError`; a reserved number left')
    out('unwritten at finish and a number written twice raise `GtPdfwWriterError`. Checked by: ref_writer.py raises in both cases.')
    fw = FileWriter()
    r = fw.reserve()
    fw.write(Int(1), r, 'Info')
    try:
        fw.write(Int(1), r, 'Info')
        raise SystemExit('expected an error')
    except WriterError:
        pass
    fw.reserve()
    try:
        fw.finish(r)
        raise SystemExit('expected an error')
    except WriterError:
        pass
    out()

    # empty page
    out('### W1.2 The empty-page A4 document, readable mode (§W5.2)')
    out()
    out('Script: `GtPdfwScript new page: GtPdfwPageSize a4 do: [:page | ]; pdfBytes`. Commands: 1 `begin page 595.2756 841.8898`,')
    out('2 `end page`. Objects: 1 catalog and 2 page tree reserved at start; 3 page and 4 content reserved at begin page; written in the')
    out('order 4 (content), 3 (page), 2 (page tree), 1 (catalog). Begin page and end page are not content commands and write')
    out('nothing in the content (§W6.2, §W6.4), so the content stream is empty.')
    out()
    doc = Document(True)
    data = doc.run(page([]))
    assert len(data) == 523, len(data)
    pdfs.append(write_pdf('w1-empty-page.pdf', data))
    whole_file('w1-empty-page.pdf', data, doc.fw)
    data2 = Document(True).run(page([]))
    out('- **Written twice**: a second, independent execution gives the same %d bytes (equal: %s). Computed by: ref_writer.py.' % (len(data2), data == data2))
    out('- The size matches the 523 bytes that §W5.2 announces. Checked by hand: header 15 + objects 49 + 114 + 57 + 49 + xref 109 + trailer')
    out('  110 + `startxref` LF `284` LF `%%EOF` LF 20 = 523.')
    out()
    doc = Document(False)
    datac = doc.run(page([]))
    pdfs.append(write_pdf('w1-empty-page-compact.pdf', datac))
    out('The same document in **compact** mode (an empty content stream is not compressed, §W4.4, so it has whole-file facts too):')
    out('the page dictionary is on one line.')
    out()
    whole_file('w1-empty-page-compact.pdf', datac, doc.fw)

    out('### W1.3 Two empty A4 pages (§W4.5, §W5.2)')
    out()
    doc = Document(True)
    data = doc.run(page([]) + page([]))
    pdfs.append(write_pdf('w1-two-pages.pdf', data))
    out('Commands 1 begin page, 2 end page, 3 begin page, 4 end page. Page tree (object 2): `%s`. Objects reserved 3, 4 (page 1), 5, 6'
        % Dict([('Type', Name('Pages')), ('Kids', Arr([Ref(3), Ref(5)])), ('Count', Int(2))]).bytes(True).decode())
    out('(page 2); written 4, 3, 6, 5, 2, 1. Computed by: ref_writer.py.')
    out()
    whole_file('w1-two-pages.pdf', data, doc.fw)
    try:
        Document(True).run([])
        raise SystemExit('expected an error')
    except WriterError:
        pass
    out('A document without pages raises `GtPdfwWriterError` (§W5.2). Checked by: ref_writer.py.')
    out()

    # ------------------------------------------------------------------ W2
    out('## W2 — commands, the PDF target and the state tracker')
    out()
    out('### W2.1 Each content command alone on an A4 page (readable mode)')
    out()
    out('Each document is `begin page` (index 1), the command (index 2), `end page` (index 3). Content streams computed by:')
    out('ref_writer.py from §W6.4; descriptions from the table and the optional parts of §W6.2.')
    out()
    dash = ((6, 3), 0)
    alone = [
        ('fill', 'page fillColor: Color blue; fillRectangle: (72 @ 700 extent: 100 @ 50)', [Fill(Path.rect(72, 700, 100, 50), BLUE)]),
        ('fill-black', 'page fillRectangle: (72 @ 700 extent: 100 @ 50)  "default fill colour black: no rg"', [Fill(Path.rect(72, 700, 100, 50), BLACK)]),
        ('fill-evenodd', 'page fillColor: Color blue; fillPath: [:p | p moveTo: 0 @ 0; lineTo: 100 @ 0; lineTo: 50 @ 80; close] rule: GtPdfwEvenOddRule new',
         [Fill(Path([('m', 0, 0), ('l', 100, 0), ('l', 50, 80), ('h',)]), BLUE, 'evenodd')]),
        ('translucent-fill', 'page fillColor: (Color red alpha: 0.5); fillRectangle: (300 @ 600 extent: 100 @ 100)',
         [Fill(Path.rect(300, 600, 100, 100), Color(1, 0, 0, 0.5))]),
        ('stroke', 'page lineWidth: 2; dash: (GtPdfwDash lengths: #(6 3) phase: 0); strokePath: [:p | p moveTo: 72 @ 350; lineTo: 300 @ 350; curveTo: 400 @ 250 via: 320 @ 350 and: 400 @ 300]',
         [Stroke(Path([('m', 72, 350), ('l', 300, 350), ('c', (400, 250), (320, 350), (400, 300))]), BLACK, StrokeStyle(2, 0, 0, dash))]),
        ('stroke-round', 'page strokeColor: Color red; lineWidth: 0.5; lineCap: GtPdfwRoundCap new; lineJoin: GtPdfwBevelJoin new; strokeRectangle: (10 @ 10 extent: 20 @ 30)',
         [Stroke(Path.rect(10, 10, 20, 30), RED, StrokeStyle(0.5, 1, 2, ((), 0)))]),
        ('transform-group', 'page transform: ((GtPdfwMatrix rotation: 30) * (GtPdfwMatrix translation: 300 @ 300)) do: [:group | ]',
         [BeginGroup(mat_mul(rotation(30), translation(300, 300))), EndGroup()]),
        ('clip-group', 'page clip: (72 @ 400 extent: 100 @ 100) do: [:group | ]', [BeginGroup(IDENTITY, Path.rect(72, 400, 100, 100)), EndGroup()]),
        ('destination', "page destination: 'start' top: 800", [Destination('start', 800)]),
        ('link', "page link: (72 @ 616 extent: 60 @ 14) toUri: 'https://gtoolkit.com'", [Link(72, 616, 60, 14, 'https://gtoolkit.com')]),
        ('link-non-ascii-uri', "page link: (72 @ 616 extent: 60 @ 14) toUri: 'https://gtoolkit.com/a b/Grüße'",
         [Link(72, 616, 60, 14, 'https://gtoolkit.com/a b/Grüße')]),
        ('link-destination', "page link: (72 @ 616 extent: 60 @ 14) toDestination: 'start'; destination: 'start' top: 800",
         [Link(72, 616, 60, 14, DestinationTarget('start')), Destination('start', 800)]),
        ('link-undefined-destination', "page link: (72 @ 616 extent: 60 @ 14) toDestination: 'nowhere'",
         [Link(72, 616, 60, 14, DestinationTarget('nowhere'))]),
    ]
    for name, src, cmds in alone:
        doc = Document(True)
        data = doc.run(page(cmds))
        fn = write_pdf('w2-alone-%s.pdf' % name, data)
        pdfs.append(fn)
        p = doc.page_records[0]
        out('#### %s' % name)
        out()
        out('`%s` — description%s %s' % (src, 's' if len(cmds) > 1 else '', ' · '.join('`%s`' % c.description() for c in cmds)))
        out()
        block(bytes(p.content))
        out()
        objs = ', '.join('%d %s' % (n, doc.fw.objects[n][2]) for n in doc.fw.order)
        out('Objects in writing order: %s. File `check/out/%s`: %d bytes, MD5 %s, `/ID` `<%s>`.' % (objs, fn, len(data), hashlib.md5(data).hexdigest().upper(), doc.fw.id.hex().upper()))
        out('Problems: %s.' % (', '.join('`%s` %r' % pr for pr in doc.problems) or 'none'))
        extra = [n for n in doc.fw.order if doc.fw.objects[n][2] not in ('Content', 'Pages', 'Catalog')]
        for n in extra:
            out()
            block(doc.fw.object_bytes[n])
        out()
    out('Notes: a group with an identity transform and no clip writes `q` and `Q` only; the clip group\'s description shows the')
    out('identity matrix (F-41, now a rule of WRITER.md: `matrix` always described); the translucent fill uses alpha')
    out('`(255.0 * 0.5) asInteger / 255.0` = 127/255 = 0.49803… → `/ca 0.498` (§W5.3). A link writes only its comment line and an')
    out('annotation; the page dictionary then has 6 entries and is written on several lines. The URI link shows rule 4: the space and')
    out('`ü` (UTF-8 C3 BC) are percent-encoded; its description shows the encoded URI (F-42, now a rule of WRITER.md). The undefined destination')
    out('keeps its annotation and gives one `GtPdfwUndefinedDestination` problem; there is no name tree (§W5.6).')
    out()

    # shapes
    out('### W2.2 The shapes page')
    out()
    out('The **shapes** page is this script (builder messages of §W6.5; `GtPdfwMatrix rotation: 30` is counter-clockwise, and `a * b` applies')
    out('`a` first). It uses only W2 commands (§W15.2): fills (one translucent, then one opaque again), a stroke with a width and a')
    out('dash, a transform group, a clip group, a link to a destination and that destination. No text, image or outline.')
    out()
    shapes_src = """script := GtPdfwScript new.
script page: GtPdfwPageSize a4 do: [:page |
	page
		fillColor: Color blue;
		fillRectangle: (72 @ 700 extent: 100 @ 50);
		fillRectangle: (200 @ 700 extent: 100 @ 50);
		transform: ((GtPdfwMatrix rotation: 30) * (GtPdfwMatrix translation: 300 @ 300))
			do: [:group | group fillColor: Color red; fillRectangle: (0 @ 0 extent: 50 @ 50)];
		fillRectangle: (72 @ 600 extent: 100 @ 50);
		clip: (72 @ 400 extent: 100 @ 100)
			do: [:group | group fillPath: [:path | path moveTo: 50 @ 380; lineTo: 250 @ 380; lineTo: 150 @ 580; close]];
		lineWidth: 2;
		dash: (GtPdfwDash lengths: #(6 3) phase: 0);
		strokePath: [:path | path moveTo: 72 @ 350; lineTo: 300 @ 350; curveTo: 400 @ 250 via: 320 @ 350 and: 400 @ 300];
		fillColor: (Color red alpha: 0.5);
		fillRectangle: (300 @ 600 extent: 100 @ 100);
		fillColor: Color blue;
		fillRectangle: (300 @ 450 extent: 100 @ 100);
		link: (72 @ 700 extent: 100 @ 50) toDestination: 'start';
		destination: 'start' top: 800].
script"""
    out('```smalltalk')
    out(shapes_src)
    out('```')
    out()
    shapes = page([
        Fill(Path.rect(72, 700, 100, 50), BLUE),
        Fill(Path.rect(200, 700, 100, 50), BLUE),
        BeginGroup(mat_mul(rotation(30), translation(300, 300))),
        Fill(Path.rect(0, 0, 50, 50), RED),
        EndGroup(),
        Fill(Path.rect(72, 600, 100, 50), BLUE),
        BeginGroup(IDENTITY, Path.rect(72, 400, 100, 100)),
        Fill(Path([('m', 50, 380), ('l', 250, 380), ('l', 150, 580), ('h',)]), BLUE),
        EndGroup(),
        Stroke(Path([('m', 72, 350), ('l', 300, 350), ('c', (400, 250), (320, 350), (400, 300))]), BLACK, StrokeStyle(2, 0, 0, dash)),
        Fill(Path.rect(300, 600, 100, 100), Color(1, 0, 0, 0.5)),
        Fill(Path.rect(300, 450, 100, 100), BLUE),
        Link(72, 700, 100, 50, DestinationTarget('start')),
        Destination('start', 800),
    ])
    out('`script commands` — %d commands (class, description). Computed by: ref_writer.py from §W6.2, §W6.5:' % len(shapes))
    out()
    out('| index | command | description |')
    out('|---|---|---|')
    cls_names = {'BeginPage': 'GtPdfwBeginPageCommand', 'EndPage': 'GtPdfwEndPageCommand', 'BeginGroup': 'GtPdfwBeginGroupCommand',
                 'EndGroup': 'GtPdfwEndGroupCommand', 'Fill': 'GtPdfwFillCommand', 'Stroke': 'GtPdfwStrokeCommand',
                 'Destination': 'GtPdfwDestinationCommand', 'Text': 'GtPdfwTextCommand', 'Image': 'GtPdfwImageCommand',
                 'Link': 'GtPdfwLinkCommand', 'Outline': 'GtPdfwOutlineCommand', 'PageLabel': 'GtPdfwPageLabelCommand'}
    for k, c in enumerate(shapes):
        out('| %d | %s | `%s` |' % (k + 1, cls_names[type(c).__name__], c.description()))
    out()
    doc = Document(True)
    data = doc.run(shapes)
    pdfs.append(write_pdf('w2-shapes.pdf', data))
    p = doc.page_records[0]
    out('The decoded content stream of the page (readable mode). Computed by: ref_writer.py from §W6.4:')
    out()
    block(bytes(p.content))
    out()
    out('Command records of the page (`GtPdfwRecordAll`, §W6.7): the byte interval is a 1-based Pharo `Interval` over the decoded')
    out('content, comment line included; begin page and end page have empty intervals (begin page `1 to: 0`; end page at the end of')
    out('the content, F-40, now a rule of WRITER.md). Objects: those written while the command ran (the begin page only reserves 3 and 4).')
    out()
    out('| index | description | bytes (Pharo interval) | operators | objects written |')
    out('|---|---|---|---|---|')
    for rec in p.records:
        out('| %d | `%s` | `%d to: %d` | %s | %s |' % (
            rec.index, rec.cmd.description(), rec.start + 1, rec.end,
            ' '.join('`%s`' % o for o in rec.operators) or '—',
            ', '.join('%d %s' % ob for ob in rec.objects) or '—'))
    out()
    out('Operators of the page in order (oracle check 3): %s.' % ' '.join(o for rec in p.records for o in rec.operators))
    out()
    out('**State tracker facts** (§W5.3, §W6.4, §W14.3), read from the records above (computed by ref_writer.py, checked by hand):')
    out('- commands 2 and 3 fill with the same colour: `0 0 1 rg` is written once, by command 2; command 3 writes no `rg`;')
    out('- inside the transform group (commands 4–6) the red fill writes `1 0 0 rg`; after `Q` the tracker pops back to blue, so command 7')
    out('  (blue again, after a group with another colour) writes no `rg`; the clip group\'s fill (9) writes none either;')
    out('- the stroke (11) writes no `RG` (black is the initial stroke colour), `2 w` and `[6 3] 0 d`, no `J`/`j` (defaults);')
    out('- the translucent fill (12) writes `/GS1 gs` (fill alpha 1 → 0.498, object 5 `/ca 0.498`) and `1 0 0 rg` (blue → red);')
    out('- the opaque fill after it (13) goes back to alpha 1 outside any group: `/GS2 gs` (object 6 `/ca 1`, §W5.3) and `0 0 1 rg`;')
    out('- the link (14) and the destination (15) write only their comment lines; the end page reserves the annotation (7) and writes')
    out('  4 content, 5 and 6 graphics states, 7 annotation, 3 page; the name tree (8) is reserved and written at finish (§W4.5).')
    out('- The link refers to a destination defined on the page: no problem (problems: %s).' % (doc.problems or 'none'))
    out()
    out('Objects (writing order) and whole file:')
    out()
    for n in doc.fw.order:
        if doc.fw.objects[n][2] in ('ExtGState', 'Annotation', 'Names', 'Page', 'Catalog'):
            block(doc.fw.object_bytes[n])
            out()
    whole_file('w2-shapes.pdf', data, doc.fw)

    # errors W2
    for bad in ([Fill(Path.rect(0, 0, 1, 1), BLUE)], [BeginPage(*A4), BeginGroup(), EndPage()]):
        try:
            Document(True).run(bad)
            raise SystemExit('expected an error')
        except CommandError:
            pass
    out('Errors (§W6.2): a fill before any begin page, and an end page with a group open, raise `GtPdfwCommandError`. Checked by: ref_writer.py.')
    out()

    # ------------------------------------------------------------------ W3
    out('## W3 — fonts and text')
    out()
    out('### W3.1 The six faces (§W7.1, §W7.2)')
    out()
    out('Files (in `feenkcom/Brick/data/fonts/`, read by ref_writer.py; `BrGlamorousFonts fontSpecifications` is expected to answer the')
    out('same bytes):')
    out()
    out('| face | file | size | MD5 |')
    out('|---|---|---|---|')
    for key, _, _ in face_files:
        fn, sz, m = face_md5[key]
        out('| %s | `%s` | %d | %s |' % (key, fn, sz, m))
    out()
    out('Computed by: ref_writer.py `TrueTypeFile` (head, hhea, maxp, hmtx, post, OS/2, name, cmap):')
    out()
    out('| face | PostScript name | numGlyphs | unitsPerEm | ascender | descender | lineGap | capHeight | italicAngle | fixed pitch | fsType | weight | cmap used | bbox |')
    out('|---|---|---|---|---|---|---|---|---|---|---|---|---|---|')
    for key, _, _ in face_files:
        f = faces[key]
        out('| %s | `%s` | %d | %d | %d | %d | %d | %d | %s | %s | %d | %d | (%d,%d) format %d | %s |' % (
            key, f.postScriptName, f.numGlyphs, f.unitsPerEm, f.ascender, f.descender, f.lineGap, f.capHeight,
            real_str(f.italicAngle), f.isFixedPitch, f.fsType, f.usWeightClass, *f.cmapChoice, ' '.join(map(str, f.bbox))))
    out()
    hw = 'Hello, World'
    out('Glyphs of `Hello, World` (one per character, §W7.3), advances in font units, and the run width at size 12 in points')
    out('(`advance * 12 / 1000`, exact). Computed by: ref_writer.py:')
    out()
    out('| face | glyphs | advances | width at 12 |')
    out('|---|---|---|---|')
    for key, _, _ in face_files:
        f = faces[key]
        run = GlyphRun(f, hw, 12)
        out('| %s | %s | %s | %s |' % (key, ' '.join(str(g) for g, _, _, _ in run.entries),
                                       ' '.join(str(a) for _, _, a, _ in run.entries), real_str(run.width())))
    out()
    out('Composite glyphs whose components are positioned by point matching (`ARGS_ARE_XY_VALUES` clear): %s. Computed by: ref_writer.py'
        % ', '.join('%s %d' % (k, sum(1 for g in range(faces[k].numGlyphs) if any(not fl & 2 for _, _, fl in faces[k].components(g))))
                    for k, _, _ in face_files))
    out('(§W7.6 rewrites their component indexes too; none occurs in these faces).')
    out()

    sr = faces['sansRegular']
    out('### W3.2 Codes of `Hello, World` in sansRegular (§W7.4)')
    out()
    doc = Document(True)
    run = GlyphRun(sr, hw, 12)
    data = doc.run(page([Text(run, 72, 700)]))
    pdfs.append(write_pdf('w3-hello-world.pdf', data))
    fr = doc.fonts[0]
    out('One code per distinct (glyph, text) pair in first-use order, from 1; all first used by command 2. Computed by: ref_writer.py:')
    out()
    out('| code | glyph | text | width (/W) |')
    out('|---|---|---|---|')
    for k, (g, t) in enumerate(fr.codes):
        out('| %d | %d | `%s` U+%04X | %s |' % (k + 1, g, t, ord(t), real_str(sr.th(sr.advances[g]))))
    out()
    out('Codes of the run: %s; as the hex string of `Tj`: `%s`.' % (' '.join(str(fr.index[(g, c)]) for g, c, _, _ in run.entries),
                                                                  ''.join('%04X' % fr.index[(g, c)] for g, c, _, _ in run.entries)))
    out()
    out('### W3.3 The page showing `Hello, World` at 72@700 in sansRegular 12 (readable mode)')
    out()
    out("Script: `script page: GtPdfwPageSize a4 do: [:page | page font: GtPdfwFonts sansRegular size: 12; text: 'Hello, World' at: 72 @ 700]`.")
    out('Content stream, computed by ref_writer.py from §W6.4:')
    out()
    block(bytes(doc.page_records[0].content))
    out()
    rec = doc.page_records[0].records[1]
    out('Record of command 2: bytes `%d to: %d`, operators %s.' % (rec.start + 1, rec.end, ' '.join('`%s`' % o for o in rec.operators)))
    out('Objects: 3 page, 4 content (reserved at begin page); 5 Type0, 6 CIDFont, 7 FontDescriptor, 8 FontFile, 9 ToUnicode (reserved at')
    out('the text command, first use); written 4, 3, then at finish 5, 6, 7, 8, 9, 2, 1. Objects as written (font file and ToUnicode are')
    out('compressed: their dictionaries are shown with `<compressed length>`, their data in W3.4 and W3.6):')
    out()
    out('Writing order: %s.' % ', '.join('%d %s' % (n, doc.fw.objects[n][2]) for n in doc.fw.order))
    out()
    for n in doc.fw.order:
        kind = doc.fw.objects[n][2]
        if kind in ('Page', 'Font', 'CIDFont', 'FontDescriptor'):
            block(doc.fw.object_bytes[n])
            out()
    ff_dict = Stream([('Length1', Int(len(fr.subset)))], b'', True).dict_bytes_uncompressed_length(True)
    out('FontFile (8) dictionary: `%s`; ToUnicode (9) dictionary: `%s` (§W4.2 rule 10, §W7.5).' % (
        ff_dict.decode(), Stream([], b'', True).dict_bytes_uncompressed_length(True).decode()))
    out()
    out('### W3.4 The subset of `Hello, World` in sansRegular (§W7.6, §W7.5)')
    out()
    info = fr.subset_info
    out('- Glyphs (subset index → original glyph): %s. Glyph count %d. Computed by: ref_writer.py `build_subset`.'
        % (', '.join('%d→%d' % (k, g) for k, g in enumerate(info['after'])), info['numGlyphs']))
    out('- Tables, in record (tag byte) order and file order (§W7.6: data in record order, sfnt version 16r00010000, every table')
    out('  padded to 4 bytes, no padding between glyphs, `post` = its 32-byte header with WRITER.md.0): %s.' % ', '.join('`%s`' % t for t in info['tables']))
    out('- Table records (tag, checksum, length): %s.' % '; '.join('`%s` %08X %d' % r for r in info['records']))
    out('- checkSumAdjustment %08X. Uncompressed size %d bytes (= `/Length1`), MD5 **%s**.' % (info['checkSumAdjustment'], len(fr.subset), hashlib.md5(fr.subset).hexdigest().upper()))
    tag, dg = subset_tag(sr.postScriptName, fr.codes)
    out('- Subset tag: MD5 of the tag input = %s → `%s`; BaseFont `/%s+%s`. Computed by: ref_writer.py `subset_tag` (§W7.5).' % (dg.hex().upper(), tag, tag, sr.postScriptName))
    out('- The subset reads back as a TrueType file (`TrueTypeFile(subset, subset=True)`): numGlyphs %d, its advances %s. Checked by: ref_writer.py.'
        % (TrueTypeFile(fr.subset, subset=True).numGlyphs, ' '.join(map(str, TrueTypeFile(fr.subset, subset=True).advances))))
    write_pdf('w3-hello-world-subset.ttf', fr.subset)
    out('- The subset is also written as `check/out/w3-hello-world-subset.ttf`.')
    out()

    out('### W3.5 `Ä` closes over its components (§W7.6)')
    out()
    out('| face | glyph of Ä | components (original ids, flags) | subset glyphs before closure | after | components rewritten to |')
    out('|---|---|---|---|---|---|')
    for key, _, _ in face_files:
        f = faces[key]
        g = f.glyph_of('Ä')
        comps = f.components(g)
        _, _, inf = build_subset(f, [g])
        rw = inf['rewritten'].get(1, [])
        out('| %s | %d | %s | %s | %s | %s |' % (key, g, ', '.join('%d (16r%04X)' % (c, fl) for c, _, fl in comps),
                                                 inf['before'], inf['after'], ', '.join('%d→%d' % x for x in rw)))
    out()
    doc_ae = Document(True)
    data_ae = doc_ae.run(page([Text(GlyphRun(sr, 'AÄ', 12), 72, 700)]))
    pdfs.append(write_pdf('w3-a-adieresis.pdf', data_ae))
    inf = doc_ae.fonts[0].subset_info
    out('`AÄ` in sansRegular: codes 1 (glyph %d, A), 2 (glyph %d, Ä); subset glyphs %s; the components of Ä are rewritten %s'
        % (sr.glyph_of('A'), sr.glyph_of('Ä'), inf['after'], ', '.join('%d→%d' % x for x in inf['rewritten'].get(2, []))))
    out('(A is already present as the glyph of code 1, so no glyph is appended for it). Subset of `AÄ`: %d bytes, MD5 %s. Computed by: ref_writer.py.' % (len(doc_ae.fonts[0].subset), hashlib.md5(doc_ae.fonts[0].subset).hexdigest().upper()))
    out()

    out('### W3.6 The ToUnicode CMap of `Hello` (§W7.5)')
    out()
    fr_h = FontResource(sr, 'F1', None)
    for c in 'Hello':
        fr_h.code_of(sr.glyph_of(c), c, 2)
    out('Codes 1 H, 2 e, 3 l, 4 o. Uncompressed CMap text, computed by: ref_writer.py `tounicode_text`:')
    out()
    block(tounicode_text(fr_h.codes).encode('ascii'))
    tag_h, _ = subset_tag(sr.postScriptName, fr_h.codes)
    out()
    out('Subset tag for `Hello` in sansRegular: `%s`. The CMap of `Hello, World` (W3.3, object 9 decoded) lists 9 codes: %d bytes, MD5 %s.'
        % (tag_h, len(fr.cmap_text), hashlib.md5(fr.cmap_text.encode()).hexdigest().upper()))
    out()

    # ------------------------------------------------------------------ W4
    out('## W4 — images and navigation')
    out()
    out('### W4.1 A three-level outline (§W5.7)')
    out()
    outline_cmds = [Destination('ch1', 800), Destination('s11', 700), Destination('s111', 600), Destination('s12', 500), Destination('ch2', 400)]
    outline_doc = page(outline_cmds) + [Outline('Chapter 1', 1, 'ch1'), Outline('Section 1.1', 2, 's11'), Outline('Section 1.1.1', 3, 's111'),
                                        Outline('Section 1.2', 2, 's12'), Outline('Chapter 2', 1, 'ch2')]
    out('Script: one A4 page with `destination: \'ch1\' top: 800`, `\'s11\' top: 700`, `\'s111\' top: 600`, `\'s12\' top: 500`, `\'ch2\' top: 400`;')
    out("then `script outline: 'Chapter 1' level: 1 destination: 'ch1'`, `'Section 1.1'` 2 `'s11'`, `'Section 1.1.1'` 3 `'s111'`,")
    out("`'Section 1.2'` 2 `'s12'`, `'Chapter 2'` 1 `'ch2'`. Commands: 1 begin page, 2–6 destinations, 7 end page, 8–12 outline.")
    out()
    doc = Document(True)
    data = doc.run(outline_doc)
    pdfs.append(write_pdf('w4-outline.pdf', data))
    roots, order, total = doc.outline_tree
    out('Items and `/Count` (computed by ref_writer.py, checked by hand from §W5.7): outline dictionary `/Count %d` (2 roots + the 2' % total)
    out('children of the open Chapter 1); %s.' % '; '.join('%s (level %d, %s): %s' % (n['title'], n['level'], 'open' if n['open'] else 'closed',
                                                                                        ('/Count %d' % n['count']) if 'count' in n else 'no /Count') for n in order))
    out('At finish (§W4.5 item 6): the page tree (2), then the outline dictionary and its items in pre-order are reserved and')
    out('written (5–10), then the name tree (11), then the catalog. Titles are text strings, `/Dest` destination names (§W4.2 rule 4).')
    out()
    for n in doc.fw.order:
        if doc.fw.objects[n][2] in ('Outlines', 'OutlineItem', 'Names', 'Catalog'):
            block(doc.fw.object_bytes[n])
            out()
    whole_file('w4-outline.pdf', data, doc.fw)

    out('### W4.2 Page labels i, ii, 1, 2 (§W5.8)')
    out()
    labels_doc = [PageLabel('r')] + page([]) + page([]) + [PageLabel('D')] + page([]) + page([])
    out("Script: `pageLabel: GtPdfwLowerRomanLabel new`, two empty pages, `pageLabel: GtPdfwDecimalLabel new`, two empty pages. Commands:")
    out('1 `%s`, 2–5 pages 1–2, 6 `%s`, 7–10 pages 3–4 (descriptions by §W6.2).' % (labels_doc[0].description(), labels_doc[5].description()))
    out()
    doc = Document(True)
    data = doc.run(labels_doc)
    pdfs.append(write_pdf('w4-page-labels.pdf', data))
    block(doc.fw.object_bytes[doc.catalog.n])
    out()
    out('`labelTextOfPageIndex:` 1–4 answers %s (§W5). Computed by: ref_writer.py.' % ', '.join(
        '`%s`' % doc.label_text_of_page_index(i) for i in range(1, 5)))
    out()
    whole_file('w4-page-labels.pdf', data, doc.fw)
    prefixed = PageLabel('r', 'A-', 3)
    doc = Document(True)
    data = doc.run(page([]) + [prefixed] + page([]) + page([]))
    pdfs.append(write_pdf('w4-page-labels-prefix.pdf', data))
    cat = doc.fw.object_bytes[doc.catalog.n].decode()
    out('A label that starts after page index 0, with a prefix and a start (`GtPdfwLowerRomanLabel prefix: \'A-\' start: 3` before page 2')
    out('of three): description `%s`; catalog `%s`; labels %s. Computed by: ref_writer.py; file `check/out/w4-page-labels-prefix.pdf`.'
        % (prefixed.description(), cat.split('\n', 1)[1].rsplit('\nendobj', 1)[0], ', '.join('`%s`' % doc.label_text_of_page_index(i) for i in range(1, 4))))
    out()

    out('### W4.3 A 1×1 JPEG (§W5.4)')
    out()
    jpg = tiny_jpeg()
    write_pdf('w4-tiny.jpg', jpg)
    w, h, nc = jpeg_info(jpg)
    out('A baseline (SOF0) JFIF JPEG, 1×1 pixel, 3 components (YCbCr 128/128/128: mid gray), built by hand in ref_writer.py `tiny_jpeg`')
    out('(one quantization table of 1s; DC and AC Huffman tables each with the single code `0` for symbol 0; scan: DC category 0 and')
    out('end-of-block for each component = 6 zero bits, padded with 1s → `03`). %d bytes, MD5 %s, also in `check/out/w4-tiny.jpg`:' % (len(jpg), hashlib.md5(jpg).hexdigest().upper()))
    out()
    out('```')
    hx = jpg.hex().upper()
    for k in range(0, len(hx), 64):
        out(' '.join(hx[i:i + 2] for i in range(k, min(k + 64, len(hx)), 2)))
    out('```')
    out()
    out('Its first SOF0 marker gives width %d, height %d, %d components → `/DeviceRGB`. Script: `page image: (GtPdfwJpegImage bytes: theBytes)' % (w, h, nc))
    out('in: (72 @ 600 extent: 100 @ 100)`. Image object (passed through, keys of §W5.4 with `/Length` then `/Filter /DCTDecode`,')
    out('§W4.2 rule 10) and the content stream (fill alpha is 1 at the start of the page, so no `gs`):')
    out()
    doc = Document(True)
    data = doc.run(page([Image(jpg, 72, 600, 100, 100)]))
    pdfs.append(write_pdf('w4-jpeg.pdf', data))
    block(bytes(doc.page_records[0].content))
    out()
    for n in doc.fw.order:
        if doc.fw.objects[n][2] in ('Image', 'Page'):
            block(doc.fw.object_bytes[n])
            out()
    whole_file('w4-jpeg.pdf', data, doc.fw)

    out('### W4.4 The same JPEG on two pages, after a translucent fill (§W5.3, §W5.4, §W6.4)')
    out()
    out("Script: page 1: `fillColor: (Color red alpha: 0.5); fillRectangle: (72 @ 700 extent: 100 @ 50); image: img in: (72 @ 600")
    out("extent: 100 @ 100)`; page 2: `image: img in: (72 @ 600 extent: 100 @ 100)`, with `img := GtPdfwJpegImage bytes: theBytes`")
    out('(the 1×1 JPEG above). Commands 1–4 page 1, 5–7 page 2. Computed by: ref_writer.py:')
    out()
    doc = Document(True)
    data = doc.run(page([Fill(Path.rect(72, 700, 100, 50), Color(1, 0, 0, 0.5)), Image(jpg, 72, 600, 100, 100)])
                   + page([Image(jpg, 72, 600, 100, 100)]))
    pdfs.append(write_pdf('w4-jpeg-twice.pdf', data))
    for k, pr in enumerate(doc.page_records):
        out('Page %d content:' % (k + 1))
        out()
        block(bytes(pr.content))
        out()
    out('- The image is one object (%s), reserved on page 1 (first use) and written when page 1 ends, after the graphics states first used'
        % ', '.join('%d' % n for n in doc.fw.order if doc.fw.objects[n][2] == 'Image'))
    out('  before it; both pages name it `/Im1` (names per content stream, §W5.1). Writing order: %s.'
        % ', '.join('%d %s' % (n, doc.fw.objects[n][2]) for n in doc.fw.order))
    out('- Before the image on page 1 the fill alpha in effect is 0.498, so the image command writes `/GS2 gs` (`/ca 1`) first;')
    out('  page 2 starts from alpha 1 and writes none.')
    out()
    for n in doc.fw.order:
        if doc.fw.objects[n][2] in ('ExtGState', 'Page'):
            block(doc.fw.object_bytes[n])
            out()
    whole_file('w4-jpeg-twice.pdf', data, doc.fw)

    out('### W4.5 Deferred pages whose content names the labels of later pages (§W4.5 item 5–6, §W5.10)')
    out()
    out('Commands: 1 `page label lower roman`; 2 `deferred pages 1` (A4) with a deferred content that, for page 1, answers: the text')
    out("`'alpha ', (context labelTextOfPageIndex: (context destinationPageIndexOf: 'alpha'))` in sansRegular 12 at 72@700, a link")
    out("`72 @ 696 extent: 60 @ 14` to destination `alpha`, the same for `beta` at 72@680 / 72@676; 3 `page label decimal`; 4–6 a page")
    out("with `destination: 'alpha' top: 800`; 7–9 a page with `destination: 'beta' top: 800`. At finish the execution steps")
    out('10 `resume deferred page 1`, 11–14 the answered commands, 15 end page (§W6.6). Readable mode. Computed by: ref_writer.py.')
    out()

    def toc_content(k, ctx):
        cmds = []
        for i, name in enumerate(['alpha', 'beta']):
            text = name + ' ' + ctx.label_text_of_page_index(ctx.destination_page_index_of(name))
            cmds.append(Text(GlyphRun(faces['sansRegular'], text, 12), 72, 700 - 20 * i))
            cmds.append(Link(72, 696 - 20 * i, 60, 14, DestinationTarget(name)))
        return cmds
    deferred_doc = ([PageLabel('r'), DeferredPages(1, A4, toc_content), PageLabel('D')]
                    + page([Destination('alpha', 800)]) + page([Destination('beta', 800)]))
    doc = Document(True)
    data = doc.run(deferred_doc)
    pdfs.append(write_pdf('w4-deferred-pages.pdf', data))
    dp = [pr for pr in doc.page_records if pr.deferred is not None][0]
    out('Decoded content stream of the deferred page (object %d):' % dp.content_ref.n)
    out()
    block(bytes(dp.content))
    out()
    out('Records of the deferred page:')
    out()
    out('| index | description | bytes (Pharo interval) | operators | objects written |')
    out('|---|---|---|---|---|')
    for rec in dp.records:
        out('| %d | `%s` | `%d to: %d` | %s | %s |' % (
            rec.index, rec.cmd.description(), rec.start + 1, rec.end,
            ' '.join('`%s`' % o for o in rec.operators) or '—', ', '.join('%d %s' % ob for ob in rec.objects) or '—'))
    out()
    out('Document records (outside pages): %s.' % '; '.join('%d `%s` writes %s' % (
        r.index, r.cmd.description(), ', '.join('%d %s' % ob for ob in r.objects) or 'nothing') for r in doc.doc_records))
    out()
    out('Writing order: %s. Object 3 (the deferred page object) is written by command 2, before any other page; its resources (4),' %
        ', '.join('%d %s' % (n, doc.fw.objects[n][2]) for n in doc.fw.order))
    out('content (5) and annotation array (6) at the end of the deferred page, after its link annotations; then the fonts, the page')
    out('tree, the name tree and the catalog. The texts read `alpha 1` and `beta 2`: the labels of pages 2 and 3 (decimal from page')
    out('index 1). Page tree `/Kids` order: %s.' % ' '.join('%d' % r.n for r in doc.page_refs))
    out()
    for n in doc.fw.order:
        if n in (dp.ref.n, dp.deferred[0].n, dp.deferred[1].n) or doc.fw.objects[n][2] == 'Annotation':
            block(doc.fw.object_bytes[n])
            out()
    out('Catalog:')
    out()
    block(doc.fw.object_bytes[doc.catalog.n])
    out()
    out('The file contains compressed font streams, so no whole-file bytes or `/ID` are given (§W14.3).')
    out()

    out('### W4.6 Information (§W5.9, §W4.3)')
    out()
    out("Script: `script title: 'Shapes and text'` (an information command before the page), one empty A4 page. Commands 1")
    out('`information "Shapes and text"`, 2 begin page, 3 end page. The information dictionary is reserved and written at finish after')
    out('the page tree (and after the outline and name tree, absent here); the trailer has `/Info`, on one line. Computed by: ref_writer.py:')
    out()
    doc = Document(True)
    data = doc.run([Information('Shapes and text')] + page([]))
    pdfs.append(write_pdf('w4-information.pdf', data))
    whole_file('w4-information.pdf', data, doc.fw)

    # ------------------------------------------------------------------ W5
    out('## W5')
    out()
    out('No precomputed facts: the W5 facts of §W14.3 are relations between executions (step back, current page PDF, inspection) and')
    out('are asserted by the examples against the W2 shapes page above (its records, operators and object numbers in W2.2).')
    out()

    # ------------------------------------------------------------------ W6
    out('## W6 — line breaking and the table of contents')
    out()
    out('### W6.1 Line breaks in sansRegular 10 (§W8.3)')
    out()
    out('One body paragraph (one plain text run) per case, broken at the given available width. Widths are exact: `advance * 10 / 1000`.')
    out('The text of each line has its trailing spaces removed (they are not part of the line). Computed by: ref_writer.py `break_lines`.')
    out()
    paras = [
        ('P1 — a word wider than the line, cut', 'Pneumonoultramicroscopicsilicovolcanoconiosis is a long word.', [60, 100, 150]),
        ('P2 — several spaces stay with the word before them', 'Several   spaces   stay   with   the   word before them.', [80, 120]),
        ('P3 — CR, LF and CR LF each end a line', 'First line\rSecond line, after a carriage return\r\nThird after CR LF\nFourth', [100]),
        ('P4 — leading spaces of the first line are kept', '   Indented start of a paragraph that wraps', [90]),
        ('P6 — a hard line keeps its leading spaces; two line ends in a row make an empty line; a final line end adds no line',
         'First\n  second keeps two spaces\n\nafter an empty line\n', [100]),
    ]
    for title, text, widths in paras:
        shown = text.replace('\r\n', '<CR><LF>').replace('\r', '<CR>').replace('\n', '<LF>')
        out('#### %s' % title)
        out()
        out('Text (`<CR>` = U+000D, `<LF>` = U+000A): `%s`' % shown)
        out()
        for wd in widths:
            lines = break_lines(text, sr, 10, wd)
            out('- width %s: %d lines — %s' % (wd, len(lines), ' · '.join('`%s` (%s)' % (l, real_str(GlyphRun(sr, l, 10).width())) for l in lines)))
        out()
    exact_w = GlyphRun(sr, 'The quick brown', 10).width()
    lines = break_lines('The quick brown fox jumps', sr, 10, exact_w)
    out('#### P5 — a line exactly as wide as the available width fits')
    out()
    out('Text `The quick brown fox jumps` at the width of `The quick brown` = %s (exactly %s): %s.' % (
        real_str(exact_w), exact_w, ' · '.join('`%s`' % l for l in lines)))
    lines2 = break_lines('The quick brown fox jumps', sr, 10, exact_w - Fraction(1, 1000))
    out('At that width minus 0.001: %s.' % ' · '.join('`%s`' % l for l in lines2))
    out()
    out('Widths in brackets are each line\'s width in points (real rule). The empty line of P6 is an empty line of the block\'s line')
    out('height; the remainder of a cut word (P1) starts the next line and takes further pieces there (§W8.3). Lines that start because')
    out('the previous one was full never begin with a space here: pieces end after their spaces, and a cut falls inside a word.')
    out()
    out('### W6.2 Table-of-contents page count on A4 (§W8.7)')
    out()
    out('Frame height H = 8418898/10000 − 2 × 566929/10000 = 7285040/10000 = %s (exact Fractions, §W5.1, §W8.5);' % real_str(FRAME_H))
    out('`e = ⌊H / 14⌋`, `e1 = ⌊(H − 40) / 14⌋`, `pages = 1 + ⌈max(0, n − e1) / e⌉`.')
    out()
    out('| n chapters | pages |')
    out('|---|---|')
    for n in (1, 2, 3, 49, 50, 101, 102, 103, 154, 155):
        pg, e, e1 = toc_pages(n)
        out('| %d | %d |' % (n, pg))
    out()
    out('e = %d, e1 = %d. Computed by: ref_writer.py `toc_pages`, by hand from §W8.7 (49 + 52 = 101 entries fill two pages).' % (e, e1))
    out()
    flow = three_chapter_flow(sr)
    out('### W6.3 A three-chapter flow document: table of contents, outline, labels and destinations (§W8.4, §W8.7)')
    out()
    out('Document (default style, `GtPdfwPageTemplate a4`, no information):')
    out()
    out('```smalltalk')
    out('document := GtPdfwFlowDocument new.')
    for i, (title, heading) in enumerate(flow['chapters'], 1):
        out("document chapter: '%s' do: [:flow |" % title)
        out("\tflow heading: '%s' level: 2." % heading)
        out("\tflow paragraph: [:p | p text: 'Text.']].")
    out('```')
    out()
    out('Computed by: ref_writer.py `three_chapter_flow` and `Document` (the outline and labels of the commands §W8.7 makes), checked by hand:')
    out('- Table of contents: n = 3 ≤ e1 = 49, so `pages = 1 + ⌈0 / 52⌉ = %d`; the document has %d pages: the table of contents (page'
        % (flow['toc'], flow['pages']))
    out('  index 1, a deferred page) and one page per chapter (2, 3, 4): every chapter starts a new page, and each chapter (title 26 +')
    out('  gap 14 + heading 20 + gap 6 + one body line 14 = 80 points) fits in the frame height %s.' % real_str(FRAME_H))
    skeleton = [PageLabel('r'), DeferredPages(flow['toc'], A4, lambda k, ctx: []), PageLabel('D')]
    for i in range(len(flow['chapters'])):
        skeleton += page([Destination(name, top) for name, pi, top in flow['dests'] if pi == flow['toc'] + i + 1])
    skeleton += [Outline(t, lv, d) for t, lv, d in flow['outline']]
    sk = Document(True)
    sk.run(skeleton)
    pl = [l for l in sk.fw.object_bytes[sk.catalog.n].decode().split('\n') if l.startswith('/PageLabels')][0]
    out('- Labels: `%s` (lower roman from page index 0, decimal from 1, §W5.8); `labelTextOfPageIndex:` 1–4 answers %s, so the'
        % (pl.strip(), ', '.join('`%s`' % sk.label_text_of_page_index(i) for i in range(1, 5))))
    out('  footers read `i`, `1`, `2`, `3` and the table of contents shows the page labels 1, 2, 3 for the three chapters.')
    out('- Destinations (name tree order, by UTF-8 bytes; page index 1-based, top in points): %s. A chapter\'s top is the frame top'
        % '; '.join('`%s` page %d top %s' % (nm, pi, real_str(top)) for nm, pi, top in sorted(flow['dests'], key=lambda d: d[0].encode('utf-8'))))
    out('  (841.8898 − 56.6929); a heading\'s is the top of its first line, below the title line (26) and the gap max(14, 14) = 14.')
    roots, order, total = sk.outline_tree
    out('- Outline (§W8.7: a chapter is an item of level 1, its level-2 heading an item of level 2): outline dictionary `/Count %d`' % total)
    out('  (3 open roots + their 3 children); items in pre-order: %s.' % '; '.join(
        '%s (level %d, %s, `/Dest (%s)`): %s' % (n['title'], n['level'], 'open' if n['open'] else 'closed', n['dest'],
                                                  ('/Count %d' % n['count']) if 'count' in n else 'no /Count') for n in order))
    out('- Not computed: the bytes and object numbers of this document. They need the decorations, the table-of-contents lines (title')
    out('  cut with `…`, labels right-aligned) and the font subsets of four faces; the rules suffice but the facts would only be stated on')
    out('  decoded data, and the examples assert the structure above.')
    out()
    return pdfs


if __name__ == '__main__':
    pdfs = main()
    out('## mutool checks')
    out()
    out('Every PDF listed below was checked with mutool 1.24.2 (`libraries-extra/mutool-1.24.2/mutool.exe`: `show <f> trailer`,')
    out('`show <f> xref`, `draw -o <png> <f> 1`, `clean -d <f> <out>`): none printed anything on stderr, none was repaired, and the')
    out('trailers show the `/ID`s above (`w4-information.pdf`: `/Info 5 0 R` and the dictionary of W4.6). Further checks: `show')
    out('w4-outline.pdf outline` lists the five items, Chapter 1 open (`-`), Section 1.1 closed (`+`), each `#nameddest=`; `show')
    out('w2-shapes.pdf 7` is the `/Dest (start)` annotation and `Root/Names/Dests` the name tree `[(start) [3 0 R /XYZ 0 800 0]]`;')
    out('`draw -F txt` gives `Hello, World`, and `alpha 1`, `beta 2` on the deferred page, back through the ToUnicode CMaps; all pages of')
    out('`w4-deferred-pages.pdf` and `w4-jpeg-twice.pdf` draw; the shapes raster shows the translucent (pink) square and the opaque')
    out('blue square after it. GtPdfi (`GtPdfiDocument file: f backend: GtPdfiNoBackend new`, read-only in the GT image) reports no')
    out('finding on any of them except `UnsupportedFeature: filter /DCTDecode` on the two JPEG files (allowed by oracle check 1), and')
    out('reads the operator names of `w2-shapes.pdf`, `w3-hello-world.pdf`, `w4-jpeg-twice.pdf` and the deferred page of')
    out('`w4-deferred-pages.pdf` exactly as the records above. Files written by the script:')
    out()
    out()
    for p in pdfs:
        out('- `check/out/%s`' % p)
    out()
    with open(FACTS, 'w', encoding='utf-8', newline='\n') as f:
        f.write('\n'.join(F) + '\n')
    print('wrote', FACTS, 'and', len(pdfs), 'PDFs in', OUT)
