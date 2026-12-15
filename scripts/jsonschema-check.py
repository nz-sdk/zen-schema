"""Check JSON files against a JSON Schema (draft 2020-12). Used by scripts/validate.sh.

    python3 -I scripts/jsonschema-check.py SCHEMA            check SCHEMA against the metaschema
    python3 -I scripts/jsonschema-check.py SCHEMA FILE       check FILE against SCHEMA

Exit 0 when valid, 1 when not (every error is printed, nested oneOf errors included), 2 on usage
or load errors. Requires python3-jsonschema 4.x. No network access: $ref is resolved inside SCHEMA.
"""
import json
import sys

try:
    from jsonschema import Draft202012Validator
    from jsonschema.exceptions import SchemaError
except ImportError:
    print("python jsonschema not found (install python3-jsonschema)")
    sys.exit(2)


def load(path):
    try:
        with open(path, encoding="utf-8") as f:
            return json.load(f)
    except (OSError, ValueError) as e:
        print(f"{path}: {e}")
        sys.exit(2)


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
    errors = sorted(Draft202012Validator(schema).iter_errors(load(argv[2])), key=lambda e: list(e.absolute_path))
    walk(errors)
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
