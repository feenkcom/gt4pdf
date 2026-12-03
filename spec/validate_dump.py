import json
import os
import re
import sys

SCHEMA_PATH = os.path.join(os.path.dirname(os.path.abspath(__file__)), "gtpdfi-dump.schema.json")


class SchemaError(Exception):
    pass


def resolve(schema_root, ref):
    if not ref.startswith("#/"):
        raise SchemaError("unsupported $ref " + ref)
    node = schema_root
    for part in ref[2:].split("/"):
        node = node[part]
    return node


def type_matches(instance, name):
    if name == "object":
        return isinstance(instance, dict)
    if name == "array":
        return isinstance(instance, list)
    if name == "string":
        return isinstance(instance, str)
    if name == "boolean":
        return isinstance(instance, bool)
    if name == "integer":
        return isinstance(instance, int) and not isinstance(instance, bool)
    if name == "number":
        return isinstance(instance, (int, float)) and not isinstance(instance, bool)
    if name == "null":
        return instance is None
    raise SchemaError("unsupported type " + name)


SUPPORTED = {"$schema", "$id", "title", "description", "$ref", "$defs", "type", "properties", "required",
             "additionalProperties", "items", "enum", "const", "oneOf", "minimum", "maximum", "exclusiveMinimum",
             "minLength", "pattern", "minItems", "maxItems"}


def kind_alternatives(schema, root):
    """A oneOf whose alternatives are all objects with a constant 'kind' is a tagged union: answer kind -> alternative."""
    alternatives = {}
    for option in schema["oneOf"]:
        resolved = resolve(root, option["$ref"]) if "$ref" in option else option
        kind = resolved.get("properties", {}).get("kind", {})
        if resolved.get("type") != "object" or "const" not in kind:
            return None
        alternatives[kind["const"]] = resolved
    return alternatives


def validate(instance, schema, root, path, errors):
    unknown = set(schema) - SUPPORTED
    if unknown:
        raise SchemaError("schema uses unsupported keywords %s at %s" % (sorted(unknown), path))
    if "$ref" in schema:
        validate(instance, resolve(root, schema["$ref"]), root, path, errors)
    if "oneOf" in schema and kind_alternatives(schema, root) is not None:
        alternatives = kind_alternatives(schema, root)
        if not isinstance(instance, dict):
            errors.append("%s: expected an object with a kind" % path)
        elif "kind" not in instance:
            errors.append("%s.kind: missing required key" % path)
        elif instance["kind"] not in alternatives:
            errors.append("%s.kind: unknown kind %r" % (path, instance["kind"]))
        else:
            validate(instance, alternatives[instance["kind"]], root, path, errors)
        return
    if "oneOf" in schema:
        matching = []
        for index, option in enumerate(schema["oneOf"]):
            option_errors = []
            validate(instance, option, root, path, option_errors)
            if not option_errors:
                matching.append(index)
        if len(matching) != 1:
            errors.append("%s: expected exactly one oneOf match, got %d" % (path, len(matching)))
        return
    if "type" in schema:
        names = schema["type"] if isinstance(schema["type"], list) else [schema["type"]]
        if not any(type_matches(instance, n) for n in names):
            errors.append("%s: expected type %s, got %r" % (path, names, type(instance).__name__))
            return
    if "const" in schema and instance != schema["const"]:
        errors.append("%s: expected const %r, got %r" % (path, schema["const"], instance))
    if "enum" in schema and instance not in schema["enum"]:
        errors.append("%s: %r not in enum" % (path, instance))
    if isinstance(instance, (int, float)) and not isinstance(instance, bool):
        if "minimum" in schema and instance < schema["minimum"]:
            errors.append("%s: %r < minimum %r" % (path, instance, schema["minimum"]))
        if "maximum" in schema and instance > schema["maximum"]:
            errors.append("%s: %r > maximum %r" % (path, instance, schema["maximum"]))
        if "exclusiveMinimum" in schema and instance <= schema["exclusiveMinimum"]:
            errors.append("%s: %r <= exclusiveMinimum %r" % (path, instance, schema["exclusiveMinimum"]))
    if isinstance(instance, str):
        if "minLength" in schema and len(instance) < schema["minLength"]:
            errors.append("%s: string shorter than %d" % (path, schema["minLength"]))
        if "pattern" in schema and not re.search(schema["pattern"], instance):
            errors.append("%s: %r does not match %s" % (path, instance, schema["pattern"]))
    if isinstance(instance, list):
        if "minItems" in schema and len(instance) < schema["minItems"]:
            errors.append("%s: fewer than %d items" % (path, schema["minItems"]))
        if "maxItems" in schema and len(instance) > schema["maxItems"]:
            errors.append("%s: more than %d items" % (path, schema["maxItems"]))
        if "items" in schema:
            for index, item in enumerate(instance):
                validate(item, schema["items"], root, "%s[%d]" % (path, index), errors)
    if isinstance(instance, dict):
        properties = schema.get("properties", {})
        for key in schema.get("required", []):
            if key not in instance:
                errors.append("%s.%s: missing required key" % (path, key))
        if schema.get("additionalProperties") is False:
            for key in sorted(instance):
                if key not in properties:
                    errors.append("%s.%s: unexpected key" % (path, key))
        for key, sub in properties.items():
            if key in instance:
                validate(instance[key], sub, root, "%s.%s" % (path, key), errors)


def check(instance, definition, root, label):
    errors = []
    validate(instance, root["$defs"][definition], root, label, errors)
    return errors


def validate_dump(directory):
    root = json.load(open(SCHEMA_PATH, encoding="utf-8"))
    errors = []

    def load(name):
        with open(os.path.join(directory, name), encoding="utf-8") as handle:
            return json.load(handle)

    if not os.path.exists(os.path.join(directory, "manifest.json")):
        return ["manifest.json: file missing"]
    manifest = load("manifest.json")
    errors += check(manifest, "manifest", root, "manifest.json")
    failed_pages = []
    if os.path.exists(os.path.join(directory, "run.json")):
        run = load("run.json")
        errors += check(run, "runFile", root, "run.json")
        failed_pages = run.get("failedPages", [])
    if not os.path.exists(os.path.join(directory, "objects.json")):
        return errors + ["objects.json: file missing"]
    objects = load("objects.json")
    errors += check(objects, "objectsFile", root, "objects.json")
    for index, entry in enumerate(objects.get("objects", [])):
        stream = entry.get("stream")
        if stream:
            for key in ("rawFile", "decodedFile"):
                if stream.get(key) and not os.path.exists(os.path.join(directory, stream[key])):
                    errors.append("objects.json.objects[%d].stream.%s: file %s does not exist" % (index, key, stream[key]))
            if os.path.exists(os.path.join(directory, stream["rawFile"])) and \
                    os.path.getsize(os.path.join(directory, stream["rawFile"])) != stream["rawLength"]:
                errors.append("objects.json.objects[%d].stream.rawLength: differs from the file size" % index)
    nums = [entry["num"] for entry in objects.get("objects", [])]
    for index, num in enumerate(nums):
        if num != index + 1:
            errors.append("objects.json.objects[%d].num: object numbers must be 1, 2, 3, ... without gaps" % index)
            break
    if manifest.get("objects", {}).get("count") is not None and manifest["objects"]["count"] != len(nums) + 1:
        errors.append("manifest.json.objects.count: must equal the number of object entries + 1 (object 0)")
    for index, page in enumerate(manifest.get("pages", [])):
        if page["number"] != index + 1:
            errors.append("manifest.json.pages[%d].number: pages must list numbers 1..pageCount in order" % index)
            break
    if len(manifest.get("pages", [])) != manifest.get("document", {}).get("pageCount", 0):
        errors.append("manifest.json.pages: must have pageCount entries")
    for index, page in enumerate(manifest.get("pages", [])):
        page_path = os.path.join(directory, page["file"])
        if not os.path.exists(page_path):
            if page["number"] not in failed_pages:
                errors.append("manifest.json.pages[%d].file: %s missing and page %d is not in run.json failedPages" % (index, page["file"], page["number"]))
            continue
        page_json = load(page["file"])
        errors += check(page_json, "pageFile", root, page["file"])
        if page_json.get("number") != page["number"]:
            errors.append("%s.number: differs from the manifest" % page["file"])
        raster = page_json.get("raster")
        if raster and not os.path.exists(os.path.join(directory, raster["file"])):
            errors.append("%s.raster.file: %s missing" % (page["file"], raster["file"]))
    return errors


if __name__ == "__main__":
    failures = 0
    for directory in sys.argv[1:]:
        problems = validate_dump(directory)
        print("%s: %s" % (directory, "valid" if not problems else "%d problems" % len(problems)))
        for problem in problems[:20]:
            print("   " + problem)
        failures += 1 if problems else 0
    sys.exit(1 if failures else 0)
