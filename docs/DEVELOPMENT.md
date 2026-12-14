# Development guide

How to change LEGALIN without breaking it. This guide gives a recipe for each common change, end to end. For what each part is, see [ARCHITECTURE.md](ARCHITECTURE.md); for the team rules (sources, decisions, git), see [CLAUDE.md](../CLAUDE.md) and [DECISION.md](DECISION.md).

## Setup

| Tool | Check |
| --- | --- |
| SWI-Prolog 9.2 or newer | `swipl --version` |
| Node.js 22 or newer | `node --version` |
| GNU Make (optional) | `make --version`; on Windows, Git for Windows, MSYS2, or WSL. Without it, run the commands from the `Makefile` by hand. |

```bash
make web-install     # frontend dependencies, exact versions (npm ci)
make test            # Prolog: KB integrity, rules, 24 cases, API, CQs
make test-web        # frontend tests
make lint            # ESLint + Prettier
```

## Daily loop

| You are working on | Run | Open |
| --- | --- | --- |
| Frontend only | `cd web && npm run dev:mock` | http://localhost:5173 (example data, no Prolog needed) |
| Frontend with real answers | `make api` in one terminal, `make web` in another | http://localhost:5173 |
| Rules or facts | `swipl kb/legalin.pl`, then queries; `make test` | Prolog console |
| The demo | `make run` | http://localhost:8080 |

## How a request flows

```
ProfileForm (web/src/features/profile)
  → keRequest()            builds the API.md request body
  → api.evaluasi()         web/src/api/client.ts, the only place that calls fetch
  → POST /api/evaluasi     server/api.pl routes it
  → profil_dari_json/5     server/json_io.pl validates it and makes case facts
  → evaluasi_json/4        server/hasil.pl loads the facts and calls the rules
  → status/4, penjelasan/3 kb/rules/, kb/explain.pl decide and explain
  → result dict            server/hasil.pl, JSON back to the browser
  → ResultsView            web/src/features/results shows the ledger
```

Every layer only calls the one below it. If you find yourself writing a status decision in `server/` or `web/`, it belongs in `kb/rules/` instead.

## Recipes

### A new document (for example a new PB UMKU)

Owners: A (facts), B (rules), C (display). Agree on it first; it changes the fact count.

1. **A:** add the source to `docs/sources.csv`, then `sumber/3` in `kb/sources.pl`, then the facts in `kb/domain/` (`pb_umku/4`, …). Follow DATABASE.md, "Changing the data".
2. **A:** add `dokumen/3` and `butuh_info/2` rows in `kb/domain/ui.pl` (constraint C10).
3. **B:** if no existing `wajib_karena/3` clause covers it, add one in `kb/rules/` and a step text in `kb/explain.pl`.
4. **C:** nothing, in most cases. The API lists every `dokumen/3` row and the UI groups by `kategori`. A new category needs a label in `web/src/features/results/format.ts` (`LABEL_KATEGORI`) and a place in `KATEGORI_URUTAN` in `web/src/api/types.ts`, plus `urutan_kategori/1` in `server/hasil.pl`.
5. Update the counts (DATABASE.md "Size", `tests/check_register.pl`) and tell the team that proposal Table 6 changes.
6. Run `make test`, `make register`, `make test-web`.

### A new yes/no question

1. **A/B:** add `pertanyaan(Atribut, Teks, Penjelasan)` in `kb/domain/ui.pl` and use the attribute in the rules and in `butuh_info/2`.
2. **C:** nothing. The form shows every question from `GET /api/pertanyaan` (except `pilih_kbli`, which the KBLI picker handles), and the API accepts every attribute that has a `pertanyaan/3` row. If the question needs a citation in "Lengkapi data", add a clause to `sumber_info/4` in `server/hasil.pl`.

### A new kind of reason (`alasan[].jenis`)

1. **B:** produce it from `penjelasan/3` as `rantai(Jenis, Kode, Steps)`.
2. **C:** add a heading for it to `LABEL_JENIS_ALASAN` in `web/src/features/results/format.ts`, and the value to the `jenis` list in API.md.

### A new API endpoint

See [server/README.md](../server/README.md), "Adding an endpoint".

### A new shared UI component

See [web/README.md](../web/README.md), "Adding a shared component". Describe it in DESIGN_SYSTEM.md first.

### Changing the API contract

Change, in the same branch: `docs/API.md`, `server/`, `web/src/api/types.ts`, the mock data in `web/src/api/mock/`, and the tests in `tests/test_api.pl` and `web/src/**/*.test.ts*`. A field rename that misses one of these shows up as a TypeScript error or a failing test, not in the demo.

## Tests

| Suite | File | What it guards |
| --- | --- | --- |
| KB integrity | `tests/test_kb_integrity.pl` | Constraints C1 to C14 on the facts |
| Rules | `tests/test_rules.pl` | Regression cases for the reasoning rules: steadfast `status/4`, halal and shared-building per activity, explanation sources and wording |
| Competency questions | `tests/cq_queries.pl` | One query per CQ (owner B); `make cq` |
| Test cases | `tests/test_cases.pl`, data in `tests/cases.pl` | The 24 cases TC-01 to TC-24: status of all 15 documents, API path equal to `status/4`, expected citations, complete explanations, 10 identical runs, clean working memory; `make test-cases` |
| Evaluation | `tests/evaluate.pl` | Not a test: prints accuracy, confusion matrix, error types, explanation checks, consistency, and time (`make eval`, results in `docs/EVALUATION.md`) |
| API | `tests/test_api.pl` | Routing, validation, error codes, response shapes, (with rules loaded) the API.md example, and static files in demo mode |
| Frontend | `web/src/**/*.test.ts(x)` | Components, form state, client error handling, the main flows with mock data |

`tests/test_api.pl` runs in both rule modes. Tests marked `condition(mode_aturan(aktif))` only run when `kb/rules/` is loaded.

## Before you open a pull request

1. `make test` and `make register` (CLAUDE.md, section 5).
2. `make lint` and `make test-web` if you touched `web/`.
3. Docs updated in the same branch (CLAUDE.md, section 4).
4. One branch per task; someone else reviews before it merges into `main`.
