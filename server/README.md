# LEGALIN API server

The HTTP API of LEGALIN, written in SWI-Prolog. It loads the knowledge base and rules from `kb/`, answers the JSON requests in [docs/API.md](../docs/API.md), and in demo mode also serves the built frontend.

Read first: [docs/API.md](../docs/API.md) (the contract) and [docs/ARCHITECTURE.md](../docs/ARCHITECTURE.md) (the layers and the request lifecycle).

## Running

From the repository root:

```bash
make api                     # API on http://localhost:8080/api
make api PORT=9090           # another port
make run                     # builds web/, then serves UI and API on http://localhost:8080
make test-api                # HTTP tests (tests/test_api.pl)
```

Without `make`:

```bash
swipl server/main.pl --port=8080
swipl server/main.pl --port=8080 --static=web/dist
swipl -g run_tests -t halt tests/test_api.pl
```

The server prints its rule mode when it starts:

```
LEGALIN API berjalan di http://localhost:8080/api (aturan: aktif)
```

- **aktif**: `kb/rules/` is loaded, and `/api/evaluasi` and `/api/bandingkan` run the rules.
- **stub**: the rules are not loaded (for example on a branch without `kb/rules/`). The two reasoning endpoints answer with the example in `stub/evaluasi.json`, which is copied from API.md. The reference endpoints still read the real knowledge base. `/api/health` reports the mode, so nobody mistakes the example for a real answer.

## Modules

Each layer only calls the one below it (ARCHITECTURE.md, "Layers"). The server never decides a status itself: every status and reason comes from `status/4` and `penjelasan/3` in the rules.

| File | Responsibility |
| --- | --- |
| `main.pl` | Entry point. Sets the `legalin` path alias to the repository root, loads `kb/legalin.pl`, reads `--port` and `--static`, starts the server, and waits. |
| `api.pl` | One prefix handler on `/api/`. Routes by path and method, enforces the 16 KB body limit, and turns every error into the JSON body from API.md. |
| `json_io.pl` | Validates a request profile and converts it to case facts (`kbli_pengguna/3`, `modal/2`, `omzet/2`, `jawaban/3`, `tanggal_periksa/1`). `null` never becomes a fact. |
| `hasil.pl` | Loads the case facts inside `setup_call_cleanup/3`, asks the rules for every document, and builds the result dict: scales, activities, documents with reasons and missing information, and the summary. Also the compare result and stub mode. |
| `referensi.pl` | `GET /api/health`, `/api/kbli`, `/api/pertanyaan`, `/api/sumber/{id}`. Reads URLs and access dates from `docs/sources.csv`. Decides the rule mode. |
| `errors.pl` | `gagal/3` throws an `api_error/4`; `error_ke_json/3` turns it into the status and body. Unknown exceptions become a 500, and their details go only to the server log. |
| `stub/evaluasi.json` | The example result from API.md, used in stub mode. |

## Conventions

- **Errors.** Never reply with an error by hand; call `gagal(Kode, Pesan, Field)`. `Pesan` is plain Bahasa Indonesia that tells the user what to fix, and `Field` is the JSON path (`"kegiatan[0].kode"`, `"sesudah.modal"`) or `null`. The HTTP status comes from the code (table in `errors.pl`, which matches API.md "Errors").
- **Working memory.** Case facts are `thread_local` (kb/case.pl), and each request gets a fresh profile ID from `id_kasus/1`. Always load them inside `setup_call_cleanup/3` so they are cleared even when evaluation throws.
- **No legal conclusions here.** Text in `hasil.pl` only wraps values from the knowledge base (labels, rupiah formatting, dates). A rule or a regulation value belongs in `kb/`.
- **Calling the knowledge base.** KB and rule predicates live in module `user`, so server modules call them as `user:status(...)`.
- **SWI-Prolog versions.** Tested on SWI-Prolog 11.0.1. JSON is loaded from `library(json)` when it exists (version 10 and newer) and from `library(http/json)` otherwise (version 9).

## Adding an endpoint

1. Describe it in API.md first: path, method, request, response, errors.
2. Add a clause to `endpoint/2` in `api.pl` (path segments and method) and a matching `layani/2` clause.
3. Put the work in the module it belongs to (`referensi.pl` for reference data, `hasil.pl` for reasoning results). `layani/2` stays short.
4. Add the TypeScript types to `web/src/api/types.ts` and the call to `web/src/api/client.ts` and `mock/mockApi.ts`.
5. Add tests to `tests/test_api.pl` for the success case and every error code.
6. Run `make test-api` and `make test-web`.
