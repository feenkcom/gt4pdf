"""Reference implementation of the text of a code (INSTRUCTIONS.md §7.8), checked against gtpdfi dumps.

font_text(dump, font, code) answers the code points the font gives a code, or None. Run as a script on dump directories: for every
source whose glyph units are fully attributed, it pairs each expected glyph unit (font and code) with its actual glyph and counts the
codes the fonts give a text for, and those whose text differs from MuPDF's (the glyph's unicode and its character continuations).
"""
import json
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from attribute import Dump, tokenize, expected_units, form_units, box, is_hidden

TABLES = json.load(open(os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "text-encodings.json"), encoding="utf-8"))
BASE_ENCODINGS = ("WinAnsiEncoding", "MacRomanEncoding", "StandardEncoding")
NON_STANDARD_TYPE1 = ("Symbol", "ZapfDingbats")


def utf16(data):
    """Code points of UTF-16BE bytes; an unpaired surrogate gives U+FFFD. None for an odd number of bytes or no bytes."""
    if not data or len(data) % 2:
        return None
    units = [int.from_bytes(data[k:k + 2], "big") for k in range(0, len(data), 2)]
    points, k = [], 0
    while k < len(units):
        unit = units[k]
        if 0xD800 <= unit < 0xDC00 and k + 1 < len(units) and 0xDC00 <= units[k + 1] < 0xE000:
            points.append(0x10000 + ((unit - 0xD800) << 10) + (units[k + 1] - 0xDC00))
            k += 2
            continue
        points.append(0xFFFD if 0xD800 <= unit < 0xE000 else unit)
        k += 1
    return points


def to_unicode_map(data):
    """code value -> code points, from the bfchar and bfrange blocks of a ToUnicode CMap; a later entry replaces an earlier one."""
    mapping = {}

    def put(code, destination):
        points = utf16(destination)
        if points is not None:
            mapping[code] = points

    for op, operands in tokenize(data):
        if op == "endbfchar":
            for k in range(0, len(operands) - 1, 2):
                if operands[k][0] == "string" and operands[k + 1][0] == "string":
                    put(int.from_bytes(operands[k][1], "big"), operands[k + 1][1])
        elif op == "endbfrange":
            for k in range(0, len(operands) - 2, 3):
                low, high, destination = operands[k], operands[k + 1], operands[k + 2]
                if low[0] != "string" or high[0] != "string" or not low[1]:
                    continue
                first, last = int.from_bytes(low[1], "big"), int.from_bytes(high[1], "big")
                if last - first >= 65536:
                    continue
                for offset in range(last - first + 1):
                    if destination[0] == "string" and destination[1] and len(destination[1]) % 2 == 0:
                        units = destination[1]
                        last_unit = (int.from_bytes(units[-2:], "big") + offset) & 0xFFFF
                        put(first + offset, units[:-2] + last_unit.to_bytes(2, "big"))
                    elif destination[0] == "array" and offset < len(destination[1]) and destination[1][offset][0] == "string":
                        put(first + offset, destination[1][offset][1])
    return mapping


def name_text(name):
    """§7.8: a glyph name of the Latin set, uniXXXX or uXXXX (4 hex digits, no surrogate); a suffix after '.' is dropped."""
    name = name.split(".")[0]
    if name in TABLES["names"]:
        return utf16(bytes.fromhex(TABLES["names"][name]))
    match = re.fullmatch(r"(?:uni|u)([0-9A-Fa-f]{4})", name)
    if match and not 0xD800 <= int(match.group(1), 16) < 0xE000:
        return [int(match.group(1), 16)]
    return None


def encoding_map(dump, font):
    """code -> code points for a simple font: its base encoding, then /Differences."""
    encoding = dump.resolve(dump.get(font, "Encoding"))
    base = None
    if encoding["kind"] == "name":
        base = encoding["value"] if encoding["value"] in BASE_ENCODINGS else None
    elif encoding["kind"] == "dict":
        value = dump.resolve(dump.get(encoding, "BaseEncoding"))
        base = value["value"] if value["kind"] == "name" and value["value"] in BASE_ENCODINGS else None
    if base is None:
        subtype = dump.get(font, "Subtype").get("value")
        base_font = (dump.get(font, "BaseFont").get("value") or "").split("+")[-1]
        has_base_entry = encoding["kind"] == "name" or (encoding["kind"] == "dict" and dump.get(encoding, "BaseEncoding")["kind"] != "null")
        if subtype in ("Type1", "MMType1") and base_font not in NON_STANDARD_TYPE1 and not has_base_entry:
            base = "StandardEncoding"
    mapping = {}
    if base:
        for code, value in enumerate(TABLES["encodings"][base]):
            if value:
                mapping[code] = utf16(bytes.fromhex(value))
    if encoding["kind"] == "dict":
        differences = dump.resolve(dump.get(encoding, "Differences"))
        code = None
        for item in differences.get("items", []) if differences["kind"] == "array" else []:
            item = dump.resolve(item)
            if item["kind"] in ("int", "real"):
                code = int(item["value"])
            elif item["kind"] == "name" and code is not None:
                if 0 <= code < 256:
                    text = name_text(item["value"])
                    if text is None:
                        mapping.pop(code, None)
                    else:
                        mapping[code] = text
                code += 1
    return mapping


CACHE = {}


def font_maps(dump, font):
    key = (dump.directory, json.dumps(font, sort_keys=True))
    if key not in CACHE:
        to_unicode = dump.get(font, "ToUnicode")
        entry = dump.objects.get(to_unicode.get("num")) if to_unicode["kind"] == "ref" else None
        cmap = to_unicode_map(dump.decoded(to_unicode["num"])) if entry and entry["kind"] == "stream" else {}
        is_type0 = dump.get(font, "Subtype").get("value") == "Type0"
        CACHE[key] = (cmap, {} if is_type0 else encoding_map(dump, font))
    return CACHE[key]


def font_text(dump, font, code):
    if font["kind"] == "null":
        return None
    cmap, encoding = font_maps(dump, font)
    value = int.from_bytes(code, "big")
    if value in cmap:
        return cmap[value]
    return encoding.get(value) if len(code) == 1 else None


def actual_glyph_texts(events):
    texts = []
    for event in events:
        if event["kind"] != "text":
            continue
        for glyph in event["glyphs"]:
            if glyph["gid"] < 0 and texts:
                texts[-1].append(glyph["unicode"])
            elif glyph["gid"] >= 0:
                texts.append([glyph["unicode"]])
    return texts


def source_units(dump, page_json, source):
    page_value = {"kind": "ref", "num": page_json["objectNum"]}
    units = []
    if source["kind"] == "pageContents":
        contents = dump.get(page_value, "Contents")
        refs = [contents] if contents["kind"] == "ref" else [r for r in contents.get("items", []) if r["kind"] == "ref"]
        data = b"\n".join(dump.decoded(r["num"]) for r in refs)
        expected_units(dump, tokenize(data), dump.inherited(page_value, "Resources"), units)
    elif source["appearanceObjectNum"] and not is_hidden(dump, source["objectNum"]):
        form_units(dump, {"kind": "ref", "num": source["appearanceObjectNum"]}, {"kind": "null"}, units, 1, ("appearance", 0, "AP"))
    return [owner for kind, owner in units if kind.startswith("glyph:")]


def check(directory, details=False):
    dump = Dump(directory)
    compared = mismatched = skipped = without = 0
    for page in dump.manifest["pages"]:
        path = os.path.join(directory, page["file"])
        if not os.path.exists(path):
            continue
        page_json = json.load(open(path, encoding="utf-8"))
        for source in page_json["sources"]:
            expected = source_units(dump, page_json, source)
            actual = actual_glyph_texts(source["events"])
            if len(expected) != len(actual):
                skipped += 1
                continue
            for owner, mupdf in zip(expected, actual):
                text = font_text(dump, owner[3], owner[4])
                if text is None:
                    without += 1
                    continue
                compared += 1
                if text != mupdf:
                    mismatched += 1
                    if details:
                        print("  mismatch p%d op %s code %s: font %s, MuPDF %s" % (page["number"], owner[1], owner[4].hex(),
                              ["%04X" % u for u in text], ["%04X" % u for u in mupdf]))
    return compared, mismatched, skipped, without


if __name__ == "__main__":
    totals = [0, 0, 0, 0]
    for directory in sys.argv[1:]:
        result = check(directory, details=True)
        totals = [a + b for a, b in zip(totals, result)]
        print("%s: compared %d, mismatched %d, skipped sources %d, codes without text %d" % ((os.path.basename(directory.rstrip("/\\")),) + result))
    print("TOTAL compared %d, mismatched %d, skipped sources %d, codes without text %d" % tuple(totals))
