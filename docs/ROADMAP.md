# Roadmap

LEGALIN goes from proposal to final submission in five course weeks (13 to 17), built by four people with one role each. This roadmap shows the phases, the milestone that closes each phase, what gets built in what priority, and who owns it. Day-to-day tasks per member live in `LEGALIN_Implementation_Plan.md`; this file is the higher-level view.

## Team and roles

| Role | Member | Owns |
| --- | --- | --- |
| A, Knowledge engineer | _assign_ | Regulation sources, domain facts, source register, fact audits |
| B, Reasoning engineer | _assign_ | Rules, three-status engine, explanation chain, what-if logic |
| C, Integration engineer | _assign_ | Repository, API server, React app, demo build |
| D, QA and report lead | _assign_ | Test cases, evaluation, submissions, report assembly |

Team: Acquirell Kriswanto, Muhammad Quthbi Danish Abqori, Dimas Setiaji, Isabella Sienna Sulisthio. Write one name per role. Backups: A and B cover each other, as do C and D.

## Calendar

| Course week | Dates | Course submission |
| --- | --- | --- |
| 13 | 16 to 22 Nov 2026 | 01 Proposal |
| 14 | 23 to 29 Nov 2026 | 02 Model & Build |
| 15 | 30 Nov to 6 Dec 2026 | 03 Test & Evaluate (part 1) |
| 16 | 7 to 13 Dec 2026 | 03 Test & Evaluate (part 2) |
| 17 | 14 to 20 Dec 2026 | 04 Present & Submit |

The dates follow the implementation plan's assumption that week 13 started on 16 November. If the course calendar differs, change this table only; everything else in this file is keyed to week numbers.

## Status as of 14 December 2026

Week 17. M0 to M2 are met in the repository: 151 facts with sources, the rules with the three statuses and explanations, the API and the web app served by `make run`, and all 24 test cases passing in plunit (`make test`). For M3, the evaluation is measured (`make eval`, `docs/EVALUATION.md`: 360 of 360 document decisions, 0 dangerous errors, consistent in 10 runs); the manual trace check and the report chapters are still open. For M4, the demo script is in `docs/DEMO.md`; the report PDF, slides, backup video, rehearsals, and the submission remain. Decisions D11 and D12 (2026-12-14) wait for the team's agreement.

## Status as of 30 November 2026

Phase 0 is mostly done. The proposal covers the problem, the knowledge sources, eight competency questions, the representation design, and 119 facts. Still open in Phase 0: the halal date update, two gaps in `status/4`, the source register's URLs and access dates, the repository, the API contract, and the test case list. Phase 0 must close before Phase 1 work starts in earnest.

## Phases

```mermaid
flowchart LR
    P0["Phase 0<br/>Foundation<br/>week 13"] --> P1["Phase 1<br/>Knowledge and reasoning core<br/>week 14"]
    P1 --> P2["Phase 2<br/>Working product<br/>week 15"]
    P2 --> P3["Phase 3<br/>Evaluate and document<br/>week 16"]
    P3 --> P4["Phase 4<br/>Deliver<br/>week 17"]
    P4 -.-> P5["Beyond the course"]
```

| Phase | Week | Goal | Closes with |
| --- | --- | --- | --- |
| 0. Foundation | 13 | Agree on what to build, from which sources, in what structure | M0 |
| 1. Knowledge and reasoning core | 14 | Every competency question answerable in the Prolog console, with reasons | M1 |
| 2. Working product | 15 | The web app runs end to end and the full test suite runs | M2 |
| 3. Evaluate and document | 16 | Frozen code, measured results, full report draft | M3 |
| 4. Deliver | 17 | Final report, demo, and submission | M4 |

## Milestones

Each milestone is checked at the Sunday gate. A milestone is met only when every criterion holds.

| Milestone | Week | Acceptance criteria | Accountable |
| --- | --- | --- | --- |
| **M0 Proposal accepted and foundation ready** | 13 | Proposal submitted with the corrected halal schedule; source register lists every reference ID with URL and access date; repo has the agreed layout and `make test` runs; API.md agreed by B and C; 24 test cases listed with inputs | D |
| **M1 Reasoning core complete** | 14 | 110 or more facts loaded, all with source IDs; all integrity constraints C1 to C13 pass; all eight CQ queries in `tests/cq_queries.pl` return the expected answers with reasons; five inference scenarios written up; submission 02 sent | B |
| **M2 End-to-end product** | 15 | `make run` serves the app on one port; a user can enter a profile, see all three statuses, expand reasons, and fill missing data; all 24 cases run in plunit with at least 20 passing; failures logged with owners | C |
| **M3 Code freeze and evaluation** | 16 | Rules frozen Thursday, code frozen Friday; accuracy, three-class confusion matrix, dangerous-error count, explanation validity, and consistency measured; every report chapter drafted; submission 03 sent | D |
| **M4 Final submission** | 17 | Report PDF with seven chapters; demo rehearsed twice with a backup video; every member can explain any part; final package submitted | D |

## Features and priorities

Priorities use MoSCoW. "Must" items are needed to meet the course requirements; nothing in "Should" starts until every "Must" in the same phase is done.

### Must have

| ID | Feature | Phase | Owner | Covers |
| --- | --- | --- | --- | --- |
| F01 | Domain facts from the five regulations, 110 or more, each with a source ID | 1 | A | KB size target |
| F02 | Source register `docs/sources.csv` in sync with `sumber/3` | 0 | A | Traceable sources |
| F03 | Scale from capital (risk) and from sales (halal) | 1 | B | CQ1 |
| F04 | KBLI 2025 to Lampiran I mapping, with the follow-up question for split codes | 1 | B | CQ7 |
| F05 | Risk per activity, and "not listed" handling for missing KBLI and scale rows | 1 | B | CQ2 |
| F06 | Licensing documents and start-of-operation condition per risk level | 1 | B | CQ3 |
| F07 | Basic requirements with the shared-building exception | 1 | B | CQ5 |
| F08 | Supporting permits, fixed and conditional | 1 | B | CQ5 |
| F09 | Halal obligation on the check date, with the 2028 UMK phase-in | 1 | B | CQ6 |
| F10 | Merging obligations across several activities | 1 | B | CQ4 |
| F11 | Three-status engine with the relevance filter for missing information | 1 | B | CQ8 |
| F12 | Explanation chain with citations for every status | 1 | B | Explainability |
| F13 | Knowledge base integrity tests C1 to C13 | 1 | A, with D | Quality |
| F14 | API: `health`, `kbli`, `pertanyaan`, `evaluasi`, with the error format | 2 | C | Implementation |
| F15 | Profile form: KBLI picker, money inputs, tri-state questions, check date | 2 | C | Implementation |
| F16 | Results ledger with stamps, reason chains, and missing-data callouts | 2 | C | Explainability |
| F17 | 24 test cases and 8 CQ queries in plunit | 2 | D | Test target |
| F18 | Demo build served from one Prolog process | 2 | C | Demo |
| F19 | Evaluation metrics and failure analysis | 3 | D | Evaluation |

### Should have

| ID | Feature | Phase | Owner | Why |
| --- | --- | --- | --- | --- |
| F20 | What-if comparison: `POST /api/bandingkan` and the compare view | 2 | B (logic), C (UI) | Fifth inference scenario; strong demo moment |
| F21 | Source details on click (`GET /api/sumber/{id}`) | 2 | C | Lets graders follow any citation |
| F22 | Consistency test: each case run 10 times with identical output | 2 | D | Feeds the evaluation |
| F23 | Print stylesheet for the results | 3 | C | Owners can take the list to DPMPTSP |

### Could have

| ID | Feature | Owner | Note |
| --- | --- | --- | --- |
| F24 | KBLI search by everyday words ("bakso", "kopi", "katering") | A, C | Needs a small synonym fact table |
| F25 | Dockerfile for a one-command setup | C | Only if someone on the team already uses Docker |
| F26 | Download results as PDF | C | Print to PDF covers most of this |

### Won't have in this course

- User accounts, login, or saved history.
- Sectors other than food and beverage, and businesses selling alcohol as their main activity (bars, nightclubs).
- Checking a location against regional spatial plans (RDTR); KKPR stays "needs local verification".
- Integration with OSS.
- English interface and dark mode.

These go to Chapter 7 of the report as future work.

## Ownership across phases

| Phase | A, Knowledge | B, Reasoning | C, Integration | D, QA and report |
| --- | --- | --- | --- | --- |
| 0 | Sources, register, halal fix | Schema, `status/4` fixes | Repo, API contract | Proposal, test case list |
| 1 | F01, F13 | F03 to F12 | API stub, form skeleton | Fixed-input tests, Chapter 1 |
| 2 | Expected outputs for annex-based cases, Chapter 2 | F20 logic, fixing failures | F14 to F16, F18, F20 UI, F21 | F17, F22, bug list |
| 3 | Chapter 3, trace checks | Rules frozen, Chapter 5 | Code frozen, README, Chapter 4 | F19, Chapter 6 |
| 4 | Final fact audit | Demo traces | Demo script, slides, video | Chapter 7, final package |

Every member must be able to explain the whole system at the demo, so each Thursday one member walks the others through their part.

## Critical path

```mermaid
flowchart LR
    S[Sources and register] --> F[Domain facts]
    F --> R[Rules and status engine]
    R --> X[Explanation chain]
    C0[API contract] --> API[API server]
    X --> API
    C0 --> UI[React app]
    API --> E2E[End-to-end demo]
    UI --> E2E
    R --> T[Test suite]
    E2E --> T
    T --> EV[Evaluation]
    EV --> REP[Report]
    REP --> SUB[Submission]
```

The API contract (API.md) is what lets C build the frontend in parallel with B's rules. If the contract changes, B and C agree on it first and update API.md and `types.ts` in the same pull request.

The two slowest links are fact entry (A, week 14) and wiring the API to the engine (C, week 15). The fallbacks for both are in the implementation plan's risk table.

## Beyond the course

Ideas for after week 17, in rough order of value:

1. More sectors, starting with other tourism-sector activities in Lampiran I.L.
2. Saved profiles with reminders when a phase-in date approaches, which would need the SQLite option in DATABASE.md.
3. A check that flags knowledge base facts whose regulation has been amended since the access date.
4. Deep links from each required document to the matching OSS page.
5. An English interface for foreign-owned food businesses.

## Changing this roadmap

- Moving a feature between priorities or phases is decided at a Monday call and noted in the group chat.
- After the week 13 gate, new features go to "Could have" or "Beyond the course", never to "Must have".
- After the week 16 freeze, the roadmap is closed. Only fixes for failing tests go in.
