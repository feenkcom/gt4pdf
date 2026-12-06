"""Independent check of the W8 facts of EXPECTED-FACTS.md (phase W8, vector figures).

Python 3 standard library only. It reads the PDF that the example
GtPdfwFigureExamples>>vectorFiguresOnPage writes to FileLocator temp / 'gtpdfw' / 'w8-figures.pdf'
(readable mode: content streams, forms included, are not compressed; font files, CMaps and image
samples are), and prints, for every XObject the page draws: forms with their bounding box, the
operators of their content (comment lines left out), the operands of `cm`, `re` and `rg`, the `/ca`
of their graphics states, the text their `Tj` show (through the font's ToUnicode CMap) and whether
each subset glyph is byte for byte the glyph of the original font that Python's own cmap reading
gives for the shown character; images with their size and soft mask.

    python -I check/check_w8_figures.py <path of w8-figures.pdf> [<fonts folder>]
    python -I check/check_w8_figures.py --fixture <path of w8-fixture.pdf>

It imports check_w7_fixture.py and ref_writer.py from its own folder; add -B to leave no __pycache__ there.
The second form counts the form and RGB image objects of the fixture export with vector figures,
which GtPdfwLepiterExamples>>fixtureExportWithVectorFigures writes to 'w8-fixture.pdf'.

The fonts folder defaults to the one ref_writer.py uses (Brick's data/fonts next to the repository).
It knows nothing of GtPdfw: it reads the file as any PDF 1.7 file without object or xref streams.
"""
import os
import re
import sys
import zlib

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)

from check_w7_fixture import Name, Parser, Ref, objects_of, trailer_of  # noqa: E402
from ref_writer import DEFAULT_FONTS, TrueTypeFile  # noqa: E402


def stream_of(data, number):
    """The decoded data of the stream object `number`."""
    match = re.search(rb'(?:^|\n)%d 0 obj\n' % number, data)
    parser = Parser(data, match.end())
    dictionary = parser.value()
    start = data.index(b'stream\n', parser.position) + len(b'stream\n')
    raw = data[start:start + dictionary['Length']]
    if dictionary.get('Filter') == 'FlateDecode':
        raw = zlib.decompress(raw)
    return dictionary, raw


def tokens_of(content):
    """Operands and operators of a content stream; comment lines are left out."""
    lines = [line for line in content.split(b'\n') if not line.startswith(b'%')]
    parser = Parser(b'\n'.join(lines))
    result = []
    while True:
        parser.skip()
        if parser.position >= len(parser.data):
            return result
        start = parser.position
        value = parser.value()
        if isinstance(value, str) and not isinstance(value, Name) and re.fullmatch(r'[A-Za-z*]+', value):
            result.append(('op', value))
        else:
            result.append(('operand', value))
        if parser.position == start:
            raise ValueError('content parser did not advance')


def operations_of(content):
    operations, operands = [], []
    for kind, value in tokens_of(content):
        if kind == 'op':
            operations.append((value, operands))
            operands = []
        else:
            operands.append(value)
    return operations


def to_unicode_of(cmap):
    mapping = {}
    for source, target in re.findall(rb'<([0-9A-F]{4})> <([0-9A-F]+)>', cmap):
        mapping[int(source, 16)] = bytes.fromhex(target.decode('ascii')).decode('utf-16-be')
    return mapping


def number(value):
    return ('%d' % value) if isinstance(value, int) else repr(value)


def fixture(path):
    """The XObjects of the fixture export with vector figures (compact mode: only dictionaries are read)."""
    data = open(path, 'rb').read()
    objects = objects_of(data)
    pages = objects[objects[trailer_of(data)['Root'].number]['Pages'].number]
    print('pages', pages['Count'])
    forms = [value for value in objects.values() if isinstance(value, dict) and value.get('Subtype') == 'Form']
    images = [value for value in objects.values()
              if isinstance(value, dict) and value.get('Subtype') == 'Image' and 'Width' in value
              and value.get('ColorSpace') == 'DeviceRGB']
    print('form objects', len(forms))
    print('image objects', len(images), sorted((each['Width'], each['Height']) for each in images))


def main():
    if sys.argv[1] == '--fixture':
        return fixture(sys.argv[2])
    path = sys.argv[1]
    fonts = sys.argv[2] if len(sys.argv) > 2 else DEFAULT_FONTS
    original = TrueTypeFile(open(os.path.join(fonts, 'Source_Sans_Pro', 'Source Sans Pro regular.ttf'), 'rb').read())
    data = open(path, 'rb').read()
    objects = objects_of(data)
    trailer = trailer_of(data)
    catalog = objects[trailer['Root'].number]
    pages = objects[catalog['Pages'].number]
    print('pages', pages['Count'])
    page = objects[pages['Kids'][0].number]
    _, page_content = stream_of(data, page['Contents'].number)
    page_xobjects = page['Resources'].get('XObject', {})
    drawn = [operands[0] for op, operands in operations_of(page_content) if op == 'Do']
    print('page draws', ' '.join('/' + name for name in drawn))
    for name in drawn:
        reference = page_xobjects[name]
        dictionary, content = stream_of(data, reference.number)
        if dictionary['Subtype'] == 'Image':
            print('/%s image %dx%d %s soft mask' % (name, dictionary['Width'], dictionary['Height'],
                                                    'with' if 'SMask' in dictionary else 'no'))
            continue
        resources = dictionary['Resources']
        print('/%s form bbox [%s]' % (name, ' '.join(number(each) for each in dictionary['BBox'])))
        operations = operations_of(content)
        print('  operators', ' '.join(op for op, _ in operations))
        for op, operands in operations:
            if op in ('cm', 're', 'rg'):
                print('  %s %s' % (op, ' '.join(number(each) for each in operands)))
            if op == 'gs':
                state = objects[resources['ExtGState'][operands[0]].number]
                print('  gs /%s ca %s' % (operands[0], number(state.get('ca', 1))))
            if op == 'Tf':
                font = objects[resources['Font'][operands[0]].number]
                descendant = objects[font['DescendantFonts'][0].number]
                descriptor = objects[descendant['FontDescriptor'].number]
                _, cmap = stream_of(data, font['ToUnicode'].number)
                _, subset_bytes = stream_of(data, descriptor['FontFile2'].number)
                subset = TrueTypeFile(subset_bytes, subset=True)
                unicode = to_unicode_of(cmap)
                print('  Tf %s %s, CIDToGIDMap %s' % (font['BaseFont'][7:], number(operands[1]),
                                                     descendant['CIDToGIDMap']))
            if op == 'Tj':
                codes = [int.from_bytes(operands[0][i:i + 2], 'big') for i in range(0, len(operands[0]), 2)]
                text = ''.join(unicode.get(code, '') for code in codes)
                glyphs = [original.glyph_of(ch) for ch in text]
                same = all(subset.glyph_bytes(code) == original.glyph_bytes(glyph)
                           for code, glyph in zip(codes, glyphs))
                print('  Tj codes %s text %r' % (' '.join(str(code) for code in codes), text))
                print('  original glyphs of the text %s; every subset glyph equals its original glyph: %s'
                      % (' '.join(str(glyph) for glyph in glyphs), same))


if __name__ == '__main__':
    main()
