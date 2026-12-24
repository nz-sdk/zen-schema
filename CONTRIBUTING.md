# Contributing

Thanks for helping. This repository holds schemas, so most changes are small, and the rules below
exist to keep published URLs trustworthy.

## Map

| Path | What it is |
|---|---|
| `<version>/zenreport.dtd` | The schema for one format version, served at `https://nz-sdk.github.io/zen-schema/<version>/zenreport.dtd`. |
| `legacy/zenreport.dtd` | Accepts 1.3 and 2.0 files. |
| `data/<version>/zendata.dtd` | The schema for the engine's data XML (`<Zen type="Data">`). |
| `samples/<version>/*.zen` | Synthetic files that must validate. |
| `samples/invalid/<version>/*.zen` | Synthetic files that must be rejected, each with an `<!-- expect: … -->` comment naming the expected error. |
| `samples/data/<version>/*.xml`, `samples/invalid/data/<version>/*.xml` | The same two kinds of sample for data XML. |
| `page/<v>/zenpage.schema.json` | JSON Schema 2020-12 for the engine's page JSON, served at `https://nz-sdk.github.io/zen-schema/page/<v>/zenpage.schema.json`. |
| `samples/page/<v>/*.json` | Synthetic page JSON that must validate. |
| `samples/invalid/page/<v>/*.json` | Synthetic page JSON that must be rejected; the expected error is in the matching `.expect` file (JSON has no comments). |
| `SHA256SUMS` | Hashes of the final schema files. Append-only. |
| `scripts/validate.sh` | Validates every schema and sample. CI runs exactly this. |
| `scripts/check-immutable.sh` | Checks that `SHA256SUMS` only grew. CI runs it on pull requests. |
| `scripts/test-checks.sh` | Tests the checks: broken copies of the repository must be reported. CI runs it too. |
| `scripts/jsonschema-check.py` | JSON Schema checker used by `validate.sh`. |
| `index.html` | Landing page for GitHub Pages. |
| `docs/audit.md` | What was audited, when, and what was left open. |

## Invariants — do not break these

1. **A final version never changes.** Not a byte, not a comment. Files listed in `SHA256SUMS` are
   final. A correction goes into a new version directory (for example `3.1/`) and is announced in
   `CHANGELOG.md`. CI rejects edits to final files and to existing `SHA256SUMS` lines.
2. **A draft is labeled as a draft** — in its header comment, in `README.md`, in `index.html` and
   in `CHANGELOG.md` (a JSON Schema says it in its `title`). Today 3.0, page 1.0 and page 2.0 are drafts.
3. **Freezing a draft** means: add its files to `SHA256SUMS`, drop the DRAFT wording everywhere,
   and record the freeze in `CHANGELOG.md`, all in one pull request.
4. **Samples are synthetic.** Never add a real customer form or any data from one. Write the
   smallest file that shows the point.
5. **Every schema change comes with a sample.** A change that accepts more needs a valid sample
   that uses it; a change that rejects more needs a negative sample with its expected error.
6. **No DOCTYPE in samples.** Reference schemas with `xml-model` (see [SECURITY.md](SECURITY.md)).
7. **No network during validation.** `validate.sh` runs xmllint with `--nonet`, and `jsonschema-check.py` resolves `$ref`
   only to schema files of this repository.

## Validate locally — the same command CI runs

You need `xmllint` (libxml2: `apt install libxml2-utils`, or preinstalled on macOS) and Python 3
with jsonschema 4.18 or later (`apt install python3-jsonschema`, or `pip install 'jsonschema>=4.18'`).

```sh
sh scripts/validate.sh
```

It prints one `PASS`/`FAIL` line per check and a final count, and exits non-zero on any failure.
CI also runs `sh scripts/test-checks.sh` and, on a pull request, `sh scripts/check-immutable.sh origin/main`.

## How the checks earn trust

A schema that accepts everything would pass every valid sample. That is why negative samples
exist, and why each one names the error it must produce: a negative sample that fails for an
unrelated reason (a typo, a missing file) is reported as a failure, not a pass.

## Commits and pull requests

- Use [Conventional Commits](https://www.conventionalcommits.org/): `feat(3.0): …`,
  `fix(samples): …`, `docs: …`, `ci: …`. Use the format version as the scope when a schema changes.
- One topic per pull request. Fill in the pull request template; it repeats the invariants above.
- Pull requests are squash-merged.

By contributing you agree that your contribution is licensed under the
[Apache License 2.0](LICENSE). Please follow the [Code of Conduct](CODE_OF_CONDUCT.md).
