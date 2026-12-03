"""Runs the reference checks of the spec on the corpus dumps and prints the totals.

Usage: python check_corpus.py <dumps directory>

Per document: dump validation (spec/validate_dump.py), byte coverage of the scan segments and all scan findings
(spec/reference/anatomy.py), compressed xref entries, attribution (spec/reference/attribute.py: actual, unattributed and
unrendered units per source) and the operator cross-check (spec/reference/crosscheck.py). Documents with failed pages are
validated and scanned but have no page checks.
"""
import collections
import glob
import json
import os
import sys

sys.dont_write_bytecode = True

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, ".."))
sys.path.insert(0, os.path.join(HERE, "..", "reference"))
import anatomy
import attribute
import crosscheck
import validate_dump


def cross_check(dump, page_json):
    page_value = {"kind": "ref", "num": page_json["objectNum"]}
    contents = dump.get(page_value, "Contents")
    refs = [contents] if contents["kind"] == "ref" else [r for r in contents.get("items", []) if r["kind"] == "ref"]
    ops = attribute.tokenize(b"\n".join(dump.decoded(r["num"]) for r in refs))
    ours = crosscheck.filtered(dump, ops, dump.inherited(page_value, "Resources"))
    return ours == page_json["sources"][0]["operatorNames"]


if __name__ == "__main__":
    dumps = sys.argv[1]
    totals = collections.Counter()
    for pdf_path in sorted(glob.glob(os.path.join(HERE, "*.pdf"))):
        name = os.path.splitext(os.path.basename(pdf_path))[0]
        directory = os.path.join(dumps, name)
        data = open(pdf_path, "rb").read()
        problems = validate_dump.validate_dump(directory)
        scan = anatomy.Scan(data)
        covered = sorted((s["start"], s["stop"]) for s in scan.segments)
        contiguous = covered[0][0] == 0 and covered[-1][1] == len(data) and all(a[1] == b[0] for a, b in zip(covered, covered[1:]))
        compressed = sum(1 for section in scan.xref_sections for entry in section["entries"].values() if entry[2] == "c")
        findings = collections.Counter(n.replace("GtPdfi", "").replace("Finding", "") for n, _ in scan.findings)
        run = json.load(open(os.path.join(directory, "run.json"), encoding="utf-8"))
        dump = attribute.Dump(directory)
        actual = unattributed = unrendered = pages = mismatches = 0
        notes = []
        for page in dump.manifest["pages"]:
            path = os.path.join(directory, page["file"])
            if not os.path.exists(path):
                continue
            page_json = json.load(open(path, encoding="utf-8"))
            pages += 1
            if not cross_check(dump, page_json):
                mismatches += 1
                notes.append("cross-check p%d" % page["number"])
            for kind, num, a, matched, u, r in attribute.page_report(dump, page_json):
                actual, unattributed, unrendered = actual + a, unattributed + u, unrendered + r
                if u or r:
                    notes.append("p%d %s %d: %d unattributed, %d unrendered" % (page["number"], kind, num, u, r))
        totals.update(documents=1, pages=pages, actual=actual, unattributed=unattributed, unrendered=unrendered,
                      mismatches=mismatches, compressed=compressed, invalid=1 if problems else 0)
        print("%-24s %s, %s, %d B, pages %d%s, units %d/%d/%d, compressed %d, scan: %s%s" % (
            name, "valid" if not problems else "INVALID %s" % problems[:2], "covered" if contiguous else "NOT COVERED", len(data),
            pages, " (failed %s)" % run["failedPages"] if run["failedPages"] else "", actual, unattributed, unrendered, compressed,
            dict(sorted(findings.items())) or "-", ("; " + "; ".join(notes)) if notes else ""))
    print("TOTAL %d documents, %d pages, actual units %d, unattributed %d, unrendered %d, cross-check mismatches %d, "
          "compressed entries %d, invalid dumps %d" % (totals["documents"], totals["pages"], totals["actual"], totals["unattributed"],
                                                       totals["unrendered"], totals["mismatches"], totals["compressed"], totals["invalid"]))
