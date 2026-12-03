"""Reference object diff (INSTRUCTIONS.md 8.1 and 8.2) on two dumps (backend values = effective table with a backend)."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import attribute

SKIPPED_KEYS = ("Parent", "P")


class Side:
    def __init__(self, directory):
        self.dump = attribute.Dump(directory)
        self.first_paths = {}

    def object(self, num):
        entry = self.dump.objects.get(num)
        return entry if entry and entry["kind"] != "missing" else None

    def info_num(self):
        for entry in self.dump.manifest["trailer"]["entries"]:
            if entry["key"] == "Info" and entry["value"]["kind"] == "ref":
                return entry["value"]["num"]
        return None


def noise(path, side_a, side_b):
    if path.startswith("trailer/ID"):
        return True
    for side in (side_a, side_b):
        info = side.info_num()
        if info is not None and side.first_paths.get(info) is not None:
            for key in ("CreationDate", "ModDate", "Producer", "Creator"):
                if path == side.first_paths[info] + "/" + key:
                    return True
    return False


def numbers_equal(a, b):
    return abs(a - b) <= 0.001


def describe(value):
    if value is None:
        return "absent"
    kind = value["kind"]
    if kind in ("int", "real", "bool", "name"):
        return "%s %s" % (kind, value["value"])
    if kind == "string":
        return "string <%s>" % value["hex"]
    if kind == "ref":
        return "ref %d" % value["num"]
    return kind


def compare(a, b, path, side_a, side_b, differences):
    if noise(path, side_a, side_b):
        return
    if a is None or b is None:
        if a is not b:
            differences.append(("added" if a is None else "removed", path, describe(a), describe(b)))
        return
    if a["kind"] == "ref" or b["kind"] == "ref":
        shared_a = side_a.first_paths.get(a["num"]) if a["kind"] == "ref" else None
        shared_b = side_b.first_paths.get(b["num"]) if b["kind"] == "ref" else None
        if shared_a is not None or shared_b is not None:
            if shared_a != shared_b:
                differences.append(("changed", path, "same object as %s" % shared_a, "same object as %s" % shared_b))
            return
        stream_a, stream_b = None, None
        if a["kind"] == "ref":
            side_a.first_paths[a["num"]] = path
            entry = side_a.object(a["num"])
            stream_a = entry if entry and entry["kind"] == "stream" else None
            a = entry["value"] if entry else {"kind": "null"}
        if b["kind"] == "ref":
            side_b.first_paths[b["num"]] = path
            entry = side_b.object(b["num"])
            stream_b = entry if entry and entry["kind"] == "stream" else None
            b = entry["value"] if entry else {"kind": "null"}
        if stream_a or stream_b:
            if not (stream_a and stream_b):
                differences.append(("changed", path + "#stream", "stream" if stream_a else "no stream", "stream" if stream_b else "no stream"))
            elif not is_metadata(a) and decoded(side_a, stream_a) != decoded(side_b, stream_b):
                differences.append(("changed", path + "#stream", "%d bytes" % len(decoded(side_a, stream_a)), "%d bytes" % len(decoded(side_b, stream_b))))
    if a["kind"] != b["kind"]:
        differences.append(("changed", path, describe(a), describe(b)))
        return
    kind = a["kind"]
    if kind in ("int", "real"):
        if not numbers_equal(a["value"], b["value"]):
            differences.append(("changed", path, describe(a), describe(b)))
    elif kind in ("bool", "name"):
        if a["value"] != b["value"]:
            differences.append(("changed", path, describe(a), describe(b)))
    elif kind == "string":
        if a["hex"] != b["hex"]:
            differences.append(("changed", path, describe(a), describe(b)))
    elif kind == "array":
        for index in range(max(len(a["items"]), len(b["items"]))):
            item_a = a["items"][index] if index < len(a["items"]) else None
            item_b = b["items"][index] if index < len(b["items"]) else None
            compare(item_a, item_b, "%s[%d]" % (path, index), side_a, side_b, differences)
    elif kind == "dict":
        entries_a = {e["key"]: e["value"] for e in a["entries"]}
        entries_b = {e["key"]: e["value"] for e in b["entries"]}
        is_page = entries_a.get("Type", {}).get("value") == "Page" or entries_b.get("Type", {}).get("value") == "Page"
        for key in sorted(set(entries_a) | set(entries_b)):
            if key in SKIPPED_KEYS or (is_page and key == "Contents"):
                continue
            compare(entries_a.get(key), entries_b.get(key), path + "/" + key, side_a, side_b, differences)


def is_metadata(dictionary):
    return any(e["key"] == "Type" and e["value"].get("value") == "Metadata" for e in dictionary.get("entries", []))


def decoded(side, entry):
    stream = entry["stream"]
    name = stream["decodedFile"] or stream["rawFile"]
    return open(os.path.join(side.dump.directory, name), "rb").read()


def object_diff(directory_a, directory_b):
    side_a, side_b = Side(directory_a), Side(directory_b)
    differences = []
    compare(side_a.dump.manifest["trailer"], side_b.dump.manifest["trailer"], "trailer", side_a, side_b, differences)
    return differences


if __name__ == "__main__":
    differences = object_diff(sys.argv[1], sys.argv[2])
    print("%d object differences" % len(differences))
    for kind, path, a, b in differences[:15]:
        print("  %-8s %s: %s -> %s" % (kind, path, a, b))
