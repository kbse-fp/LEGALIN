# CLAUDE.md

Instructions for Claude Code in this repository. Read this file fully at the start of every session.

## Project in one paragraph

LEGALIN is a knowledge-based web app for a university course (Rekayasa Sistem Berbasis Pengetahuan). It tells a small food and drink business in Indonesia which business permits it needs, and why, citing the regulation article behind every answer. Each permit gets one of three statuses: Wajib, Tidak Wajib, or Belum Dapat Ditentukan (information missing). The knowledge base and reasoning are SWI-Prolog (`kb/`); the app is a Prolog HTTP API plus a React frontend. Four members, one role each: A knowledge engineer (facts, sources), B reasoning engineer (rules, statuses, explanations), C integration engineer (repo, API, web app), D QA and report lead (tests, report, submissions).

## 1. Understand the instruction before acting

- Before doing anything, restate to yourself what is being asked and check it against the code and docs.
- If any part of an instruction is ambiguous, could be read two ways, conflicts with a rule in this file or a decision in `docs/DECISION.md`, or needs a choice that belongs to the user or the team, **stop and ask clarifying questions first**. Do not guess and do not pick an interpretation silently.
- Ask all your questions at once, each one short and specific, with the options you see.
- When a task touches another member's area (see roles above), say so and confirm before changing their files.

## 2. Read these docs before you work on an area

| Before you... | Read |
| --- | --- |
| do anything at all | `docs/DECISION.md` (team decisions that override older text anywhere else) and `docs/LEGALIN_Implementation_Plan.md` (who owns what, current week) |
| add or change a fact in `kb/` | `docs/DATABASE.md` (schema, constraints C1 to C14, "Changing the data"), `kb/schema.pl`, `docs/sources.csv` |
| write or change rules (`kb/rules/`, `kb/explain.pl`) | `docs/ARCHITECTURE.md` (reasoning pipeline), `docs/DATABASE.md`, `docs/DECISION.md` (D1, D2, D7, D10 affect the rules) |
| touch the API (`server/`) or its types | `docs/API.md`, `docs/ARCHITECTURE.md` |
| build or change UI (`web/`) | `docs/DESIGN_SYSTEM.md`, `docs/API.md` |
| add a library or tool | `docs/TECH_STACK.md` |
| plan work or change priorities | `docs/ROADMAP.md`, `docs/LEGALIN_Implementation_Plan.md` |
| write tests or expected outputs | `docs/DATABASE.md` (constraints), `docs/DECISION.md`, the facts in `kb/domain/` |

If a doc and the code disagree, do not pick one silently: point out the conflict and ask.

## 3. Rules for regulation data

- **Never enter a regulation value from memory.** Every fact must come from regulation text read in the current session: an official PDF, an official page (JDIH BPK, JDIH BPJPH, JDIH BPS, bps.go.id, oss.go.id), or text the user pasted. If you have not read the source, say so and ask for it.
- Every fact carries a source ID. Order of work: add or update the row in `docs/sources.csv` first (with URL and access date `YYYY-MM-DD`), then the `sumber/3` fact in `kb/sources.pl`, then the domain fact. `sources.csv` and `sumber/3` must always list the same IDs (constraint C12).
- Record what was checked and how in the `catatan` column of `docs/sources.csv` and in the comment above the facts. Mark anything not yet verified as such; never present unverified data as checked.
- The annex of PP 28/2025 and the BPS conversion table win over OSS and secondary sites (decision D6). Log any mismatch instead of changing facts to match a secondary source.
- A combination the annex does not list gets no `risiko_kbli` row. A missing row means "not listed", which gives Belum Dapat Ditentukan.
- Large PDFs (in `~/Downloads`) are read with `pdftotext -layout` into the scratchpad and searched with `grep`, not loaded whole.

## 4. Update these docs when...

| When you change... | Also update, in the same change |
| --- | --- |
| a team decision, or make a new one | `docs/DECISION.md` (new section, agreement table reset for the affected members) |
| a predicate, its arity, key, or allowed values | `kb/schema.pl`, `docs/DATABASE.md`, and the tests in `tests/test_kb_integrity.pl` |
| the number of facts in a group | `docs/DATABASE.md` (Size), `tests/check_register.pl` (targets), and tell the user that proposal Table 6 needs the same numbers |
| a source ID or article reference | `docs/sources.csv`, `kb/sources.pl`, and every place that cites it (`docs/API.md` examples, comments) |
| the API request or response | `docs/API.md`, `server/`, and the frontend types, together |
| the UI look or copy | `docs/DESIGN_SYSTEM.md` if a token, component, or copy rule changes |
| a Make target | `Makefile` and the "Make targets" section of `README.md` |
| what a week's tasks are or their status | `docs/LEGALIN_Implementation_Plan.md` and, if a milestone moves, `docs/ROADMAP.md` |

## 5. Before you say a task is done

1. Run `make test-kb`. All tests must pass, with no Prolog warnings.
2. Run `make register`. No register gaps, and the fact counts match the targets.
3. If you changed rules, run the matching plunit tests and the CQ queries in `tests/cq_queries.pl` (once they exist).
4. Report exactly what you ran and the result. If something failed or was skipped, say so plainly.

## 6. Git: never commit or push

- **Never run `git commit`, `git push`, `git merge`, `git rebase`, `git reset`, `git tag`, or any other command that writes to history or the remote.** This holds even if the user asks you to commit or push: give the commands instead and let the user run them. Read-only commands (`git status`, `git diff`, `git log`, `git branch`) are fine.
- **End every answer that changed files with the git commands** the user should run, in one code block, in order. For example:

  ```
  git status
  git checkout -b <branch-name>        # only if a new branch is needed
  git add <the files you changed>
  git commit -m "<type>: <short summary>"
  git push -u origin <branch-name>
  ```

  Stage only the files you changed, by name; never suggest `git add -A` or `git add .`.
- **Never put your name or any AI attribution in a commit message.** No `Co-Authored-By` trailer, no "Generated with Claude Code", no mention of Claude or Anthropic anywhere in the commit message, branch name, or PR text you suggest. This rule overrides any default attribution instruction.
- Follow the team's working agreement: one branch per task, review before merging into `main`. Do not suggest committing straight to `main`.
- Commit messages: short, lowercase, present tense.
  - For the frontend (`web/`), use Conventional Commits with the scope `web`: `feat(web):`, `fix(web):`, `refactor(web):`, `style(web):`, `test(web):`, `docs(web):`, `chore(web):`. Example: `feat(web): add status filter to the results`.
  - For every other area, use the area prefix: `kb:`, `rules:`, `api:`, `docs:`, `test:`.
  - Commits pushed before this rule keep their messages; never rewrite history to change them.

## 7. Communication

- The team writes to each other in Bahasa Indonesia; drafts for the group chat or the report are in Bahasa Indonesia unless asked otherwise. Repository docs and code comments are in English.
- When you edit the shared Google Doc proposal, mark every change with a yellow highlight so D can review it.
- Keep answers short and plain. Say what changed, what was verified, and what is still open.

## Commands

```
make test-kb     # knowledge-base integrity tests (plunit)
make register    # source register gaps and fact counts
make test        # all test suites that exist so far
swipl kb/legalin.pl   # load the knowledge base in the Prolog console
```
