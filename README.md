# The Oregon Trail for Apple II

Build both sides of the MECC release from 6502 assembly, Applesoft listings, graphics, music and disk structures. The rebuilt disks match all 1,120 decoded sectors of the supplied WOZ images. The recorded journey boots from side 1, changes disks at Fort Laramie and reaches the Green River crossing on May 17, 1848.

![The Green River encounter on the reference disk](docs/evidence/green-river.png)

## Build

Install Python 3 with Pillow, a2kit 4.5.0 and the cc65 toolchain with `ca65` and `ld65` on PATH. The tested versions were Python 3.14.4, Pillow 12.1.1 and ca65/ld65 2.19, git a162565ec. From the repository root run

```sh
make
```

The output is `build/disks/side1.woz` and `build/disks/side2.woz`. Mount side 1 in slot 6, drive 1 of an Enhanced Apple IIe and replace the disk in that drive at the in-game prompt. Use copies when playing if you want to retain the release scores and tombstones. The build reads `src/`, `config/` and `tools/`. Only the comparison and original replay require the supplied WOZ files. The DSK files are backups.

| Command | Result |
| --- | --- |
| `make rehearse` | Extract both references in physical sector order, write fresh WOZs, read them back and retain the sector dumps in `build/rehearsal/comparison/`. |
| `make compare` | Build into `build/disks/` and compare both images to the references. Print physical sector differences, track bit counts and container hashes. |
| `make verify` | Build twice in independent source-only directories, walk the reference catalogs and compare 101 files, compare every sector and check the rehearsal. Write `build/validation/audit.json`. |
| `make replay` | Run the same audit, replay the original, rehearsal and source disks, exercise temporary edits in disposable copies and verify the restored build. |

## Korean edition

Run `make korean` to build the reviewed Korean edition for a 128K Apple IIe. Boot `build/korean/side1.woz` and mount `build/korean/side2.woz` at the Fort Laramie prompt. The original keyboard controls work, including ASCII names and epitaphs. Run `make verify-korean` to check the images and both save formats. [Korean edition and screenshots](localization/README.md)

## Replay

For replay, use a checkout of Apple2TS at commit `889e54b93780db603ded9d3048e6fbe7ebe38492` with its npm dependencies installed. The driver uses its motherboard, CPU, ROM and Disk II implementation directly. It expects the checkout at `../apple2ts` by default. The recorded run used Node 26.15.0 and TypeScript 5.9.3.

```sh
git clone https://github.com/ct6502/apple2ts.git ../apple2ts
git -C ../apple2ts checkout 889e54b93780db603ded9d3048e6fbe7ebe38492
npm --prefix ../apple2ts ci
make replay
```

For an existing checkout elsewhere, set `APPLE2TS=/path/to/apple2ts`. To run one journey and inspect its keys, loads, screen captures and speaker timings, use

```sh
node tools/replay.cjs route build/disks/side1.woz build/disks/side2.woz build/my-route
```

The other replay modes are `side2`, which boots the prompt and presses Space, and `hunt`, which enters the hunting field from the trail menu.

## Find and edit the game

- **A line of dialogue.** Search the Applesoft listings with `rg -n 'You must cross the river' src/basic`. Edit line 50005 in `river-lib.bas`, build, and replay the route. A shared listing changes both sides. The edit test redirects only side 2’s map entry to a temporary copy so the western crossing proves which file ran. Keep the original line numbers for existing GOSUB and GOTO targets. Inside strings, DATA and REM, spaces are significant. A literal byte can be entered as `\xNN`. [River listing](src/basic/river-lib.bas)
- **A native routine.** Start from the BASIC command name. For example, search `rg -n '^cmd_(app|image|pt):|^play_pitch_duration:' src/native/commands.s`. Each command has a named entry and a dispatch-table definition. To see addresses alongside the assembled opcodes, run `ca65 -l build/commands.lst -o build/commands.o src/native/commands.s`. [Runtime walkthrough](docs/runtime.md)
- **A picture.** Edit an indexed PNG, such as `src/assets/l9-pck/page.png`. Each group of seven horizontal pixels shares one phase bit. Palette indexes 0/1 mean dot off/on with phase 0, and 2/3 mean off/on with phase 1. Keep that phase consistent across each group. The accompanying layout retains packet boundaries, table slots and stored terminators. The encoder can split changed runs into literal packets. [Green River picture](src/assets/l9-pck/page.png)
- **A tune.** Change a `note pitch, duration` pair. The first note in `ms0-bin.s` plays at departure from Independence. Pitch 0 is a rest and the high-bit marker ends playback. [Independence melody](src/assets/music/ms0-bin.s)
- **A glyph, name or record.** The game's font contains one label per character and bitmap rows. The trail-state JSON holds the landmark names, weather, inventory and Applesoft arrays. The SEQ files have editable Latin-1 text, CR delimiters and fixed record sizes. [Font](src/assets/trail-font.inc) · [Trail state](src/assets/state/trail-state.json) · [Sequential records](src/assets/text)

Each catalog file keeps its original sector allocation. BASIC lengths and links, binary headers and image-table offsets are rebuilt. An edit that exceeds its allocation fails the build and identifies the file. Native components use their original load addresses. Revert your source edits and run `make compare` to check restoration.

## Maps and evidence

The [disk and loader map](docs/disk-map.md) describes both boot paths, every direct-load range and padding. The [catalog atlas](docs/catalog.md) lists every named file’s allocation, runtime destination, use and editable input. The [replay record](docs/runtime.md) covers the player route, temporary edits and test boundaries. The [audit](docs/evidence/audit.json) contains the hashes of both clean builds, every catalog payload and the track-level comparison.
