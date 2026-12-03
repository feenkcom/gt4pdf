"""Reference operation diff for INSTRUCTIONS.md phase 4: Myers on operation keys, then 'changed' and 'moved' classification."""
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import attribute


def operand_key(operand):
    kind, value = operand
    if kind == "number":
        text = ("%.3f" % round(value, 3)).rstrip("0").rstrip(".")
        return "0" if text in ("-0", "") else text
    if kind == "name":
        return "/" + value
    if kind == "string":
        return "<" + value.hex() + ">"
    if kind in ("array", "dict"):
        return ("[" if kind == "array" else "<<") + " ".join(operand_key(o) for o in value) + ("]" if kind == "array" else ">>")
    return str(value)


def operations(directory, page_number):
    dump = attribute.Dump(directory)
    page_json = json.load(open(os.path.join(directory, "pages/%04d.json" % page_number), encoding="utf-8"))
    contents = dump.get({"kind": "ref", "num": page_json["objectNum"]}, "Contents")
    refs = [contents] if contents["kind"] == "ref" else [r for r in contents.get("items", []) if r["kind"] == "ref"]
    ops = attribute.tokenize(b"\n".join(dump.decoded(r["num"]) for r in refs))
    return [(op, " ".join([operand_key(o) for o in operands] + [op])) for op, operands in ops]


def myers(a, b):
    n, m = len(a), len(b)
    v, trace = {1: 0}, []
    for d in range(n + m + 1):
        snapshot = {}
        for k in range(-d, d + 1, 2):
            x = v.get(k + 1, 0) if k == -d or (k != d and v.get(k - 1, -1) < v.get(k + 1, -1)) else v.get(k - 1, 0) + 1
            y = x - k
            while x < n and y < m and a[x] == b[y]:
                x, y = x + 1, y + 1
            v[k] = x
            snapshot[k] = x
            if x >= n and y >= m:
                trace.append(snapshot)
                return script(trace, n, m)
        trace.append(snapshot)


def script(trace, n, m):
    steps, x, y = [], n, m
    for d in range(len(trace) - 1, 0, -1):
        k, previous = x - y, trace[d - 1]
        prev_k = k + 1 if k == -d or (k != d and previous.get(k - 1, -1) < previous.get(k + 1, -1)) else k - 1
        prev_x = previous.get(prev_k, 0)
        prev_y = prev_x - prev_k
        while x > prev_x and y > prev_y:
            x, y = x - 1, y - 1
            steps.append(("same", x, y))
        if x == prev_x:
            y -= 1
            steps.append(("inserted", None, y))
        else:
            x -= 1
            steps.append(("deleted", x, None))
    while x > 0 and y > 0:
        x, y = x - 1, y - 1
        steps.append(("same", x, y))
    return list(reversed(steps))


def classify(a, b, steps):
    hunks, current = [], None
    for kind, i, j in steps:
        if kind == "same":
            current = None
            continue
        if current is None:
            current = {"deleted": [], "inserted": []}
            hunks.append(current)
        current[kind].append(i if kind == "deleted" else j)
    result = []
    for hunk in hunks:
        deleted, inserted = list(hunk["deleted"]), list(hunk["inserted"])
        changed = []
        for i in list(deleted):
            match = next((j for j in inserted if b[j][0] == a[i][0]), None)
            if match is not None:
                changed.append((i, match))
                deleted.remove(i)
                inserted.remove(match)
        result.append({"deleted": deleted, "inserted": inserted, "changed": changed})
    moved = []
    for hd in result:
        for hi in result:
            if hd is hi or len(hd["deleted"]) < 3:
                continue
            keys_deleted = [a[i][1] for i in hd["deleted"]]
            keys_inserted = [b[j][1] for j in hi["inserted"]]
            for start in range(0, len(keys_inserted) - len(keys_deleted) + 1):
                if keys_inserted[start:start + len(keys_deleted)] == keys_deleted:
                    moved.append((hd["deleted"], hi["inserted"][start:start + len(keys_deleted)]))
                    break
    return result, moved


OPENERS = {"q": "Q", "BT": "ET", "BMC": "EMC", "BDC": "EMC"}


def blocks(ops):
    result, i = [], 0
    while i < len(ops):
        op = ops[i][0]
        if op in OPENERS:
            depth, j = 0, i
            while j < len(ops):
                if ops[j][0] in OPENERS:
                    depth += 1
                elif ops[j][0] in ("Q", "ET", "EMC"):
                    depth -= 1
                    if depth == 0:
                        break
                j += 1
            end = min(j, len(ops) - 1)
            result.append((i, end))
            i = end + 1
        else:
            result.append((i, i))
            i += 1
    return result


def block_key(ops, block):
    return "\n".join(k for _, k in ops[block[0]:block[1] + 1])


def hierarchical(a, b):
    blocks_a, blocks_b = blocks(a), blocks(b)
    keys_a, keys_b = [block_key(a, x) for x in blocks_a], [block_key(b, x) for x in blocks_b]
    steps = myers(keys_a, keys_b)
    deleted = [i for kind, i, _ in steps if kind == "deleted"]
    inserted = [j for kind, _, j in steps if kind == "inserted"]
    moved = []
    for i in list(deleted):
        match = next((j for j in inserted if keys_b[j] == keys_a[i]), None)
        if match is not None:
            moved.append((blocks_a[i], blocks_b[match]))
            deleted.remove(i)
            inserted.remove(match)
    changed_ops, deleted_ops, inserted_ops = [], [], []
    for i in list(deleted):
        opener = a[blocks_a[i][0]][0]
        match = next((j for j in inserted if b[blocks_b[j][0]][0] == opener), None)
        if match is None:
            continue
        deleted.remove(i)
        inserted.remove(match)
        sub_a = a[blocks_a[i][0]:blocks_a[i][1] + 1]
        sub_b = b[blocks_b[match][0]:blocks_b[match][1] + 1]
        hunks, _ = classify(sub_a, sub_b, myers([k for _, k in sub_a], [k for _, k in sub_b]))
        for h in hunks:
            changed_ops += [sub_a[x][0] for x, _ in h["changed"]]
            deleted_ops += [sub_a[x][0] for x in h["deleted"]]
            inserted_ops += [sub_b[y][0] for y in h["inserted"]]
    for i in deleted:
        deleted_ops += [op for op, _ in a[blocks_a[i][0]:blocks_a[i][1] + 1]]
    for j in inserted:
        inserted_ops += [op for op, _ in b[blocks_b[j][0]:blocks_b[j][1] + 1]]
    return blocks_a, blocks_b, moved, changed_ops, deleted_ops, inserted_ops


if __name__ == "__main__":
    from collections import Counter
    a_dir, b_dir = sys.argv[1], sys.argv[2]
    a, b = operations(a_dir, 1), operations(b_dir, 1)
    blocks_a, blocks_b, moved, changed, deleted, inserted = hierarchical(a, b)
    print("A %d ops / %d top-level blocks, B %d ops / %d blocks" % (len(a), len(blocks_a), len(b), len(blocks_b)))
    for x, y in moved:
        print("  moved block: A ops #%d..#%d -> B ops #%d..#%d" % (x[0], x[1], y[0], y[1]))
    print("  changed operators:", dict(Counter(changed)))
    print("  deleted operators:", dict(Counter(deleted)))
    print("  inserted operators:", dict(Counter(inserted)))
