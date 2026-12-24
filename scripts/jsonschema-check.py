"""Check JSON files against a JSON Schema (draft 2020-12). Used by scripts/validate.sh.

    python3 -I scripts/jsonschema-check.py SCHEMA            check SCHEMA against the metaschema
    python3 -I scripts/jsonschema-check.py SCHEMA FILE       check FILE against SCHEMA

Exit 0 when valid, 1 when not (every error is printed, nested oneOf errors included), 2 on usage
or load errors. Requires python3-jsonschema 4.18 or later. No network access: a $ref to another
file resolves only to a *.schema.json file of this repository, found by its $id.
"""
import json
import pathlib
import sys

try:
    from jsonschema import Draft202012Validator
    from jsonschema.exceptions import SchemaError
    from referencing import Registry, Resource
except ImportError:
    print("python jsonschema 4.18+ not found (install python3-jsonschema)")
    sys.exit(2)

ROOT = pathlib.Path(__file__).resolve().parent.parent


def unique_keys(pairs):
    obj = dict(pairs)
    if len(obj) != len(pairs):
        names = [k for k, _ in pairs]
        raise ValueError(f"duplicate key {next(k for k in names if names.count(k) > 1)!r}")
    return obj


def not_json(name):
    raise ValueError(f"{name} is not JSON")


def load(path):
    """Strict JSON: json.load alone keeps the last of two equal keys and accepts NaN and Infinity."""
    try:
        with open(path, encoding="utf-8") as f:
            return json.load(f, object_pairs_hook=unique_keys, parse_constant=not_json)
    except (OSError, ValueError) as e:
        print(f"{path}: {e}")
        sys.exit(2)


def registry():
    """Every *.schema.json in the repository, keyed by its $id. Nothing is fetched."""
    resources = []
    for path in sorted(ROOT.glob("**/*.schema.json")):
        contents = load(path)
        if isinstance(contents, dict) and "$id" in contents:
            resources.append((contents["$id"], Resource.from_contents(contents)))
    return Registry().with_resources(resources)


def walk(errors, depth=0):
    for e in errors:
        where = "/".join(str(p) for p in e.absolute_path) or "(root)"
        print(f"{'  ' * depth}{where}: {e.message}")
        walk(sorted(e.context, key=lambda c: list(c.absolute_path)), depth + 1)


def main(argv):
    if len(argv) not in (2, 3):
        print(__doc__.strip())
        return 2
    schema = load(argv[1])
    try:
        Draft202012Validator.check_schema(schema)
    except SchemaError as e:
        print(f"{argv[1]}: not a valid 2020-12 schema: {e.message}")
        return 1
    if len(argv) == 2:
        return 0
    validator = Draft202012Validator(schema, registry=registry())
    errors = sorted(validator.iter_errors(load(argv[2])), key=lambda e: list(e.absolute_path))
    walk(errors)
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
