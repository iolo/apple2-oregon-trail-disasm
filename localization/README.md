# The Oregon Trail in Korean

Build the two WOZ images with `make korean`. Boot side 1 on a 128K Enhanced Apple IIe using slot 6, drive 1. At Fort Laramie, press Space after mounting side 2. The graphics prompts retain the original keys. Party names, score entries and epitaphs accept ASCII. The hardware boot and error screens use English. [Build and Apple2TS dependencies](../README.md)

| Image | Free sectors | SHA-256 |
| --- | ---: | --- |
| `build/korean/side1.woz` | 5 | `b34c52cde3f2cfef845b90bb03f8c4c6f04064b2be999bc16ffaadea728306f1` |
| `build/korean/side2.woz` | 43 | `16d6bbb0c023b26343bcf9d9c3221fe7c38304aae93912af6dd6a5adf3c05621` |

## Wording and artwork

The user approved the 1,568-row catalog on December 12, 2026. Its SHA-256 is `1c41f7f7a63f26d2d74ca4001e6896339fbcb2d33b738cc75c349985c3ce8eb6`. The image target checks this digest. Use `make korean-draft` to measure wording changes for another review. Each entry identifies its source and handling. The Korean field uses ∅ for an intentional omission, including an English plural ending. [Catalog](catalog.tsv) · [Glossary](glossary.md)

The title, publisher credit, copyright panel, three banners, map and five Independence Rock inscriptions use the approved lettering. The MECC logo, keyboard diagram and directional arrow keep their original designs. The year uses the original numerals alongside a hand-drawn ©. [Title](../docs/evidence/korean/release/title.png) · [Map](../docs/evidence/korean/release/map.png) · [Rock lettering](../docs/evidence/korean/release/independence-rock.png)

## Disk and memory placement

| Resource | Side 1 | Side 2 |
| --- | ---: | ---: |
| Distinct referenced messages | 426 | 97 |
| Messages stored inside existing dialogue slots | 29 | 62 |
| Pool outside those slots | 5,872 bytes | 644 bytes |
| Message addresses | 852 bytes | 194 bytes |
| Bitmap cells | 516 / 4,128 bytes | 125 / 1,000 bytes |
| Installer and decoder | 49 + 453 bytes | Loaded from side 1 |
| Resource file including four-byte header | 11,358 bytes | 1,842 bytes |
| Data sectors plus T/S list | 45 + 1 | 8 + 1 |
| Sectors available after repacking | 51 | 52 |

BASIC strings and record fields carry two seven-bit bytes. Inside a message, each of the 120 most frequent eastern cells uses one byte. Remaining cells use a lead and index byte. The game draws Latin letters, numbers and key hints in its own font. The compiler validates Galmuri source and license hashes and checks all selected cells against a 7×8 cell. [Font provenance](font/source.json) · [License](font/LICENSE.txt)

The first menu loads `KOTEXT1` at main $2400 before appending libraries. The installer copies the decoder, eastern font, directory and pool to auxiliary $1000–$3C28. Eastern dialogue occupies $8000–$8EFF. The validated side change reads the western package at auxiliary $5000–$5731 and dialogue at $9600–$B9FF. The original 15 and 36 direct-seek slots retain their 256-byte stride. [Final per-file sizes, sector assignments and VTOC balance](../docs/evidence/korean/capacity.json)

The mirrored bank-switching code fits at $912B–$9203. Each buffered Korean glyph occupies one byte in the game's 80-byte wrap buffer. Two auxiliary arrays at $0900 and $0950 keep the corresponding bitmap addresses through shifts and redraws. Main $6846–$6851 holds the file name during loading or eight bitmap rows during drawing. The replay checks caller bank mapping, each staged glyph, rendered dots, and the auxiliary data and gaps across checkpoints. It records BASIC end, array end, heap floor and their minimum separation by program and last library loaded. At Green River the overlay starts at $2B30 and the linked program ends at $3445 exclusive. The 3,003 bytes up to the HGR page at $4000 matched at entry and at the prompt. The smallest observed gap between the variables and string heap across the runs was 1,287 bytes. [Runtime measurements and sector audit](../docs/evidence/korean/release.json)

## Verification and screenshots

`make verify-korean` builds the pair independently a second time, checks all 560 sectors per side, walks the catalogs and T/S lists, and reads the free-space bitmap. It writes the complete emulator runs, screenshots and writable test copies under `build/korean-validation`. `make verify` and `make replay` exercise the English reconstruction.

| Path | How it was exercised |
| --- | --- |
| Opening menu, ranking list, shopping, departure, Fort Laramie and Green River | Keyboard replay of the release disks. The seeded river has landmark 9, date May 17, 1848, width 407 feet and depth 21.1 feet. [Menu](../docs/evidence/korean/release/menu.png) · [Disk change](../docs/evidence/korean/release/flip.png) · [Green River](../docs/evidence/korean/release/green-river.png) |
| Hunting, map and management | Separate keyboard replays enter hunting from the trail, open the map and enter management using Control-A. [Hunt](../docs/evidence/korean/release/hunt-field.png) · [Management](../docs/evidence/korean/release/management.png) |
| Long name, prices, trade and dialogue | The journey fixture edits a mistyped name with Backspace to enter Alexandra. It speaks to a landmark character on each side and opens the fort store. A fixture calls the trade label routine with one and two oxen. [Party](../docs/evidence/korean/release/party-names.png) · [Shopping](../docs/evidence/korean/release/receipt.png) · [Trade](../docs/evidence/korean/release/trade-quantities.png) · [Eastern dialogue](../docs/evidence/korean/release/dialogue-1.png) · [Western dialogue](../docs/evidence/korean/release/dialogue-2.png) · [Fort store](../docs/evidence/korean/release/fort-store.png) |
| Raft, ending and Top Ten | A disposable branch at Fort Laramie transfers the party to The Dalles. The replay steers with arrow keys, finishes the rafting game, enters “Korean Trail” with 1,492 points, ejects and remounts the saved side, and checks all 30 fields against the reopened Top Ten. [Raft](../docs/evidence/korean/release/raft.png) · [Ending](../docs/evidence/korean/release/ending.png) · [Score readback](../docs/evidence/korean/release/score-readback.png) |
| Tombstone | A separate fixture triggers the last death at Fort Laramie, types “Beyond the river” and reopens the tombstone through the game after remounting side 2. The verifier compares the second slot and every byte from offset 49 onward with the initial copy. [Tombstone readback](../docs/evidence/korean/release/tomb-readback.png) |
| Entire message directory and full-size synthetic font | After Green River, a CPU fixture sends all 523 references through the installed COUT hook and checks decoded characters and rendered cells. Separate hunt and journey runs substitute synthetic patterns for all 641 cells and retain the production message lengths. |
| Hardware text mode | Side 2 cold-boots normally. Fixtures load the cataloged side 2 HELLO or select the native disk, RAM or Applesoft ROM error branch. All five screens match the English disk replays. [Hardware text captures](../docs/evidence/korean/release.json) |

## Native feasibility evidence

Run `make korean-probe` with the English build dependencies and the Apple2TS checkout described in the project README. The command cold-boots disposable source builds in the enhanced 128K Apple IIe emulator, verifies the seeded route and writes the images, placement, screenshots and trace to `build/korean-probe`.

- The side 1 menu loads KOTEXT at main $3000 with RNH before appending COMMON.LIB. Its installer copies two pages to auxiliary memory and mirrors the fetch instructions at $912B. The runtime code and staging cell fit below the next main asset at $9204. The fixture contains 16 bitmap bytes and 262 encoded message bytes. Its 383-byte installer and data payload has a four-byte DOS header. [Fixture allocation](../docs/evidence/korean/probe-placement.json)
- A BASIC reference and a TREED field reference enter the same HGR reader. Two synthetic IDs pass through the existing wrap buffer as single cells and retain the inverse bit. The replay compares all 56 captured dots of each cell to the fixture at its observed cursor position. It checks the bank switches around glyph lookup. The formatting exercises select labels for quantities one and two and draw a box around a measured 58-pixel heading. These particular inputs run inside the diagnostic menu. [Menu](../docs/evidence/korean/menu.png) · [Wrapped inverse output](../docs/evidence/korean/probe-wrap.png) · [Heading](../docs/evidence/korean/probe-heading.png) · [Quantities](../docs/evidence/korean/probe-trade.png)
- A two-byte glyph spans data bytes 240 and 241 in the dedicated reader. The replay checks the complete decoded sequence. Separately, TREED reads Big Louie's 245-byte English speech in two calls, then seeks directly to the next speaker. The verifier checks the exact strings. The Korean compiler accepts a 250-byte BASIC body and rejects 251.
- The glyphs render again after overlay loads, I/O and the Fort Laramie side change. At the Green River stop the actual width and depth variables round to 407 and 21.1 feet on May 17, 1848. The live BASIC chain starts at $0801, the river overlay starts at $2ECE and ends at $3F2D exclusive. The 211 bytes from there to the HGR page at $4000 match between overlay entry and the prompt. This comparison samples the gap at those checkpoints. [Green River](../docs/evidence/korean/green-river.png)
