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
