PYTHON ?= python3
ROM ?= $(CURDIR)/private/roms/rs3-jp-v1.1.sfc
export ROM MESEN_BIN TRANSLATION_REFERENCE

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

# Reference work is opt-in and runs in an isolated historical source tree.
.PHONY: prepare-english-reference english-reference migration
prepare-english-reference:
	@$(PYTHON) -B -m english.audit.prepare stage

english-reference:
	@$(PYTHON) -B -m english.audit.history
	@$(PYTHON) -B -m english.audit.prepare reference

migration: english-reference
	@$(PYTHON) -B -m english.audit.prepare collect
	@$(PYTHON) -B -m english.audit.prepare trace early
	@$(PYTHON) -B -m english.audit.prepare trace bridge opening
	@$(PYTHON) -B -m english.audit.prepare trace middle
	@$(PYTHON) -B -m english.audit.prepare trace bridge
	@$(PYTHON) -B -m english.audit.prepare trace producers
	@$(PYTHON) -B -m english.audit.prepare trace branches
	@$(PYTHON) -B -m english.audit.index

.PHONY: mapping mapping-check mapping-play test-english
mapping: match
	@$(PYTHON) -B -m english.build mapping link

mapping-check: verify
	@$(PYTHON) -B -m english.build mapping compare

mapping-play: mapping-check
	@$(PYTHON) -B -m english.replay

test-english: check-files
	@$(PYTHON) -B -m unittest discover -s english/tests -v

.PHONY: english-import catalog-check renderer-probe
english-import: match
	@$(PYTHON) -B -m english.audit.modules
	@$(PYTHON) -B -m english.audit.scripts
	@$(PYTHON) -B -m english.catalog install

catalog-check: verify
	@$(PYTHON) -B -m english.catalog check

renderer-probe: catalog-check
	@$(PYTHON) -B -m english.audit.relocation

# Private diagnostic only. Contains identified historical control products.
.PHONY: english-plan english-candidate candidate-pilot
english-plan: renderer-probe
	@$(PYTHON) -B -m english.audit.prepare labels
	@$(PYTHON) -B -m english.audit.placement
	@$(PYTHON) -B -m english.audit.plan
	@$(PYTHON) -B -m english.audit.native
	@cmp translation/modules.json build/phase7/modules-plan.json
	@$(PYTHON) -B -m english.audit.resources
	@$(PYTHON) -B -m english.audit.army
	@$(PYTHON) -B -m english.audit.resources army
	@$(PYTHON) -B -m english.audit.hooks
	@cmp translation/hooks.json build/phase7/hooks.json
	@$(PYTHON) -B -m english.audit.techniques

	@$(PYTHON) -B -m english.audit.prepare rowan
	@$(PYTHON) -B -m english.audit.archives

	@$(PYTHON) -B -m english.audit.candidate views
	@$(PYTHON) -B -m english.audit.lettering

	@$(PYTHON) -B -m english.audit.candidate type
	@$(PYTHON) -B -m english.audit.partials

	@$(PYTHON) -B -m english.audit.candidate parts
	@$(PYTHON) -B -m english.audit.banners

	@$(PYTHON) -B -m english.audit.candidate banners
	@$(PYTHON) -B -m english.audit.windows

	@$(PYTHON) -B -m english.audit.candidate windows
	@$(PYTHON) -B -m english.audit.preview

	@$(PYTHON) -B -m english.audit.candidate preview
	@$(PYTHON) -B -m english.audit.panels

	@$(PYTHON) -B -m english.audit.candidate panels
	@$(PYTHON) -B -m english.audit.art

	@$(PYTHON) -B -m english.audit.candidate render
	@$(PYTHON) -B -m english.audit.bindings

	@$(PYTHON) -B -m english.audit.candidate bindings
	@$(PYTHON) -B -m english.audit.commands

	@$(PYTHON) -B -m english.audit.candidate commands
	@$(PYTHON) -B -m english.audit.controls

	@$(PYTHON) -B -m english.audit.candidate controls
	@$(PYTHON) -B -m english.audit.detail

	@$(PYTHON) -B -m english.audit.candidate legacy
	@$(PYTHON) -B -m english.audit.routes

	@$(PYTHON) -B -m english.audit.candidate routes
	@$(PYTHON) -B -m english.audit.directories

english-candidate: verify
	@$(PYTHON) -B -m english.audit.candidate

candidate-pilot: english-candidate
	@$(PYTHON) -B -m english.pilot_check candidate
	@$(PYTHON) -B -m english.pilot_edit candidate

.PHONY: english-art-reference
english-art-reference:
	@$(PYTHON) -B -m english.audit.prepare trace draw early
	@$(PYTHON) -B -m english.audit.prepare trace draw bridge opening
	@$(PYTHON) -B -m english.audit.prepare trace draw middle
	@$(PYTHON) -B -m english.audit.prepare trace draw bridge
	@$(PYTHON) -B -m english.audit.prepare trace draw producers
	@$(PYTHON) -B -m english.audit.prepare trace draw branches

.PHONY: english-resources english english-check english-fresh english-pilot
english-resources: english-candidate
	@$(PYTHON) -B -m english.audit.install

english: match
	@$(PYTHON) -B -m english.build english link
	@$(PYTHON) -B -m english.patch

english-fresh: match
	@$(PYTHON) -B -m english.build english fresh
	@$(PYTHON) -B -m english.patch

english-check: verify
	@$(PYTHON) -B -m english.build english compare

.PHONY: english-menus
english-menus: english-check
	@$(PYTHON) -B -m english.menu_checks

english-pilot: english-check
	@$(PYTHON) -B -m english.pilot_check english
	@$(PYTHON) -B -m english.pilot_edit english

.PHONY: english-repro
english-repro: english-check
	@$(PYTHON) -B -m english.reproduce

.PHONY: english-fixtures english-saves english-models english-battles english-endings english-business
english-fixtures:
	@$(PYTHON) -B -m english.fixtures

english-saves: english-check
	@$(PYTHON) -B -m english.exchange
	@$(PYTHON) -B -m english.custom
	@$(PYTHON) -B -m english.media

english-models: english-saves
	@$(PYTHON) -B -m english.scenarios
	@$(PYTHON) -B -m english.economy

english-battles: english-check
	@$(PYTHON) -B -m english.battles

english-endings: english-check english-fixtures
	@$(PYTHON) -B -m english.audit.prepare campaign endings
	@$(PYTHON) -B -m english.audit.prepare campaign instrument ending
	@$(PYTHON) -B -m english.audit.prepare scenes ship stories roll

english-business: english-check
	@$(PYTHON) -B -m english.audit.prepare campaign trading
	@$(PYTHON) -B -m english.audit.prepare campaign market
	@$(PYTHON) -B -m english.audit.prepare campaign coins
	@$(PYTHON) -B -m english.audit.prepare campaign grid
	@$(PYTHON) -B -m english.audit.prepare campaign instrument trade
	@$(PYTHON) -B -m english.audit.prepare campaign instrument panels
	@$(PYTHON) -B -m english.audit.prepare business

.PHONY: english-finale
english-finale: english-check
	@$(PYTHON) -B -m english.finale

.PHONY: english-journeys
english-journeys: english-check english-fixtures
	@$(PYTHON) -B -m english.trials
	@$(PYTHON) -B -m english.journeys

.PHONY: english-watch english-palace english-coverage
english-watch: english-saves
	@$(PYTHON) -B -m english.watch
	@$(PYTHON) -B -m english.positions

english-palace: english-check english-fixtures
	@$(PYTHON) -B -m english.palace

english-coverage: english-check accounting
	@$(PYTHON) -B -m english.audit.prepare consumer
	@$(PYTHON) -B -m english.coverage
	@$(PYTHON) -B -m english.audit.prepare systems
	@$(PYTHON) -B -m english.audit.residual

.PHONY: english-loanne
english-loanne: english-check english-fixtures
	@$(PYTHON) -B -m english.loanne

.PHONY: english-board english-accuracy english-patch english-editorial english-edits
english-board: english-check
	@$(PYTHON) -B -m english.board bundle

english-accuracy: english-board english-fixtures
	@$(PYTHON) -B -m english.board

english-patch: english-check
	@$(PYTHON) -B -m english.patch

english-editorial: english-coverage
	@$(PYTHON) -B -m english.audit.editorial

english-edits: english-saves
	@$(PYTHON) -B -m english.audit.edits

# Private one-time import. Run prepare-english-reference first, in a
# workspace with no prior reference. Keep the pinned checkout read-only.
.PHONY: english-bootstrap
english-bootstrap:
	@$(MAKE) migration english-import english-art-reference english-plan english-resources
	@$(MAKE) english english-check

.PHONY: english-illustrations english-gallery english-audit english-regression
english-illustrations: english-saves
	@$(PYTHON) -B -m english.audit.soldier
	@$(PYTHON) -B -m english.audit.pictures

english-gallery: english-illustrations english-journeys english-loanne english-watch english-business english-endings
	@$(PYTHON) -B -m english.audit.gallery

english-audit: english-editorial english-journeys
	@$(PYTHON) -B -m english.audit.reconcile
	@$(PYTHON) -B -m english.audit.listings
	@$(PYTHON) -B -m english.audit.outcomes
	@$(PYTHON) -B -m english.audit.spell
	@$(PYTHON) -B -m english.audit.radom

# Run serially. As with review, use the unedited baseline. The historical
# import, authenticated private fixtures and all three emulators are required.
english-regression: test-english docs-check catalog-check english-check english-menus mapping mapping-play \
                    english-accuracy english-patch english-edits english-pilot english-journeys \
                    english-loanne english-palace english-models english-battles english-watch \
                    english-finale english-business english-endings english-repro english-audit english-gallery
	@$(PYTHON) -B -m english.audit.finish

# Private archives and disposable build artifacts. Keep backups outside build/.
export BACKUP
.PHONY: private-check private-backup private-restore disk-usage
private-check private-backup private-restore disk-usage:
	@$(PYTHON) -B -m tools.review.storage $@

.PHONY: clean clean-tests clean-all
clean clean-tests clean-all:
	@$(PYTHON) -B -m tools.review.cleanup $@

.PHONY: private-research-check
private-research-check: private-check
	@$(PYTHON) -B -m english.audit.research

# Optional research only. See docs/phase8.md for prerequisites.
.PHONY: test-phase8 phase8-research
test-phase8:
	@$(PYTHON) -B -m unittest research.test_research

phase8-research: test-phase8
	@$(PYTHON) -B -m research.compare
	@$(PYTHON) -B -m research.media
	@$(PYTHON) -B -m research.probes
	@$(PYTHON) -B -m research.space
	@$(PYTHON) -B -m research.stress
	@$(PYTHON) -B -m research.report

# Opt-in disposable experiments. Run the prerequisites in docs/phase8c1.md first.
.PHONY: test-phase8c1 phase8c1 phase8c1-boards
test-phase8c1:
	@$(PYTHON) -B -m unittest research.c1.test_c1

phase8c1-boards: test-phase8c1
	@$(PYTHON) -B -m research.c1.pages
	@$(PYTHON) -B -m research.c1.play

phase8c1: phase8c1-boards
	@$(PYTHON) -B -m research.c1.references
	@$(PYTHON) -B -m research.c1.timing
	@$(PYTHON) -B -m research.c1.planes
	@$(PYTHON) -B -m research.c1.openings
	@$(PYTHON) -B -m research.c1.campaign
	@$(PYTHON) -B -m research.c1.matrix
	@$(PYTHON) -B -m research.c1.synchrony
	@$(PYTHON) -B -m research.c1.report

# Separate, disposable save proof. No production build depends on this.
.PHONY: test-phase8c2 phase8c2-host phase8c2
test-phase8c2:
	@$(PYTHON) -B -m unittest research.c2.test_c2

phase8c2-host: test-phase8c2
	@$(PYTHON) -B -m research.c2.proof

phase8c2: phase8c2-host
	@$(PYTHON) -B -m research.c1.report
	@$(PYTHON) -B -m research.c2.compatibility
	@$(PYTHON) -B -m research.c2.native
	@$(PYTHON) -B -m research.c2.trace
	@$(PYTHON) -B -m research.c2.exchange
	@$(PYTHON) -B -m research.c2.report

# Opt-in Enhanced edition with its own output and save namespace.
.PHONY: enhanced enhanced-check test-enhanced enhanced-regression enhanced-repro
enhanced: match
	@$(PYTHON) -B -m enhanced.build link

enhanced-check: verify test-enhanced
	@$(PYTHON) -B -m enhanced.build check

test-enhanced: check-files
	@$(PYTHON) -B -m unittest discover -s enhanced/tests -v

enhanced-repro: verify
	@$(PYTHON) -B -m enhanced.tests.clean

.PHONY: enhanced-menus
enhanced-menus: enhanced-check
	@$(PYTHON) -B -m enhanced.tests.menus

# Recreate disposable media before testing any consumer of those fixtures.
enhanced-regression: enhanced-check enhanced-menus
	@$(PYTHON) -B -m enhanced.tests.rescue
	@$(PYTHON) -B -m enhanced.tests.new_game
	@$(PYTHON) -B -m enhanced.tests.safety
	@$(PYTHON) -B -m enhanced.tests.power
	@$(PYTHON) -B -m enhanced.tests.boards
	@$(PYTHON) -B -m enhanced.tests.first_use
	@$(PYTHON) -B -m enhanced.tests.runtime
	@$(PYTHON) -B -m enhanced.tests.growth
	@$(PYTHON) -B -m enhanced.tests.independence
	@$(PYTHON) -B -m enhanced.tests.joins
	@$(PYTHON) -B -m enhanced.tests.cycles
	@$(PYTHON) -B -m enhanced.tests.history
	@$(PYTHON) -B -m enhanced.tests.readers
	@$(PYTHON) -B -m enhanced.tests.battles
	@$(PYTHON) -B -m enhanced.tests.forest
	@$(PYTHON) -B -m enhanced.tests.ending
	@$(PYTHON) -B -m enhanced.tests.availability
	@$(PYTHON) -B -m enhanced.tests.accessories
	@$(PYTHON) -B -m enhanced.tests.accessory_limits
	@$(PYTHON) -B -m enhanced.tests.accessory_play
	@$(PYTHON) -B -m enhanced.tests.item_readers

# Optional private art lab. Independent of all three cartridge builds.
.PHONY: test-phase8g1 phase8g1
test-phase8g1:
	@$(PYTHON) -B -m unittest research.maze.test_maze research.maze.test_memories

phase8g1: test-phase8g1
	@$(PYTHON) -B -m research.maze
	@$(PYTHON) -B -m research.maze.verify

# Private 8G1c lab. Requires the verified Enhanced image and Mesen.
.PHONY: test-phase8g1c phase8g1c phase8g1c-replay
test-phase8g1c: test-phase8g1
	@$(PYTHON) -B -m unittest research.maze.test_field

phase8g1c: phase8g1 test-phase8g1c
	@$(PYTHON) -B -m research.maze.trial

phase8g1c-replay: test-phase8g1c
	@$(PYTHON) -B -m research.maze.verify
	@$(PYTHON) -B -m research.maze.trial

# Opt-in 8G1d walking trial. No release target generates a dungeon or test save.
.PHONY: test-phase8g1d phase8g1d maze-playtest maze-prepare
test-phase8g1d: test-phase8g1c
	@$(PYTHON) -B -m unittest research.maze.test_walking

phase8g1d: test-phase8g1d
	@$(PYTHON) -B -m research.maze.verify
	@$(PYTHON) -B -m research.maze.walktest

maze-playtest maze-prepare:
	@$(PYTHON) -B -m research.maze.verify
	@$(PYTHON) -B -m research.maze.playtest $(if $(filter maze-playtest,$@),--launch)

# One shared private map pack. Preserve the offline lab and release entry points.
.PHONY: test-phase8g1e phase8g1e phase8g1-full
test-phase8g1e: test-phase8g1d
	@$(PYTHON) -B -m unittest research.maze.test_atlas

phase8g1e: test-phase8g1e
	@$(PYTHON) -B -m research.maze.verify
	@$(PYTHON) -B -m research.maze.split_test

phase8g1-full: phase8g1e
	@$(PYTHON) -B -m research.maze.route_test

# Private first chapter. Separate profiles and saves on every invocation.
.PHONY: test-phase8g2 phase8g2 phase8g2-full
test-phase8g2: test-phase8g1e
	@$(PYTHON) -B -m unittest research.maze.test_episode

phase8g2 phase8g2-full: test-phase8g2
	@$(PYTHON) -B -m research.maze.verify
	$(if $(filter phase8g2-full,$@),@$(PYTHON) -Bu -m research.maze.budget)
	@PYTHONPATH=local/phase8/packages $(PYTHON) -Bu -m research.maze.campaign $(if $(filter phase8g2-full,$@),--full)

# Independent regression and capacity study. Never installs a playtest.
.PHONY: test-phase8g2-night phase8g2-night
test-phase8g2-night: test-phase8g2
	@$(PYTHON) -B -m unittest research.maze.test_overnight

phase8g2-night: test-phase8g2-night
	@$(PYTHON) -B -m research.maze.verify
	@PYTHONPATH=local/phase8/packages $(PYTHON) -Bu -m research.maze.overnight

# Read-only chapter comparison and separate disposable harnesses.
.PHONY: test-phase8g2-study phase8g2-study
test-phase8g2-study: test-phase8g2-night
	@$(PYTHON) -B -m unittest research.maze.test_study

phase8g2-study: test-phase8g2-study
	@$(PYTHON) -B -m research.maze.verify
	@PYTHONPATH=local/phase8/packages $(PYTHON) -Bu -m research.maze.study

# Two rendering phases for every group in the original private episode.
.PHONY: phase8g2-formations
phase8g2-formations:
	@$(PYTHON) -B -m unittest research.maze.test_formations
	@PYTHONPATH=local/phase8/packages $(PYTHON) -Bu -m research.maze.formations

# Revised chapter in a new, isolated session. Leave the first review intact.
.PHONY: test-phase8g2-stable phase8g2-stable
test-phase8g2-stable: test-phase8g2-study
	@$(PYTHON) -B -m unittest research.maze.test_formations research.maze.test_revision

phase8g2-stable: test-phase8g2-stable
	@$(PYTHON) -B -m research.maze.verify
	@PYTHONPATH=local/phase8/packages $(PYTHON) -Bu -m research.maze.stabilize

# Connected relay preview. Never write a patch or open an existing session.
.PHONY: test-phase8h1b phase8h1b
test-phase8h1b: test-phase8g2-stable
	@$(PYTHON) -B -m unittest research.maze.test_second

phase8h1b: test-phase8h1b
	@$(PYTHON) -B -m research.maze.verify
	@PYTHONPATH=local/phase8/packages $(PYTHON) -Bu -m research.maze.relay

# Private third relay review. Separate launchers and disposable emulator media.
.PHONY: test-phase8h2b phase8h2b
test-phase8h2b: test-phase8h1b
	@$(PYTHON) -B -m unittest research.maze.test_third

phase8h2b: test-phase8h2b
	@$(PYTHON) -B -m research.maze.verify
	@PYTHONPATH=local/phase8/packages $(PYTHON) -Bu -m research.maze.third_run

# Point 4 review uses new sessions and does not build a release patch.
.PHONY: test-phase8h2d phase8h2d
test-phase8h2d: test-phase8h2b
	@$(PYTHON) -B -m unittest research.maze.test_fourth

phase8h2d: test-phase8h2d
	@$(PYTHON) -B -m research.maze.verify
	@PYTHONPATH=local/phase8/packages $(PYTHON) -Bu -m research.maze.fourth_run

# Keep the original Point 4 gallery and playtest profiles for comparison.
.PHONY: test-phase8h2e phase8h2e
test-phase8h2e: test-phase8h2d
	@$(PYTHON) -B -m unittest research.maze.test_staging

phase8h2e: test-phase8h2e
	@$(PYTHON) -B -m research.maze.verify
	@PYTHONPATH=local/phase8/packages $(PYTHON) -Bu -m research.maze.fourth_run --polish

# Private summit and reward trial. No release or ordinary build dependency.
.PHONY: test-phase8h3 phase8h3
test-phase8h3: test-phase8h2e
	@$(PYTHON) -B -m unittest research.maze.test_summit

phase8h3: test-phase8h3
	@$(PYTHON) -B -m research.maze.verify
	@PYTHONPATH=local/phase8/packages $(PYTHON) -Bu -m research.maze.summit_run

# Explicit private acceptance run. No patch packaging.
.PHONY: test-phase8h3d phase8h3d
test-phase8h3d: test-phase8h3
	@$(PYTHON) -B -m unittest research.maze.test_integration

phase8h3d: test-phase8h3d
	@$(PYTHON) -B -m research.maze.verify
	@PYTHONPATH=local/phase8/packages $(PYTHON) -Bu -m research.maze.summit_run --integrated

# Opt-in private story review. The continuity investigation runs on stock Enhanced.
.PHONY: test-phase8i1 phase8i1
test-phase8i1: test-phase8h3d
	@$(PYTHON) -B -m unittest research.maze.test_aftermath

phase8i1: test-phase8i1
	@$(PYTHON) -B -m research.maze.verify
	@PYTHONPATH=local/phase8/packages $(PYTHON) -Bu -m research.maze.aftermath_run

.PHONY: test-phase8i2 phase8i2
test-phase8i2: test-phase8i1
	@$(PYTHON) -B -m unittest research.maze.test_quest

phase8i2: test-phase8i2
	@$(PYTHON) -B -m research.maze.verify
	@PYTHONPATH=local/phase8/packages $(PYTHON) -Bu -m research.maze.quest_run

# Original Rev 1 and the pinned local assembly. No English or Enhanced build.
.PHONY: test-phase8i3 phase8i3
test-phase8i3:
	@$(PYTHON) -B -m unittest research.test_research research.battles.test_review

phase8i3: test-phase8i3
	@PYTHONPATH=local/phase8/packages $(PYTHON) -Bu -m research.battles.review

# Private Enhanced 2.0 only. Rebuild the quest candidate, then stage battle drills.
.PHONY: test-phase8i3b phase8i3b
test-phase8i3b: test-phase8i3
	@$(PYTHON) -B -m unittest research.battles.test_prototype

phase8i3b: test-phase8i3b
	@PYTHONPATH=local/phase8/packages $(PYTHON) -Bu -m research.battles.playtest

# Combined private review. Read the staged 8I3b drills without recreating them.
.PHONY: test-phase8i5 phase8i5
test-phase8i5: test-phase8i3b
	@$(PYTHON) -B -m unittest research.battles.test_skills

phase8i5: test-phase8i5
	@PYTHONPATH=local/phase8/packages $(PYTHON) -Bu -m research.battles.review_i5

# One private Enhanced 2.0 cartridge and three fresh disposable slots.
.PHONY: test-phase8i5b phase8i5b
test-phase8i5b: test-phase8i5
	@$(PYTHON) -B -m unittest research.battles.test_combined

phase8i5b: test-phase8i5b
	@PYTHONPATH=local/phase8/packages $(PYTHON) -Bu -m research.battles.combined

# Uses the disposable 15 seed already generated by phase8i2.
.PHONY: party-names
party-names:
	@PYTHONPATH=local/phase8/packages $(PYTHON) -Bu -m research.maze.party_review

# Standalone December 29 builds only. No Maze ROM or test save required.
.PHONY: party-release
party-release:
	@$(PYTHON) -B -m research.maze.party_release

.PHONY: intro-release intro-check
intro-release:
	@$(PYTHON) -B -m research.maze.party_release --intro

intro-check: intro-release
	@PYTHONPATH=local/phase8/packages $(PYTHON) -Bu -m research.maze.intro_review
