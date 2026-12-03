"""Reference runner. Usage:
    run_extractor.py --mutool <mutool executable> <target root> <pdf>...
    run_extractor.py --mutool <mutool executable> --fixtures <fixture directory>...
Instead of --mutool, the environment variable GTPDFI_MUTOOL may name the executable (in a plain GT install:
<image directory>/libraries-extra/mutool-1.24.2/mutool.exe).
run.json records the executable by its file name only, and mutool runs in spec/, so that every file inside spec/ is named
relative to it (with /): the committed dumps carry no paths of the machine that made them."""
import json
import os
import shutil
import subprocess
import sys

MUTOOL = os.environ.get("GTPDFI_MUTOOL")
SPEC = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SCRIPT = os.path.join(SPEC, "reference", "dump-poc.js")


def recorded(path):
    absolute = os.path.abspath(path)
    try:
        relative = os.path.relpath(absolute, SPEC)
    except ValueError:
        return absolute
    return absolute if relative.startswith("..") else relative.replace(os.sep, "/")


def backend_version():
    completed = subprocess.run([MUTOOL], capture_output=True)
    for line in (completed.stdout + completed.stderr).decode("utf-8", "replace").splitlines():
        if line.startswith("mutool version "):
            return line[len("mutool version "):].strip()
    return "unknown"


def invoke(pdf, out_dir, scale, what, invocations):
    arguments = ["run", recorded(SCRIPT), recorded(pdf), recorded(out_dir), str(scale), what, backend_version()]
    completed = subprocess.run([MUTOOL] + arguments, capture_output=True, cwd=SPEC)
    stderr = [line for line in completed.stderr.decode("utf-8", "replace").splitlines() if line]
    exit_status = completed.returncode if completed.returncode >= 0 else 128 - completed.returncode
    invocations.append({"arguments": arguments, "exitStatus": exit_status, "stderr": stderr})
    return exit_status


def page_count(out_dir):
    with open(os.path.join(out_dir, "manifest.json"), encoding="utf-8") as handle:
        return json.load(handle)["document"]["pageCount"]


def extract(pdf, out_dir, scale=2):
    if os.path.exists(out_dir):
        shutil.rmtree(out_dir)
    os.makedirs(os.path.join(out_dir, "streams"))
    os.makedirs(os.path.join(out_dir, "pages"))
    invocations, failed = [], []
    if invoke(pdf, out_dir, scale, "all", invocations) != 0:
        if invoke(pdf, out_dir, scale, "document", invocations) == 0:
            for number in range(1, page_count(out_dir) + 1):
                if invoke(pdf, out_dir, scale, "page:%d" % number, invocations) != 0:
                    failed.append(number)
                    for leftover in (".json", ".png"):
                        path = os.path.join(out_dir, "pages", "%04d%s" % (number, leftover))
                        if os.path.exists(path):
                            os.remove(path)
    with open(os.path.join(out_dir, "run.json"), "w", encoding="utf-8") as handle:
        json.dump({"schema": "gtpdfi-run", "version": 1, "executable": os.path.basename(MUTOOL),
                   "invocations": invocations, "failedPages": failed}, handle)
    return invocations, failed


if __name__ == "__main__":
    arguments = sys.argv[1:]
    if arguments[:1] == ["--mutool"] and len(arguments) > 1:
        MUTOOL = arguments[1]
        arguments = arguments[2:]
    if not MUTOOL:
        sys.exit(__doc__)
    scale = 2
    if arguments and arguments[0] == "--fixtures":
        for fixture in arguments[1:]:
            invocations, failed = extract(os.path.join(fixture, "source.pdf"), os.path.join(fixture, "dump"), scale=0)
            print("%s: exit %s, failed pages %s" % (fixture, [i["exitStatus"] for i in invocations], failed))
        sys.exit(0)
    target_root = arguments[0]
    for pdf in arguments[1:]:
        name = os.path.splitext(os.path.basename(pdf))[0]
        invocations, failed = extract(pdf, os.path.join(target_root, name), scale=scale)
        print("%s: %d invocation(s), exit %s, failed pages %s" % (name, len(invocations), [i["exitStatus"] for i in invocations], failed))
