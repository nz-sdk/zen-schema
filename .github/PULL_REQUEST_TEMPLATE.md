<!--
Title in Conventional Commits form, e.g. `feat(3.0): allow Band@foo`.
Use the format version as the scope when a schema changes. Delete sections that do not apply.
-->

## What and why

<!-- What does this change, and which files or tools need it? -->

## Format versions touched

- [ ] 3.0 (draft)
- [ ] page 1.0 (draft)
- [ ] page 2.0 (draft)
- [ ] none — docs, samples, CI only

<!-- 1.3, 2.0 and legacy are final and cannot change. A correction to them is a new version. -->

## Invariants (see CONTRIBUTING.md)

- [ ] No file listed in `SHA256SUMS` changed, and no existing `SHA256SUMS` line changed.
- [ ] A schema change comes with a sample: a valid one if it accepts more, a negative one with an
      `<!-- expect: … -->` comment if it rejects more.
- [ ] Samples are synthetic — no real form or data from one.
- [ ] Samples reference schemas with `xml-model`, not DOCTYPE.
- [ ] If this freezes a draft: its files are added to `SHA256SUMS` and the DRAFT wording is gone
      from the DTD header, README, `index.html` and CHANGELOG.
- [ ] `CHANGELOG.md` has an entry under Unreleased.

## Verification

```sh
sh scripts/validate.sh
```

- [ ] `validate.sh` passes locally (paste the last line: `passed: N  failed: 0`).

## Related

<!-- Closes #… -->
