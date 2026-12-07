# LEGALIN shortcuts. See the "Make targets" section of README.md.

SWIPL ?= swipl
NPM   ?= npm
PORT  ?= 8080

.PHONY: test test-kb test-rules test-api register web-install web build lint test-web api run

## Run every Prolog test suite that exists so far.
test: test-kb test-rules test-api

## Knowledge-base integrity constraints C1 to C14 (plunit).
test-kb:
	$(SWIPL) -g run_tests -t halt tests/test_kb_integrity.pl

## Reasoning rule regression tests (plunit).
test-rules:
	$(SWIPL) -g run_tests -t halt tests/test_rules.pl

## HTTP API tests: routing, validation, errors, response shapes (plunit).
test-api:
	$(SWIPL) -g run_tests -t halt tests/test_api.pl

## Progress report: source register gaps and fact counts (never fails).
register:
	$(SWIPL) tests/check_register.pl

## Start the API server on PORT (default 8080).
api:
	$(SWIPL) server/main.pl --port=$(PORT)

## Build the frontend, then serve it and the API from one Prolog process.
run: build
	$(SWIPL) server/main.pl --port=$(PORT) --static=web/dist

## Install the exact frontend dependencies from web/package-lock.json.
web-install:
	$(NPM) --prefix web ci

## Start the Vite dev server on port 5173 (proxies /api to port 8080).
web:
	$(NPM) --prefix web run dev

## Build the frontend into web/dist.
build:
	$(NPM) --prefix web run build

## Lint and format-check the frontend.
lint:
	$(NPM) --prefix web run lint

## Run the frontend tests.
test-web:
	$(NPM) --prefix web test
