PYTHON ?= python3
export ROM MESEN_BIN

.PHONY: match verify progress smoke analyze survey opening interrupts controls actions vm dialogue menus field characters combat persistence special story reach discover integration accounting edit-proof test test-data regression check-files
match verify progress smoke analyze survey opening interrupts controls actions vm dialogue menus field characters combat persistence special story reach discover integration accounting edit-proof:
	@$(PYTHON) -B -m tools.build $@

test: check-files
	@$(PYTHON) -B -m unittest discover -s tests -v

check-files:
	@$(PYTHON) -B -m tools.check_files

test-data:
	@$(PYTHON) -B -m unittest discover -s tests/events -v

regression: test test-data
	@PYTHONPATH=. $(PYTHON) -B tests/opcodes.py
	@$(PYTHON) -B -m tools.build regression
	@$(PYTHON) -B tests/rebuild.py

.PHONY: extract inspect repack resource-proof
extract inspect repack resource-proof: match
	@$(PYTHON) -B -m tools.resources $@ $(if $(FAMILY),--family "$(FAMILY)")

.PHONY: scripts
scripts: match
	@$(PYTHON) -B -m tools.events.symbolic

.PHONY: spc
spc: match
	@$(PYTHON) -B -m tools.resources.audio_checks
