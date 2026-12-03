"""Extracts dumps of the showcase pairs and computes what GtPdfi shows for each, with the spec's reference scripts.

Usage: python analyse_showcases.py <mutool.exe> <dumps directory> [pair ...]

Per pair: page counts, object differences (spec/reference/objectdiff.py, with the default noise rules and without them),
and per page index: operations and top-level blocks, moved blocks, changed/deleted/inserted operators and change categories
(diffcheck.py, optypes.py), and the differing 16x16 pixel cells at raster scale 1 (pixeldiff.py). A page that exists on one
side only is reported as such (GtPdfiMissingPageDiff). Writes analysis.json next to this script.
"""
import collections
import json
import os
import sys

sys.dont_write_bytecode = True
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "spec", "reference"))
import diffcheck
import objectdiff
import optypes
import pixeldiff
import run_extractor


def page_count(directory):
    return json.load(open(os.path.join(directory, "manifest.json"), encoding="utf-8"))["document"]["pageCount"]


def analyse(dir_a, dir_b):
    result = collections.OrderedDict()
    pages_a, pages_b = page_count(dir_a), page_count(dir_b)
    result["pages"] = "%d -> %d" % (pages_a, pages_b)
    differences = objectdiff.object_diff(dir_a, dir_b)
    result["objectDifferences"] = len(differences)
    result["objectPaths"] = ["%s %s" % (kind, path) for kind, path, _, _ in differences]
    noise = objectdiff.noise
    objectdiff.noise = lambda *arguments: False
    result["objectDifferencesWithoutNoiseRules"] = len(objectdiff.object_diff(dir_a, dir_b))
    objectdiff.noise = noise
    result["pageDiffs"] = []
    for number in range(1, max(pages_a, pages_b) + 1):
        if number > pages_a or number > pages_b:
            result["pageDiffs"].append({"page": number, "missing": "only in " + ("B" if number > pages_a else "A")})
            continue
        ops_a, ops_b = diffcheck.operations(dir_a, number), diffcheck.operations(dir_b, number)
        blocks_a, blocks_b, moved, changed, deleted, inserted = diffcheck.hierarchical(ops_a, ops_b)
        categories = collections.Counter([optypes.category("changed", n) for n in changed] +
                                         [optypes.category("deleted", n) for n in deleted] +
                                         [optypes.category("inserted", n) for n in inserted])
        cells = pixeldiff.differing_cells(os.path.join(dir_a, "pages", "%04d.png" % number),
                                          os.path.join(dir_b, "pages", "%04d.png" % number))
        result["pageDiffs"].append({
            "page": number, "operations": "%d -> %d" % (len(ops_a), len(ops_b)),
            "blocks": "%d -> %d" % (len(blocks_a), len(blocks_b)),
            "movedBlocks": ["%d-%d -> %d-%d" % (x[0], x[1], y[0], y[1]) for x, y in moved],
            "changed": dict(sorted(collections.Counter(changed).items())),
            "deleted": dict(sorted(collections.Counter(deleted).items())),
            "inserted": dict(sorted(collections.Counter(inserted).items())),
            "categories": dict(sorted(categories.items(), key=lambda item: (-item[1], item[0]))),
            "pixelCells": "sizes differ" if cells is None else len(cells),
            "pixelCellBounds": None if not cells else [min(c[0] for c in cells), min(c[1] for c in cells),
                                                       max(c[0] for c in cells), max(c[1] for c in cells)]})
    return result


if __name__ == "__main__":
    run_extractor.MUTOOL = sys.argv[1]
    dumps = sys.argv[2]
    names = sys.argv[3:] or sorted({f.rsplit("-", 1)[0] for f in os.listdir(HERE) if f.endswith(".pdf")})
    results = {}
    for name in names:
        for variant in "ab":
            invocations, failed = run_extractor.extract(os.path.join(HERE, "%s-%s.pdf" % (name, variant)),
                                                        os.path.join(dumps, "%s-%s" % (name, variant)), scale=1)
            stderr = [line for invocation in invocations for line in invocation["stderr"]]
            if failed or stderr:
                print("%s-%s: failed pages %s, stderr %s" % (name, variant, failed, stderr[:3]))
        results[name] = analyse(os.path.join(dumps, name + "-a"), os.path.join(dumps, name + "-b"))
        r = results[name]
        print("== %s: pages %s, object differences %d (%d without noise rules)" % (
            name, r["pages"], r["objectDifferences"], r["objectDifferencesWithoutNoiseRules"]))
        for page in r["pageDiffs"]:
            if "missing" in page:
                print("   page %d: %s" % (page["page"], page["missing"]))
                continue
            print("   page %d: ops %s, blocks %s, moved %s, cells %s %s" % (page["page"], page["operations"], page["blocks"],
                                                                         page["movedBlocks"], page["pixelCells"], page["pixelCellBounds"] or ""))
            print("      categories %s" % page["categories"])
    if not sys.argv[3:]:
        with open(os.path.join(HERE, "analysis.json"), "w", encoding="utf-8") as handle:
            json.dump(results, handle, indent=1)
