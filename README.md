# zen-schema

[![CI](https://github.com/nz-sdk/zen-schema/actions/workflows/ci.yml/badge.svg)](https://github.com/nz-sdk/zen-schema/actions/workflows/ci.yml)
[![License: Apache-2.0](https://img.shields.io/badge/license-Apache--2.0-blue.svg)](LICENSE)

Schemas for **.zen** form files, the report templates of zReport, and for the **data XML** the
engine fills them with. Each format version has its own DTD at a fixed URL, so XML editors and
tools can check the structure of a form or data file. The repository also holds a JSON Schema for
the engine's page output (page JSON).

- [What a .zen file is](#what-a-zen-file-is)
- [Versions](#versions)
- [Referencing the schema from a file](#referencing-the-schema-from-a-file)
- [Validating with xmllint](#validating-with-xmllint)
- [Offline and closed networks](#offline-and-closed-networks)
- [What a DTD cannot check](#what-a-dtd-cannot-check)
- [Data XML](#data-xml)
- [Page JSON](#page-json)
- [Repository layout](#repository-layout)
- [Contributing](#contributing) · [Security](#security) · [License](#license)

## What a .zen file is

A .zen file is a UTF-8 XML document that describes one report form: paper and page setup, the
bands that repeat over data rows, the objects placed on each page (text boxes, circles, tables of
cells, lines, images, approval grids and, in 3.0, charts, shapes, curves, barcodes and crosstabs),
the data sets the form binds to, the font table, and scripts that run when the report is filled.

```text
Zen type="Report"
├── Version          format version (and, in 3.0, the line-ending settings)
├── reportTemplate   report-level scripts
├── DataSet          Table name="…"  (text: comma-separated column names)
├── Images           ImageData id="…" … (3.0, optional: pictures for chart series)
├── Fonts            Font id="…" …
└── Pages
    └── Page …       page scripts, then
        ├── Bands    Band … (scripts)
        └── Table | Box | Circle | Image | Line | Sign,
            and in 3.0 Chart | Shape | Curve | Barcode | Crosstab …
```

Object text and scripts are written as CDATA sections. Small synthetic examples of every version
are in [`samples/`](samples/).

## Versions

| Version | Schema URL | Status | Notes |
|---|---|---|---|
| 3.0 | `https://nz-sdk.github.io/zen-schema/3.0/zenreport.dtd` | **draft** | Written by the new designer. Adds `Version@newline` (required) and `Version@xmlnewline` (optional), new objects and attributes (listed in [CHANGELOG.md](CHANGELOG.md)). Script elements are optional: a 3.0 writer omits empty ones. |
| 1.3 | `https://nz-sdk.github.io/zen-schema/1.3/zenreport.dtd` | final | Format written by the existing designers. |
| 2.0 | `https://nz-sdk.github.io/zen-schema/2.0/zenreport.dtd` | final | **Older than 1.3.** The format number was later lowered from 2.0 to 1.3. 2.0 files have `overplus*` offsets where most 1.3 files have `margin_*`, and do not use `mode` or `Band@subreport`. |
| 1.3 or 2.0 | `https://nz-sdk.github.io/zen-schema/legacy/zenreport.dtd` | final | Accepts both, for collections that mix the two. |

Pick the schema that matches the file's `<Version version="…">`.

**Final versions never change.** Their files are listed in [`SHA256SUMS`](SHA256SUMS). Any
correction to a final version is published as a new version directory.

**3.0 is a draft** until the designer that writes 3.0 is released. Until then `3.0/zenreport.dtd` may
change. At release it is frozen like the others, and later changes go to 3.1.

The 1.3, 2.0 and legacy schemas were derived from and checked against a corpus of production
forms. Writers of 1.3 added attributes over several releases without changing the version number,
so the schemas declare most attributes as optional (`#IMPLIED`).

## Referencing the schema from a file

Put a W3C [`xml-model`](https://www.w3.org/TR/xml-model/) processing instruction right after the
XML declaration:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<?xml-model href="https://nz-sdk.github.io/zen-schema/3.0/zenreport.dtd" type="application/xml-dtd"?>
<Zen type="Report">
    <Version version="3.0" newline="crlf" xmlnewline="lf" />
    …
```

Editors that understand `xml-model` use it to check the file. Readers that do not understand it
ignore it, so it does not change how the file is read.

**Do not add a `<!DOCTYPE Zen SYSTEM "…">` declaration.** A validating parser fetches the DOCTYPE
URL every time the file is opened, which fails without network access and makes the file depend on
an external host. The designers also remove a DOCTYPE when they save a file. See
[SECURITY.md](SECURITY.md).

## Validating with xmllint

`xmllint` comes with libxml2 (`apt install libxml2-utils` on Debian/Ubuntu; included with macOS).
It does not read `xml-model` and its built-in downloader has no HTTPS, so download the schema and
give the file on the command line:

```sh
curl -fsSO https://nz-sdk.github.io/zen-schema/3.0/zenreport.dtd
xmllint --noout --dtdvalid zenreport.dtd form.zen
```

Or with a local copy of this repository:

```console
$ xmllint --noout --dtdvalid 3.0/zenreport.dtd samples/3.0/invoice.zen
$ echo $?
0
$ xmllint --noout --dtdvalid 3.0/zenreport.dtd samples/invalid/3.0/missing-newline.zen
samples/invalid/3.0/missing-newline.zen:5: element Version: validity error : Element Version does not carry attribute newline
Document samples/invalid/3.0/missing-newline.zen does not validate against 3.0/zenreport.dtd
$ echo $?
3
```

No output and exit code 0 means the file is valid.

## Offline and closed networks

The schemas are plain files with no dependencies. Copy the version directories you need (for
example from the [repository archive](https://github.com/nz-sdk/zen-schema/archive/refs/heads/main.zip))
and point tools at the local copy.

To keep the public URLs in files and commands but resolve them locally, use an
[OASIS XML catalog](https://www.oasis-open.org/committees/download.php/14809/xml-catalogs.html).
With the schema directories copied next to the catalog under `zen-schema/`:

```xml
<?xml version="1.0"?>
<catalog xmlns="urn:oasis:names:tc:entity:xmlns:xml:catalog">
  <rewriteSystem systemIdStartString="https://nz-sdk.github.io/zen-schema/" rewritePrefix="zen-schema/"/>
  <rewriteURI    uriStartString="https://nz-sdk.github.io/zen-schema/"      rewritePrefix="zen-schema/"/>
</catalog>
```

```console
$ XML_CATALOG_FILES=/opt/xml/catalog.xml \
    xmllint --nonet --noout --dtdvalid https://nz-sdk.github.io/zen-schema/3.0/zenreport.dtd form.zen
$ echo $?
0
```

`--nonet` makes xmllint refuse network access, so a successful run proves the catalog was used.
Many XML editors can load an OASIS catalog as well.

## What a DTD cannot check

A file that passes the DTD has the right elements, nesting and attribute names. It can still be
wrong in ways a DTD cannot express:

- **Value types.** A DTD has no integer, range or color type. Numeric attributes are `NMTOKEN`, so
  `height="abc"` passes.
- **The two `Table` elements.** `DataSet/Table` (attribute `name`, text = column list) and
  `Page/Table` (attribute `uniquename`, `TableCell` children) share a name. A DTD allows one
  declaration per name, so `Table` is declared as mixed content `(#PCDATA | TableCell)*` with all
  attributes optional, and either form is accepted in either place.
- **References and uniqueness.** `uniquename` values must be unique, `font` must name a `Font@id`,
  `masterbandname` must name a page or band. None of this is checked.
- **CDATA.** Writers use CDATA sections for text and scripts; a DTD only sees `#PCDATA`.
- **Links and bookmarks (3.0).** `linkurl` must be an http or https URL, `linkcolumn` must name a
  column of the bound data set, and an `Image` (or an image cell, `Imagetype="1"`) with
  `outlinelevel` needs an `outlinetitle` because it prints no text. The designer checks these.
- **Line endings.** XML parsers convert every line ending to LF before validation, so no schema
  language can check that object text uses the ending named by `Version@newline`. Check bytes
  with a separate tool if it matters.

## Data XML

The engine takes a report's data separately from the form, as JSON or as XML. The data XML has
its own schema:

| Version | Schema URL | Status |
|---|---|---|
| data 1.0 | `https://nz-sdk.github.io/zen-schema/data/1.0/zendata.dtd` | final |

```text
Zen type="Data"
└── Table name="…"            one per data set (DataSet/Table@name in the form)
    └── Record                one per row
        └── Column name="…"   text = the value
```

```xml
<?xml version="1.0" encoding="UTF-8"?>
<?xml-model href="https://nz-sdk.github.io/zen-schema/data/1.0/zendata.dtd" type="application/xml-dtd"?>
<Zen type="Data">
    <Table name="S1">
        <Record>
            <Column name="a">1</Column>
            <Column name="b"> </Column>
        </Record>
    </Table>
</Zen>
```

- **Every value is a string.** The data XML carries no types; a value is the text of its `Column`.
  It is all the text inside the `Column`: text and CDATA sections joined in order, comments left
  out (like the DOM's `textContent`). `<Column name="a">1<!--memo-->2</Column>` reads as `"12"`,
  `<Column name="a">x<![CDATA[&]]>y</Column>` as `"x&y"`. One exception to
  `textContent`: the engine keeps line breaks inside CDATA as written, where an XML parser turns
  CR LF into LF; outside CDATA it does the same as a parser. Character references work as anywhere
  in XML.
- **UTF-8 only.** The engine reads the bytes as UTF-8 and ignores another `encoding` in the XML
  declaration, although a validator honours it.
- **Whitespace is part of the value.** `<Column name="b"> </Column>` has the value `" "`, the same
  as `" "` in JSON data ([XML 1.0 §2.10](https://www.w3.org/TR/xml/#sec-white-space)). The schema
  fixes `xml:space="preserve"` on `Column` to say so. An empty `Column` has the empty value.
- **Names.** The engine skips a `Table` or `Column` whose `name` is empty. It trims spaces around a
  `Column` name after that check, so `name="  "` is not skipped: it becomes a column named `""`.
  A `Table` name is not trimmed. When two columns of a record have the same name, the first counts.
- **One root.** The engine refuses data whose tags do not match, that has more than one root element
  or text outside the root, and reports `Data XML : <cause> (line N)` (`(record K, line N)` when it
  was given a list of documents, no line for an empty document). Data with no rows at all is refused
  with a different message: `XML Data : Invalid record data.`
- **Not every XML error is found.** The engine takes a bare `&`, an undefined entity or a raw control
  character as it stands, and reads `&#0;` as U+FFFD (nz-sdk/zreport-all#1789). Check data with a
  validator, not by loading it.
- **No DOCTYPE.** The engine refuses a DOCTYPE with an internal subset.
- **Processing instructions go first.** The engine accepts `<?xml-model …?>` only at the start of the
  document (after the XML declaration, if there is one), before any comment or element. After a
  comment it refuses the file: `Data XML : processing instruction allowed only at the start of the document (line N)`.
- **The schema is stricter than the engine.** Files the DTD rejects may still load: the engine skips
  a `Column` without `name`, ignores `xml:space`, and skips any element under `Zen`, `Table` or
  `Record` that is not `Table`, `Record` or `Column` respectively, wherever it stands. The text of an
  element inside a `Column` becomes part of the value. Write what
  the DTD accepts: the engine is to refuse files that do not match it (nz-sdk/zreport-all#606).

Data 1.0 is final: like the final form schemas, its file never changes and is listed in
[`SHA256SUMS`](SHA256SUMS). The engine keeps whitespace-only values since nz-sdk/zreport-all#551.
The engine notes above describe the engine, not the schema; they are updated here when the engine
changes.

Validate a data file the same way as a form:

```sh
curl -fsSO https://nz-sdk.github.io/zen-schema/data/1.0/zendata.dtd
xmllint --noout --dtdvalid zendata.dtd data.xml
```

The DTD cannot check that names are non-empty or unique within a record, that a `Table` name
matches a data set of the form, or that at least one table has a record.

## Page JSON

The engine returns rendered pages as JSON from `GetPageJSON(i)`, `GetPageRangeJSON` and
`MakeJSON`. One call returns one bundle; each page lists the objects to draw in drawing order.
`GetPageJSON(i)` returns at most 100 pages, `GetPageRangeJSON` every page of the range asked for.
The engine has two layouts of this tree, picked with
`SetOutputFormat({ format, layout: 'v1' | 'v2' })`; v1 is the default. The encoding (`json`,
`json-bytes` or `mpack`) does not change the tree: the schemas apply to the decoded tree.

| Version | Schema URL | Status | Notes |
|---|---|---|---|
| page 1.0 | `https://nz-sdk.github.io/zen-schema/page/1.0/zenpage.schema.json` | **draft** | Layout v1, the engine's default output. Written against engine `3.0.0+dev.fbcf12f`; key names follow `PageKey` in `engine/basic_lib/page_writer.h`. |
| page 2.0 | `https://nz-sdk.github.io/zen-schema/page/2.0/zenpage.schema.json` | **draft** | Layout v2, written on request (nz-sdk/zreport-all#221, #826; the engine reports it as `features.layoutV2`). Same information as 1.0 in positional arrays with a per-page style table. |

Both are JSON Schema 2020-12. This repository is where the engine's page JSON schemas are kept.

Layout v1 (page 1.0):

```text
{ maxpage, maxtempfile, issign, uniquefilename, largepages,
  page: [ { name, no, id, orientation, type, width, height, l, t, r, b,
            object: [ { obj, … } ],          obj: 1 line, 2 box, 3 circle, 4 image, 6 cell,
                                             8 chart, 9 shape, 10 text, 11 curve, 12 barcode
            fonts, image, links?, outline? } ],
  adjustment? }
```

Layout v2 (page 2.0):

```text
{ layout: "v2", maxpage, maxtempfile, issign, uniquefilename, largepages,
  page: [ { name, no, id, orientation, type, width, height, l, t, r, b,
            styles: [ [kind, …fields] ],     kind = 1.0's obj; one entry per distinct combination
            object: [ [style, …coordinates, …the kind's own items] ],
            fonts,
            image: [ { src } ],              each src once per page
            links?, outline? } ],
  adjustment? }
```

- Coordinates and sizes are 96 DPI pixels. The exception is `adjustment[].info[].left`/`right`,
  which are points.
- Colours are Windows `COLORREF` integers (`0x00BBGGRR`); white is `16777215`.
- A key marked `?` is left out when it would be empty. A report without pages has one blank page,
  without `fonts` and, in 1.0, without `image`.
- Tables and sign-off boxes do not appear as objects of their own: the engine expands them into
  cell borders (6), boxes (2), text (10), images (4) and diagonal lines (1). Crosstabs become table
  cells in the same way.
- The same key can mean different things in different objects (`type`, `width`, `color`, `align`,
  `trans`). The schema describes each one per object.
- Image objects can carry `name` (the form object's uniquename) and `column` (the data link
  `<table>.<column>`), nz-sdk/zreport-all#825: keys in 1.0, the last two items in 2.0.
- In 2.0, the shape of an object must match the kind of the style it points at, and style and
  image indexes must be in range. JSON Schema cannot express these checks; the engine CI does.
- page 2.0 takes the bundle head's `adjustment` and the page's `fonts`, `links` and `outline` from
  page 1.0 by `$ref`, so a validator needs both files. `scripts/jsonschema-check.py` finds them in
  this repository and fetches nothing.

**page 1.0 and 2.0 are drafts.** 1.0 stays a draft until the engine session confirms it against a
release build, and 2.0 until an engine with layout v2 is released. Until then they may change.
2.0 refers to 1.0, so 1.0 is frozen first.

Validate a file with any JSON Schema 2020-12 validator, for example:

```sh
python3 -I scripts/jsonschema-check.py page/1.0/zenpage.schema.json page.json
python3 -I scripts/jsonschema-check.py page/2.0/zenpage.schema.json page-v2.json
```

## Repository layout

```text
1.3/zenreport.dtd                final schema
2.0/zenreport.dtd                final schema
legacy/zenreport.dtd             final schema (1.3 or 2.0)
3.0/zenreport.dtd                draft schema
data/1.0/zendata.dtd             final schema for data XML
SHA256SUMS                       hashes of the final schemas (append-only)
samples/<version>/*.zen          synthetic files that must validate
samples/invalid/<version>/*.zen  synthetic files that must be rejected
samples/data/<version>/*.xml     synthetic data XML that must validate
samples/invalid/data/<version>/*.xml  synthetic data XML that must be rejected
page/1.0/zenpage.schema.json     draft JSON Schema for the engine's page JSON, layout v1
page/2.0/zenpage.schema.json     draft JSON Schema for the engine's page JSON, layout v2
samples/page/<v>/*.json          synthetic page JSON that must validate
samples/invalid/page/<v>/*.json  synthetic page JSON that must be rejected (.expect: expected error)
scripts/validate.sh              the check CI runs
scripts/check-immutable.sh       checks that SHA256SUMS only grew (pull requests)
scripts/test-checks.sh           tests the checks themselves
scripts/jsonschema-check.py      JSON Schema checker used by validate.sh
index.html                       landing page served by GitHub Pages
docs/audit.md                    audit records
```

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). One command validates every sample:

```sh
sh scripts/validate.sh
```

Changes are listed in [CHANGELOG.md](CHANGELOG.md); planned and declined work is in
[ROADMAP.md](ROADMAP.md).

## Security

See [SECURITY.md](SECURITY.md) for the threat model and how to report a problem privately.

## License

[Apache License 2.0](LICENSE). See [NOTICE](NOTICE).
