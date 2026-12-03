"""Reference pixel diff (INSTRUCTIONS.md 8.4 step 5) on two PNG rasters written by mutool (8-bit RGB, non-interlaced)."""
import struct
import sys
import zlib


def read_png(path):
    data = open(path, "rb").read()
    assert data[:8] == b"\x89PNG\r\n\x1a\n"
    pos, idat, width, height, channels = 8, b"", 0, 0, 3
    while pos < len(data):
        length, kind = struct.unpack(">I4s", data[pos:pos + 8])
        chunk = data[pos + 8:pos + 8 + length]
        if kind == b"IHDR":
            width, height, depth, color = struct.unpack(">IIBB", chunk[:10])
            assert depth == 8 and color in (2, 6)
            channels = 3 if color == 2 else 4
        elif kind == b"IDAT":
            idat += chunk
        pos += 12 + length
    raw, stride, rows, previous = zlib.decompress(idat), width * channels, [], bytearray(width * channels)
    for y in range(height):
        filter_type = raw[y * (stride + 1)]
        line = bytearray(raw[y * (stride + 1) + 1:(y + 1) * (stride + 1)])
        for x in range(stride):
            left = line[x - channels] if x >= channels else 0
            up = previous[x]
            upper_left = previous[x - channels] if x >= channels else 0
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
        rows.append(bytes(line))
        previous = line
    return width, height, channels, rows


def differing_cells(path_a, path_b, cell=16):
    wa, ha, ca, rows_a = read_png(path_a)
    wb, hb, cb, rows_b = read_png(path_b)
    if (wa, ha) != (wb, hb):
        return None
    cells = set()
    for y in range(ha):
        for x in range(wa):
            if rows_a[y][x * ca:x * ca + 3] != rows_b[y][x * cb:x * cb + 3]:
                cells.add((x // cell, y // cell))
    return sorted(cells)


if __name__ == "__main__":
    cells = differing_cells(sys.argv[1], sys.argv[2])
    print("differing cells:", len(cells) if cells is not None else "sizes differ", cells[:20] if cells else "")
