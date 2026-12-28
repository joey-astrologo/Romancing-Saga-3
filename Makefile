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

.PHONY: census clean-review second-suite
census: accounting
	@$(PYTHON) -B -m tools.review.census

clean-review: repack
	@$(PYTHON) -B -m tools.review.repro

second-suite: repack
	@$(PYTHON) -B -m tools.review.repro --full

.PHONY: region-check
region-check: match
	@$(PYTHON) -B -m tools.review.core_checks

.PHONY: native-review
native-review: integration region-check
	@$(PYTHON) -B -m tools.review.native

.PHONY: resource-review
resource-review: discover integration
	@$(PYTHON) -B -m tools.review.limits
	@$(PYTHON) -B -m tools.review.residual

.PHONY: source-review
source-review:
	@$(PYTHON) -B -m tools.review.source

.PHONY: routine-review
routine-review: source-review integration spc
	@$(PYTHON) -B -m tools.review.routines

.PHONY: memory-review
memory-review: source-review discover integration
	@$(PYTHON) -B -m tools.review.memory

.PHONY: schema-review workshop
schema-review: routine-review memory-review repack
	@$(PYTHON) -B -m tools.review.schemas

workshop: repack
	@$(PYTHON) -B -m tools.review.workshop

.PHONY: gameplay-review
gameplay-review: schema-review
	@$(PYTHON) -B -m tools.review.gameplay

.PHONY: exchange cross-core animation-review
exchange: match
	@$(PYTHON) -B -m tools.review.exchange

cross-core: exchange region-check
	@$(PYTHON) -B -m tools.review.platforms

animation-review: match
	@$(PYTHON) -B -m tools.review.animation

.PHONY: ci
ci: test source-review docs-check

.PHONY: docs-check
docs-check:
	@$(PYTHON) -B -m tools.review.guides

# The core regression must already be current. Reuse verified controller inputs.
.PHONY: review
review: docs-check census native-review resource-review gameplay-review workshop cross-core animation-review clean-review
	@$(PYTHON) -B -m tools.review.gate
