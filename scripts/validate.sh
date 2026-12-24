#!/bin/sh
# Validate every sample against its schema. CI runs exactly this script.
#
#   samples/<version>/*.zen          must validate against <version>/zenreport.dtd
#                                    (1.3 and 2.0 samples must also validate against legacy/zenreport.dtd)
#   samples/invalid/<version>/*.zen  must FAIL against <version>/zenreport.dtd, with the message
#                                    given in the file's "<!-- expect: ... -->" comment
#   <?xml-model href="..."?>         if present, must point at this repository's URL for <version>
#   samples/data/<version>/*.xml     must validate against data/<version>/zendata.dtd (data XML)
#   samples/invalid/data/<version>/*.xml  must FAIL against data/<version>/zendata.dtd, as above
#   samples/page/<v>/*.json          must validate against page/<v>/zenpage.schema.json
#   samples/invalid/page/<v>/*.json  must FAIL against it, with the message in the matching .expect file
#   page/<v>/zenpage.schema.json     must itself be a valid JSON Schema 2020-12
#   SHA256SUMS                       final schema files must match their recorded hashes
#
# Requires xmllint (libxml2) and python3 with jsonschema 4.18 or later (python3-jsonschema).
# Runs every check, then exits 1 if any failed; exits 2 at once when a tool is missing.
set -u
cd "$(dirname "$0")/.." || exit 2

BASE_URL="https://nz-sdk.github.io/zen-schema"
pass=0
fail=0
ok() { pass=$((pass + 1)); echo "PASS $*"; }
ng() { fail=$((fail + 1)); echo "FAIL $*"; }

command -v xmllint >/dev/null 2>&1 || { echo "xmllint not found (install libxml2-utils / libxml2)"; exit 2; }
python3 -I -c 'import jsonschema, referencing' >/dev/null 2>&1 || { echo "python3 jsonschema 4.18+ not found (install python3-jsonschema)"; exit 2; }

for dir in samples/*/; do
  v=$(basename "$dir")
  case "$v" in invalid|data|page) continue ;; esac
  [ -f "$v/zenreport.dtd" ] || { ng "$dir has no schema $v/zenreport.dtd"; continue; }
  found=0
  for f in "$dir"*.zen; do
    [ -f "$f" ] || continue
    found=1
    dtds="$v/zenreport.dtd"
    case "$v" in 1.3|2.0) dtds="$dtds legacy/zenreport.dtd" ;; esac
    for dtd in $dtds; do
      if out=$(xmllint --noout --nonet --dtdvalid "$dtd" "$f" 2>&1); then
        ok "valid   $f against $dtd"
      else
        ng "valid   $f against $dtd"; echo "$out"
      fi
    done
    href=$(sed -n 's/.*<?xml-model href="\([^"]*\)".*/\1/p' "$f" | head -n 1)
    if [ -n "$href" ]; then
      if [ "$href" = "$BASE_URL/$v/zenreport.dtd" ]; then ok "xml-model $f"; else ng "xml-model $f points at $href, expected $BASE_URL/$v/zenreport.dtd"; fi
    fi
  done
  [ "$found" = 1 ] || ng "$dir has no samples"
done

for f in samples/invalid/*/*.zen; do
  [ -f "$f" ] || continue
  v=$(basename "$(dirname "$f")")
  expect=$(sed -n 's/.*<!-- expect: \(.*\) -->.*/\1/p' "$f" | head -n 1)
  [ -n "$expect" ] || { ng "invalid $f has no <!-- expect: ... --> comment"; continue; }
  if out=$(xmllint --noout --nonet --dtdvalid "$v/zenreport.dtd" "$f" 2>&1); then
    ng "invalid $f was ACCEPTED by $v/zenreport.dtd"
  elif printf '%s\n' "$out" | grep -qF -- "$expect"; then
    ok "invalid $f rejected by $v/zenreport.dtd ($expect)"
  else
    ng "invalid $f rejected for another reason than: $expect"; echo "$out"
  fi
done

# Data XML: samples/data/<version>/*.xml against data/<version>/zendata.dtd.
for dir in samples/data/*/; do
  [ -d "$dir" ] || continue
  v=$(basename "$dir")
  dtd="data/$v/zendata.dtd"
  [ -f "$dtd" ] || { ng "$dir has no schema $dtd"; continue; }
  found=0
  for f in "$dir"*.xml; do
    [ -f "$f" ] || continue
    found=1
    if out=$(xmllint --noout --nonet --dtdvalid "$dtd" "$f" 2>&1); then
      ok "valid   $f against $dtd"
    else
      ng "valid   $f against $dtd"; echo "$out"
    fi
    href=$(sed -n 's/.*<?xml-model href="\([^"]*\)".*/\1/p' "$f" | head -n 1)
    if [ -n "$href" ]; then
      if [ "$href" = "$BASE_URL/$dtd" ]; then ok "xml-model $f"; else ng "xml-model $f points at $href, expected $BASE_URL/$dtd"; fi
    fi
  done
  [ "$found" = 1 ] || ng "$dir has no samples"
done

for f in samples/invalid/data/*/*.xml; do
  [ -f "$f" ] || continue
  v=$(basename "$(dirname "$f")")
  dtd="data/$v/zendata.dtd"
  expect=$(sed -n 's/.*<!-- expect: \(.*\) -->.*/\1/p' "$f" | head -n 1)
  [ -n "$expect" ] || { ng "invalid $f has no <!-- expect: ... --> comment"; continue; }
  if out=$(xmllint --noout --nonet --dtdvalid "$dtd" "$f" 2>&1); then
    ng "invalid $f was ACCEPTED by $dtd"
  elif printf '%s\n' "$out" | grep -qF -- "$expect"; then
    ok "invalid $f rejected by $dtd ($expect)"
  else
    ng "invalid $f rejected for another reason than: $expect"; echo "$out"
  fi
done

for dtd in data/*/zendata.dtd; do
  [ -f "$dtd" ] || continue
  v=$(basename "$(dirname "$dtd")")
  [ -d "samples/data/$v" ] || ng "$dtd has no samples/data/$v directory"
done

# Every schema directory needs at least one valid sample (legacy is covered by the 1.3 and 2.0 samples).
for dtd in */zenreport.dtd; do
  v=$(dirname "$dtd")
  [ "$v" = legacy ] && continue
  [ -d "samples/$v" ] || ng "$dtd has no samples/$v directory"
done

# Page JSON (engine page output): page/<v>/zenpage.schema.json, JSON Schema 2020-12.
jcheck() { python3 -I scripts/jsonschema-check.py "$@"; }
for schema in page/*/zenpage.schema.json; do
  [ -f "$schema" ] || continue
  v=$(basename "$(dirname "$schema")")
  if out=$(jcheck "$schema" 2>&1); then ok "schema  $schema"; else ng "schema  $schema"; echo "$out"; fi
  id=$(sed -n 's/^  "\$id": "\([^"]*\)".*/\1/p' "$schema" | head -n 1)
  if [ "$id" = "$BASE_URL/$schema" ]; then ok "\$id    $schema"; else ng "\$id    $schema is $id, expected $BASE_URL/$schema"; fi
  found=0
  for f in samples/page/"$v"/*.json; do
    [ -f "$f" ] || continue
    found=1
    if out=$(jcheck "$schema" "$f" 2>&1); then ok "valid   $f against $schema"; else ng "valid   $f against $schema"; echo "$out"; fi
  done
  [ "$found" = 1 ] || ng "$schema has no samples in samples/page/$v"
done
for dir in samples/page/*/; do
  [ -d "$dir" ] || continue
  schema="page/$(basename "$dir")/zenpage.schema.json"
  [ -f "$schema" ] || ng "$dir has no schema $schema"
done
for f in samples/invalid/page/*/*.json; do
  [ -f "$f" ] || continue
  v=$(basename "$(dirname "$f")")
  schema="page/$v/zenpage.schema.json"
  [ -f "${f%.json}.expect" ] || { ng "invalid $f has no ${f%.json}.expect file"; continue; }
  expect=$(head -n 1 "${f%.json}.expect")
  if out=$(jcheck "$schema" "$f" 2>&1); then
    ng "invalid $f was ACCEPTED by $schema"
  elif printf '%s\n' "$out" | grep -qF -- "$expect"; then
    ok "invalid $f rejected by $schema ($expect)"
  else
    ng "invalid $f rejected for another reason than: $expect"; echo "$out"
  fi
done

if command -v sha256sum >/dev/null 2>&1; then sum="sha256sum"; else sum="shasum -a 256"; fi
if out=$($sum -c SHA256SUMS 2>&1); then ok "SHA256SUMS ($(grep -c . SHA256SUMS) final files unchanged)"; else ng "SHA256SUMS"; echo "$out"; fi

echo "---"
echo "passed: $pass  failed: $fail"
[ "$fail" -eq 0 ]
