# Roadmap

## Planned

- **RELAX NG schemas** (`<version>/zenreport.rng`, next to `zenreport.dtd`) for 3.0 and possibly
  1.3, which can check value types and distinguish the two `Table` elements — things a DTD cannot express.
- **Freeze 3.0** when the designer that writes it is released; later changes go to 3.1.
- **Freeze data 1.0** when the engine keeps whitespace-only values (nz-sdk/zreport-all#551); later
  changes go to data 1.1.

## Not planned — and why

| Not planned | Why |
|---|---|
| Changing a final schema to fix a mistake | Published URLs must stay stable; tools may pin them by hash. Fixes go into a new version. |
| A `DOCTYPE`-based reference in files | Makes every parser fetch the schema; see [SECURITY.md](SECURITY.md). Use `xml-model`. |
| Publishing real customer forms as samples | Forms carry customer data. Samples are synthetic. |
| An XSD | RELAX NG is planned for the checks a DTD cannot do; maintaining a third grammar for the same format adds drift without adding checks. |
| Checking line endings in the schema | XML parsers normalize line endings before validation; no schema language can see them. |
