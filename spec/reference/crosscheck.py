"""Checks the operator cross-check rule: tokenized page operators, filtered as INSTRUCTIONS.md says, equal operatorNames."""
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import attribute

SCHEMA = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "gtpdfi-dump.schema.json"), encoding="utf-8"))
VOCABULARY = set(SCHEMA["$defs"]["operatorName"]["enum"])
RENAMES = {"SC": "SCN", "sc": "scn"}


def sets_dash(dump, resources, operands):
    """A gs whose ExtGState has /D as a two-item array: mutool reports a `d` for it."""
    if not operands or operands[0][0] != "name":
        return False
    dash = dump.resolve(dump.get(dump.get(dump.get(resources, "ExtGState"), operands[0][1]), "D"))
    return dash["kind"] == "array" and len(dash["items"]) == 2


def filtered(dump, ops, resources):
    names = []
    for op, operands in ops:
        op = RENAMES.get(op, op)
        if op == "gs":
            if sets_dash(dump, resources, operands):
                names.append("d")
            continue
        if op not in VOCABULARY or op == '"':
            continue
        if op == "Do":
            xobject = dump.get(dump.get(resources, "XObject"), operands[0][1])
            if dump.get(xobject, "Subtype").get("value") != "Image":
                continue
        names.append(op)
    return names


if __name__ == "__main__":
    checked = mismatched = 0
    for directory in sys.argv[1:]:
        dump = attribute.Dump(directory)
        for page in dump.manifest["pages"]:
            path = os.path.join(directory, page["file"])
            if not os.path.exists(path):
                continue
            page_json = json.load(open(path, encoding="utf-8"))
            page_value = {"kind": "ref", "num": page_json["objectNum"]}
            contents = dump.get(page_value, "Contents")
            refs = [contents] if contents["kind"] == "ref" else [r for r in contents.get("items", []) if r["kind"] == "ref"]
            ops = attribute.tokenize(b"\n".join(dump.decoded(r["num"]) for r in refs))
            ours = filtered(dump, ops, dump.inherited(page_value, "Resources"))
            theirs = page_json["sources"][0]["operatorNames"]
            checked += 1
            if ours != theirs:
                mismatched += 1
                first = next((k for k in range(min(len(ours), len(theirs))) if ours[k] != theirs[k]), min(len(ours), len(theirs)))
                print("%s p%d: ours %d vs mutool %d, first difference at %d: %s vs %s" % (
                    os.path.basename(directory), page["number"], len(ours), len(theirs), first, ours[first:first + 4], theirs[first:first + 4]))
    print("checked %d page sources, %d mismatched" % (checked, mismatched))
