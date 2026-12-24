# Security policy

## Threat model

This repository publishes **static schema files** (DTDs and JSON Schemas) and synthetic samples. It runs no service
and ships no executable code for users; `scripts/` is only for CI. What it controls is the content
served at `https://nz-sdk.github.io/zen-schema/…`, which other tools may fetch and trust.

**In scope**

- A schema at a published URL that differs from this repository, or a final schema that changes
  (final files are pinned in `SHA256SUMS`; compare a downloaded copy with `sha256sum -c`).
- A schema construct that harms the tool that loads it — for example an external entity or
  parameter entity that makes a parser fetch another URL or read a local file, or entity
  expansion that grows without bound. The schemas here declare no entities; a change that adds
  one is a security issue.
- Documentation here that leads users to configure parsers unsafely.
- Compromise of the CI or Pages workflows of this repository.

**Out of scope**

- Bugs in XML parsers or editors themselves (report them to their projects).
- Applications that read .zen files with unsafe parser settings of their own.
- A file that passes the DTD but has wrong values: a DTD cannot check value types or references
  (see README, "What a DTD cannot check"). That is a limit of DTDs, not a vulnerability.

## Guidance for files and tools

- **Reference a schema with `xml-model`, never with `<!DOCTYPE Zen SYSTEM "https://…">`.**
  `xml-model` is a hint that only tools asked to validate act on. A DOCTYPE makes every
  validating parser fetch the URL whenever the file is opened: it leaks that the file was opened,
  fails without network access, and lets whoever controls the URL change how the file parses.
- When your own code validates .zen files, load the schema from a local copy (or an XML catalog,
  see README) and disable network access and external entity loading in the parser — for
  xmllint, `--nonet`; for libxml2, `XML_PARSE_NONET` and no `XML_PARSE_NOENT`.
- Do not process an internal DTD subset or entities from untrusted .zen files. The format uses
  none.

## Reporting a vulnerability

Report privately through
[GitHub private vulnerability reporting](https://github.com/nz-sdk/zen-schema/security/advisories/new).
Do not open a public issue. If you cannot use GitHub, email
[zreport@newzen.kr](mailto:zreport@newzen.kr).

## Supported versions

Every published schema is served unchanged indefinitely. A fix to a final version is published as
a new version; the drafts (3.0, page 1.0 and page 2.0 today) are fixed in place.
