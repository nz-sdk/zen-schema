# Audit records

One section per audit, newest first. Procedure: `procedures/audit.md` in nz-sdk/zreport-all, with
this repository as the folder.

## 2026-12-24 — before 3.0 ([#31](https://github.com/nz-sdk/zen-schema/issues/31))

- Base commit: d23cd1a. Compared with nz-sdk/zreport-all a9e78f76.
- Out of scope: `LICENSE`, `NOTICE`, `CODE_OF_CONDUCT.md` — license and adopted standard texts.
- Pull requests: #32 (checks), #33 (page schemas), #34 (documents), #35 (comments).

| Module | Bugs | Documents | Comments | Checked with |
|---|---|---|---|---|
| `3.0/zenreport.dtd` | none in the structure | — | wrong or incomplete statements corrected | the designer's real save code, the engine's reader, 377 collected forms, the 3.0 test forms in zreport-all |
| `1.3`, `2.0`, `legacy` | none | 1 corrected (README) | final, not changed | all 374 collected 1.3 and 2.0 forms pass their own DTD, `legacy`, and 3.0 once `Version` is rewritten; declarations compared one by one |
| `data/1.0` | none | README "Data XML" corrected | final, not changed | about 95 synthetic inputs through the engine's data reader |
| `page/1.0`, `page/2.0` | 2 fixed (#33) | README "Page JSON" corrected | stale names and descriptions corrected | the engine's writer, 13 recorded outputs, `scripts/validate.sh` |
| `scripts/`, `.github/workflows/` | 3 fixed (#32) | — | 2 corrected (#32) | `scripts/test-checks.sh`, CI log |
| `samples/` | 1 fixed (#33: `page/1.0/empty.json`) | — | 1 corrected | `scripts/validate.sh` |
| README, CONTRIBUTING, SECURITY, ROADMAP, `index.html`, issue template | — | corrected | — | every command run, every link opened |

### Not fixed

- `Image`, `Line` and `Sign` in `2.0/zenreport.dtd` rest on little evidence: none of the 14 collected
  2.0 forms uses them. 2.0 is final; a real form that fails would need a new version.
- JSON Schema cannot check that style and image indexes of page 2.0 are in range, or that a curve's
  `bezier` has the right count. The engine's CI does.
- Whether a 3.0 writer should always write `Page@emptypage` and `Band@emptydetail` is open: the DTD
  comment says that writers omit `0`, the engine's design document that they always write a value.
- Bugs found in the engine and the designer were handed to those projects.
