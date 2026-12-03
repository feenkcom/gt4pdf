"""Reference sequential byte scan (INSTRUCTIONS.md section 6).

segments() answers the segments in file order; scan_findings() the counts of the five scan checks used in corpus-facts.json.
Run as a script to print the facts listed in fixtures/EXPECTED-FACTS.md.
"""
import re
import sys
import zlib

WS = b" \t\r\n\f\0"
STANDARD_ROW_ENDS = (b" \r", b" \n", b"\r\n")
OTHER_ROW_ENDS = (b" \r\n", b"\r", b"\n")
OBJ_HEADER = re.compile(rb"(\d+)[ \t\r\n\f\0]+(\d+)[ \t\r\n\f\0]+obj(?=[ \t\r\n\f\0<\[/(%]|$)")
CONSTRUCT = re.compile(rb"(\d+[ \t\r\n\f\0]+\d+[ \t\r\n\f\0]+obj)|xref|trailer|startxref|%%EOF")


def eol_length(data, pos):
    if data[pos:pos + 2] == b"\r\n":
        return 2
    return 1 if data[pos:pos + 1] in (b"\r", b"\n") else 0


def line_end(data, pos):
    while pos < len(data) and data[pos:pos + 1] not in (b"\r", b"\n"):
        pos += 1
    return pos + eol_length(data, pos)


def png_unpredict(data, columns, bytes_per_pixel):
    """PNG predictors 10-15: every row starts with its filter type (0 None, 1 Sub, 2 Up, 3 Average, 4 Paeth)."""
    out, previous, stride = bytearray(), bytearray(columns), columns + 1
    for start in range(0, len(data) - stride + 1, stride):
        filter_type, line = data[start], bytearray(data[start + 1:start + stride])
        for x in range(columns):
            left = line[x - bytes_per_pixel] if x >= bytes_per_pixel else 0
            up = previous[x]
            upper_left = previous[x - bytes_per_pixel] if x >= bytes_per_pixel else 0
            if filter_type == 1:
                line[x] = (line[x] + left) & 255
            elif filter_type == 2:
                line[x] = (line[x] + up) & 255
            elif filter_type == 3:
                line[x] = (line[x] + (left + up) // 2) & 255
            elif filter_type == 4:
                p = left + up - upper_left
                pa, pb, pc = abs(p - left), abs(p - up), abs(p - upper_left)
                line[x] = (line[x] + (left if pa <= pb and pa <= pc else up if pb <= pc else upper_left)) & 255
        out += line
        previous = line
    return bytes(out)


def skip_dictionary(data, pos):
    depth = 0
    while pos < len(data):
        if data[pos:pos + 2] == b"<<":
            depth += 1
            pos += 2
        elif data[pos:pos + 2] == b">>":
            depth -= 1
            pos += 2
            if depth == 0:
                return pos
        elif data[pos:pos + 1] == b"(":
            nesting, pos = 1, pos + 1
            while pos < len(data) and nesting:
                c = data[pos:pos + 1]
                if c == b"\\":
                    pos += 2
                    continue
                nesting += 1 if c == b"(" else -1 if c == b")" else 0
                pos += 1
        else:
            pos += 1
    return pos


class Scan:
    def __init__(self, data):
        self.data = data
        self.segments = []
        self.objects = []
        self.xref_sections = []
        self.startxrefs = []
        self.findings = []
        self.object_streams = {}
        self.header = None
        self.run()

    def add(self, kind, start, stop, **info):
        segment = dict(kind=kind, start=start, stop=stop, **info)
        self.segments.append(segment)
        return segment

    def run(self):
        data, n = self.data, len(self.data)
        pos = 0
        match = re.match(rb"%PDF-(\d\.\d)", data)
        if not match:
            found = re.search(rb"%PDF-(\d\.\d)", data[:1024])
            if found:
                self.add("unrecognized", 0, found.start())
                self.findings.append(("GtPdfiUnrecognizedBytesFinding", 0))
                pos, match = found.start(), found
            else:
                self.findings.append(("GtPdfiMissingHeaderFinding", 0))
        if match:
            self.header = match.group(1).decode()
            header_start = pos
            pos = line_end(data, pos)
            while pos < n and data[pos:pos + 1] == b"%" and data[pos:pos + 5] != b"%%EOF":
                pos = line_end(data, pos)
            self.add("header", header_start, pos)
        while pos < n:
            start = pos
            if data[pos:pos + 1] in WS or (data[pos:pos + 1] == b"%" and data[pos:pos + 5] != b"%%EOF"):
                while pos < n and (data[pos:pos + 1] in WS or (data[pos:pos + 1] == b"%" and data[pos:pos + 5] != b"%%EOF")):
                    pos = line_end(data, pos) if data[pos:pos + 1] == b"%" else pos + 1
                self.add("whitespace", start, pos)
                continue
            if data[pos:pos + 5] == b"%%EOF":
                self.add("eof", pos, pos + 5)
                pos += 5
                continue
            header = OBJ_HEADER.match(data, pos)
            if header:
                pos = self.object(header)
                continue
            if data[pos:pos + 4] == b"xref" and data[pos + 4:pos + 5] in WS:
                pos = self.xref_table(pos)
                continue
            if data[pos:pos + 7] == b"trailer":
                stop = skip_dictionary(data, pos + 7)
                prev = re.search(rb"/Prev\s+(\d+)", data[pos:stop])
                if self.xref_sections and self.xref_sections[-1]["kind"] == "table" and self.xref_sections[-1]["prev"] is None:
                    self.xref_sections[-1]["prev"] = int(prev.group(1)) if prev else None
                self.add("trailer", pos, stop)
                pos = stop
                continue
            startxref = re.match(rb"startxref[ \t\r\n\f\0]+(\d+)", data[pos:])
            if startxref:
                self.startxrefs.append({"at": pos, "value": int(startxref.group(1))})
                self.add("startxref", pos, pos + startxref.end(), value=int(startxref.group(1)))
                pos += startxref.end()
                continue
            stop = pos
            while True:
                stop = line_end(data, stop)
                if stop >= n or CONSTRUCT.match(data, stop):
                    break
            self.add("unrecognized", start, stop)
            self.findings.append(("GtPdfiUnrecognizedBytesFinding", start))
            pos = stop
        self.check()

    def object(self, header):
        data = self.data
        num, gen, start = int(header.group(1)), int(header.group(2)), header.start()
        pos = header.end()
        stream = re.match(rb"[ \t\r\n\f\0]*<<", data[pos:])
        is_stream = False
        if stream:
            dict_end = skip_dictionary(data, pos + stream.end() - 2)
            keyword = re.match(rb"[ \t\r\n\f\0]*stream(\r\n|\n|\r)", data[dict_end:])
            if keyword:
                is_stream = True
                if keyword.group(1) == b"\r":
                    self.findings.append(("GtPdfiNonStandardStreamEolFinding", num))
                data_start = dict_end + keyword.end()
                length = self.stream_length(data[start:dict_end], start)
                end = None
                if length is not None:
                    candidate = data_start + length
                    while candidate < len(data) and data[candidate:candidate + 1] in WS:
                        candidate += 1
                    if data[candidate:candidate + 9] == b"endstream":
                        end = candidate
                if end is None:
                    self.findings.append(("GtPdfiStreamLengthFinding", num))
                    end = data.find(b"endstream", data_start)
                pos = end + 9
        close = data.find(b"endobj", pos)
        stop = close + 6 if close >= 0 else len(data)
        body = data[start:stop]
        self.objects.append({"num": num, "gen": gen, "offset": start, "stop": stop})
        self.add("object", start, stop, num=num, gen=gen)
        dictionary = body[:body.find(b"stream")] if is_stream else b""
        if is_stream and re.search(rb"/Type\s*/XRef", dictionary):
            self.xref_stream(start, body)
        if is_stream and re.search(rb"/Type\s*/ObjStm", dictionary):
            self.object_stream(num, body)
        return stop

    def stream_length(self, dictionary, object_start):
        """An indirect /Length uses the definition of that object nearest before the stream object, else the first one after it."""
        indirect = re.search(rb"/Length\s+(\d+)\s+(\d+)\s+R", dictionary)
        if indirect:
            wanted = (int(indirect.group(1)), int(indirect.group(2)))
            headers = [m for m in OBJ_HEADER.finditer(self.data) if (int(m.group(1)), int(m.group(2))) == wanted]
            before = [m for m in headers if m.start() < object_start]
            after = [m for m in headers if m.start() > object_start]
            chosen = before[-1] if before else (after[0] if after else None)
            if chosen is None:
                return None
            value = re.match(rb"[ \t\r\n\f\0]*(\d+)[ \t\r\n\f\0]*endobj", self.data[chosen.end():])
            return int(value.group(1)) if value else None
        direct = re.search(rb"/Length\s+(\d+)", dictionary)
        return int(direct.group(1)) if direct else None

    def decoded_stream(self, body):
        raw = body[body.index(b"stream") + 6:]
        raw = raw[2:] if raw[:2] == b"\r\n" else raw[1:]
        length = int(re.search(rb"/Length\s+(\d+)", body).group(1))
        data = zlib.decompress(raw[:length])
        predictor = re.search(rb"/Predictor\s+(\d+)", body)
        if predictor and int(predictor.group(1)) >= 10:
            def parameter(name, default):
                found = re.search(rb"/" + name + rb"\s+(\d+)", body)
                return int(found.group(1)) if found else default
            colors, bits, columns = parameter(b"Colors", 1), parameter(b"BitsPerComponent", 8), parameter(b"Columns", 1)
            data = png_unpredict(data, (columns * colors * bits + 7) // 8, max(1, colors * bits // 8))
        return data

    def object_stream(self, num, body):
        data = self.decoded_stream(body)
        count = int(re.search(rb"/N\s+(\d+)", body).group(1))
        first = int(re.search(rb"/First\s+(\d+)", body).group(1))
        numbers = [int(x) for x in data[:first].split()]
        self.object_streams[num] = [numbers[2 * k] for k in range(count)]

    def xref_table(self, start):
        data, entries, pos, odd = self.data, {}, start + 4, False
        while True:
            sub = re.match(rb"[ \t\r\n\f\0]*(\d+) (\d+)[ \t]*(?:\r\n|\r|\n)", data[pos:])
            if not sub:
                break
            first, count = int(sub.group(1)), int(sub.group(2))
            pos += sub.end()
            for k in range(count):
                row = re.match(rb"(\d{10}) (\d{5}) ([nf])", data[pos:pos + 18])
                if not row:
                    break
                ending = next((e for e in sorted(STANDARD_ROW_ENDS + OTHER_ROW_ENDS, key=len, reverse=True)
                               if data[pos + 18:pos + 18 + len(e)] == e), None)
                if ending is None:
                    break
                odd = odd or ending not in STANDARD_ROW_ENDS
                entries[first + k] = (int(row.group(1)), int(row.group(2)), row.group(3).decode())
                pos += 18 + len(ending)
        if odd:
            self.findings.append(("GtPdfiNonStandardXrefRowFinding", start))
        self.xref_sections.append({"kind": "table", "offset": start, "entries": entries, "prev": None})
        self.add("xrefTable", start, pos)
        return pos

    def xref_stream(self, offset, body):
        w = [int(x) for x in re.search(rb"/W\s*\[\s*(\d+)\s+(\d+)\s+(\d+)\s*\]", body).groups()]
        rows = self.decoded_stream(body)
        entries, size = {}, sum(w)
        index = re.search(rb"/Index\s*\[([\d\s]+)\]", body)
        ranges = [int(x) for x in index.group(1).split()] if index else [0, int(re.search(rb"/Size\s+(\d+)", body).group(1))]
        numbers = [num for k in range(0, len(ranges), 2) for num in range(ranges[k], ranges[k] + ranges[k + 1])]
        for row_index, num in enumerate(numbers):
            row = rows[row_index * size:(row_index + 1) * size]
            fields, pos = [], 0
            for field_index, width in enumerate(w):
                fields.append(int.from_bytes(row[pos:pos + width], "big") if width else (1 if field_index == 0 else 0))
                pos += width
            entries[num] = (fields[1], fields[2], {0: "f", 1: "n", 2: "c"}[fields[0]])
        prev = re.search(rb"/Prev\s+(\d+)", body)
        self.xref_sections.append({"kind": "stream", "offset": offset, "entries": entries, "prev": int(prev.group(1)) if prev else None})

    def check(self):
        by_offset = {o["offset"]: (o["num"], o["gen"]) for o in self.objects}
        for section in self.xref_sections:
            # §6 rule 9: an in-use entry at offset 0 marks a deleted object (iText 2 writes them so), not a drifted one
            if any(kind == "n" and field == 0 for field, _, kind in section["entries"].values()):
                self.findings.append(("GtPdfiZeroOffsetXrefEntryFinding", section["offset"]))
            for num, (field, gen, kind) in sorted(section["entries"].items()):
                if kind == "n" and field == 0:
                    continue
                if kind == "n" and by_offset.get(field) != (num, gen):
                    self.findings.append(("GtPdfiXrefOffsetDriftFinding", num))
                if kind == "c":
                    members = self.object_streams.get(field)
                    if members is None or gen >= len(members) or members[gen] != num:
                        self.findings.append(("GtPdfiXrefOffsetDriftFinding", num))
        xref_offsets = [s["offset"] for s in self.xref_sections]
        checked = self.startxrefs[1:] if self.is_linearized() else self.startxrefs
        for s in checked:
            if s["value"] not in xref_offsets:
                self.findings.append(("GtPdfiStartxrefMismatchFinding", s["at"]))
        for section in self.xref_sections:
            if section["prev"] is not None and section["prev"] not in xref_offsets:
                self.findings.append(("GtPdfiStartxrefMismatchFinding", section["offset"]))
        if not any(s["kind"] == "eof" for s in self.segments):
            self.findings.append(("GtPdfiMissingEofFinding", len(self.data)))

    def is_linearized(self):
        """§6 rule 8: the first object segment in file order has a dictionary with the key /Linearized (ISO 32000-1 Annex F)."""
        objects = [s for s in self.segments if s["kind"] == "object"]
        if not objects:
            return False
        data = self.data[objects[0]["start"]:objects[0]["stop"]]
        return re.search(rb"obj[ \t\r\n\f\0]*<<", data) is not None and re.search(rb"/Linearized(?![A-Za-z0-9])", data) is not None

    def revision_count(self):
        """§6.8: one revision per EOF segment; in a linearized file the first EOF segment ends the first-page section, not a revision."""
        eofs = len([s for s in self.segments if s["kind"] == "eof"])
        if eofs == 0:
            return 1
        return eofs - 1 if self.is_linearized() and eofs > 1 else eofs


SCAN_CHECKS = ("GtPdfiXrefOffsetDriftFinding", "GtPdfiStartxrefMismatchFinding", "GtPdfiNonStandardXrefRowFinding",
               "GtPdfiNonStandardStreamEolFinding", "GtPdfiStreamLengthFinding")


def scan_findings(data):
    counts = {}
    for name, _ in Scan(data).findings:
        if name in SCAN_CHECKS:
            counts[name] = counts.get(name, 0) + 1
    return dict(sorted(counts.items()))


def report(path):
    data = open(path, "rb").read()
    scan = Scan(data)
    print("==", path, "size", len(data), "header", scan.header, "revisions", scan.revision_count(),
          "linearized" if scan.is_linearized() else "")
    print("  segments:", " ".join("%s[%d,%d)%s" % (s["kind"], s["start"], s["stop"], "#%d" % s["num"] if "num" in s else "") for s in scan.segments))
    for section in scan.xref_sections:
        print("  xref %s @%d entries %d prev %s" % (section["kind"], section["offset"], len(section["entries"]), section["prev"]))
    print("  findings:", sorted(scan.findings) or "none")


if __name__ == "__main__":
    for path in sys.argv[1:]:
        report(path)
