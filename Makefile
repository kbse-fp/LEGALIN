# LEGALIN shortcuts. Knowledge-base targets work now; the app targets
# (api, web, build, run, lint, test-web) are placeholders until the
# server/ and web/ folders exist (owner: C).

SWIPL ?= swipl
PORT  ?= 8080

.PHONY: test test-kb register api web build run lint test-web

## Run every test suite that exists so far.
test: test-kb

## Knowledge-base integrity constraints C1 to C14 (plunit).
test-kb:
	$(SWIPL) -g run_tests -t halt tests/test_kb_integrity.pl

## Progress report: source register gaps and fact counts (never fails).
register:
	$(SWIPL) tests/check_register.pl

api web build run lint test-web:
	@echo "make $@: not implemented yet (needs server/ and web/, owner C)"; exit 1
