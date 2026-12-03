import collections
import json
import os
import sys


def summarize(directory):
    manifest = json.load(open(os.path.join(directory, "manifest.json"), encoding="utf-8"))
    objects = json.load(open(os.path.join(directory, "objects.json"), encoding="utf-8"))["objects"]
    run = json.load(open(os.path.join(directory, "run.json"), encoding="utf-8"))
    print("==", directory)
    print("  document", manifest["document"], "objects.count", manifest["objects"]["count"],
          "trailer keys", [e["key"] for e in manifest["trailer"]["entries"]])
    print("  object kinds", dict(collections.Counter(e["kind"] for e in objects)),
          "streams", [(e["num"], e["stream"]["rawLength"], e["stream"]["decodedLength"]) for e in objects if e["kind"] == "stream"])
    warnings = sorted(set(line for i in run["invocations"] for line in i["stderr"]))
    print("  stderr", warnings[:6], "failedPages", run["failedPages"])
    for page in manifest["pages"]:
        path = os.path.join(directory, page["file"])
        if not os.path.exists(path):
            print("  page", page["number"], "MISSING")
            continue
        data = json.load(open(path, encoding="utf-8"))
        print("  page", data["number"], "obj", data["objectNum"], "bounds", data["bounds"], "userToDevice", data["userToDevice"])
        for source in data["sources"]:
            sequence = []
            for e in source["events"]:
                label = e["kind"]
                if e["kind"] == "text":
                    label = "text:%s(%d glyphs '%s')" % (e["mode"], len(e["glyphs"]), "".join(chr(g["unicode"]) if g["unicode"] > 0 else "?" for g in e["glyphs"]))
                elif e["kind"] == "marker":
                    label = e["marker"]
                elif e.get("bbox"):
                    label += str([round(v, 1) for v in e["bbox"]])
                sequence.append(label)
            print("    source", source["kind"], "obj", source["objectNum"], "type", source["annotationType"],
                  "appearance", source["appearanceObjectNum"])
            print("      operators", " ".join(source["operatorNames"]))
            print("      events", " | ".join(sequence))


for d in sys.argv[1:]:
    summarize(d)
