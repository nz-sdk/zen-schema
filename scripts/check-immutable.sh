#!/bin/sh
# Final schema versions never change. SHA256SUMS lists every final file with its hash, and
# scripts/validate.sh checks the files against it. This script checks SHA256SUMS itself:
# it is append-only, so every line on the base branch must still be present, byte for byte.
#
#   sh scripts/check-immutable.sh origin/main
set -u
base=${1:-origin/main}
cd "$(dirname "$0")/.." || exit 2

if ! old=$(git show "$base:SHA256SUMS" 2>/dev/null); then
  echo "PASS no SHA256SUMS on $base yet"
  exit 0
fi
missing=0
printf '%s\n' "$old" | while IFS= read -r line; do
  [ -n "$line" ] || continue
  grep -qxF -- "$line" SHA256SUMS || { echo "FAIL changed or removed final entry: $line"; exit 1; }
done || missing=1
if [ "$missing" -eq 0 ]; then
  echo "PASS SHA256SUMS keeps all $(printf '%s\n' "$old" | grep -c .) entries of $base"
else
  echo "Published final versions are immutable. Put the change in a new version directory instead."
  exit 1
fi
