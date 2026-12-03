"""Reference for INSTRUCTIONS.md §14 (phase 5): operation types, effect operations and change categories.

Usage: optypes.py <dump dir>                 classes and effect operations of the page-1 contents
       optypes.py <dump dir A> <dump dir B>  change categories of the page-1 content diff (uses diffcheck.py)
"""
import collections
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import attribute
import diffcheck

# §14.2: operator -> (operation class, category noun)
TYPES = {}
for names, cls, noun in [
    ("Tj TJ ' \"", "GtPdfiTextShowingOperation", "text"),
    ("Td TD Tm T*", "GtPdfiTextPositioningOperation", "text position"),
    ("Tc Tw Tz TL Tr Ts", "GtPdfiTextStateOperation", "text style"),
    ("Tf", "GtPdfiFontOperation", "text style"),
    ("w J j M d ri i", "GtPdfiGraphicsStateOperation", "graphics state"),
    ("gs", "GtPdfiExtGStateOperation", "graphics state"),
    ("CS cs SC SCN sc scn G g RG rg K k", "GtPdfiColorOperation", "colour"),
    ("cm", "GtPdfiTransformOperation", "transform"),
    ("m l c v y h re", "GtPdfiPathConstructionOperation", "geometry"),
    ("W W*", "GtPdfiClippingOperation", "clip"),
    ("S s f F f* B B* b b* n", "GtPdfiPathPaintingOperation", "painting"),
    ("Do", "GtPdfiXObjectOperation", "placed object"),
    ("BI", "GtPdfiInlineImageOperation", "inline image"),
    ("sh", "GtPdfiShadingOperation", "shading"),
    ("q Q BT ET BX EX", "GtPdfiBlockDelimiterOperation", "structure"),
    ("MP DP BMC BDC EMC", "GtPdfiMarkedContentOperation", "marked content"),
    ("d0 d1", "GtPdfiOperation", "other"),
]:
    for name in names.split():
        TYPES[name] = (cls, noun)


def type_of(name):
    return TYPES.get(name, ("GtPdfiOperation", "other"))


def category(kind, name):
    noun = type_of(name)[1]
    if kind == "changed":
        return "text moved" if noun == "text position" else noun + " changed"
    return noun + " " + kind


# §14.3: the fields each state operation sets
TEXT_FIELDS = {"Tc": ["charSpacing"], "Tw": ["wordSpacing"], "Tz": ["horizontalScaling"], "TL": ["leading"],
               "Tf": ["font", "fontSize"], "Tr": ["renderMode"], "Ts": ["rise"]}
GRAPHICS_FIELDS = {"w": ["lineWidth"], "J": ["lineCap"], "j": ["lineJoin"], "M": ["miterLimit"], "d": ["dash"],
                   "ri": ["renderingIntent"], "i": ["flatness"], "cm": ["ctm"]}
EXTGSTATE_KEYS = {"LW": ["lineWidth"], "LC": ["lineCap"], "LJ": ["lineJoin"], "ML": ["miterLimit"], "D": ["dash"],
                  "Font": ["font", "fontSize"]}
STROKE_COLOUR = ["strokeColorSpace", "strokeColor"]
FILL_COLOUR = ["fillColorSpace", "fillColor"]


def set_fields(name, operands, extgstates):
    if name in TEXT_FIELDS:
        return TEXT_FIELDS[name]
    if name in GRAPHICS_FIELDS:
        return GRAPHICS_FIELDS[name]
    if name in ("Td", "TD", "Tm", "T*"):
        return ["lineMatrix"]
    if name in ("CS", "SC", "SCN", "G", "RG", "K"):
        return STROKE_COLOUR
    if name in ("cs", "sc", "scn", "g", "rg", "k"):
        return FILL_COLOUR
    if name == "gs" and operands:
        return [f for key in extgstates.get(operands[0][1], []) for f in EXTGSTATE_KEYS.get(key, [])]
    return None


# §14.3: the fields each drawing operation uses
LINE = ["lineWidth", "lineCap", "lineJoin", "miterLimit", "dash"]
PAINT = {"S": (False, True), "s": (False, True), "f": (True, False), "F": (True, False), "f*": (True, False),
         "B": (True, True), "B*": (True, True), "b": (True, True), "b*": (True, True), "n": (False, False)}


def used_fields(name):
    if name in ("Tj", "TJ", "'", '"'):
        return (["ctm", "lineMatrix", "font", "fontSize", "charSpacing", "wordSpacing", "horizontalScaling", "leading",
                 "rise", "renderMode", "renderingIntent"] + FILL_COLOUR + STROKE_COLOUR)
    if name in PAINT:
        fills, strokes = PAINT[name]
        return (["ctm", "renderingIntent", "flatness"] + (FILL_COLOUR if fills else [])
                + (STROKE_COLOUR + LINE if strokes else []))
    if name in ("Do", "BI", "sh"):
        return ["ctm", "renderingIntent"]
    return None


def multiply(m, n):
    a, b, c, d, e, f = m
    p, q, r, s, t, u = n
    return (a * p + b * r, a * q + b * s, c * p + d * r, c * q + d * s, e * p + f * r + t, e * q + f * s + u)


INITIAL = {"ctm": (1, 0, 0, 1, 0, 0), "lineWidth": 1, "lineCap": 0, "lineJoin": 0, "miterLimit": 10, "dash": ((), 0),
           "renderingIntent": "RelativeColorimetric", "flatness": 1, "strokeColorSpace": "DeviceGray", "strokeColor": (0,),
           "fillColorSpace": "DeviceGray", "fillColor": (0,), "font": None, "fontSize": None, "charSpacing": 0,
           "wordSpacing": 0, "horizontalScaling": 100, "leading": 0, "rise": 0, "renderMode": 0,
           "textMatrix": (1, 0, 0, 1, 0, 0), "lineMatrix": (1, 0, 0, 1, 0, 0)}
DEVICE = {"G": "DeviceGray", "g": "DeviceGray", "RG": "DeviceRGB", "rg": "DeviceRGB", "K": "DeviceCMYK", "k": "DeviceCMYK"}


def numbers(operands):
    return tuple(v for kind, v in operands if kind == "number")


def states_after(ops, extgstate_values):
    state, stack, result = dict(INITIAL), [], []
    for name, operands in ops:
        state = dict(state)
        nums = numbers(operands)
        if name == "q":
            stack.append(dict(state))
        elif name == "Q" and stack:
            state = stack.pop()
        elif name == "cm" and len(nums) == 6:
            state["ctm"] = multiply(nums, state["ctm"])
        elif name in GRAPHICS_FIELDS and name != "cm":
            field = GRAPHICS_FIELDS[name][0]
            state[field] = (tuple(numbers(operands[0][1])), nums[-1]) if name == "d" else (operands[0][1] if operands else None)
        elif name == "gs" and operands:
            for key, value in extgstate_values.get(operands[0][1], {}).items():
                for field in EXTGSTATE_KEYS.get(key, []):
                    state[field] = value
        elif name in DEVICE:
            space = "strokeColorSpace" if name.isupper() else "fillColorSpace"
            state[space] = DEVICE[name]
            state["strokeColor" if name.isupper() else "fillColor"] = nums
        elif name in ("SC", "SCN", "sc", "scn"):
            state["strokeColor" if name.isupper() else "fillColor"] = nums
        elif name in ("CS", "cs") and operands:
            state["strokeColorSpace" if name == "CS" else "fillColorSpace"] = operands[0][1]
        elif name == "Tf" and len(operands) == 2:
            state["font"], state["fontSize"] = operands[0][1], operands[1][1]
        elif name in TEXT_FIELDS and name != "Tf" and nums:
            state[TEXT_FIELDS[name][0]] = nums[0]
        elif name == "BT":
            state["textMatrix"] = state["lineMatrix"] = (1, 0, 0, 1, 0, 0)
        elif name in ("Td", "TD") and len(nums) == 2:
            if name == "TD":
                state["leading"] = -nums[1]
            state["textMatrix"] = state["lineMatrix"] = multiply((1, 0, 0, 1) + nums, state["lineMatrix"])
        elif name == "Tm" and len(nums) == 6:
            state["textMatrix"] = state["lineMatrix"] = nums
        elif name in ("T*", "'", '"'):
            if name == '"' and len(nums) >= 2:
                state["wordSpacing"], state["charSpacing"] = nums[0], nums[1]
            state["textMatrix"] = state["lineMatrix"] = multiply((1, 0, 0, 1, 0, -state["leading"]), state["lineMatrix"])
        result.append(state)
    return result


def effect_operations(ops, extgstates, extgstate_values):
    after = states_after(ops, extgstate_values)
    effects = []
    for i, (name, operands) in enumerate(ops):
        if used_fields(name) is not None:
            effects.append([i])
            continue
        if name in ("m", "l", "c", "v", "y", "h", "re", "W", "W*"):
            effects.append([next((j for j in range(i + 1, len(ops)) if ops[j][0] in PAINT), None)])
            effects[-1] = [j for j in effects[-1] if j is not None]
            continue
        fields = set_fields(name, operands, extgstates)
        if fields is None:
            effects.append([])
            continue
        found = []
        for j in range(i + 1, len(ops)):
            if any(after[j][f] != after[i][f] for f in fields):
                break
            uses = used_fields(ops[j][0])
            if uses is not None and any(f in uses for f in fields):
                found.append(j)
        effects.append(found)
    return effects


def page_operations(directory):
    dump = attribute.Dump(directory)
    page_json = json.load(open(os.path.join(directory, "pages/0001.json"), encoding="utf-8"))
    page = {"kind": "ref", "num": page_json["objectNum"]}
    contents = dump.get(page, "Contents")
    refs = [contents] if contents["kind"] == "ref" else [r for r in contents.get("items", []) if r["kind"] == "ref"]
    ops = attribute.tokenize(b"\n".join(dump.decoded(r["num"]) for r in refs))
    extgstates, values = {}, {}
    gs_dict = dump.resolve(dump.get(dump.inherited(page, "Resources"), "ExtGState"))
    for entry in gs_dict.get("entries", []):
        value = dump.resolve(entry["value"])
        extgstates[entry["key"]] = [e["key"] for e in value.get("entries", [])]
        values[entry["key"]] = {e["key"]: e["value"].get("value") for e in value.get("entries", [])}
    return ops, extgstates, values


if __name__ == "__main__":
    if len(sys.argv) == 2:
        ops, extgstates, values = page_operations(sys.argv[1])
        for i, ((name, _), effect) in enumerate(zip(ops, effect_operations(ops, extgstates, values))):
            print("%3d %-4s %-34s effect %s" % (i, name, type_of(name)[0], effect))
    else:
        a, b = diffcheck.operations(sys.argv[1], 1), diffcheck.operations(sys.argv[2], 1)
        _, _, _, changed, deleted, inserted = diffcheck.hierarchical(a, b)
        counts = collections.Counter([category("changed", n) for n in changed] + [category("deleted", n) for n in deleted]
                                     + [category("inserted", n) for n in inserted])
        for label, count in sorted(counts.items(), key=lambda item: (-item[1], item[0])):
            print("%-26s %d" % (label, count))
