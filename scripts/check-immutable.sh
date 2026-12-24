#!/bin/sh
# Final schema versions never change. SHA256SUMS lists every final file with its hash, and
# scripts/validate.sh checks the files against it. This script checks SHA256SUMS itself:
# it is append-only, so every line on the base branch must still be present, byte for byte.
#
#   sh scripts/check-immutable.sh origin/main
#
# Exit 0 when every entry is kept, 1 when one changed or is gone, 2 when the base cannot be read.
set -u
base=${1:-origin/main}
cd "$(dirname "$0")/.." || exit 2

# A base that cannot be read is an error, never a pass: git also fails here for an unknown ref or
# a checkout owned by another user ("dubious ownership"), and nothing would have been compared.
if ! old=$(git show "$base:SHA256SUMS"); then
  echo "FAIL cannot read SHA256SUMS on $base; nothing was compared"
  exit 2
fi
[ -n "$old" ] || { echo "FAIL SHA256SUMS on $base is empty; nothing was compared"; exit 2; }

if printf '%s\n' "$old" | {
  missing=0
  while IFS= read -r line; do
    [ -n "$line" ] || continue
    grep -qxF -- "$line" SHA256SUMS || { echo "FAIL changed or removed final entry: $line"; missing=1; }
  done
  [ "$missing" -eq 0 ]
}; then
  echo "PASS SHA256SUMS keeps all $(printf '%s\n' "$old" | grep -c .) entries of $base"
else
  echo "Published final versions are immutable. Put the change in a new version directory instead."
  exit 1
fi
