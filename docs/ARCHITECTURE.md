# Architecture

LEGALIN is a two-tier web application: a React single-page app in the browser, and one SWI-Prolog process that holds the knowledge base, runs the reasoning, and serves a JSON API. There is no separate database. Each request loads one business profile into thread-local working memory, asks the rules for a status per document, returns the results with their reasons, and clears the profile.

## System overview

```mermaid
flowchart LR
    subgraph Browser
        UI[React app<br/>profile form, results, compare]
    end
    subgraph Prolog["SWI-Prolog process"]
        API[HTTP server<br/>server/api.pl]
        IO[JSON mapping<br/>server/json_io.pl]
        WM[(Working memory<br/>kb/case.pl, thread-local)]
        R[Rules<br/>kb/rules/*.pl]
        EX[Explanation<br/>kb/explain.pl]
        KB[(Domain facts<br/>kb/domain/*.pl, kb/sources.pl)]
    end
    UI -- "JSON over HTTP /api/*" --> API
    API --> IO
    IO -- "assert case facts" --> WM
    API -- "status/4 per document" --> R
    R --> WM
    R --> KB
    R --> EX
    EX --> KB
    API -- "JSON result" --> UI
```

## Layers

| Layer | Lives in | Responsibility | Talks to |
| --- | --- | --- | --- |
| Presentation | `web/src` | Collects the profile, validates input, shows statuses, reasons, and missing data; compares two profiles | API layer over HTTP |
| API | `server/` | Routes, request validation, JSON conversion, per-request working memory lifecycle, error responses, static files in demo mode | Reasoning layer through predicate calls |
| Reasoning | `kb/rules/`, `kb/explain.pl` | Scale, activity mapping, risk, obligations, halal timing, the three statuses, the explanation chain | Knowledge and working memory |
| Knowledge | `kb/domain/`, `kb/sources.pl` | Read-only facts taken from the regulations, each with a source ID | Nothing; it is only read |
| Working memory | `kb/case.pl` | The facts of the one business profile being evaluated | Written by the API layer, read by the rules |

Each layer only calls the one below it. The frontend never sees predicate names, and the rules never see JSON.

## Prolog modules

| File | Responsibility | Key predicates |
| --- | --- | --- |
| `kb/legalin.pl` | Loads every KB and rule file in the right order | `load_kb/0` |
| `kb/schema.pl` | Documents each predicate, its arguments, and allowed values; used by the integrity tests | `allowed/2` |
| `kb/case.pl` | Declares case facts as `thread_local`; loads and clears a profile | `load_case/2`, `clear_case/1`, `load_case_file/1` |
| `kb/domain/kbli.pl` | KBLI 2020 codes in Lampiran I and KBLI 2025 codes | `kbli/4` |
| `kb/domain/konversi.pl` | KBLI 2025 to Lampiran I mapping | `konversi_kbli/3` |
| `kb/domain/skala.pl` | Scale thresholds | `ambang_skala/3` |
| `kb/domain/risiko.pl` | Risk per KBLI and scale | `risiko_kbli/4` |
| `kb/domain/izin.pl` | Documents and start-of-operation conditions per risk level | `izin_risiko/2`, `mulai_operasi/2` |
| `kb/domain/pb_umku.pl` | Fixed and conditional supporting permits | `pb_umku/4`, `pb_umku_bersyarat/5` |
| `kb/domain/persyaratan_dasar.pl` | Basic requirements | `persyaratan_dasar/1` |
| `kb/domain/halal.pl` | Halal phase-in end dates per scale | `jadwal_halal/3` |
| `kb/domain/ui.pl` | Display names and question texts for the frontend | `dokumen/3`, `pertanyaan/3`, `butuh_info/2` |
| `kb/sources.pl` | Regulation references | `sumber/3` |
| `kb/rules/skala.pl` | Scale for risk (capital) and for halal (sales) | `skala_usaha/2`, `skala_kemudahan/2` |
| `kb/rules/kegiatan.pl` | Activity mapping, split question, unlisted combinations | `kegiatan/2`, `kombinasi_tidak_tercantum/3` |
| `kb/rules/risiko.pl` | Risk per activity | `risiko_kegiatan/4` |
| `kb/rules/kewajiban.pl` | Every obligation rule and every exception | `wajib_karena/3`, `dikecualikan/3`, `bentuk_kkpr/3` |
| `kb/rules/halal.pl` | Halal obligation by date | `wajib_karena/3` (halal clauses), `belum_berlaku/3` |
| `kb/rules/status.pl` | The three statuses | `diketahui/2`, `atribut_relevan/3`, `kondisi_relevan/3`, `info_kurang/3`, `status/4` |
| `kb/explain.pl` | Builds the step-by-step reason chain with references | `penjelasan/3` |
| `server/main.pl` | Entry point, command-line options (`--port`, `--static`), static files in demo mode | `main/0` |
| `server/api.pl` | One prefix handler on `/api/`: routing, method check, body size limit, JSON errors; static files in demo mode, 404 for anything else | `server_start/2`, `layani/2` |
| `server/json_io.pl` | Validates a request profile and converts it to case facts | `profil_dari_json/5` |
| `server/hasil.pl` | Loads the case, calls `status/4` and `penjelasan/3`, builds the result dict; stub answer when the rules are not loaded | `evaluasi_json/4`, `bandingkan_json/3` |
| `server/referensi.pl` | KBLI list, questions, sources (with URL and access date from `docs/sources.csv`), health, rule mode | `kbli_json/2`, `sumber_json/2`, `mode_aturan/1` |
| `server/errors.pl` | The `api_error/4` term and its JSON body | `gagal/3`, `error_ke_json/3` |

`wajib_karena/3` is declared `discontiguous` and `multifile` so that `kewajiban.pl` and `halal.pl` can both add clauses to it.

## Frontend modules

| Folder | Responsibility |
| --- | --- |
| `web/src/api/` | `client.ts` (fetch wrapper with error mapping), `errors.ts` (`ApiError`), `types.ts` (TypeScript types that mirror API.md), and `mock/` (example data for `npm run dev:mock` and tests) |
| `web/src/features/profile/` | The business profile form: KBLI picker, capital and sales inputs, yes/no/unknown questions, check date |
| `web/src/features/results/` | The results ledger: scale and risk summary, one row per document with its status, reason chain, and missing data |
| `web/src/features/compare/` | Two profiles side by side and the list of changed documents |
| `web/src/components/` | Shared components from DESIGN_SYSTEM.md (app shell, status stamp, button, field, money input, tri-state question, callout) |
| `web/src/pages/` | The three pages (Beranda, Pemeriksaan, Bandingkan); each composes features and shared components |
| `web/src/hooks/` | `useRequest` (one API call at a time, latest result wins), `usePemeriksaan` (profile, current step, result of the check), `useRute` (hash routing: `#/`, `#/periksa`, `#/bandingkan`) |
| `web/src/features/intro/` | The home page bands: the opening with a picture of a real result, how it works, the three statuses, coverage, and the legal basis |
| `web/src/styles/` | `tokens.css` with the design tokens, and global styles |

State stays local to each feature with `useReducer`. There is no global store and no router library: `App.tsx` reads the page from the URL hash and holds the only shared state, the reference data and the check (`usePemeriksaan`), so the profile and result survive moving between pages.

## Request lifecycle: evaluating one profile

```mermaid
sequenceDiagram
    participant U as User
    participant W as React app
    participant H as HTTP handler
    participant J as json_io
    participant C as case.pl
    participant S as status/4 + explain
    U->>W: Fills profile, presses "Periksa kewajiban"
    W->>W: Client-side validation
    W->>H: POST /api/evaluasi (JSON)
    H->>J: profil_dari_json(Dict, Id, Prefix, Facts, Tanggal)
    alt invalid input
        J-->>H: error(validation, Field)
        H-->>W: 400 with error code and field
    else valid
        H->>C: setup_call_cleanup(load_case(Id, Facts), evaluate, clear_case(Id))
        loop each document in dokumen/3
            C->>S: status(Id, Doc, Status, Alasan)
            S->>S: penjelasan(Id, Doc, Steps)
        end
        H->>H: evaluasi_json/4 builds the result dict (server/hasil.pl)
        H-->>W: 200 with statuses and reason chains
    end
    W-->>U: Results ledger
```

`setup_call_cleanup/3` guarantees the case facts are removed even when evaluation throws an error.

## Reasoning pipeline

The rules run in the order the proposal describes. Each step uses only facts produced by the steps before it.

1. **Activity mapping** (`kegiatan/2`): a KBLI 2020 code passes through. A KBLI 2025 code with pattern `satu_satu` maps directly; one with pattern `pecah` maps only after the user answers `pilih_kbli`.
2. **Scale** (`skala_usaha/2` from capital for risk; `skala_kemudahan/2` from sales for halal).
3. **Risk** (`risiko_kegiatan/4`), or `kombinasi_tidak_tercantum/3` when Lampiran I has no row for that KBLI and scale.
4. **Obligations** (`wajib_karena/3`): one clause per kind of obligation (risk-based PB, fixed PB UMKU, conditional PB UMKU, basic requirements, halal), each returning a reason term with its source ID. Exceptions come from `dikecualikan/3`.
5. **Status** (`status/4`): Wajib if any `wajib_karena/3` proves; otherwise Belum Dapat Ditentukan if `info_kurang/3` is non-empty (counting only attributes relevant to the profile's activities) or the combination is unlisted; otherwise Tidak Wajib.
6. **Explanation** (`penjelasan/3`): turns the reason terms into ordered steps (scale, risk, rule) and attaches each step's `sumber/3` reference.

For a business with several activities, step 4 runs per activity and the API merges the results: a document appears once, with every reason that requires it.

## Concurrency and isolation

The HTTP server uses a pool of worker threads (`library(http/thread_httpd)`), so two users can evaluate at the same time. Case predicates (`kbli_pengguna/3`, `modal/2`, `omzet/2`, `jawaban/3`, `tanggal_periksa/1`) are declared `thread_local`, which gives each worker thread its own copy. A request can only see its own profile, and the cleanup step empties it before the thread takes the next request.

Domain facts are loaded once at startup and never change while the server runs, so threads can read them without locks.

## Deployment views

| Mode | Processes | Ports | Use |
| --- | --- | --- | --- |
| Development | Vite dev server + Prolog API | 5173 (UI), 8080 (API) | Daily work; Vite proxies `/api` to 8080 |
| Demo | Prolog only, serving `web/dist` and the API | 8080 | Class demo and grading; one command, same origin |
| Console | `swipl kb/legalin.pl` | none | Testing rules and answering CQs directly |

Because the demo build serves the frontend and the API from the same origin, CORS is never needed.

## Cross-cutting concerns

- **Validation** happens twice: the frontend checks types and ranges for fast feedback; `json_io.pl` checks everything again, because the API must not trust the client.
- **Errors** are converted into the JSON error format in API.md by one `catch/3` around each handler. Stack traces are logged on the server and never sent to the browser.
- **Logging** uses `library(http/http_log)` to write one line per request to `logs/httpd.log`. Profiles are not logged.
- **Privacy**: nothing a user enters is stored after the response is sent.
- **Performance**: the knowledge base has a few hundred facts, so an evaluation should take well under 100 ms. The integrity and case tests report their timing, and the team investigates anything slower.

## Key design decisions

| Decision | Alternative considered | Reason |
| --- | --- | --- |
| SWI-Prolog for knowledge and reasoning | Neo4j with a custom rule layer | Inference, negation, and unification are built in; the grade weighs reasoning heavily |
| Reasons carried inside `wajib_karena/3` terms | Separate meta-interpreter | Simpler to test; each reason already holds its source ID |
| Thread-local working memory | One global set of case facts with unique IDs | Isolation by construction, with no risk of one request reading another's facts |
| No database | SQLite for saved profiles | No accounts or history are needed; less to build and secure; no personal data kept |
| Prolog serves the built frontend in demo mode | Separate static file server | One process and one port for the demo, and no CORS |
