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
- 3.0 (**draft**): object links and PDF bookmarks on `TableCell`, `Box`, `Circle` and `Image`
  (#5). Four optional attributes: `linkurl` (a fixed link target), `linkcolumn` (a data column that
  holds the target per record; wins over `linkurl`), `outlinelevel` (`1`, `2` or `3`) and
  `outlinetitle` (the bookmark title; empty means the object's printed text). Approval-box cells
  are `TableCell` elements and take them too. 1.3, 2.0 and legacy are final and do not change.
- 3.0 (**draft**): chart objects (#9, nz-sdk/zreport-all#870). `Page` takes a new `Chart`
  element: the common object attributes, the `Box` look (`transparent`, `textcolor`,
  `backgroundcolor`, `font`, `linewidth`, `linetype`, `linecolor`), links and bookmarks, and the
  optional chart attributes `charttype`, `chartsubtype`, `markers`, `dbtablename`, `datashape`,
  `categorycolumn`, `seriescolumn`, `valuecolumn`, `summation_type`, `sortorder`, `topn`,
  `charttitle`, `titlefont`, `legend`, `valuelabels`, `labelformat`, `axisformat`, `axismin`,
  `axismax`, `gridlines`, `categoryaxistitle` and `valueaxistitle` (defaults in the DTD). Its
  children are up to ten `Series` (`column`, `name`, `color`) before the script elements.
  Second stage (#870 stage 2): `charttype` adds `combo` and `scatter`, scatter's `chartsubtype` may be
  `lines`; `Chart` adds `axis2min`, `axis2max`, `axis2format` and `valueaxis2title` for the secondary
  value axis; `Series` adds `type` (`column` or `line`, in a combo) and `axis` (`primary` or
  `secondary`).
- 3.0 (**draft**): shapes, curves and line ends (#11, nz-sdk/zreport-all#1142). `Page` takes two new
  elements. `Shape` has `Circle`'s content and attributes plus `shapetype` (required: `triangle`,
  `rtTriangle`, `diamond`, `pentagon`, `star5`, `rightArrow`, `leftRightArrow`,
  `wedgeEllipseCallout`, `wedgeRoundRectCallout`, the Excel preset names), `direction`, `tailx`
  and `taily` (callout tail). `Curve` has `Line`'s attributes without `linestyle` plus `points`
  (required: 2 to 22 points from the box's top-left; first = start, last = end). `Line` and `Curve`
  add `startarrow` and `endarrow` (`none`, `triangle`, `oval`, `diamond`, `arrow`, `stealth`,
  `square`, `squareOpen`, `ovalOpen`, `halfArrow`, `bar`); `Line`, `Curve`, `Box`, `Circle` and
  `Shape` add `linecap` (`flat`, `round`, `square`). All new attributes but `shapetype` and
  `points` are optional; writers omit the defaults (`none`, `flat`).
- 3.0 (**draft**): chart styles, axis labels, 3D charts and a form image table (#13,
  nz-sdk/zreport-all#1223, #1175, #1192, #1193). `Chart` adds the 3D attributes `chart3d`, `rotx`,
  `roty`, `perspective`, `depthpercent`, `rightangleaxes`, `heightpercent` and `surfacebands`
  (Excel's `view3D` names, ranges and defaults); `charttype` adds `surface`, and `chartsubtype` may
  be `depth` (3D column, series front to back). Style attributes: `chartstyle` (`flat`, `vivid`,
  `soft`, `outline`, `gloss3d`; absent = the default style), `chartstylename`, `colorset`
  (`default`, `vivid`, `muted`, `deep`, `blues`), `barradius`, `slicegap` and `barshape` (`box`,
  `cylinder`, `cone`, `pyramid`). Label attributes: `categoryaxislabeloffset`,
  `valueaxislabeloffset`, `legendoffset`, `titleoffset` (percent of the usual gap),
  `categoryaxislabelrotation` (`auto`, `0`, `45`, `90`, `-45`), `categoryaxislabelskip`,
  `categoryaxislabelposition` and `valueaxislabelposition` (`nextto`, `low`, `high`, `none`).
  `Series` adds `fill` (`solid`, `gradient`, `image`), `gradient`, `gradientcolors`,
  `gradientangle`, `opacity`, `outlinewidth`, `outlinecolor`, `outlinetype`, `shadow`,
  `shadowblur`, `shadowdistance`, `shadowangle`, `shadowcolor`, `shadowopacity`, `image` and
  `imagemode` (`stretch`, `tile`, `stack`). `Zen` takes an optional `Images` table after `DataSet`:
  `ImageData` entries (`id` an XML ID, `name`, `type` `png` or `jpeg`, `data` in base64) that
  `Series@image` refers to as an IDREF. All new attributes are optional; writers omit values equal
  to the style's or the default.
- 3.0 (**draft**): conditional visibility (#17, nz-sdk/zreport-all#1324, #1336). `Page`, `Band`,
  `TableCell`, `Box`, `Circle`, `Image`, `Line`, `Chart`, `Shape` and `Curve` take two optional
  CDATA attributes: `showwhen` (shown only while the condition is true) and `hidewhen` (hidden while
  it is true); both may be set. The value is an expression of `col('[table.]column')`,
  `global('key')`, `int(…)`, `'text'` and numbers, compared with `==` `!=` `>` `>=` `<` `<=` and
  joined by either `||` or `&&` (grammar in the DTD comment above `Page`; the engine contract is
  `engine/docs/design/conditional-visibility.md` in nz-sdk/zreport-all). `Table`, `Sign` and
  `reportTemplate` take neither. The DTD checks only that the value is text.
- 3.0 (**draft**): barcode and QR code objects (#19, nz-sdk/zreport-all#1338, #1399, #1402,
  #1418). `Page` takes a new `Barcode` element with `Chart`'s frame, link, bookmark and condition
  attributes (no border) and optional script children, plus the optional attributes
  `barcodetype` (the zint symbology name in lower case, e.g. `qrcode`, `code128`, `ean13`,
  `ean13_cc`; not enumerated, the engine takes the list from zint), `dbtablename`, `columnname`,
  `text` (fixed value when no column), `primarytext` and `primarycolumn` (the primary value of
  composites and MaxiCode modes 2 and 3), `ecclevel`, `symbolsize` and `barcodemode` (words per
  type), `quietzone` (`0`, `1`), `hrt` (`none`, `below`, `above`), `rotation` (`0`, `90`, `180`,
  `270`), `fitmode` (`fit`, `module`), `modulewidth` (mm, 0.01 steps) and `gs1` (`0`, `1`).
  `showwhen` and `hidewhen` apply to it too.
- 3.0 (**draft**): crosstab objects (nz-sdk/zreport-all#1339, #1446, #1455). `Page` takes a new
  `Crosstab` element with `Chart`'s frame, name and condition attributes and optional script
  children, plus the optional attributes `dbtablename`, `datashape` (`long`, `wide`),
  `rowcolumns` and `colcolumns` (1–2 key columns, comma-separated), `rowsort` and `colsort`
  (`asc`, `desc`, `data`), `rowsubtotal`, `colsubtotal`, `rowgrandtotal`, `colgrandtotal`,
  `subtotallabel`, `grandtotallabel`, `repeatcolheader`, `repeatrowheader`, `pageorder` (`down`;
  `across` reserved), `emptycell` (`blank`, `zero`) and `measurelabelpos` (`header`, `row`). Its
  children are `Measure` (`column`, `summation_type` 0–5, `formatmask`, `label`), `Value` (wide
  shape: `column`, `name`) and `TableCell` cell templates, which take a new optional `role`
  attribute (`corner`, `colheader1`, `colheader2`, `rowheader1`, `rowheader2`, `value`,
  `subtotal`, `grandtotal`). The engine lays a crosstab out into ordinary table cells, so the page
  schemas do not change.
- 3.0 (**draft**): named formats in `formatmask` are language-independent keys (#23,
  nz-sdk/zreport-all#1593, #1617). The DTD documents the values: empty, a number pattern or a
  pattern the user typed (stored as written), or one of 14 keys — `NumberToKorean`,
  `NumberToKorean2` (new: 원 after every value except 0), `YearMonthWork_1` to `YearMonthWork_5`,
  `MonthWork_1`, `MonthWork_2`, `ZipCode`, `PhoneNumber_4`, `PhoneNumber_3`,
  `RegistrationNumber`, `CompanyNumber`. `Measure@formatmask` takes the same values. Engines look a
  value up as a key first, then as display text, whatever the form version. A DTD cannot check the
  value, so the structure does not change. 1.3 and 2.0 are final and keep the display text.
- 3.0 (**draft**): `Band` takes an optional `masterrepeat` (`0`, `1`; nz-sdk/zreport-all#1603).
  On a detail data header band (`bandtype` 3), `1` prints the header again for every master row,
  even on the same page; `0` or absent keeps the current behaviour.
- 3.0 (**draft**): `Band` takes an optional `emptydetail` and `Page` an optional `emptypage`
  (`0`, `1`; nz-sdk/zreport-all#1644). On a master data band, `emptydetail="1"` skips master rows
  with no detail rows. `emptypage="1"` skips pages with no data: no detail rows with a
  master-detail, otherwise no data band rows; subreport pages count too. `0` or absent keeps the
  current behaviour.
- 3.0 (**draft**): `TableCell` takes an optional `sumformula` (nz-sdk/zreport-all#1611). On a
  total cell it replaces the cell's own total: `SUM(table.column)`, `table.column`, numbers,
  `+ - * /`, unary sign and parentheses, e.g. `SUM(t1.c) + t2.c`. An empty or unreadable formula
  counts as absent.
- Synthetic samples for every version, negative samples that must be rejected, and
  `scripts/validate.sh`, which CI runs on every pull request.
- `SHA256SUMS` for the final schema files.
- `page/1.0/zenpage.schema.json` (**draft**): JSON Schema 2020-12 for the engine's page output
  (page JSON), written against engine `3.0.0+dev.fbcf12f`. Synthetic samples, negative samples
  with `.expect` files, and `scripts/jsonschema-check.py`; `validate.sh` now also needs
  `python3-jsonschema`.
  Image objects may carry `name` and `column` (nz-sdk/zreport-all#825).
- `page/2.0/zenpage.schema.json` (**draft**): the engine's page output in layout v2
  (nz-sdk/zreport-all#221, #826): positional arrays, a per-page style table and numbered images.
  Refers to page 1.0 for the shared parts; `scripts/jsonschema-check.py` resolves such `$ref`s
  to this repository's files.
- page 1.0 and 2.0 (**draft**): charts, shapes, curves and line ends, as the engine writes them
  since nz-sdk/zreport-all#1058, #1072, #1142, #1175, #1192 and #1193. 1.0: chart objects (obj 8,
  every look field resolved: 3D view, style, series formats, axis labels, `images`), shapes
  (obj 9), curves (obj 11), `linecap` · `startarrow` · `endarrow` · `name` on lines and `linecap`
  on boxes and circles. 2.0 is layout version 5: chart, shape and curve styles and their object
  entries; line, box and circle styles may end with the new fields. Object entries are matched
  with `anyOf`, because a line with a name, a shape and a text entry have the same outline (the
  style tells them apart). Samples `chart.json` and `shapes.json` are engine output of its CI
  fixtures.
- page 1.0 and 2.0 (**draft**): barcodes (obj 12, #19, nz-sdk/zreport-all#1399). 1.0: the
  barcode object with the resolved words, the value (`text`), `name`, and `column` and `primary`
  when present (with `primary`, `column` is always there). 2.0 is layout version 6: the barcode
  style `[12, barcodetype … gs1]` and the object entry `[s, l, t, w, h, text, name, column?,
  primary?]`. The engine writes the value without encoding it. Samples `barcode.json` are engine
  output (`3.0.0+dev.c595faf`, WASM) of `samples/3.0/barcode.zen`.
- GitHub Pages site serving every schema at `https://nz-sdk.github.io/zen-schema/<version>/zenreport.dtd`.
- `data/1.0/zendata.dtd` (final): the data XML the engine reads next to a form
  (`<Zen type="Data">` → `Table@name` → `Record` → `Column@name`). `Column` fixes
  `xml:space="preserve"`: a whitespace-only value is kept, as the engine does since
  nz-sdk/zreport-all#551. Published final; later changes go to data 1.1.
  Synthetic samples and negative samples under `samples/data/` and `samples/invalid/data/`.

### Fixed

- `scripts/check-immutable.sh` reported a pass when it could not read the base branch, so in CI,
  where git refused the checkout, it had never compared anything (#31). It now fails, and CI marks
  the checkout safe. No final file had changed in the meantime.
- `scripts/validate.sh` reports `samples/page/<v>/` directories that have no schema;
  `scripts/jsonschema-check.py` rejects duplicate keys and `NaN`/`Infinity` (#31).
  `scripts/test-checks.sh` tests the checks themselves.
- page 1.0 and 2.0 (**draft**): a bundle may hold more than 100 pages, as `GetPageRangeJSON` returns
  them (#31). Shapes the engine never writes are now rejected: a page without `fonts` (1.0: or
  `image`) in a report that has pages, a line with one end only, a callout without its tail, a
  tail or `direction` on a shape without one, and a pie or doughnut without `colors`.
- Documents (#31): validation by HTTPS URL never worked with xmllint, so the examples download the
  schema first; README describes the 3.0 objects, the page output and the engine's data XML reading
  as they are.
- 3.0, page 1.0 and page 2.0 (**draft**): comments and descriptions corrected against the engine and
  the designer (#31); no declaration changes. Among them: a `Page` without `emptypage` is not quite
  the same as `0`, `titlefont` defaults to the chart's font in bold, `sumformula` needs `datatype`
  6 and works with any `summation_type`, and a wide crosstab may have one `Measure` with
  `column=""`.

[Unreleased]: https://github.com/nz-sdk/zen-schema/commits/main
