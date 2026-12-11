# Gameplay and verification record

The original, sector-rehearsal and source-built disks ran under Apple2TS 3.8.0 at commit `889e54b93780db603ded9d3048e6fbe7ebe38492`. The replay boots an Enhanced IIe, 64 KiB main and 64 KiB auxiliary memory, with one slot 6 Disk II drive. Each mount gets a writable in-memory copy. The IIe ROM SHA-256 is `aab38a03ca8deabbb2f868733148c2efd6f655a59cd9c5d058ef3e0b7aa86a1a`. The slot ROM SHA-256 is `de1e3e035878bab43d0af8fe38f5839c527e9548647036598ee6fe7ec74d2a7d`.

## A reproducible journey

Boot side 1, view the Oregon Top Ten (3), answer N to the points explanation, then select Travel the trail (1). Choose the banker, name the leader Jo, accept the generated companions and choose March. Buy 9 yoke, 2,000 pounds of food, 20 sets of clothing, and three each of the spare parts. Leave the store with Space. Continue on the trail, use crossing choice 2 at the first two rivers, decline the look-around questions and select route choice 1 at the fork. Replace side 1 with side 2 in the same drive when asked. The manual’s Program Preview supplies the player terminology and illustrates preparation, hunting and the Green River decision (printed pages 7–12). [Supplied manual](../oregon.pdf)

MENU line 1015 seeds Applesoft RND from the two-byte keyboard polling counter at $4E/$4F. The driver types the final menu Return when the guest counter reads 594. All inputs use the keyboard device. This makes the weather, travel times and river conditions repeatable across disks with different rotational timing. The original key log gives each character, current BASIC line and CPU cycle. The driver schedules keys at the corresponding guest prompts. [Replay driver](../tools/replay.cjs) · [Keys and CPU observations](evidence/original-route.json)

| Checkpoint | Observed on all three pairs |
| --- | --- |
| Side 2 cold boot | “Please insert side 1 of your Oregon Trail diskette.” Space transfers through $C600 and redisplays the prompt with side 2 still mounted. |
| Side 1 title | Full-screen HGR title from the direct-loaded packed stream. |
| Menu | Travel, learn, see the Oregon Top Ten, and turn sound off. |
| Scores | Oregon Top Ten and the question about how points are earned. |
| Store | Independence outfitting introduction with $1600.00. |
| Departure | Independence, March 1, 1848. |
| Flip | April 12, 1848, 640 miles. The game asks for side 2. |
| First screen after swap | “You are now at Fort Laramie. Would you like to look around?” |
| Green River | May 17, 1848. The river is 407 feet across and 21.1 feet deep. |

All eight HGR checkpoints produced the same 7,680 visible screen bytes, including the phase bit of every byte, on the three pairs. The PNGs render monochrome dots. The transcripts record text through the COUT hook, including earlier output still in the capture window. The side 2 prompt is read directly from text screen memory. Disk timing can change the absolute cycle at which a checkpoint is reached. [Title](evidence/title.png) · [Menu](evidence/menu.png) · [Flip](evidence/flip.png) · [Fort Laramie](evidence/fort-laramie.png) · [Checkpoint hashes by disk pair](evidence/replays.json)

## Follow the Green River encounter

1. OREGON TRAIL restores the Applesoft state with VAR.BIN at $9902 and PT.BIN at $0069. Line 100 appends COMMON.LIB. Lines 110 and 190 delete finished setup or overlay lines to reclaim space. The side 1 FLIP.LIB changes the side, validates the first catalog entry with CDN and loads MOUNTAINS.IMA. The main trail program stays in memory across the swap. [Trail listing](../src/basic/oregon-trail.bas) · [Disk flip](../src/basic/flip-lib.bas)
2. At a river, line 3500 loads OREGON.IMA at SA ($9204), assigns shape table 7, draws the frame and calls APP with RIVER.LIB. The resident dispatcher at $602B matches the command name. The APP handler finds the BASIC end link and passes the filename, length and destination to the loader at $7C36. The file reader follows the T/S list, skips the stored length and relinks the program. In this run the destination was $2ECE, on both sides. Line 3504 executes GOSUB 50000. The `riverEntries` trace records that transition for the Kansas, Big Blue and Green crossings. [Command handlers](../src/native/commands.s)
3. RIVER.LIB line 50000 uses the landmark index LM, sets the crossing class RC, and prepares the river and date strings. Line 50005 prints RW and RD in the current graphics window. The COUT hook at $6115 passes printable characters to the glyph renderer at $762A. The font descriptors supply widths and bitmap rows, and the HGR row tables locate the destination. Line 50015 takes the player’s selection with INP. After the overlay returns, the trail program deletes it and appends CROSS.LIB to animate the result. [River listing](../src/basic/river-lib.bas) · [Crossing animation](../src/basic/cross-lib.bas)

The released side 2 RIVER.LIB uses list page 335 and data pages 334 down through 320 followed by 31 and 30. Its two-byte DOS length is `5b 10`, followed by 4,187 bytes of Applesoft. Its first stored link is $0860 and the first line number is 50000. Before writing either new image, the verifier walks the original catalogs and compares each encoded file through EOF. The listing rebuilds all 4,189 stored bytes with SHA-256 `b433acbf5569904004f522c4f58bd969cbf551a32f9784b939996356cc8f2361`. Remaining bytes in the last allocated sector are recorded separately. [Side 2 placement](../src/side2.json)

## How the assets reach the screen and speaker

| Source | In-game consumer and representation |
| --- | --- |
| Boot title, L0–L17, M0, TS and RIVER packed pictures | The boot routine and DUN emit bytes down each 192-line column. For a control below $C0 the low six bits plus one give the count. Top bits 00 copy literal bytes, 01 repeat one byte, and 10 repeat a two-byte pair. $C0 ends the stream. HGR placement uses the interleaved scanline address. |
| Packed and raw shape tables | DFT assigns a table, IMAGE resolves a one-based slot and draws at the supplied pixel coordinates. Width is measured in seven-dot bytes. Packed shapes decode down columns. Raw shapes use rows and set the high bit on their offsets. Sparse or repeated slots retain their mapping to physical images. Hunt initialization selects its embedded tables at $D000, $D430 and $F780. |
| Game font | The resident engine uses the descriptor for the character code, fetches its bitmap and selects a draw routine for the horizontal alignment. The printable set and cursor are in trail-font.inc. |
| Music and speaker | The current tune is table 15. PT finds the tune’s indexed offset and consumes pitch/duration pairs. At $7F2B, A gives the pitch, Y the duration. The two delay counts determine when the code reads $C030 and toggles the speaker. The trail departure line 955 plays MS0. |
| Printed and stored text | BASIC literals and DATA preserve their bytes and controls. TALK.LIB seeks by landmark and speaker in 256-byte dialogue slots. TOMB.LIB uses 49-byte records. The Top Ten is a CR-delimited sequential stream. TREED places a field in $0200, then creates the BASIC string. |
| Trail variables | The state encoder builds seven-byte scalar entries, dimensioned arrays, five-byte reals, big-endian integer values, string descriptors and the heap. It generates PT.BIN’s six pointers from the same layout. The display at a landmark takes its name from LM$. |
| Raft | FLOAT loads ORSPRITE.IMA into the banked $C000 area and calls DALLESUTIL.OBJ at $3000. Its secondary dispatcher handles CST, IMAGE, DPB, KILP, PUTP and RMOVP. FLOAT reads arrow keys with USR and updates raft coordinates before compositing each frame. |
| Hunting | HUNT.LIB passes ammunition and terrain flags to HUNT in line 50011. The resident routine builds an argument block at $8AE9 and enters language-card code at $E003. Initialization draws the field, then the tick loop at $E0B3 polls input and advances actors. The BASIC caller receives remaining ammunition and meat from the native result block. |

The picture codec can also operate on headerless game payloads. Use `python3 tools/pictures.py unpack-page input.bin output-directory` for a packed page, `unpack-table` for a shape table, or `pack path/to/layout.json output.bin` to re-encode an edited directory. Strip the four-byte DOS binary header when taking a payload from a catalog file. [Picture codec](../tools/pictures.py)

## Temporary edits and restoration

The verification script applies edits in a disposable source checkout, rebuilds both disks and replays the same key sequence. The original listings and reference WOZs remain available for byte comparisons. [Edit definitions and assertions](../tools/verify.py)

| Edit | Recorded effect |
| --- | --- |
| Change side 2 RIVER.LIB line 50005 to “Our party must cross here” and change the LM$ name to “Green River ford” | Both strings appear in the May 17 encounter with the same 407-foot width and 21.1-foot depth. |
| Replace Stephen Meek with Source Party in HISCORE.SEQ | Source Party appears in the Oregon Top Ten. |
| Change the first MS0 pitch from 27 to 32, keep duration 45 | The first six speaker edges move from cycles 144, 1365, 2655, 3876, 5166, 6389 to 147, 1069, 2037, 2959, 3927, 4849, relative to the note entry. |
| Invert the dot bits in the boot title and L0.PCK | Visible pixels change across the title and in the Independence illustration at the store. |
| Invert the FIRST.IMA banner and alter the question mark glyph | The menu banner and the question mark in “What is your choice?” each change in their own screen region. |
| Invert the raw action sprites | The hunt-field difference occupies x=221–241, y=37–64. |

Restoring the original sources reproduced both clean build hashes, including the original river file and its sector padding. The original and edited Green River images show the change in context. [Original encounter](evidence/green-river.png) · [Edited encounter](evidence/edited-green-river.png) · [Hunt field](evidence/hunt-field.png)

## Disk identity

| Side | Reference WOZ SHA-256 | Source build and rehearsal WOZ SHA-256 |
| --- | --- | --- |
| 1 | `3f6d23081f7ab6dd38c9bd33cdeee4bae6550dc6e450939da51ce185427224c6` | `8ebece408343ba7c23146947c26ced56a3e9d547f7f36d9f096bf473bc6e7940` |
| 2 | `d8bd451ba6db81d0d6e0754fbd83e7a799e989f983f5afcdea87bba8d3f3af4e` | `c0baa46a1aa4b834513c66fb5d21bd5d9480c3d6bb8189cd38571512cfcffa54` |

Two independent builds with only the source, tools and config produced this pair. All 560 decoded physical sectors per side match. At the track level, all 35 aligned TMAP/TRKS streams differ on each side. The reference tracks contain 51,024–51,091 bits on side 1 and 51,053–51,113 on side 2. The formatter writes 51,664 bits per track. At the container level, each reference is 234,806 bytes and each fresh WOZ is 234,496 bytes. The recorded gameplay covers cold boots, setup, the side change, Green River and entry to the hunting field. Later choices such as the Columbia River raft and final scoring have source and byte comparisons. [Detailed audit](evidence/audit.json)
