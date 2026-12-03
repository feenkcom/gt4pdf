"""Subsets, in memory, the SIL OFL fonts that the corpus and the showcases embed.

spec/corpus/fonts/ holds unmodified copies of Source Sans Pro (regular and 700) and Source Code Pro (regular), as Glamorous
Toolkit ships them in gt-extra/feenkcom/Brick/data/fonts, with their licences (OFL-*.txt). The generators call subset_font;
no subset is written to disk.

The subset keeps every glyph id (glyphs outside the character set become empty, so loca/hmtx keep their size and compress well),
drops the layout tables (GDEF, GPOS, GSUB), replaces 'post' by format 3, and keeps the 'name' table (copyright and licence).
The output is deterministic.
"""
import os
import struct

HERE = os.path.dirname(os.path.abspath(__file__))
FONTS = os.path.join(HERE, "fonts")

CHARACTERS = "".join(chr(c) for c in range(0x20, 0x7F)) + "éèàçüöäß°±×–—‘’“”•…€"

KEPT_TABLES = ["OS/2", "cmap", "cvt ", "fpgm", "gasp", "glyf", "head", "hhea", "hmtx", "loca", "maxp", "name", "post", "prep"]


def read_tables(data):
    count = struct.unpack(">H", data[4:6])[0]
    tables = {}
    for index in range(count):
        tag, _, offset, length = struct.unpack(">4sIII", data[12 + 16 * index:28 + 16 * index])
        tables[tag.decode("latin1")] = data[offset:offset + length]
    return tables


def cmap_lookup(cmap):
    """Answers a dict unicode -> glyph id from the (3,1) format 4 subtable."""
    count = struct.unpack(">H", cmap[2:4])[0]
    for index in range(count):
        platform, encoding, offset = struct.unpack(">HHI", cmap[4 + 8 * index:12 + 8 * index])
        if (platform, encoding) == (3, 1) and struct.unpack(">H", cmap[offset:offset + 2])[0] == 4:
            return format4(cmap[offset:])
    raise ValueError("no (3,1) format 4 cmap")


def format4(table):
    segments = struct.unpack(">H", table[6:8])[0] // 2
    ends = struct.unpack(">%dH" % segments, table[14:14 + 2 * segments])
    base = 16 + 2 * segments
    starts = struct.unpack(">%dH" % segments, table[base:base + 2 * segments])
    deltas = struct.unpack(">%dh" % segments, table[base + 2 * segments:base + 4 * segments])
    range_base = base + 4 * segments
    offsets = struct.unpack(">%dH" % segments, table[range_base:range_base + 2 * segments])
    mapping = {}
    for s in range(segments):
        for code in range(starts[s], ends[s] + 1):
            if code == 0xFFFF:
                continue
            if offsets[s] == 0:
                gid = (code + deltas[s]) & 0xFFFF
            else:
                position = range_base + 2 * s + offsets[s] + 2 * (code - starts[s])
                gid = struct.unpack(">H", table[position:position + 2])[0]
                if gid:
                    gid = (gid + deltas[s]) & 0xFFFF
            if gid:
                mapping[code] = gid
    return mapping


def glyph_offsets(tables):
    long_format = struct.unpack(">h", tables["head"][50:52])[0] == 1
    glyphs = struct.unpack(">H", tables["maxp"][4:6])[0]
    loca = tables["loca"]
    if long_format:
        return list(struct.unpack(">%dI" % (glyphs + 1), loca[:4 * (glyphs + 1)]))
    return [2 * v for v in struct.unpack(">%dH" % (glyphs + 1), loca[:2 * (glyphs + 1)])]


def components(glyph):
    """Answers the glyph ids referenced by a composite glyph."""
    if len(glyph) < 10 or struct.unpack(">h", glyph[:2])[0] >= 0:
        return []
    result, position = [], 10
    while True:
        flags, gid = struct.unpack(">HH", glyph[position:position + 4])
        result.append(gid)
        position += 4 + (4 if flags & 1 else 2)
        if flags & 8:
            position += 2
        elif flags & 0x40:
            position += 4
        elif flags & 0x80:
            position += 8
        if not flags & 0x20:
            return result


def small_cmap(mapping):
    """A cmap with one (3,1) format 4 subtable: one segment per kept character (idDelta), plus the final 0xFFFF segment."""
    codes = sorted(c for c in mapping if c < 0xFFFF)
    segments = [(c, c, (mapping[c] - c) & 0xFFFF) for c in codes] + [(0xFFFF, 0xFFFF, 1)]
    count = len(segments)
    entries = 1
    while entries * 2 <= count:
        entries *= 2
    table = struct.pack(">HHHHHHH", 4, 0, 0, 2 * count, 2 * entries, entries.bit_length() - 1, 2 * count - 2 * entries)
    table += struct.pack(">%dH" % count, *[end for _, end, _ in segments]) + b"\0\0"
    table += struct.pack(">%dH" % count, *[start for start, _, _ in segments])
    table += struct.pack(">%dH" % count, *[delta for _, _, delta in segments])
    table += b"\0\0" * count
    table = table[:2] + struct.pack(">H", len(table)) + table[4:]
    return struct.pack(">HHHHI", 0, 1, 3, 1, 12) + table


def checksum(data):
    padded = data + b"\0" * (-len(data) % 4)
    return sum(struct.unpack(">%dI" % (len(padded) // 4), padded)) & 0xFFFFFFFF


def subset(data, characters=None):
    characters = characters or CHARACTERS
    tables = read_tables(data)
    mapping = cmap_lookup(tables["cmap"])
    offsets = glyph_offsets(tables)
    glyf = tables["glyf"]
    keep = {0}
    pending = [mapping[ord(c)] for c in characters if ord(c) in mapping]
    while pending:
        gid = pending.pop()
        if gid in keep:
            continue
        keep.add(gid)
        pending += components(glyf[offsets[gid]:offsets[gid + 1]])
    new_glyf, new_offsets = bytearray(), []
    for gid in range(len(offsets) - 1):
        new_offsets.append(len(new_glyf))
        if gid in keep:
            new_glyf += glyf[offsets[gid]:offsets[gid + 1]]
            new_glyf += b"\0" * (-len(new_glyf) % 4)
    new_offsets.append(len(new_glyf))
    tables["glyf"] = bytes(new_glyf)
    tables["loca"] = struct.pack(">%dI" % len(new_offsets), *new_offsets)
    head = bytearray(tables["head"])
    head[8:12] = b"\0\0\0\0"
    head[50:52] = struct.pack(">h", 1)
    tables["head"] = bytes(head)
    tables["post"] = struct.pack(">I", 0x00030000) + tables["post"][4:32]
    tables["cmap"] = small_cmap({ord(c): mapping[ord(c)] for c in characters if ord(c) in mapping})
    tags = [t for t in KEPT_TABLES if t in tables]
    header_size = 12 + 16 * len(tags)
    entries = 1
    while entries * 2 <= len(tags):
        entries *= 2
    search_range = entries * 16
    selector = entries.bit_length() - 1
    out = bytearray(struct.pack(">IHHHH", 0x00010000, len(tags), search_range, selector, len(tags) * 16 - search_range))
    body, directory = bytearray(), bytearray()
    for tag in tags:
        table = tables[tag]
        directory += struct.pack(">4sIII", tag.encode("latin1"), checksum(table), header_size + len(body), len(table))
        body += table + b"\0" * (-len(table) % 4)
    out += directory + body
    head_offset = header_size + sum(len(tables[t]) + (-len(tables[t]) % 4) for t in tags[:tags.index("head")])
    adjustment = (0xB1B0AFBA - checksum(bytes(out))) & 0xFFFFFFFF
    out[head_offset + 8:head_offset + 12] = struct.pack(">I", adjustment)
    return bytes(out), len(keep)


def subset_font(name, characters=None):
    """The subset of the font file `name` in fonts/ to `characters` (default CHARACTERS)."""
    with open(os.path.join(FONTS, name), "rb") as handle:
        return subset(handle.read(), characters)[0]
