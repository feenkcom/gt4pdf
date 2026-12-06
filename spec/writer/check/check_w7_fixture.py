"""Independent check of the W7 facts of EXPECTED-FACTS.md (phase W7, Lepiter export of the fixtures).

Python 3 standard library only. It reads the PDF that the example
GtPdfwLepiterExamples>>fixtureExportWithRasterFigures writes to FileLocator temp / 'gtpdfw' /
'w7-fixture.pdf', parses its objects (Lepiter exports are written in compact mode: content streams,
fonts and images are compressed, the other objects are plain), and prints what the facts state about
the document structure: page count, page labels, information, outline (pre-order, with levels and
/Count), destination names, and link annotations.

    python -I check/check_w7_fixture.py <path of w7-fixture.pdf>

It knows nothing of GtPdfw: it reads the file as any PDF 1.7 file without object or xref streams.
"""
import re
import sys
import zlib


class Ref:
    def __init__(self, number):
        self.number = number

    def __repr__(self):
        return '%d 0 R' % self.number


class Name(str):
    pass


DELIMITERS = b'()<>[]{}/%'
WHITE = b' \t\r\n\f\x00'


class Parser:
    def __init__(self, data, position=0):
        self.data = data
        self.position = position

    def skip(self):
        while self.position < len(self.data) and self.data[self.position] in WHITE:
            self.position += 1

    def value(self):
        self.skip()
        c = self.data[self.position:self.position + 1]
        if self.data.startswith(b'<<', self.position):
            self.position += 2
            result = {}
            while True:
                self.skip()
                if self.data.startswith(b'>>', self.position):
                    self.position += 2
                    return result
                key = self.value()
                result[str(key)] = self.value()
        if c == b'[':
            self.position += 1
            result = []
            while True:
                self.skip()
                if self.data[self.position:self.position + 1] == b']':
                    self.position += 1
                    return result
                result.append(self.value())
        if c == b'(':
            return self.literal()
        if c == b'<':
            end = self.data.index(b'>', self.position)
            text = self.data[self.position + 1:end]
            self.position = end + 1
            return bytes.fromhex(text.decode('ascii'))
        if c == b'/':
            self.position += 1
            start = self.position
            while self.position < len(self.data) and self.data[self.position] not in WHITE + DELIMITERS:
                self.position += 1
            raw = self.data[start:self.position]
            return Name(re.sub(rb'#([0-9A-F]{2})', lambda m: bytes([int(m.group(1), 16)]), raw).decode('utf-8'))
        start = self.position
        while self.position < len(self.data) and self.data[self.position] not in WHITE + DELIMITERS:
            self.position += 1
        token = self.data[start:self.position].decode('ascii')
        if re.fullmatch(r'-?\d+', token):
            saved = self.position
            match = re.match(rb'\s+(\d+)\s+R', self.data[self.position:])
            if match and match.group(1) == b'0':
                self.position += match.end()
                return Ref(int(token))
            self.position = saved
            return int(token)
        if re.fullmatch(r'-?\d*\.\d+', token):
            return float(token)
        return token

    def literal(self):
        self.position += 1
        out = bytearray()
        depth = 1
        while True:
            c = self.data[self.position]
            self.position += 1
            if c == 0x5C:
                n = self.data[self.position]
                if 0x30 <= n <= 0x37:
                    digits = self.data[self.position:self.position + 3]
                    out.append(int(digits, 8))
                    self.position += 3
                else:
                    out.append({0x6E: 10, 0x72: 13, 0x74: 9}.get(n, n))
                    self.position += 1
            elif c == 0x28:
                depth += 1
                out.append(c)
            elif c == 0x29:
                depth -= 1
                if depth == 0:
                    return bytes(out)
                out.append(c)
            else:
                out.append(c)


def text_string(value):
    if value.startswith(b'\xfe\xff'):
        return value[2:].decode('utf-16-be')
    return value.decode('latin-1')


def objects_of(data):
    objects = {}
    for match in re.finditer(rb'(\d+) 0 obj\n', data):
        parser = Parser(data, match.end())
        objects[int(match.group(1))] = parser.value()
    return objects


def trailer_of(data):
    position = data.rindex(b'trailer')
    return Parser(data, position + len(b'trailer')).value()


def main():
    path = sys.argv[1]
    data = open(path, 'rb').read()
    objects = objects_of(data)
    trailer = trailer_of(data)
    catalog = objects[trailer['Root'].number]
    pages = objects[catalog['Pages'].number]
    print('pages', pages['Count'], len(pages['Kids']))
    page_numbers = {ref.number: index + 1 for index, ref in enumerate(pages['Kids'])}
    print('page labels', catalog['PageLabels']['Nums'])
    info = objects[trailer['Info'].number]
    print('title', text_string(info['Title']), 'producer', text_string(info['Producer']))
    outline = objects[catalog['Outlines'].number]
    print('outline count', outline['Count'])

    def walk(ref, level):
        while ref is not None:
            item = objects[ref.number]
            print('  ' * level + '- %s (level %d%s)' % (text_string(item['Title']), level,
                                                       ', count %d' % item['Count'] if 'Count' in item else ''))
            if 'First' in item:
                walk(item['First'], level + 1)
            ref = item.get('Next')

    walk(outline['First'], 1)
    names = objects[catalog['Names']['Dests'].number]['Names']
    destinations = {}
    print('destinations', len(names) // 2)
    for index in range(0, len(names), 2):
        name = names[index].decode('utf-8')
        destinations[name] = page_numbers[names[index + 1][0].number]
        print('  %s page %d' % (name, destinations[name]))
    dests, uris = [], []
    for page_ref in pages['Kids']:
        page = objects[page_ref.number]
        annots = page.get('Annots', [])
        if isinstance(annots, Ref):
            annots = objects[annots.number]
        for annot_ref in annots:
            annot = objects[annot_ref.number]
            if 'Dest' in annot:
                dests.append(annot['Dest'].decode('utf-8'))
            else:
                uris.append(annot['A']['URI'].decode('latin-1'))
    print('links to destinations', len(dests), 'undefined', sorted(set(d for d in dests if d not in destinations)))
    for name in sorted(set(dests), key=lambda each: each.encode('utf-8')):
        print('  %s x%d' % (name, dests.count(name)))
    print('links to URIs', len(uris))
    for uri in uris:
        print('  ' + uri)
    images = [number for number, value in objects.items()
              if isinstance(value, dict) and value.get('Subtype') == 'Image' and 'Width' in value]
    print('image objects', len(images), sorted((objects[n]['Width'], objects[n]['Height']) for n in images))


if __name__ == '__main__':
    main()
