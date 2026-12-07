"""Checks PDF/A-2b files written by GtPdfw against the rules of ISO 19005-2 that apply to what GtPdfw writes (WRITER.md
section W5.11), independently of the writer: the sRGB profile is rebuilt here from IEC 61966-2-1 and ICC.1:2001-04, the XMP is
parsed as XML and compared with the information dictionary, and the content streams are scanned for the q nesting limit.
Not a full validator: rules about things GtPdfw never writes (encryption, actions other than URI, embedded files, other colour
spaces, Type 1 or Type 3 fonts, ...) are checked only by their absence.

Usage: python -I check_pdfa.py <file.pdf> [...]     Prints one line per check; the exit code is the number of failed files."""
import hashlib
import math
import re
import struct
import sys
import xml.etree.ElementTree as ET
import zlib
from fractions import Fraction

NS = {'x': 'adobe:ns:meta/', 'rdf': 'http://www.w3.org/1999/02/22-rdf-syntax-ns#', 'pdfaid': 'http://www.aiim.org/pdfa/ns/id/',
      'dc': 'http://purl.org/dc/elements/1.1/', 'pdf': 'http://ns.adobe.com/pdf/1.3/', 'xmp': 'http://ns.adobe.com/xap/1.0/'}


def srgb_profile():
    """ICC version 2.1 display profile of sRGB, as section W5.11 describes it, computed from the standards' numbers."""
    def u32(n): return struct.pack('>I', n)
    def u16(n): return struct.pack('>H', n)
    def s15(f): return u32(round(f * 65536))
    def xyz(values): return b'XYZ ' + bytes(4) + b''.join(s15(Fraction(v, 10000000)) for v in values)
    def text(s): return b'text' + bytes(4) + s.encode('ascii') + b'\0'
    def desc(s): return b'desc' + bytes(4) + u32(len(s) + 1) + s.encode('ascii') + b'\0' + bytes(8 + 2 + 1 + 67)

    def linear(i):
        v = Fraction(i, 1023)
        if v <= Fraction(4045, 100000):
            return round(v / Fraction(1292, 100) * 65535)
        t = (v + Fraction(55, 1000)) / Fraction(1055, 1000)
        # t ** 2.4 * 65535 to well below half a unit; Python's decimal-free check: compare with float, then round exactly
        exact = (t ** 12) * 65535 ** 5      # (t ** 2.4 * 65535) ** 5
        r = round(float(t) ** 2.4 * 65535)
        # choose the integer n whose interval [n - 1/2, n + 1/2) holds the fifth root of exact
        while Fraction(2 * r + 1, 2) ** 5 <= exact:
            r += 1
        while Fraction(2 * r - 1, 2) ** 5 > exact:
            r -= 1
        return r

    curve = b'curv' + bytes(4) + u32(1024) + b''.join(u16(linear(i)) for i in range(1024))
    tags = [('desc', desc('sRGB IEC61966-2.1')), ('cprt', text('No copyright, use freely')),
            ('wtpt', xyz((9504559, 10000000, 10890578))), ('rXYZ', xyz((4360747, 2225045, 139322))),
            ('gXYZ', xyz((3850649, 7168786, 971045))), ('bXYZ', xyz((1430804, 606169, 7141733))),
            ('rTRC', curve), ('gTRC', curve), ('bTRC', curve)]
    table_size = 4 + 12 * len(tags)
    data = b''
    offsets = {}
    for sig, body in tags:
        if id(body) not in offsets:
            offsets[id(body)] = 128 + table_size + len(data)
            data += body + bytes((4 - len(body) % 4) % 4)
    size = 128 + table_size + len(data)
    header = (u32(size) + bytes(4) + bytes([2, 16, 0, 0]) + b'mntrRGB XYZ ' + b''.join(u16(n) for n in (2026, 1, 1, 0, 0, 0))
              + b'acsp' + bytes(28) + s15(Fraction(9642, 10000)) + s15(1) + s15(Fraction(8249, 10000)) + bytes(48))
    assert len(header) == 128
    table = u32(len(tags)) + b''.join(sig.encode('ascii') + u32(offsets[id(body)]) + u32(len(body)) for sig, body in tags)
    return header + table + data


class Pdf:
    def __init__(self, data):
        self.data = data
        self.objects = {}
        for m in re.finditer(rb'(?m)^(\d+) 0 obj\n', data):
            end = data.index(b'\nendobj\n', m.end())
            self.objects[int(m.group(1))] = data[m.end():end]

    def dictionary(self, number):
        body = self.objects[number]
        return body.split(b'\nstream\n', 1)[0]

    def stream(self, number):
        body = self.objects[number]
        head, rest = body.split(b'\nstream\n', 1)
        length = int(re.search(rb'/Length (\d+)', head).group(1))
        raw = rest[:length]
        if rest[length:] != b'\nendstream':
            raise ValueError('object %d: /Length %d does not end at endstream' % (number, length))
        return zlib.decompress(raw) if b'/FlateDecode' in head else raw

    def ref(self, text, key):
        m = re.search(rb'/' + key + rb' (\d+) 0 R', text)
        return int(m.group(1)) if m else None


def pdf_string(raw):
    """Decodes a literal string as GtPdfw writes it: octal escapes, then UTF-16BE after FE FF, or bytes."""
    out = bytearray()
    i = 0
    while i < len(raw):
        c = raw[i]
        if c == 0x5C:
            n = raw[i + 1]
            if 0x30 <= n <= 0x37:
                out.append(int(raw[i + 1:i + 4], 8))
                i += 4
                continue
            out.append(n)
            i += 2
            continue
        out.append(c)
        i += 1
    b = bytes(out)
    return b[2:].decode('utf-16-be') if b.startswith(b'\xfe\xff') else b.decode('latin-1')


def info_entries(text):
    entries = {}
    for m in re.finditer(rb'/(\w+) \(((?:\\.|[^\\)])*)\)', text):
        entries[m.group(1).decode()] = pdf_string(m.group(2))
    return entries


def xmp_date(pdf_date):
    d = pdf_date[2:]
    tz = 'Z' if d[14:] == 'Z' else d[14:17] + ':' + d[18:20]
    return '%s-%s-%sT%s:%s:%s%s' % (d[0:4], d[4:6], d[6:8], d[8:10], d[10:12], d[12:14], tz)


def subset_glyphs(font):
    """The glyf data of each glyph of an embedded TrueType subset, by glyph index (code k shows glyph k, CIDToGIDMap Identity)."""
    count = struct.unpack('>H', font[4:6])[0]
    tables = {}
    for i in range(count):
        tag, _, offset, length = struct.unpack('>4sIII', font[12 + 16 * i:28 + 16 * i])
        tables[tag] = font[offset:offset + length]
    head, loca, glyf, maxp = tables[b'head'], tables[b'loca'], tables[b'glyf'], tables[b'maxp']
    glyph_count = struct.unpack('>H', maxp[4:6])[0]
    if struct.unpack('>h', head[50:52])[0] == 0:
        offsets = [2 * struct.unpack('>H', loca[2 * i:2 * i + 2])[0] for i in range(glyph_count + 1)]
    else:
        offsets = [struct.unpack('>I', loca[4 * i:4 * i + 4])[0] for i in range(glyph_count + 1)]
    return [glyf[offsets[i]:offsets[i + 1]] for i in range(glyph_count)]


def max_q_depth(pdf, content, resources_of_forms, depth=0, seen=()):
    best = depth
    current = depth
    tokens = re.findall(rb'\((?:\\.|[^\\)])*\)|<[0-9A-Fa-f]*>|/[^\s/\[\]<>()]+|[^\s/\[\]<>()]+', content)
    for i, t in enumerate(tokens):
        if t == b'q':
            current += 1
            best = max(best, current)
        elif t == b'Q':
            current -= 1
        elif t == b'Do':
            name = tokens[i - 1][1:]
            form = resources_of_forms.get(name)
            if form is not None and form not in seen:
                best = max(best, max_q_depth(pdf, pdf.stream(form), xobjects_of(pdf, form), current, seen + (form,)))
    return best


def xobjects_of(pdf, number):
    text = pdf.dictionary(number)
    m = re.search(rb'/XObject << (.*?) >>', text, re.S)
    found = {}
    if m:
        for n, ref in re.findall(rb'/(\S+) (\d+) 0 R', m.group(1)):
            if b'/Subtype /Form' in pdf.dictionary(int(ref)):
                found[n] = int(ref)
    return found


def check(path):
    data = open(path, 'rb').read()
    pdf = Pdf(data)
    results = []

    def rule(name, ok, detail=''):
        results.append((name, ok, detail))

    version = data[5:8].decode()
    rule('6.1.2 header %PDF-1.n, n <= 7, then a comment of four bytes above 127',
         data.startswith(b'%PDF-1.') and version in ('1.4', '1.5', '1.6', '1.7') and data[8:9] == b'\n'
         and data[9:10] == b'%' and all(b > 127 for b in data[10:14]), version)
    trailer = data[data.rindex(b'trailer\n') + 8:].split(b'\n', 1)[0]
    rule('6.1.3 trailer has /ID, no /Encrypt', b'/ID [<' in trailer and b'/Encrypt' not in trailer)
    root = pdf.ref(trailer, b'Root')
    catalog = pdf.dictionary(root)
    metadata = pdf.ref(catalog, b'Metadata')
    rule('6.6.2.1 catalog /Metadata', metadata is not None)
    intents = re.search(rb'/OutputIntents \[<<(.*?)>>\]', catalog, re.S)
    rule('6.2.3 one output intent /S /GTS_PDFA1 with a profile', intents is not None and b'/S /GTS_PDFA1' in intents.group(1)
         and b'/OutputConditionIdentifier (' in intents.group(1))
    profile_ref = pdf.ref(intents.group(1), b'DestOutputProfile') if intents else None
    profile = pdf.stream(profile_ref) if profile_ref else b''
    expected = srgb_profile()
    rule('6.2.3 profile /N 3 and the sRGB profile of W5.11, byte for byte', b'/N 3' in pdf.dictionary(profile_ref)
         and profile == expected, 'MD5 %s, %d bytes' % (hashlib.md5(profile).hexdigest().upper(), len(profile)))
    rule('6.2.3 profile header: version 2.1, mntr, RGB, XYZ, acsp, size',
         profile[8:12] == bytes([2, 16, 0, 0]) and profile[12:24] == b'mntrRGB XYZ ' and profile[36:40] == b'acsp'
         and struct.unpack('>I', profile[:4])[0] == len(profile))

    head = pdf.dictionary(metadata)
    rule('6.6.2.1 metadata stream /Type /Metadata /Subtype /XML, not filtered',
         b'/Type /Metadata' in head and b'/Subtype /XML' in head and b'/Filter' not in head)
    xmp_bytes = pdf.stream(metadata)
    rule('6.6.2.1 xpacket header with BOM, no bytes or encoding attribute',
         xmp_bytes.startswith(b'<?xpacket begin="\xef\xbb\xbf" id="W5M0MpCehiHzreSzNTczkc9d"?>')
         and b'bytes=' not in xmp_bytes and b'encoding=' not in xmp_bytes)
    root_element = ET.fromstring(xmp_bytes.decode('utf-8').split('?>', 1)[1].rsplit('<?xpacket', 1)[0])
    description = root_element.find('rdf:RDF/rdf:Description', NS)
    rule('6.6.4 pdfaid:part 2, pdfaid:conformance B', description.findtext('pdfaid:part', None, NS) == '2'
         and description.findtext('pdfaid:conformance', None, NS) == 'B')
    info_ref = pdf.ref(trailer, b'Info')
    info = info_entries(pdf.dictionary(info_ref)) if info_ref else {}
    xmp_values = {
        'Title': description.findtext('dc:title/rdf:Alt/rdf:li', None, NS),
        'Author': description.findtext('dc:creator/rdf:Seq/rdf:li', None, NS),
        'Subject': description.findtext('dc:description/rdf:Alt/rdf:li', None, NS),
        'Keywords': description.findtext('pdf:Keywords', None, NS),
        'CreationDate': description.findtext('xmp:CreateDate', None, NS),
        'Producer': description.findtext('pdf:Producer', None, NS)}
    mismatches = [key for key, value in info.items()
                  if (xmp_date(value) if key == 'CreationDate' else value) != xmp_values.get(key)]
    rule('6.6.2.3.1 every information entry repeated in the XMP with the same value', not mismatches,
         'entries %s, mismatches %s' % (sorted(info), mismatches))
    if info.get('Author') is not None:
        rule('6.6.2.3.1 dc:creator has exactly one item', len(description.findall('dc:creator/rdf:Seq/rdf:li', NS)) == 1)

    fonts = [n for n, body in pdf.objects.items() if body.startswith(b'<< /Type /FontDescriptor')]
    rule('6.2.11.4.1 every font descriptor embeds its font program (FontFile2)',
         all(b'/FontFile2 ' in pdf.objects[n] for n in fonts), '%d descriptors' % len(fonts))
    cid_fonts = [n for n, body in pdf.objects.items() if b'/Subtype /CIDFontType2' in pdf.dictionary(n)]
    rule('6.2.11.3.2 every CIDFontType2 has /CIDToGIDMap', all(b'/CIDToGIDMap ' in pdf.dictionary(n) for n in cid_fonts))
    rule('6.2.11.3.1 CIDSystemInfo Adobe Identity 0 with Identity-H',
         all(b'/CIDSystemInfo << /Registry (Adobe) /Ordering (Identity) /Supplement 0 >>' in pdf.dictionary(n)
             for n in cid_fonts))
    notdef_codes = []
    for n in cid_fonts:
        text = pdf.dictionary(n)
        widths = re.search(rb'/W \[1 \[([^\]]*)\]\]', text)
        count = len(widths.group(1).split()) if widths else 0
        descriptor = pdf.dictionary(pdf.ref(text, b'FontDescriptor'))
        glyphs = subset_glyphs(pdf.stream(pdf.ref(descriptor, b'FontFile2')))
        if glyphs and glyphs[0]:
            notdef_codes += [(n, code) for code in range(1, count + 1) if code < len(glyphs) and glyphs[code] == glyphs[0]]
    rule('6.2.11.8 no code shows the .notdef glyph (a subset glyph equal to glyph 0)', not notdef_codes,
         'codes %s' % notdef_codes[:10] if notdef_codes else '')
    states = [pdf.dictionary(n) for n in pdf.objects if pdf.dictionary(n).startswith(b'<< /Type /ExtGState')]
    rule('6.2.5 graphics states hold only ca or CA (no TR, TR2, HTP, BM)',
         all(re.fullmatch(rb'<< /Type /ExtGState /(ca|CA) [0-9.]+ >>', s) for s in states), '%d states' % len(states))
    images = [pdf.dictionary(n) for n in pdf.objects if b'/Subtype /Image' in pdf.dictionary(n)]
    rule('6.2.8 images: no /Interpolate true, no /Alternates, no /OPI',
         all(b'/Interpolate true' not in i and b'/Alternates' not in i and b'/OPI' not in i for i in images),
         '%d images' % len(images))
    annotations = [pdf.dictionary(n) for n in pdf.objects if pdf.dictionary(n).startswith(b'<< /Type /Annot')]
    rule('6.3.2 annotations: links with /F 4 (print), actions only URI',
         all(b'/Subtype /Link' in a and b'/F 4' in a and (b'/S /' not in a or b'/S /URI' in a) for a in annotations),
         '%d annotations' % len(annotations))
    rule('6.1.7 / 6.1.8 / 6.6 nothing GtPdfw never writes: Encrypt, JavaScript, Launch, EmbeddedFiles, F/FFilter, AA',
         not re.search(rb'/(Encrypt|JavaScript|JS|Launch|EmbeddedFiles|FFilter|FDecodeParms|AA) ', data))
    pages = [n for n, body in pdf.objects.items() if pdf.dictionary(n).startswith(b'<< /Type /Page ')
             or pdf.dictionary(n).startswith(b'<<\n/Type /Page\n')]
    depth = 0
    for n in pages:
        text = pdf.dictionary(n)
        contents = pdf.ref(text, b'Contents')
        resources = pdf.ref(text, b'Resources')
        forms = xobjects_of(pdf, resources if resources else n)
        depth = max(depth, max_q_depth(pdf, pdf.stream(contents), forms))
    rule('6.1.13 graphics state nesting (q, including the forms a page draws) at most 28', depth <= 28,
         'deepest %d' % depth)
    failed = [r for r in results if not r[1]]
    print('%s: %d checks, %d failed' % (path, len(results), len(failed)))
    for name, ok, detail in results:
        print('  %s %s%s' % ('ok  ' if ok else 'FAIL', name, (' (' + detail + ')') if detail else ''))
    return 1 if failed else 0


if __name__ == '__main__':
    sys.exit(sum(check(p) for p in sys.argv[1:]))
