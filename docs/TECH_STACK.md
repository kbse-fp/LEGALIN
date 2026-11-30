# Tech Stack

LEGALIN runs on two technologies: SWI-Prolog for everything on the server (knowledge base, reasoning, API, tests) and React with Vite for the browser. The stack is kept small on purpose, so that all four members can understand every part, as the course requires.

## Summary

| Area | Choice | Version policy |
| --- | --- | --- |
| Knowledge representation and reasoning | SWI-Prolog | 9.x stable, 9.2 or newer; whole team on the same minor version |
| HTTP API | SWI-Prolog HTTP libraries | Bundled with SWI-Prolog |
| Prolog tests | plunit | Bundled with SWI-Prolog |
| Frontend framework | React | 19.x |
| Build tool and dev server | Vite with `@vitejs/plugin-react` | Latest stable major at setup; locked in `package-lock.json` |
| Language (frontend) | TypeScript | 5.x, `strict: true` |
| Styling | Plain CSS with custom properties and CSS Modules | Built into Vite |
| Icons | lucide-react | Latest; locked |
| Fonts | Plus Jakarta Sans, Source Serif 4, self-hosted through Fontsource | Locked |
| Frontend tests | Vitest and React Testing Library | Latest; locked |
| Linting and formatting | ESLint and Prettier | Latest; locked |
| Runtime for frontend tooling | Node.js | 22 LTS or newer |
| Task runner | GNU Make | Any recent version |
| Version control | Git and GitHub | n/a |

"Locked" means the exact version is fixed in `package-lock.json`, which is committed. Always run `npm ci`, not `npm install`, after pulling, so everyone gets the same versions.

## Server side: SWI-Prolog

### Why Prolog

The knowledge in this project is a set of regulations shaped like "if these conditions hold, this obligation applies," and every conclusion must trace back to an article. Horn clauses express that directly, and Prolog's built-in backward chaining, unification, and negation as failure provide the inference engine. Writing the same logic in a general-purpose language would mean building a rule engine first.

### Libraries used

| Library | Purpose |
| --- | --- |
| `library(http/thread_httpd)` | Multi-threaded HTTP server |
| `library(http/http_dispatch)` | Routing (`http_handler/3`) |
| `library(http/http_json)` | Reading JSON bodies as dicts and replying with JSON |
| `library(http/http_files)` | Serving `web/dist` in demo mode |
| `library(http/http_log)` | Request logging |
| `library(main)` and `library(optparse)` or `argv_options/3` | Command-line options such as `--port` |
| `library(plunit)` | Unit and integration tests |
| `library(apply)`, `library(lists)`, `library(aggregate)` | `maplist`, `member`, `findall`/`aggregate_all` helpers |

No third-party Prolog packs are needed.

### Conventions

- Predicate, atom, and variable names follow the proposal: Indonesian snake_case predicates (`wajib_karena/3`), atoms for enumerated values (`menengah_rendah`), and KBLI codes as quoted atoms (`'56102'`) so leading zeros and lookups behave consistently.
- Dates are `date(Y, M, D)` terms. Standard order of terms compares them correctly, so `Tgl @> Akhir` works.
- Money is an integer number of rupiah. Floats are never used for amounts.
- Every fact that comes from a regulation ends with a source ID that exists in `sumber/3`.

## Client side: React and Vite

### Why React with Vite

The results page is interactive: expandable reason chains, follow-up questions that appear only when needed, and a side-by-side comparison. React's component model fits that, and Vite gives a fast dev server with a built-in proxy to the Prolog API. Several team members already know React, which lowers the risk for a five-week project.

### Why TypeScript

The API returns nested results (documents, statuses, reasons, references). TypeScript types in `web/src/api/types.ts` mirror API.md exactly, so a mismatch between the frontend and the API shows up as a compile error rather than a blank screen during the demo.

### Why plain CSS with tokens instead of a UI kit or Tailwind

The design system is small and specific (see DESIGN_SYSTEM.md). CSS custom properties in `tokens.css` hold every color, size, and spacing value, and CSS Modules keep component styles scoped. This adds no dependency and keeps the visual identity under the team's control instead of a kit's defaults.

### Packages

| Package | Kind | Purpose |
| --- | --- | --- |
| `react`, `react-dom` | dependency | UI |
| `lucide-react` | dependency | Icons for statuses and actions |
| `@fontsource-variable/plus-jakarta-sans` | dependency | Interface typeface |
| `@fontsource-variable/source-serif-4` | dependency | Typeface for regulation citations |
| `vite`, `@vitejs/plugin-react` | dev | Build and dev server |
| `typescript` | dev | Type checking |
| `vitest`, `@testing-library/react`, `@testing-library/user-event`, `jsdom` | dev | Component tests |
| `eslint`, `prettier` and their React/TypeScript configs | dev | Code quality |

Anything not on this list needs agreement at a Monday call before it is added. Every new dependency is one more thing each member must be able to explain.

### Vite proxy

`web/vite.config.ts`:

```ts
import { defineConfig } from "vite";
import react from "@vitejs/plugin-react";

export default defineConfig({
  plugins: [react()],
  server: {
    port: 5173,
    proxy: { "/api": "http://localhost:8080" },
  },
});
```

## What is deliberately not in the stack

| Not used | Reason |
| --- | --- |
| A database (SQLite, PostgreSQL) | The knowledge base is the data store; no accounts or saved history are in scope. See DATABASE.md. |
| Authentication | LEGALIN is a public information tool with no user data to protect between sessions. See API.md. |
| A graph database (Neo4j) | Considered and rejected; reasoning would need a hand-built rule layer. |
| An LLM in the reasoning path | The course rejects LLM-only systems, and conclusions must be reproducible and traceable to articles. |
| A global state library (Redux, Zustand) | One profile and one result per page; `useReducer` is enough. |
| Docker | Optional. Installing SWI-Prolog and Node.js directly is simpler for the team; a Dockerfile can be added later as a "Could" item in the roadmap. |

## Fallback

If the SWI-Prolog HTTP server causes problems that block the demo, the fallback from the risk register applies: a small FastAPI (Python) service calls `swipl` as a subprocess for each request and returns the same JSON, so the frontend does not change. This is a contingency, not the plan.

## Upgrading

- Upgrade SWI-Prolog or any npm package only on a branch, with `make test` and `make test-web` passing, and announce it in the group chat.
- After the week 16 code freeze, no upgrades.
