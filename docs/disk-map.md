# Disk and loader map

The placement maps assign each of the 560 sectors per side to one writer. A map page is the decimal value `16 * track + DOS logical sector`. Divide by 16 to recover track and sector. In a physical dump, translate the low nibble through `0,13,11,9,7,5,3,1,14,12,10,8,6,4,2,15`. The [side 1 map](../src/side1.json) and [side 2 map](../src/side2.json) give the sector order inside each file, including fragmented files.

## Physical format

| Tracks | Quarter-track geometry | Address prologue | Data prologue |
| --- | --- | --- | --- |
| 0 | [0,4,4] | D5 AA 96 | D5 AA AD |
| 1–34 | [4,140,4] | AA D5 AD | D5 96 AA |

Both zones use 4-and-4 address fields and 6-and-2 data at 250 kbps. The native address reader at $B944 compares each custom prologue byte. The shipped profile also gives the sync patterns, masks and epilogues used by a2kit. To obtain the exact 143,360-byte physical comparison input for one side, run the following command from the project root. [Format profile](../config/format.json)

```sh
a2kit get -d oregon-disk1.woz -t sec -f 0..35,0,0..16 --pro config/format.json > build/side1.sec
```

## Side 1 cold boot

The slot 6 firmware puts track 0 physical sector 0 at $0800 and enters $0801. The JMP goes to $081A. The loader constructs $C65C using the slot in $2B, puts the next physical sector in $3D and the destination page in $27, and jumps indirectly through $3E. Firmware reads physical IDs 15, 2, 4, 6, 8, 10, 12, 14, 1, 3, 5, 7, 9, 11, 13 into pages $17 down to $09. This reconstructs contiguous DOS-logical order in RAM. With the count exhausted the program jumps to $087A. [Side 1 boot assembly](../src/boot/side1.s)

| Order | Logical pages | Destination and control |
| --- | --- | --- |
| 1 | 0–15 | $0800–$17FF. The second stage checks RAM and ROM. At $099C it prepares a monitor MOVE of $0F00–$172D to $B7D2–$BFFF, configures the drive and installs the DOS entry vectors at $03D0. |
| 2 | 22–32 | $7400–$7EFF. Call $7400 with graphics page $40 in $E6. Decode the picture at $7623, select full-screen HGR page 2 and return. |
| 3 | 16–21 | $3000–$35FF. Load the system loader for the transfer following Applesoft initialization. |
| 4 | 33–43 | $6000–$6AFF. Copy the first $0AC4 bytes to $AD00–$B7C3. The DOS file manager entry is $AE44 and the already installed RWTS entry is $B7D2. |
| 5 | 95–141 | $D000–$FEFF with language-card writes enabled. The loader at $3000 first installs hunting code, sprites and scenery here. |
| 6 | 44–94 | $6000–$92FF. The loader calls the resident MECC engine at $6000, then runs the cataloged MENU program through its named-file loader at $310A. |

From the title onwards the direct reader walks sectors backwards. It takes the final track in A, logical sector in Y, count in $40, destination base in $3E/$3F and operation in X. It starts at the highest destination page and decrements both disk position and memory page until the count reaches zero. The calls at $0B97 and $315C account for all 126 direct RWTS reads after track zero. At $BD00, A:Y identifies the I/O block. Bytes 4 and 5 are track and logical sector, bytes 8 and 9 point to the destination, and byte 12 is the operation (1 for read). The original replay’s `directBoot` arrays record every request, destination, transfer and operation in order. [Original execution trace](evidence/original-route.json)

Within the language-card load, $D000 holds the first raw image table, $D42A–$D42F is alignment, and the scenery table starts at $D430. The native hunt module occupies $DFEC–$F656, with entry jumps at $E000 and $E003. Action sprites start at $F780 and end immediately before $FCAC. The operands in hunt field initialization select these three tables. [Hunt source](../src/native/hunt.s)

## Side 2 cold boot

Page 0 contains the complete 256-byte program. After HOME and the text/page-1 switches, it installs its high-bit character output hook, displays the side 1 message and polls the keyboard latch at $084E. Space clears the strobe and transfers to the slot boot ROM, whose page was derived from $2B. Leaving side 2 mounted makes the prompt reappear. The verification assembles this sector separately, compares its 256 bytes to the rehearsal, writes only physical 0/0/0 into a rehearsal copy, and reads back all 560 sectors. Replaying that copy observes the return through $C600. The side 2 catalog’s HELLO is a separate Applesoft program. [Side 2 boot assembly](../src/boot/side2.s) · [Original boot record](evidence/original-side2.json) · [Assembled-sector boot record](evidence/assembled-boot-side2.json)

## Directory and allocation

The volume table of contents (VTOC) is on track 17 logical sector 0. Its catalog pointer is 17/15. Each directory sector has a next link at bytes 1–2 and seven 35-byte entries beginning at byte 11. A live file entry contains its T/S-list pointer, type and lock flag, 30 high-bit name bytes, and the little-endian allocated sector count. Each list stores its file data addresses in order beginning at byte 12. All release files have one list. The sectors are enumerated in the [catalog atlas](catalog.md).

- Side 1 has 43 files. Track 17 logical sectors 15 down through 9 are catalog sectors. The link from 9 reaches sector 8, which also holds OREGON.IMA’s T/S list. Its zero next pointer terminates the directory walk. The map writes that sector once as the allocation list. The VTOC volume byte is 0. The game and the independent walker read this layout even though a2kit’s high-level catalog command reports FileSystemMismatch on this side.
- Side 2 has 58 files. Its directory chain descends from 17/15 to 17/1 and ends there. The VTOC volume byte is 2.
- On each side the first entry is a bracketed disk label with type 1, count 0 and pointer 2/15. The game's CDN handler reads this name directly from 17/15. FLIP.LIB checks the title and side digit in this string before proceeding. MECC$$DISK is a separate 40-byte cataloged binary.
- A structure’s `bytes` restores nonzero spans over a zero-filled sector. File headers and name entries are assembled. File-sector `padding` retains pre-existing bytes after EOF at their original offsets, including text or code left over from earlier contents. `list_residue` retains extra T/S-list bytes. The build checks for duplicate ownership and requires exactly 560 assigned sectors on each side.

## Stored padding and residue

| Location | What supplies the bytes |
| --- | --- |
| Side 1 track 0, logical offsets $F2E–$FFF | Tail following the relocated RWTS range, retained in track0-tail.bin. The second-stage assembly also identifies the older DOS fragment following its buffer initializer. |
| Side 1 system loader $34AF–$35FF | 337-byte suffix identical to RWTS at side 1 logical byte offset $0BAF. The source preserves its stored copy. |
| Side 1 title block after the stream ($7D18–$7EFF) | title-tail.bin, including old DOS text. Its offset is measured from the end of the allocation. A longer edited title can use these bytes. |
| Side 1 file manager $6AC4–$6AFF in staging | Last 60 staged bytes lie beyond the relocation endpoint. The assembly identifies the boundary. |
| Side 1 resident block $912B–$92FF | Tail after the vector installer returns. The release later loads other assets into part of this memory, including OREGON.IMA at $9204. |
| Side 1 language card $F657–$F77F and $FCAC–$FEFF | hunt-tail.bin and language-card-tail.bin retain the bytes between or after complete hunt/image objects. The former contains an older loader fragment with absolute references into $BE00. The latter duplicates 596 bytes beginning at $8CAC in the resident image. |
| Side 1 page 142 | One reserved zero-filled sector. |
| Side 2 pages 1–15 | Reserved track-zero contents after the standalone prompt. The cold boot returns to firmware from page 0. |
| Side 2 free bitmap | 25 free sectors, stored in map order in side2-free.bin. Their previous contents include nonzero data. |

The release reproducer preserves the contents of these ranges independently of the executable source, including historical fragments whose earlier use is unknown. To inspect all 35 original and rebuilt bit counts, open the [release audit](evidence/audit.json).
