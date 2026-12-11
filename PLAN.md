# Oregon Trail disassembly and rebuild plan

Produce readable 6502 and Applesoft source, editable assets, and one command that builds both sides of the game. Use the supplied WOZ 2.0 images as the reference release, keep the DSK files for backup, and use the PDF for player-visible terminology and checkpoints.

## Verified starting point

With a2kit 4.5.0, each WOZ decodes to 35 tracks of 16 sectors, each 256 bytes. The default settings recognize track 0. Starting with the profile from `a2kit geometry --abstract -d oregon-disk1.woz`, split its zone as follows. Keep the other encoding and marker settings from the original zone.

| Tracks | a2kit `motor_range` | Address prologue | Data prologue |
| --- | --- | --- | --- |
| 0 | `[0,4,4]` | `D5 AA 96` | `D5 AA AD` |
| 1–34 | `[4,140,4]` | `AA D5 AD` | `D5 96 AA` |

Using this profile, all 560 sector payloads on each side survived extraction, writing to a fresh WOZ, and reading back. The fresh WOZ files differed from the originals at the whole-file level. Boot and side-change behavior still need testing.

The profile exposes side 2’s catalog, and both `HELLO` and `RIVER.LIB` yield tokenized Applesoft. On side 1, `a2kit catalog` still reports `FileSystemMismatch`. Track 17, sector 15 contains recognizable directory entries including `HELLO` and `OREGON.IMA`, giving the side 1 investigation a starting point.

## Milestones

### 1. Record the original behavior

Hash both reference images. Boot disposable copies in a WOZ-capable Apple II emulator. Record the emulator version, machine, ROM, memory, drive configuration, inputs, and initial screens. Start once from each side. From side 1, record a route that requests side 2, the disk swap, and the first recognizable screen after the load.

**Pass when** another run with the recorded setup reproduces the side 1 boot, the side 2 boot prompt, and the in-game side change.

### 2. Rehearse the disk build and map the loader

Save the two-zone a2kit profile. Extract sectors in physical track and sector order using `-t sec -f 0..35,0,0..16` with `--pro`. Write those payloads into two freshly formatted WOZ images and compare every sector by side, track, and sector. Boot this pair and repeat the Step 1 checkpoints while the original payloads are still intact. If behavior diverges, trace the first failing disk read and compare that track’s encoding and layout before changing game code.

Follow side 1’s initial jump to `$081A` through the next executable stage. Record the sectors read, load addresses, and transfers of control. Follow the track 17 directory and its file allocations on each side, and record direct reads that bypass the directory.

**Pass when** the fresh pair matches all 1,120 sector payloads and reproduces the boot and side-change checkpoints. The disk map must link the side 1 boot sector to the next stage and identify the ranges still awaiting classification.

### 3. Rebuild the side 2 boot sector from annotated 6502 source

Assemble the boot sector at its observed load address with ca65. Label the high-bit prompt text, keyboard wait, and transfer back to the boot ROM. Place the assembled sector in the rehearsal image.

**Pass when** all 256 bytes match the original and the image reproduces the prompt and its response to the space bar.

### 4. Recover one playable Applesoft module

Start with side 2’s `RIVER.LIB`. Trace how the game loads and enters it. Recover a readable listing and rebuild the stored file, including its length field, line links, tokens, and literal bytes. Compare the rebuilt file with the original before placing it on disk. Make one temporary, visible edit to a line the game reaches and run the river encounter.

**Pass when** the baseline file matches byte-for-byte, the emulator shows the edit at the expected point, and restoring the listing restores the original bytes.

### 5. Recover the remaining modules and assets in load order

Follow the side 1 loader through title, setup, and trail play. For each module, record its disk extents, runtime addresses, and load phase. Use callers and traces to identify 6502 routines, Applesoft, and data. Name routines and document the inputs and state changes needed to follow a player action through to its displayed result.

Follow text, graphics, and speaker routines to the data or code that produces each asset. Pair each editable representation with an encoder or assembler definition that preserves control codes, packing, and padding.

**Pass each module** when its source rebuilds the original stored payload. Verify a temporary edit to a representative asset of each recovered type through the running game. Track unresolved code and assets by disk location as incomplete work.

### 6. Build both disks from source

Provide one command that assembles the 6502, tokenizes Applesoft, encodes assets, and places the results into fresh WOZ images. Maintain a placement map that ties every occupied byte range to its source, asset, or identified disk structure. Account separately for unused sectors and padding, including the bytes needed to reproduce them. Keep the rehearsal’s extracted sector dumps in the comparison workflow.

**Pass when** two clean builds with only declared source inputs produce the same pair of hashes, and a separate comparison against the WOZ references matches all 560 sector payloads on each side. Every occupied range must have an identified input. Any unresolved gameplay code or asset keeps this milestone open.

### 7. Verify gameplay fidelity and publish the guide

Replay the original boot and side-change checkpoints on the source-built pair, plus a representative trail event exercised on both the originals and the rebuild. Record inputs, observed results, and tested image hashes. Document how to build the disks, locate a routine, edit an asset, and rerun the comparisons.

**Pass when** the source-built pair reproduces the recorded behaviors and the guide makes the source build and sector comparisons reproducible. Report track-level and whole-file differences separately. Byte-identical WOZ containers are a stretch goal.
