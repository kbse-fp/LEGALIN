# LEGALIN: Implementation Plan & Milestones

Last updated: 14 December 2026

## Overview

The group takes LEGALIN (Aplikasi Web Berbasis Pengetahuan untuk Menentukan Kewajiban Perizinan Berusaha UMKM Makanan dan Minuman) from proposal to final submission in five weeks: proposal by Sunday 22 November, final package by Sunday 20 December 2026. Each week ends with a gate the whole team checks on Sunday evening.

Assumptions: weeks run Monday to Sunday, with week 13 = 16 to 22 November. Shift the dates if your course calendar differs. Scope and stack follow the proposal: SWI-Prolog with a web API, food and beverage UMKM, PP 28/2025.

The team knows Prolog basics from class, so week 13 includes a short refresher before rule writing starts in week 14. Members are labelled A to D below. The team is Acquirell Kriswanto, Muhammad Quthbi Danish Abqori, Dimas Setiaji, and Isabella Sienna Sulisthio; write each name next to a letter in the roles table.

| Week | Dates | A · Knowledge | B · Reasoning | C · Integration | D · QA and report | Gate |
| --- | --- | --- | --- | --- | --- | --- |
| 13 | 16 to 22 Nov | Collect 5 sources; start source register | Predicate schema; explanation design | Repo and run script; API contract draft | Finalize proposal; 24 test cases listed | Proposal submitted, repo and sources ready |
| 14 | 23 to 29 Nov | Enter 110+ facts; cross-check 5 KBLI | All rules and explanation chain; 8 CQs in console | API stub; UI form started | Fixed-case plunit; draft Ch 1 | Submission 02 sent, 8 CQs answer with traces |
| 15 | 30 Nov to 6 Dec | Ground truth for TCs; draft Ch 2 | What-if, JSON reasons; fix test failures | API wired to engine; UI groups and trace | 24 tests in plunit; bug list | Demo runs end to end, 20+ of 24 tests pass |
| 16 | 7 to 13 Dec | Draft Ch 3 with B; finish Ch 2 | Rules frozen Thu; draft Ch 5 | Code frozen Fri; draft Ch 4, README | Metrics, failures; draft Ch 6 | Code frozen, every chapter drafted, submission 03 sent |
| 17 | 14 to 20 Dec | Final fact audit; rehearse | Demo case traces; rehearse | Demo script, slides; backup video | Merge report, Ch 7; submit package | **Final submission: demo, code, knowledge base, report** |

## Roles

Each member owns one part of the system and one or more report chapters, and backs up one other member if they fall behind.

| Member | Role | Owns in the system | Report chapters | Backs up |
| --- | --- | --- | --- | --- |
| A | Knowledge engineer | Source register, all domain facts, final fact audit | Ch 2, Ch 3 (lead) | B |
| B | Reasoning engineer | Rules, data-completeness checks, explanation chain | Ch 5, Ch 3 (support) | A |
| C | Integration engineer | Repo, web API, web UI, run script, demo | Ch 4 | D |
| D | QA and report lead | Test cases, evaluation, submissions, report assembly | Ch 1, Ch 6, Ch 7 | C |

The course requires every member to understand the whole system, so each Thursday one member walks the others through their part.

## Week 13 (16 to 22 Nov): proposal and setup

Gate: proposal submitted, repo running, all five sources downloaded and logged, predicate schema agreed by the whole team.

- [x] **A:** Download PP 28/2025 with Lampiran I and II, PP 7/2021, Peraturan BPS 7/2025, PP 42/2024, and Peraturan BPOM 22/2018 from official sites (JDIH, BPS, BPJPH).
- [x] **A:** Check the PB articles in PP 28/2025 (now cited as Pasal 12, 128, and 130 to 133).
- [x] **A:** Find the food and beverage rows in Lampiran I.L and I.F and list the codes in scope (13 codes, proposal Table 3).
- [x] **B:** Define the predicate schema (proposal Table 5).
- [x] **B:** Explanation design: reasons travel inside `wajib_karena/3` terms instead of a separate meta-interpreter (proposal sections 5f and 5h).
- [x] **D:** Fill in names and NRP in the proposal.
- [x] **A:** Finish the source register `docs/sources.csv`. Reference IDs such as `lamp_IL_14` exist; each still needs a URL and an access date. (Done: `make register` shows no gaps.)
- [x] **A:** Update the halal schedule. The UMK phase-in for food and beverages now ends 17 October 2028 (amendment to PP 42/2024, reported as PP 40/2026; confirm on JDIH). Fix the background, Table 1, the `jadwal_halal` facts, and the trace example in section 5h. (KB side done: `jadwal_halal`, `jadwal_halal_jasa`, D1. Proposal text not checked here.)
- [x] **A:** Check the KBLI 2025 mapping (Table 4) against the BPS conversion table published in April 2026. (Done: D4.)
- [x] **B:** Close two gaps in `status/4`: use `kombinasi_tidak_tercantum/3` to give "Belum Dapat Ditentukan", and list `pilih_kbli`, sales, and `produk_wajib_halal` in `butuh_info/2`. (Done: `kb/rules/status.pl`.)
- [x] **C:** Create the GitHub repo with the structure in the repository section, a README skeleton, and `make test` running an empty plunit suite. (Done.)
- [x] **C:** Draft `docs/api-contract.md`: request JSON for a business profile, response JSON with three status groups and a reason chain. (Done as `docs/API.md`.)
- [x] **D:** List the 24 test cases with inputs in `tests/cases.md`, including a micro warung checked on 22 November 2026 (halal not yet required) and on 18 October 2028 (required). (Done 2026-12-14: `tests/cases.md`, data in `tests/cases.pl`; TC-01 and TC-02 are the warung on 22 November 2026 and 18 October 2028.)
- [ ] **D:** Apply A's and B's fixes to the proposal and submit it by Sunday.
- [ ] **Everyone:** Prolog refresher, about 3 hours: `findall`/`setof`, `assertz`/`retract`, negation as failure. C also tries `http_json` with a hello-world endpoint.

Sunday check: B walks through the fixed `status/4` rules, and A confirms the halal update before D submits.

## Week 14 (23 to 29 Nov): model and build

Gate: at least 110 facts with source IDs, all rules written, all eight CQs answered in the Prolog console with a trace, and course submission 02 sent.

- [x] **A:** Enter the domain facts as Prolog files by Wednesday, starting from the 119 listed in proposal Table 6: KBLI codes, `konversi_kbli`, `risiko_kbli`, `pb_umku` and `pb_umku_bersyarat`, `ambang_skala`, `izin_risiko`, `persyaratan_dasar`, `jadwal_halal`, `sumber`. Type every value from the regulation text, never from memory or an AI tool. (Done: 151 facts, D9.)
- [x] **A:** Cross-check the risk level of at least 5 KBLI codes against OSS or kbli.co.id. Log any mismatch with both sources. (Done: comments in `kb/domain/risiko.pl`, D6.)
- [x] **B:** Implement the rules from proposal section 5f in this order: scale (capital for risk, sales for halal), KBLI mapping with the split question, risk, PB documents, operational status, basic requirements with the shared-building exception, PB UMKU, halal by date. (Done: `kb/rules/`.)
- [x] **B:** Implement `status/4` and `info_kurang/3` for the three statuses, with the week 13 fixes included. (Done.)
- [x] **B:** Build the explanation chain: for each document, gather the reasons from `wajib_karena/3` and add the scale and risk steps with their `sumber/3` references, as in the proposal 5h example. (Done: `kb/explain.pl`.)
- [x] **B:** Save one console query per CQ in `tests/cq_queries.pl`, with its expected answer. (Done: `make cq`.)
- [x] **C:** API stub: `POST /api/evaluasi` returns a fixed response that matches the contract. Start the UI form: KBLI version and code, capital, annual sales, the yes/no questions (`jawaban/3`), check date.
- [x] **D:** Turn the annex-independent cases into plunit tests and draft Chapter 1 from the proposal. (Plunit part done 2026-12-14: `make test-cases`. Chapter 1 not checked here.)
- [ ] **D:** Package submission 02 (KB files, rules, a one-page note on the representation) and submit it.

Thursday check: A and B pick 10 random facts and verify them against the source register together.

## Week 15 (30 Nov to 6 Dec): integration and full test suite

Gate: the end-to-end demo runs with one command, all 24 tests run in plunit with at least 20 passing, and every failure is logged with an owner. The course lists test and evaluation submissions in weeks 15 and 16, so D checks what is due this week.

- [x] **C:** Wire the API to the engine: assert the profile, run inference, collect results and traces, and retract inside `setup_call_cleanup`. Reject invalid input with a reason. (Done on branch `web/frontend`; checked against branch `rules/reasoning-core`. The rules are now on `main`, so the API answers in mode `aktif`.)
- [x] **C:** UI shows the three groups (required, not required, undetermined), an expandable trace for each item, and a what-if view that compares two profiles.
- [x] **B:** Add the what-if predicate (the difference between two profiles) and convert reason chains into JSON-ready terms. (Done: `kb/rules/bandingkan.pl`, `server/hasil.pl`.)
- [x] **B:** Fix rule failures reported by D within one day. (Done 2026-12-14: TC-07 and TC-16, D12.)
- [x] **A:** Fill expected outputs for the annex-dependent cases (TC-01 to TC-06, TC-11 to TC-13, TC-21, TC-22), each with its source ID. (Drafted 2026-12-14 for all 24 cases from the facts and D1 to D12; A to review against the annex.)
- [ ] **A:** Draft Chapter 2.
- [x] **D:** Put all 24 cases in plunit and add a consistency test: each case runs 10 times and must give identical output. (Done 2026-12-14: `tests/test_cases.pl`, including the 10-run consistency check.)
- [x] **D:** Keep a bug list (case, symptom, owner, status) and review it at the Thursday call. (Failure analysis in `docs/EVALUATION.md`.)

Thursday walkthrough: one hour, each member explains their part to the other three.

## Week 16 (7 to 13 Dec): evaluation and full report draft

Gate: rules frozen Thursday, code frozen Friday, evaluation numbers final, every chapter drafted, and submission 03 sent.

- [x] **D:** Run the metrics on the frozen code: accuracy, the three-class confusion matrix, the count of "not required" answers that should have been required or undetermined, and consistency. (Done 2026-12-14: `make eval`, results in `docs/EVALUATION.md`.)
- [ ] **D and A:** Check every trace of the 24 cases by hand: right rule, right article. Record a valid or invalid mark per case.
- [ ] **D:** Write the failure analysis and limitations, draft Chapter 6, and package submission 03.
- [ ] **B:** Freeze the rules on Thursday. Draft Chapter 5 with the five inference scenarios and their real traces from the system.
- [ ] **A:** Draft Chapter 3 with B (concept map, predicates, fact counts per group, sample facts) and finish Chapter 2.
- [ ] **C:** Code freeze on Friday. Finish the README (install, run, test, example request) and draft Chapter 4 with the architecture diagram, API contract, and UI screenshots.
- [ ] **Everyone, weekend:** review the chapter assigned to you in the report plan and leave comments in the draft.

After the freeze, only fixes for failing tests go in, and each needs D's approval.

## Week 17 (14 to 20 Dec): final report, demo, and submission

Status on 14 December: the code, knowledge base, 24 test cases, evaluation (`docs/EVALUATION.md`), and demo script (`docs/DEMO.md`) are in the repository and `make test` passes. Still open: the manual trace check (D and A), agreement on D11 and D12 (everyone), the report merge and PDF, slides, backup video, rehearsals, and the submission.

Gate: the final package (demo, source code, knowledge base, report) is submitted before the course deadline.

- [ ] **D:** Merge all chapters by Tuesday. Write Chapter 7 and the reference list, format the report, and export the PDF by Thursday.
- [x] **C:** Write the demo script (5 cases covering all five scenarios, about 8 minutes) and the slides. Record a backup video of the full demo. (Script done 2026-12-14: `docs/DEMO.md`. Slides and backup video still open.)
- [x] **A:** Final fact audit: every fact has a source ID and an access date in the register. (Done 2026-12-14: all fact groups re-read against the PDFs, see `docs/EVALUATION.md`; one page citation corrected.)
- [x] **B:** Prepare a trace walkthrough for each demo case and list the reasoning questions the lecturer is likely to ask. (Done 2026-12-14: traces and likely questions in `docs/DEMO.md`.)
- [ ] **Everyone:** two full rehearsals. Any member must be able to explain any part, including the rules and the explanation chain.
- [ ] **D:** Submit the package and confirm every item in the submission checklist.

## Final report plan

The report follows the course's seven-chapter structure, written in Bahasa Indonesia, at roughly 30 pages. Page counts are suggestions; adjust them if the course sets a format. Each chapter maps to a rubric component, so the most pages go where the most marks are.

| Chapter | Owner | Reviewer | Contents | Pages | Draft by | Rubric component |
| --- | --- | --- | --- | --- | --- | --- |
| 1 Pendahuluan | D | C | Background, problem, research questions, goals, scope; reuse the proposal | 3 | Week 14 | Problem analysis (15%, with Ch 2) |
| 2 Akuisisi Pengetahuan | A | B | Sources, extraction steps, source register, interpretation decisions, KBLI conversion handling | 4 to 5 | Week 15 | Knowledge acquisition (15%, with Ch 1) |
| 3 Representasi Pengetahuan | A, with B | D | Concept map, predicates, fact counts per group, example facts, domain vs case split | 5 | Week 16 | Representation and design (25%, with Ch 4) |
| 4 Desain dan Implementasi | C | A | Architecture, API contract, UI, repo structure, how to run | 4 | Week 16 | Design (25%) and system implementation (15%) |
| 5 Penalaran | B | A | Rule list with IDs and sources, five scenarios with real traces, explanation chain, three-status mechanism | 6 | Week 16 | Reasoning (25%) |
| 6 Evaluasi dan Diskusi | D | C | Test design, results, metrics, failure analysis, limitations | 5 | Week 16 | Evaluation and explainability (15%) |
| 7 Kesimpulan dan Referensi | D | B | An answer to each research question, future work, reference list | 2 plus references | Week 17 | Supports all components |

Every number in the report comes from the source register or the test results, and every regulation is cited by article, the same way the knowledge base cites it.

## Repository and working agreements

C sets up this structure in week 13, and everyone works inside it from then on.

```
legalin/
├── kb/
│   ├── schema.pl        # predicate signatures and allowed values
│   ├── domain/          # kbli, konversi, risiko, skala, pb, pb_umku, halal
│   ├── sources.pl       # sumber/3
│   ├── rules/           # skala, risiko, kewajiban, status, halal, data
│   └── explain.pl       # explanation chain from wajib_karena/3
├── server/api.pl        # HTTP server and /api/evaluasi
├── web/                 # index.html, app.js, style.css
├── tests/               # cases.md, cq_queries.pl, plunit suites
├── docs/                # sources.csv, api-contract.md
├── report/              # chapter drafts and figures
├── Makefile             # make run, make test
└── README.md
```

- Daily check-in in the group chat: done yesterday, doing today, blocked by.
- Two 30-minute calls a week: Monday to plan, Thursday to check. The weekly gate is checked on Sunday evening.
- One branch per task. Another member reviews before it merges into `main`.
- Every fact carries a source ID from `docs/sources.csv`. No values from memory or AI tools.
- A rule change ships together with its test.
- A task is done when it is merged, the tests pass, and its owner can explain it.

## Risks and fallbacks

The two risks most likely to cost a week are slow fact entry from the annex and the web integration; both have a fallback that still meets every course target.

| Risk | Early sign | Fallback | Watches it |
| --- | --- | --- | --- |
| Fact entry from Lampiran I is slower than planned | Fewer than 60 facts by Wednesday of week 14 | Narrow to 8 KBLI codes and have B help enter facts; the total still clears 50 | A |
| SWI-Prolog HTTP integration stalls | API not wired to the engine by Wednesday of week 15 | FastAPI calling `swipl` as a subprocess, or a command-line demo | C |
| Prolog gaps slow rule writing | CQs not working in the console by Friday of week 14 | A pairs with B; the trace can drop to a list of rule IDs instead of a full tree | B |
| Annex codes don't match KBLI 2025 | Conversion returns one-to-many for a code in scope | Record the mapping as an assumption, check it in OSS, return "undetermined" | A |
| A member is unavailable | Two missed check-ins in a row | The backup in the roles table takes over that member's tasks | D |
| Scope creep | New sectors or features proposed after week 13 | Scope is frozen after week 13; ideas go into future work in Chapter 7 | D |
| A regulation changes mid-project | News of an amendment | Keep the access-dated version and mention the change under limitations | A |

## Final submission checklist

D ticks these in week 17; the first six are the course's required artifacts.

- [x] Source code with a README covering install, run, and test (Checked 2026-12-14.)
- [x] Knowledge base and rules (`kb/`) (Checked 2026-12-14.)
- [x] Knowledge sources: `docs/sources.csv` and the list of downloaded documents (Checked 2026-12-14.)
- [x] Query scenarios and test cases (`tests/`) (Checked 2026-12-14.)
- [ ] Report PDF with all seven chapters
- [ ] Slides, demo script, and backup video
- [x] Course targets met: 8 CQs (more than 5), 5 inference scenarios (more than 3), 24 test cases (more than 10), 110+ facts (at least 50) (Checked 2026-12-14.)
- [ ] Every member has rehearsed explaining the whole system
