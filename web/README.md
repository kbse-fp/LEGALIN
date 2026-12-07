# LEGALIN web

The React frontend of LEGALIN. It collects a business profile, sends it to the Prolog API, and shows each document's status with its reason chain.

Read these first:

- [docs/DESIGN_SYSTEM.md](../docs/DESIGN_SYSTEM.md): colours, type, spacing, components, and copy rules. Every visual decision comes from there.
- [docs/API.md](../docs/API.md): the request and response shapes. `src/api/types.ts` mirrors it.
- [docs/ARCHITECTURE.md](../docs/ARCHITECTURE.md): where the frontend sits and how it talks to the server.
- [docs/TECH_STACK.md](../docs/TECH_STACK.md): which packages are allowed. A new package needs team agreement.

## Running

Requires Node.js 22 or newer.

```bash
cd web
npm ci            # install the exact versions from package-lock.json
npm run dev       # http://localhost:5173, /api is proxied to http://localhost:8080
npm run dev:mock  # the same, with example data instead of the Prolog server
```

From the repository root, `make web`, `make build`, `make lint`, and `make test-web` do the same.

## Scripts

| Script               | What it does                                                          |
| -------------------- | --------------------------------------------------------------------- |
| `npm run dev`        | Dev server with hot reload on port 5173                               |
| `npm run dev:mock`   | Dev server using `src/api/mock/` instead of the API (`.env.mock`)     |
| `npm run build`      | Type-checks, then builds into `dist/` (served by Prolog in demo mode) |
| `npm run preview`    | Serves the built `dist/` locally                                      |
| `npm run typecheck`  | TypeScript only, no build                                             |
| `npm test`           | Runs every test once (Vitest + React Testing Library)                 |
| `npm run test:watch` | Re-runs tests on save                                                 |
| `npm run lint`       | ESLint, then a Prettier format check                                  |
| `npm run format`     | Rewrites files with Prettier                                          |

## Folder layout

```
web/
├── index.html              # page shell, lang="id"
├── ASSETS.md               # source and licence of every image (add a row before adding one)
├── public/                 # files copied as-is: favicon, images/ (photos, ilustrasi/)
├── src/
│   ├── main.tsx            # entry: fonts, global styles, mounts <App/>
│   ├── App.tsx             # root: picks the page from the URL hash, holds shared state
│   ├── pages/              # HomePage, CheckPage, ComparePage: compose the features
│   ├── api/
│   │   ├── types.ts        #   mirrors API.md
│   │   ├── client.ts       #   the only module that calls fetch; picks HTTP or mock
│   │   ├── errors.ts       #   ApiError (message ready to show)
│   │   └── mock/           #   example data for dev:mock and tests
│   ├── components/         # shared components from DESIGN_SYSTEM.md, one folder each:
│   │                       #   AppShell (header, column footer), Band, BingkaiAplikasi,
│   │                       #   Button, Callout, Field, MoneyInput, PageHeader,
│   │                       #   StatusStamp, Stepper, TriStateQuestion
│   ├── features/           # one folder per screen area, each with an index.ts
│   │   ├── intro/          #   home page bands: opening, step cards, how it works, statuses, coverage, basis
│   │   ├── profile/        #   Wizard (steps/), MulaiCepat, RingkasanProfil, ProfileForm, LengkapiData, state
│   │   ├── results/        #   result sheet, status filter, ledger, reasons, infoKurang.ts
│   │   └── compare/        #   two profiles side by side and the change list
│   ├── hooks/              # useRequest, usePemeriksaan (the check), useRute (#/, #/periksa, #/bandingkan)
│   ├── styles/
│   │   ├── tokens.css      # design tokens, copied from DESIGN_SYSTEM.md
│   │   └── global.css      # reset, base type, focus ring, reduced motion
│   └── test/setup.ts       # runs before every test file
└── vite.config.ts          # dev server, /api proxy, test settings
```

## Conventions

**Pages.** A page in `pages/` lays out features and shared components and passes state down; it holds no business logic. Add a page by adding a hash to `hooks/useRute.ts`, a component in `pages/`, and a menu item in `App.tsx`.

**Layers.** `features/` may import from `components/`, `hooks/`, and `api/`, and from another feature only through that feature's `index.ts`. `components/` never imports from `features/` and never calls the API: shared components only receive props. Only `api/client.ts` calls `fetch`.

**State.** `App.tsx` holds the profile (`useReducer` with `profilReducer`) and the result. The reducer and the request builder (`keRequest`) are plain functions in `features/profile/profileState.ts`, so they are tested without React. There is no global store (TECH_STACK.md).

**Linking results to the form.** Field ids come from `features/profile/fieldIds.ts`. A missing item in the results (`info_kurang[].atribut`) maps to a field with `fieldUntukAtribut`, and "Isi sekarang" focuses it with `fokusField`.

**One folder per component.**

```
components/StatusStamp/
├── StatusStamp.tsx          # the component, named export
├── StatusStamp.module.css   # scoped styles
├── StatusStamp.test.tsx     # tests next to the code
└── index.ts                 # re-exports the public parts
```

Export it from `components/index.ts` so features can write `import { StatusStamp } from "../../components"`.

**Styling.** Use the CSS variables from `tokens.css` for colour, type, spacing, radius, and shadow; never a raw hex value. Fixed sizes that DESIGN_SYSTEM.md names (44 px touch targets, the 400 px form column, 3 px callout rules) are written as literals. If a value is missing, add it to DESIGN_SYSTEM.md first, then to `tokens.css`. Media queries use the literal breakpoints `640px` and `960px`.

**Types.** `strict` TypeScript. Types for API data live in `src/api/types.ts` and follow API.md field names exactly (Indonesian snake_case, such as `info_kurang`). Change API.md, `server/`, and `types.ts` together.

**Copy.** All interface text is in Bahasa Indonesia, sentence case, and addresses the user as "Anda". Follow the copy table in DESIGN_SYSTEM.md. Code, comments, and this README are in English.

**Accessibility.** Status is never shown by colour alone, icons are `aria-hidden`, every input has a label, and the whole flow works by keyboard.

**Tests.** Test what the user sees: query by role or text, not by class name. Every new component gets at least one test.

## Adding a shared component

1. Check that DESIGN_SYSTEM.md describes it. If not, add it there first.
2. Create the folder under `src/components/` with the four files above.
3. Export it from `src/components/index.ts`.
4. Run `npm run lint` and `npm test`.
