"""Rejection cases the GtPdfi dump reader must reject, each with the exact path of the first error.

Usage: python check_validator_rejects.py fixtures/f2-shapes-and-text/dump
Path rule (INSTRUCTIONS.md 4.2): file name, then .key for object members and [i] for array items; a missing or unexpected key is
reported at <container>.<key>; a tagged union (value, object entry, event) is dispatched on its kind, a missing or unknown kind is
reported at <union>.kind.
"""
import json
import os
import shutil
import sys
import tempfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import validate_dump


def copy_with(source_dir, file_name, mutate):
    target = tempfile.mkdtemp(prefix="gtpdfi-neg-")
    shutil.rmtree(target)
    shutil.copytree(source_dir, target)
    path = os.path.join(target, file_name)
    if file_name.endswith(".json"):
        data = json.load(open(path, encoding="utf-8"))
        mutate(data)
        json.dump(data, open(path, "w", encoding="utf-8"))
    else:
        mutate(path)
    return target


def text_event(page):
    return next(e for e in page["sources"][0]["events"] if e["kind"] == "text")


def add_page(manifest):
    manifest["pages"].append({"number": 2, "file": "pages/0002.json"})
    manifest["document"]["pageCount"] = 2


def truncate_raw_file(path):
    with open(path, "ab") as handle:
        handle.write(b" ")


CASES = [
    ("unexpected manifest key", "manifest.json", lambda m: m.update({"extra": 1}), "manifest.json.extra"),
    ("wrong version", "manifest.json", lambda m: m.update({"version": 2}), "manifest.json.version"),
    ("missing trailer", "manifest.json", lambda m: m.pop("trailer"), "manifest.json.trailer"),
    ("page numbers not 1..pageCount", "manifest.json", lambda m: m["pages"][0].update({"number": 2}), "manifest.json.pages[0].number"),
    ("page file missing, not a failed page", "manifest.json", add_page, "manifest.json.pages[1].file"),
    ("value without kind", "objects.json", lambda o: o["objects"][0]["value"].pop("kind"), "objects.json.objects[0].value.kind"),
    ("uppercase hex string", "objects.json",
     lambda o: o["objects"].__setitem__(0, {"kind": "object", "num": o["objects"][0]["num"], "value": {"kind": "string", "hex": "AB"}}),
     "objects.json.objects[0].value.hex"),
    ("raw stream file longer than rawLength", "streams/4.raw", truncate_raw_file, "objects.json.objects[3].stream.rawLength"),
    ("event with unknown kind", "pages/0001.json", lambda p: p["sources"][0]["events"][0].update({"kind": "paint"}), "pages/0001.json.sources[0].events[0].kind"),
    ("bbox with 3 numbers", "pages/0001.json", lambda p: p["sources"][0]["events"][0].update({"bbox": [1, 2, 3]}), "pages/0001.json.sources[0].events[0].bbox"),
    ("glyph without advance", "pages/0001.json", lambda p: text_event(p)["glyphs"][0].pop("advance"), "pages/0001.json.sources[0].events[2].glyphs[0].advance"),
    ("unknown operator name", "pages/0001.json", lambda p: p["sources"][0]["operatorNames"].append("gs"), "pages/0001.json.sources[0].operatorNames[12]"),
    ("source without appearanceObjectNum", "pages/0001.json", lambda p: p["sources"][0].pop("appearanceObjectNum"), "pages/0001.json.sources[0].appearanceObjectNum"),
]


def first_path(problem):
    return problem.split(":", 1)[0]


if __name__ == "__main__":
    source_dir = sys.argv[1]
    assert not validate_dump.validate_dump(source_dir), "baseline dump must be valid"
    failures = 0
    for label, file_name, mutate, expected_path in CASES:
        target = copy_with(source_dir, file_name, mutate)
        problems = validate_dump.validate_dump(target)
        shutil.rmtree(target)
        actual = first_path(problems[0]) if problems else None
        ok = actual == expected_path
        failures += 0 if ok else 1
        print("%-40s %-60s %s" % (label, expected_path, "ok" if ok else "GOT %r" % actual))
    sys.exit(1 if failures else 0)
