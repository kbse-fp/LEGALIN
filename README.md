# LEGALIN

**Aplikasi Web Berbasis Pengetahuan untuk Menentukan Kewajiban Perizinan Berusaha UMKM Makanan dan Minuman**

LEGALIN is a knowledge-based web application that tells a micro, small, or medium food and beverage business (UMKM) which business licensing documents it must have under Indonesia's risk-based licensing regime (PP 28/2025), and explains why. Every conclusion comes with the rule that produced it and the regulation article behind that rule.

Final project for EF234505 Rekayasa Sistem Berbasis Pengetahuan (Knowledge-Based System Engineering), Departemen Teknik Informatika, Institut Teknologi Sepuluh Nopember, 2026.

> LEGALIN is a decision-support tool. It does not replace OSS or an official consultation with the local DPMPTSP.

## Team

| Name | NRP |
| --- | --- |
| Acquirell Kriswanto | 5025241035 |
| Muhammad Quthbi Danish Abqori | 5025241036 |
| Dimas Setiaji | 5025241056 |
| Isabella Sienna Sulisthio | 5025241199 |

Lecturer: Shintami Chusnul Hidayati, S.Kom., M.Sc., Ph.D.

## What it does

Given a business profile (KBLI code, capital, annual sales, a few yes/no answers, and a check date), LEGALIN:

- Maps a KBLI 2025 code to the KBLI 2020 code used in Lampiran I of PP 28/2025, asking a follow-up question when one new code covers several old ones.
- Determines the business scale (PP 7/2021) and the risk level of each activity (PP 28/2025, Lampiran I).
- Lists the required licensing documents and when the business may start operating.
- Checks basic requirements (KKPR, environmental approval, PBG, SLF), supporting permits (PB UMKU such as SLHS, Label HSP, SPP-IRT), and the halal certification schedule on the check date.
- Gives every document one of three statuses:
  - **Wajib**: a rule requires it.
  - **Tidak Wajib**: all needed information is known and no rule requires it.
  - **Belum Dapat Ditentukan**: information is missing, and LEGALIN names what to fill in.
- Compares two profiles side by side (what-if), for example before and after the business grows.

## How it works

The knowledge base and rules are written in SWI-Prolog as Horn clauses. A small HTTP server in the same Prolog process exposes a JSON API. The React frontend collects the business profile, calls the API, and shows the results with their explanation chains.

```
Browser (React + Vite)  ──JSON over HTTP──▶  SWI-Prolog HTTP server  ──▶  rules  ──▶  knowledge base
```

See [ARCHITECTURE.md](docs/ARCHITECTURE.md) for the full picture.

## Prerequisites

| Tool | Version | Used for |
| --- | --- | --- |
| SWI-Prolog | 9.x stable, 9.2 or newer | Knowledge base, reasoning, API server, tests |
| Node.js | 22 LTS or newer | Building and running the frontend |
| npm | Comes with Node.js | Frontend dependencies |
| make | Any recent version | Shortcuts for common commands |
| Git | Any recent version | Version control |

All four team members should install the same SWI-Prolog minor version. Record it in the table above once the team has agreed.

### Installing SWI-Prolog

- **Ubuntu/Debian:**
  ```bash
  sudo apt-add-repository ppa:swi-prolog/stable
  sudo apt update
  sudo apt install swi-prolog
  ```
- **macOS (Homebrew):** `brew install swi-prolog`
- **Windows:** download the stable installer from the SWI-Prolog website and tick "Add swipl to the system PATH" during setup. Install `make` through Git for Windows, MSYS2, or WSL, or run the commands in the Makefile by hand.

Check the install:

```bash
swipl --version
node --version
```

## Installation

```bash
git clone <repository-url> legalin
cd legalin
make web-install   # or: cd web && npm ci
```

There is no database to create and nothing to configure for a local run. The knowledge base is loaded from `kb/` when the server starts.

## Running the application

### Development (two terminals)

```bash
# Terminal 1: API server on http://localhost:8080
make api

# Terminal 2: frontend with hot reload on http://localhost:5173
make web
```

Open http://localhost:5173. The Vite dev server forwards every `/api` request to port 8080, so the browser never makes a cross-origin call.

To work on the frontend without the Prolog server, run `cd web && npm run dev:mock`: the app then uses example data from `web/src/api/mock/`.

Until `kb/rules/` is loaded, the API runs in **stub mode**: `/api/evaluasi` returns the example from API.md and `/api/health` reports `"mode_aturan": "stub"`. The reference endpoints (`/api/kbli`, `/api/pertanyaan`, `/api/sumber/{id}`) always read the real knowledge base. See [server/README.md](server/README.md).

### Demo build (one process)

```bash
make build   # builds the frontend into web/dist
make run     # starts the Prolog server, which serves web/dist and the API on port 8080
```

Open http://localhost:8080. Use this mode for the class demo.

### Changing the port

```bash
make api PORT=9090
```

If you change the API port during development, set the same port in `web/vite.config.ts` under `server.proxy`.

## Querying the knowledge base directly

You can ask questions in the Prolog console without the web app:

```bash
swipl kb/legalin.pl
```

```prolog
?- skala_modal(200000000, S).
S = mikro.

?- risiko_kbli('56102', mikro, R, Ref).
R = menengah_rendah, Ref = lamp_IL_14.

?- load_case(w, [kbli_pengguna(w, kbli2020, '56102'), modal(w, 200000000),
                 tanggal_periksa(date(2026, 12, 14))]),
   status(w, nib, Status, Alasan).
Status = wajib, Alasan = [aturan(lamp_IL_14, via_risiko('56102', menengah_rendah))].

?- penjelasan(w, nib, Langkah).   % the reason chain, step by step, with sources

?- clear_case(w).
```

`tests/cq_queries.pl` contains one query per competency question (`make cq`), and `tests/cases.pl` holds the 24 test cases with their expected outputs (`tests/cases.md`).

## Testing

```bash
make test       # all Prolog tests: KB integrity, rules, the 24 test cases
make test-web   # frontend tests (Vitest)
make lint       # ESLint and Prettier check on the frontend
```

Every rule change must ship with its test, and `make test` must pass before a branch merges into `main`.

## Make targets

| Target | What it does |
| --- | --- |
| `make api` | Starts the API server on `PORT` (default 8080) |
| `make web-install` | Installs the exact frontend dependencies (`npm ci` in `web/`) |
| `make web` | Starts the Vite dev server on port 5173 |
| `make build` | Builds the frontend into `web/dist` |
| `make run` | Serves `web/dist` and the API from one Prolog process |
| `make test` | Runs every Prolog check: `test-kb`, `test-rules`, `test-cases`, `test-api`, and `cq` |
| `make test-kb` | Runs only the knowledge base integrity tests |
| `make test-rules` | Runs only the reasoning rule regression tests |
| `make test-cases` | Runs only the 24 test cases (TC-01 to TC-24): statuses, API path, citations, consistency |
| `make test-api` | Runs only the HTTP API tests (starts the server on a free port) |
| `make cq` | Runs the eight competency question queries |
| `make eval` | Prints the evaluation report (accuracy, confusion matrix, error types, explanations, consistency, time) |
| `make register` | Prints source register gaps and fact counts |
| `make test-web` | Runs the frontend tests |
| `make lint` | Lints and format-checks the frontend |

## Repository layout

```
legalin/
├── kb/
│   ├── legalin.pl         # loads the whole knowledge base and rules
│   ├── schema.pl          # predicate signatures and allowed values
│   ├── case.pl            # thread-local case facts (one business profile)
│   ├── domain/            # facts from the regulations
│   ├── sources.pl         # sumber/3: regulation references
│   ├── rules/             # scale, activity mapping, risk, obligations, halal, status
│   └── explain.pl         # explanation chain from wajib_karena/3
├── server/
│   ├── main.pl            # entry point, options, static file serving
│   ├── api.pl             # routes and handlers
│   ├── json_io.pl         # request validation, JSON to case facts
│   ├── hasil.pl           # runs the rules, builds the result JSON
│   ├── referensi.pl       # KBLI list, questions, sources, health
│   ├── errors.pl          # the API error term and its JSON body
│   └── stub/              # example answer used until kb/rules/ is loaded
├── web/                   # React + Vite frontend
├── tests/                 # plunit suites, cases.pl and cases.md, cq_queries.pl, evaluate.pl
├── docs/                  # project documentation and sources.csv
├── Makefile
└── README.md
```

## Documentation

| File | Contents |
| --- | --- |
| [DECISION.md](docs/DECISION.md) | Team decisions on how the regulations are read (D1 to D12) |
| [LEGALIN_Implementation_Plan.md](docs/LEGALIN_Implementation_Plan.md) | Weekly tasks per member and the submission checklist |
| [DEMO.md](docs/DEMO.md) | Demo script: five cases, what to click, what to say, and the traces |
| [ARCHITECTURE.md](docs/ARCHITECTURE.md) | Components, layers, modules, and how they communicate |
| [TECH_STACK.md](docs/TECH_STACK.md) | Technologies, versions, and technical decisions |
| [DATABASE.md](docs/DATABASE.md) | Knowledge base schema, relationships, constraints, and indexing |
| [API.md](docs/API.md) | Endpoints, request and response formats, errors |
| [DESIGN_SYSTEM.md](docs/DESIGN_SYSTEM.md) | Colors, typography, spacing, components, and copy rules |
| [ROADMAP.md](docs/ROADMAP.md) | Phases, milestones, priorities, and ownership |
| [DEVELOPMENT.md](docs/DEVELOPMENT.md) | How to extend the app: recipes for a new document, question, endpoint, or component |
| [server/README.md](server/README.md) | API server modules, running, and testing |
| [web/README.md](web/README.md) | Frontend layout, conventions, and scripts |
| `docs/sources.csv` | Source register: every reference ID with its document, article, URL, and access date |

## Knowledge sources

| Document | Articles / Sections (`kb/sources.pl`) | Used for |
| --- | --- | --- |
| PP 28/2025 on Penyelenggaraan Perizinan Berusaha Berbasis Risiko | Pasal 12 dan 13, Pasal 130–133, Lampiran I.L No. 13–19 & 22–24, Lampiran I.F No. 57, 68, 78, Lampiran II | Risk levels, licensing documents, basic requirements & shared-building exemption, PB UMKU |
| PP 7/2021 | Pasal 35 ayat (3)–(5) | Business scale thresholds from capital and annual sales |
| Tabel Konversi KBLI 2020-2025 (BPS 2026) *(companion to Peraturan BPS 7/2025)* | hlm. 197–198, 327–328, 393–394 | KBLI 2025 titles and mapping (`konversi_kbli/3`) to Lampiran I (KBLI 2020) codes |
| PP 42/2024 sebagaimana diubah dengan PP 40/2026 | Pasal 160 ayat (1), (1a), dan (2) | Halal certification phase-in by business scale (medium/large ended 17 October 2024; UMK and KBLI 56 food/drink service products end 17 October 2028) |
| Peraturan BPOM 4/2024 | Pasal 3 ayat (1)–(3), Pasal 4 ayat (1) | SPP-IRT for home-industry processed food, and its exemptions (decision D11) |

All 27 source IDs are registered in [`kb/sources.pl`](kb/sources.pl) and [`docs/sources.csv`](docs/sources.csv) with their official URLs and verification dates.

