.PHONY: all build rehearse compare verify replay
all: build
build:
	python3 tools/build.py
rehearse:
	python3 tools/disks.py rehearse build/rehearsal
compare: build
	python3 tools/disks.py compare build/disks
verify:
	python3 tools/verify.py
replay:
	python3 tools/verify.py --runtime

.PHONY: korean-catalog korean-probe korean-draft
korean-catalog:
	python3 tools/korean_catalog.py --check

korean-probe: korean-catalog
	python3 tools/korean_probe.py
	node tools/replay.cjs probe build/korean-probe/side1.woz build/korean-probe/side2.woz build/korean-probe/observed
	python3 tools/check_korean_probe.py

korean-draft: korean-catalog
	python3 tools/korean_draft.py

.PHONY: korean
korean: korean-catalog
	python3 tools/korean_draft.py --images build/korean

.PHONY: verify-korean
verify-korean: korean
	python3 tools/verify_korean.py
