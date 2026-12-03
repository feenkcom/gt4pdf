"""Reference implementation of the attribution rules in INSTRUCTIONS.md, run against gtpdfi dumps.

Prints, per dump and page source, how many actual paint units were attributed to an operation and how many
expected units were not rendered. Used to check that the rules handed to the implementing agent hold on the corpus.
"""
import json
import os
import re
import sys

WS = b" \t\r\n\f\0"
DELIM = b"()<>[]{}/%"


def composite_end(src, i):
    """The end of the array, dictionary, literal string or hex string that starts at i (used for inline-image dictionaries)."""
    depth, n = 0, len(src)
    while i < n:
        c = src[i:i + 1]
        if c == b"(":
            nesting, i = 1, i + 1
            while i < n and nesting:
                if src[i:i + 1] == b"\\":
                    i += 1
                elif src[i:i + 1] == b"(":
                    nesting += 1
                elif src[i:i + 1] == b")":
                    nesting -= 1
                i += 1
        elif src[i:i + 2] in (b"<<", b">>"):
            depth += 1 if src[i:i + 2] == b"<<" else -1
            i += 2
        elif c == b"<":
            i = src.index(b">", i) + 1
        elif c in (b"[", b"]"):
            depth += 1 if c == b"[" else -1
            i += 1
        else:
            i += 1
        if depth == 0:
            return i
    return n


def tokenize(src):
    ops, operands, stack, i, n = [], [], [], 0, len(src)

    def push(v):
        (stack[-1] if stack else operands).append(v)

    while i < n:
        c = src[i:i + 1]
        if c in (b" ", b"\t", b"\r", b"\n", b"\f", b"\0"):
            i += 1
            continue
        if c == b"%":
            while i < n and src[i:i + 1] not in (b"\r", b"\n"):
                i += 1
            continue
        if c == b"(":
            depth, out, i = 1, bytearray(), i + 1
            while i < n and depth:
                ch = src[i:i + 1]
                if ch == b"\\":
                    nxt = src[i + 1:i + 2]
                    if nxt.isdigit() and nxt in b"01234567":
                        m = re.match(rb"[0-7]{1,3}", src[i + 1:i + 4])
                        out.append(int(m.group(0), 8) & 255)
                        i += 1 + len(m.group(0))
                        continue
                    if nxt in (b"\r", b"\n"):
                        i += 2
                        if nxt == b"\r" and src[i:i + 1] == b"\n":
                            i += 1
                        continue
                    out += {b"n": b"\n", b"r": b"\r", b"t": b"\t", b"b": b"\b", b"f": b"\f"}.get(nxt, nxt)
                    i += 2
                    continue
                if ch == b"(":
                    depth += 1
                elif ch == b")":
                    depth -= 1
                    if depth == 0:
                        i += 1
                        break
                out += ch
                i += 1
            push(("string", bytes(out)))
            continue
        if src[i:i + 2] == b"<<":
            stack.append([])
            i += 2
            continue
        if src[i:i + 2] == b">>":
            push(("dict", stack.pop()))
            i += 2
            continue
        if c == b"<":
            j = src.index(b">", i)
            digits = re.sub(rb"\s", b"", src[i + 1:j])
            if len(digits) % 2:
                digits += b"0"
            push(("string", bytes.fromhex(digits.decode())))
            i = j + 1
            continue
        if c == b"[":
            stack.append([])
            i += 1
            continue
        if c == b"]":
            push(("array", stack.pop()))
            i += 1
            continue
        j = i + (1 if c == b"/" else 0)
        while j < n and src[j:j + 1] not in (b" ", b"\t", b"\r", b"\n", b"\f", b"\0") and src[j:j + 1] not in [bytes([d]) for d in DELIM]:
            j += 1
        word = src[i:j]
        if not word:
            i += 1
            continue
        i = j
        if word.startswith(b"/"):
            push(("name", word[1:].decode("latin1")))
        elif re.fullmatch(rb"[+-]?(\d+\.?\d*|\.\d+)", word):
            push(("number", float(word)))
        elif word in (b"true", b"false", b"null"):
            push(("keyword", word.decode()))
        elif word == b"BI":
            entries = []
            while True:
                while i < n and src[i:i + 1] in WS:
                    i += 1
                if src[i:i + 2] == b"ID" and (i + 2 >= n or src[i + 2:i + 3] in WS):
                    break
                if src[i:i + 1] in (b"[", b"(", b"<"):
                    j = composite_end(src, i)
                    entries.append(tokenize(src[i:j] + b" x")[0][1][0])
                    i = j
                    continue
                j = i + 1 if src[i:i + 1] == b"/" else i
                while j < n and src[j:j + 1] not in WS and src[j:j + 1] not in [bytes([d]) for d in DELIM]:
                    j += 1
                if j == i:
                    j = i + 1
                token = src[i:j]
                i = j
                if token.startswith(b"/"):
                    entries.append(("name", token[1:].decode("latin1")))
                elif re.fullmatch(rb"[+-]?(\d+\.?\d*|\.\d+)", token):
                    entries.append(("number", float(token)))
                else:
                    entries.append(("keyword", token.decode("latin1")))
            data_start = i + 3
            ei = src.find(b"EI", data_start)
            while ei > 0 and not (src[ei - 1:ei] in WS and (ei + 2 >= n or src[ei + 2:ei + 3] in WS)):
                ei = src.find(b"EI", ei + 2)
            ops.append(("BI", entries + [("string", src[data_start:ei - 1])]))
            operands = []
            i = ei + 2
        else:
            ops.append((word.decode("latin1"), operands))
            operands = []
    return ops


class Dump:
    def __init__(self, directory):
        self.directory = directory
        self.manifest = json.load(open(os.path.join(directory, "manifest.json"), encoding="utf-8"))
        self.objects = {e["num"]: e for e in json.load(open(os.path.join(directory, "objects.json"), encoding="utf-8"))["objects"]}

    def resolve(self, value):
        seen = 0
        while value and value["kind"] == "ref" and seen < 50:
            entry = self.objects.get(value["num"])
            value = entry["value"] if entry and entry["kind"] != "missing" else {"kind": "null"}
            seen += 1
        return value

    def get(self, dict_value, key):
        dict_value = self.resolve(dict_value)
        if not dict_value or dict_value["kind"] != "dict":
            return {"kind": "null"}
        for entry in dict_value["entries"]:
            if entry["key"] == key:
                return entry["value"]
        return {"kind": "null"}

    def decoded(self, num):
        entry = self.objects.get(num)
        if not entry or entry["kind"] != "stream" or not entry["stream"]["decodedFile"]:
            return b""
        return open(os.path.join(self.directory, entry["stream"]["decodedFile"]), "rb").read()

    def inherited(self, page_value, key):
        node, depth = page_value, 0
        while node and node["kind"] != "null" and depth < 30:
            found = self.get(node, key)
            if found["kind"] != "null":
                return found
            node = self.get(node, "Parent")
            depth += 1
        return {"kind": "null"}


def codespace(dump, font):
    """Answers a list of (low bytes, high bytes) ranges; simple fonts answer one 1-byte range."""
    if dump.get(font, "Subtype").get("value") != "Type0":
        return [(b"\x00", b"\xff")]
    encoding = dump.get(font, "Encoding")
    if encoding["kind"] == "ref":
        cmap = dump.decoded(encoding["num"])
        ranges = []
        for block in re.findall(rb"begincodespacerange(.*?)endcodespacerange", cmap, re.S):
            for low, high in re.findall(rb"<([0-9A-Fa-f]+)>\s*<([0-9A-Fa-f]+)>", block):
                ranges.append((bytes.fromhex(low.decode()), bytes.fromhex(high.decode())))
        if ranges:
            return ranges
    return [(b"\x00\x00", b"\xff\xff")]


def split_codes(data, ranges):
    codes, i = [], 0
    while i < len(data):
        for length in sorted(set(len(low) for low, _ in ranges)):
            chunk = data[i:i + length]
            if len(chunk) == length and any(len(low) == length and all(low[k] <= chunk[k] <= high[k] for k in range(length)) for low, high in ranges):
                codes.append(chunk)
                i += length
                break
        else:
            codes.append(data[i:i + 1])
            i += 1
    return codes


def code_count(data, ranges):
    return len(split_codes(data, ranges))


PAINT = {"f": ["fillPath"], "F": ["fillPath"], "f*": ["fillPath"], "S": ["strokePath"], "s": ["strokePath"],
         "B": ["fillPath", "strokePath"], "B*": ["fillPath", "strokePath"], "b": ["fillPath", "strokePath"],
         "b*": ["fillPath", "strokePath"], "n": []}
# §7.5: the paints of each text render mode, in the order MuPDF reports them
TEXT_PAINTS = {0: ["fill"], 1: ["stroke"], 2: ["fill", "stroke"], 3: ["invisible"], 4: ["fill", "clip"], 5: ["stroke", "clip"],
               6: ["fill", "stroke", "clip"], 7: ["clip"]}
# §7.5: operators that keep the current text run open; every other operator flushes it first
TEXT_RUN_KEEPERS = {"Tj", "TJ", "'", "\"", "Td", "TD", "Tm", "T*", "Tc", "Tw", "Tz", "TL", "Tf", "Ts", "q", "i"}


def expected_units(dump, ops, resources, units, depth=0, inherited=None):
    clip_depths = [0]
    pending_clip = False
    font_ranges, render_mode, font = inherited if inherited else ([(bytes([0]), bytes([255]))], 0, {"kind": "null"})
    saved_states = []
    run, run_mode = [], 0

    def flush():
        for paint in TEXT_PAINTS.get(run_mode, ["fill"]):
            for owner in run:
                units.append(("glyph:" + paint, owner))
        if run and "clip" in TEXT_PAINTS.get(run_mode, []):
            clip_depths[-1] += 1
        run.clear()

    for index, (op, operands) in enumerate(ops):
        if run and op not in TEXT_RUN_KEEPERS and not (op == "Tr" and int(operands[0][1]) == run_mode):
            flush()
        if op == "q":
            clip_depths.append(0)
            saved_states.append((font_ranges, render_mode, font))
        elif op == "Q":
            for _ in range(clip_depths.pop() if len(clip_depths) > 1 else 0):
                units.append(("popClip", (depth, index, op)))
            if saved_states:
                font_ranges, render_mode, font = saved_states.pop()
        elif op in ("W", "W*"):
            pending_clip = True
        elif op in PAINT:
            for kind in PAINT[op]:
                units.append((kind, (depth, index, op)))
            if pending_clip:
                units.append(("clipPath", (depth, index, op)))
                clip_depths[-1] += 1
                pending_clip = False
        elif op == "Tf":
            font = dump.get(dump.get(resources, "Font"), operands[0][1])
            font_ranges = codespace(dump, font)
        elif op == "Tr":
            render_mode = int(operands[0][1])
        elif op in ("Tj", "TJ", "'", "\""):
            strings = [o for o in operands[0][1] if o[0] == "string"] if op == "TJ" else [operands[-1]]
            run_mode = render_mode
            for s in strings:
                for code in split_codes(s[1], font_ranges):
                    run.append((depth, index, op, font, code))
        elif op == "sh":
            units.append(("shading", (depth, index, op)))
        elif op == "BI":
            mask = any(operands[k][0] == "name" and operands[k][1] in ("IM", "ImageMask") and operands[k + 1] == ("keyword", "true")
                       for k in range(0, len(operands) - 2, 2))
            units.append(("imageMask" if mask else "image", (depth, index, op)))
        elif op == "Do":
            xobject = dump.get(dump.get(resources, "XObject"), operands[0][1])
            subtype = dump.get(xobject, "Subtype").get("value")
            if subtype == "Image":
                mask = dump.get(xobject, "ImageMask").get("value") is True
                masked = is_stream(dump, dump.get(xobject, "SMask")) or is_stream(dump, dump.get(xobject, "Mask"))
                if masked:
                    units.append(("clipImageMask", (depth, index, op)))
                units.append(("imageMask" if mask else "image", (depth, index, op)))
                if masked:
                    units.append(("popClip", (depth, index, op)))
            elif subtype == "Form" and xobject["kind"] == "ref" and depth < 10:
                form_units(dump, xobject, resources, units, depth + 1, (depth, index, op), (font_ranges, render_mode, font))
    if run:
        flush()
    for _ in range(sum(clip_depths)):
        units.append(("popClip", (depth, len(ops), "end")))


def is_stream(dump, value):
    """True when value is a reference to a stream object (an /SMask or a stencil /Mask; a colour-key /Mask is an array)."""
    entry = dump.objects.get(value["num"]) if value.get("kind") == "ref" else None
    return bool(entry) and entry["kind"] == "stream"


def form_units(dump, form_ref, outer_resources, units, depth, invoker, inherited=None):
    units.append(("clipPath", invoker))
    form_resources = dump.get(form_ref, "Resources")
    if form_resources["kind"] == "null":
        form_resources = outer_resources
    expected_units(dump, tokenize(dump.decoded(form_ref["num"])), form_resources, units, depth, inherited)
    units.append(("popClip", invoker))


def actual_units(events):
    units = []
    for event in events:
        if event["kind"] == "text":
            # §7.5: a glyph with gid -1 continues the characters of the previous code (MuPDF adds one for every extra
            # character of a multi-character /ToUnicode mapping); it is not a unit
            units += [("glyph:" + event["mode"], event)] * len([g for g in event["glyphs"] if g["gid"] >= 0])
        elif event["kind"] == "marker":
            if event["marker"] == "popClip":
                units.append(("popClip", event))
        else:
            units.append((event["kind"], event))
    return units


def align(expected, actual):
    a, b = [k for k, _ in expected], [k for k, _ in actual]
    n, m = len(a), len(b)
    offset = n + m + 1
    v = {1: 0}
    trace = []
    for d in range(n + m + 1):
        snapshot = {}
        for k in range(-d, d + 1, 2):
            if k == -d or (k != d and v.get(k - 1, -1) < v.get(k + 1, -1)):
                x = v.get(k + 1, 0)
            else:
                x = v.get(k - 1, 0) + 1
            y = x - k
            while x < n and y < m and a[x] == b[y]:
                x, y = x + 1, y + 1
            v[k] = x
            snapshot[k] = x
            if x >= n and y >= m:
                trace.append(snapshot)
                return backtrack(trace, n, m)
        trace.append(snapshot)
    return 0


def backtrack(trace, n, m):
    x, y, matched = n, m, 0
    for d in range(len(trace) - 1, -1, -1):
        k = x - y
        if d == 0:
            matched += min(x, y)
            break
        previous = trace[d - 1]
        if k == -d or (k != d and previous.get(k - 1, -1) < previous.get(k + 1, -1)):
            prev_k = k + 1
        else:
            prev_k = k - 1
        prev_x = previous.get(prev_k, 0)
        prev_y = prev_x - prev_k
        while x > prev_x and y > prev_y:
            x, y, matched = x - 1, y - 1, matched + 1
        x, y = prev_x, prev_y
    return matched


def box(dump, page_value, key):
    value = dump.resolve(dump.inherited(page_value, key))
    if value["kind"] != "array":
        return None
    return [dump.resolve(item).get("value") for item in value["items"]]


def is_hidden(dump, annotation_num):
    flags = dump.resolve(dump.get({"kind": "ref", "num": annotation_num}, "F")).get("value") or 0
    return bool(int(flags) & (2 | 32))


def page_report(dump, page_json):
    page_value = {"kind": "ref", "num": page_json["objectNum"]}
    lines = []
    for source in page_json["sources"]:
        units = []
        if source["kind"] == "pageContents":
            contents = dump.get(page_value, "Contents")
            refs = [contents] if contents["kind"] == "ref" else [r for r in contents.get("items", []) if r["kind"] == "ref"]
            data = b"\n".join(dump.decoded(r["num"]) for r in refs)
            crop, media = box(dump, page_value, "CropBox"), box(dump, page_value, "MediaBox")
            clipped = crop is not None and crop != media
            if clipped:
                units.append(("clipPath", ("page", 0, "CropBox")))
            expected_units(dump, tokenize(data), dump.inherited(page_value, "Resources"), units)
            if clipped:
                units.append(("popClip", ("page", 0, "CropBox")))
        elif source["appearanceObjectNum"] and not is_hidden(dump, source["objectNum"]):
            form_units(dump, {"kind": "ref", "num": source["appearanceObjectNum"]}, {"kind": "null"}, units, 1, ("appearance", 0, "AP"))
        actual = actual_units(source["events"])
        matched = align(units, actual)
        lines.append((source["kind"], source["objectNum"], len(actual), matched, len(actual) - matched, len(units) - matched))
    return lines


if __name__ == "__main__":
    totals = [0, 0, 0]
    for directory in sys.argv[1:]:
        dump = Dump(directory)
        for page in dump.manifest["pages"]:
            path = os.path.join(directory, page["file"])
            if not os.path.exists(path):
                continue
            for kind, num, actual, matched, unattributed, unrendered in page_report(dump, json.load(open(path, encoding="utf-8"))):
                totals[0] += actual
                totals[1] += unattributed
                totals[2] += unrendered
                if unattributed or unrendered:
                    print("%s p%d %s obj %d: actual %d, attributed %d, unattributed %d, expected-not-rendered %d" % (
                        os.path.basename(directory), page["number"], kind, num, actual, matched, unattributed, unrendered))
    print("TOTAL actual units %d, unattributed %d, expected-not-rendered %d" % tuple(totals))
