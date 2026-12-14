# Changelog

All notable changes to this repository are documented here. The format is based on
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

Two kinds of version appear below. **Format versions** (1.3, 2.0, 3.0) are the `.zen` file
versions; each has its own schema directory. A **final** format version's schema never changes
(see [SHA256SUMS](SHA256SUMS)); a **draft** may change until it is frozen. Entries name the format
versions they touch.

## [Unreleased]

### Added

- `1.3/zenreport.dtd` (final): files with `<Version version="1.3">`.
- `2.0/zenreport.dtd` (final): files with `<Version version="2.0">`. 2.0 is older than 1.3.
- `legacy/zenreport.dtd` (final): files with version 1.3 or 2.0.
- `3.0/zenreport.dtd` (**draft**): files with `<Version version="3.0">`. Adds `Version@newline`
  (required) and `Version@xmlnewline` (optional); script elements are optional. May change until
  the designer that writes 3.0 is released; after that 3.0 is frozen and changes go to 3.1.
- Synthetic samples for every version, negative samples that must be rejected, and
  `scripts/validate.sh`, which CI runs on every pull request.
- `SHA256SUMS` for the final schema files.
- GitHub Pages site serving every schema at `https://nz-sdk.github.io/zen-schema/<version>/zenreport.dtd`.
- `data/1.0/zendata.dtd` (**draft**): the data XML the engine reads next to a form
  (`<Zen type="Data">` → `Table@name` → `Record` → `Column@name`). `Column` fixes
  `xml:space="preserve"`: a whitespace-only value is kept. May change until the engine reads such
  values (nz-sdk/zreport-all#551); after that data 1.0 is frozen and changes go to data 1.1.
  Synthetic samples and negative samples under `samples/data/` and `samples/invalid/data/`.

[Unreleased]: https://github.com/nz-sdk/zen-schema/commits/main
