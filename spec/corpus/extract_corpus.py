"""Extracts gtpdfi dumps of the corpus PDFs with spec/reference/run_extractor.py and dump-poc.js.

Usage: python extract_corpus.py <mutool executable> <dumps directory> [name ...]
       (no names: every *.pdf in spec/corpus; each dump goes to <dumps directory>/<name>)
The dumps are written at raster scale 2.
"""
import glob
import os
import sys

sys.dont_write_bytecode = True

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "reference"))
import run_extractor

if __name__ == "__main__":
    run_extractor.MUTOOL = sys.argv[1]
    target = sys.argv[2]
    names = sys.argv[3:] or sorted(os.path.splitext(os.path.basename(p))[0] for p in glob.glob(os.path.join(HERE, "*.pdf")))
    os.makedirs(target, exist_ok=True)
    for name in names:
        invocations, failed = run_extractor.extract(os.path.join(HERE, name + ".pdf"), os.path.join(target, name), scale=2)
        stderr = [line for invocation in invocations for line in invocation["stderr"]]
        print("%-26s exit %s, failed pages %s, %d stderr lines%s" % (
            name, [i["exitStatus"] for i in invocations], failed, len(stderr), (": " + " | ".join(stderr[:4])) if stderr else ""))
