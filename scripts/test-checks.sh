#!/bin/sh
# Tests of the checks themselves: each case breaks a copy of the repository and expects
# check-immutable.sh, validate.sh or jsonschema-check.py to notice. CI runs it after validate.sh.
#
#   sh scripts/test-checks.sh
#
# Needs git and what validate.sh needs. Works in a temporary directory, not in the checkout.
set -u
cd "$(dirname "$0")/.." || exit 2
tmp=$(mktemp -d) || exit 2
trap 'rm -rf "$tmp"' EXIT
pass=0
fail=0
# expect NAME EXIT TEXT COMMAND...: COMMAND must exit with EXIT and print TEXT.
expect() {
  name=$1; want=$2; text=$3; shift 3
  out=$("$@" 2>&1); got=$?
  if [ "$got" -eq "$want" ] && printf '%s\n' "$out" | grep -qF -- "$text"; then
    pass=$((pass + 1)); echo "PASS $name"
  else
    fail=$((fail + 1)); echo "FAIL $name: exit $got, expected $want with: $text"; printf '%s\n' "$out" | grep -v '^PASS' | tail -n 20
  fi
}

repo="$tmp/repo"
mkdir "$repo"
cp -R ./*.* SHA256SUMS data legacy page samples scripts "$repo" || exit 2
git -C "$repo" init -q
git -C "$repo" add -A
git -C "$repo" -c user.name=test -c user.email=test@example.invalid -c commit.gpgsign=false commit -qm base
git -C "$repo" branch base

immutable() { sh "$repo/scripts/check-immutable.sh" "$@"; }
expect "immutable: unchanged" 0 "keeps all" immutable base
expect "immutable: unknown base is not a pass" 2 "nothing was compared" immutable no-such-ref
echo "0000  9.9/zenreport.dtd" >> "$repo/SHA256SUMS"
expect "immutable: an added line passes" 0 "keeps all" immutable base
sed '1s/^./x/' "$repo/SHA256SUMS" > "$tmp/sums" && cp "$tmp/sums" "$repo/SHA256SUMS"
expect "immutable: a changed line fails" 1 "changed or removed final entry" immutable base
git -C "$repo" checkout -q -- SHA256SUMS

# One sample of each kind is enough here; validate.sh itself runs on all of them.
rm -r "$repo/samples/3.0" "$repo/samples/invalid" "$repo/samples/page"
mkdir "$repo/samples/3.0" "$repo/samples/page" "$repo/samples/page/9.0"
cp samples/3.0/minimal.zen "$repo/samples/3.0/"
for v in 1.0 2.0; do mkdir "$repo/samples/page/$v" && cp "samples/page/$v/empty.json" "$repo/samples/page/$v/"; done
validate() { sh "$repo/scripts/validate.sh"; }
echo '{' > "$repo/samples/page/9.0/x.json"
expect "validate: page samples without a schema" 1 "samples/page/9.0/ has no schema page/9.0/zenpage.schema.json" validate
rm -r "$repo/samples/page/9.0"
expect "validate: the reduced copy is valid without it" 0 "failed: 0" validate

echo '{"type": "object"}' > "$tmp/schema.json"
echo '{"a": 1, "a": 2}' > "$tmp/duplicate.json"
echo '{"a": NaN}' > "$tmp/nan.json"
jcheck() { python3 -I scripts/jsonschema-check.py "$tmp/schema.json" "$1"; }
expect "jsonschema-check: duplicate key" 2 "duplicate key 'a'" jcheck "$tmp/duplicate.json"
expect "jsonschema-check: NaN is not JSON" 2 "NaN is not JSON" jcheck "$tmp/nan.json"

echo "---"
echo "passed: $pass  failed: $fail"
[ "$fail" -eq 0 ]
