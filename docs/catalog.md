# Catalog atlas

Read page numbers in decimal. Each arrow includes both endpoints and preserves the file’s sector order. For example, page 334 is track 20, logical sector 14. Read the two header words of a DOS binary as its suggested address and payload length. A caller can override the suggested address.

A **trail overlay** starts at the current BASIC end link. On the replay it is $2ECE after the setup lines have been deleted. PART.LIB enters at line 42000. Most other event overlays enter at 50000. COMMON.LIB also appends to its host, with observed destinations $2198 in MENU, $1E93 in BUY SUPPLIES and $2DD7 in OREGON TRAIL.

**HGR** means streamed output to the selected graphics page ($4000 in the route captures). DUN uses a sector buffer at its supplied AT address or the default I/O buffer. A **stream** stays on disk. TREED reads a field through $0200 into the caller’s Applesoft string. $C000–$CFFF addresses in the table are logical addresses accepted by the engine. Its bank selector maps them to $D000–$DFFF in language-card bank 1.

Locations come from the released T/S lists. Destinations and phases come from the BASIC callers and native command handlers. The executed subset and its actual load targets are recorded in the [route trace](evidence/original-route.json).

## Side 1

| File | T/S list page | Data pages in file order | Destination | Load phase or use | Editable input |
| --- | ---: | --- | --- | --- | --- |
| `HELLO` | 303 | 302→295 | $0801 + native $08A0 | cataloged startup alternative | [basic/hello.bas](../src/basic/hello.bas) + [boot/hello-loader.s](../src/boot/hello-loader.s) |
| `OREGON.IMA` | 280 | 279→273 | $9204 or $C000 | shared menu, trail and ending images | [assets/oregon-ima/layout.json](../src/assets/oregon-ima/layout.json) |
| `TOMB.LIB` | 335 | 334→330 | trail overlay | gravesite display, read and write | [basic/tomb-lib.bas](../src/basic/tomb-lib.bas) |
| `BUY.LIB` | 351 | 350→346 | trail overlay | buy at a fort | [basic/buy-lib.bas](../src/basic/buy-lib.bas) |
| `RIVER.LIB` | 367 | 366→352, 143, 159 | trail overlay | river conditions and decision | [basic/river-lib.bas](../src/basic/river-lib.bas) |
| `PACE.LIB` | 383 | 382→378 | trail overlay | change pace | [basic/pace-lib.bas](../src/basic/pace-lib.bas) |
| `RATION.LIB` | 399 | 398→396 | trail overlay | change rations | [basic/ration-lib.bas](../src/basic/ration-lib.bas) |
| `PART.LIB` | 415 | 414→412 | trail overlay | broken wagon part | [basic/part-lib.bas](../src/basic/part-lib.bas) |
| `TRADE.LIB` | 431 | 430→426 | trail overlay | trade supplies | [basic/trade-lib.bas](../src/basic/trade-lib.bas) |
| `MAP.LIB` | 447 | 446 | trail overlay | map display | [basic/map-lib.bas](../src/basic/map-lib.bas) |
| `TALK.LIB` | 463 | 462→461 | trail overlay | landmark conversation | [basic/talk-lib.bas](../src/basic/talk-lib.bas) |
| `HUNT.LIB` | 479 | 478→475 | trail overlay | hunting instructions, field and results | [basic/hunt-lib.bas](../src/basic/hunt-lib.bas) |
| `LF.LIB` | 495 | 494→491 | trail overlay | lost or found items | [basic/lf-lib.bas](../src/basic/lf-lib.bas) |
| `CROSS.LIB` | 511 | 510→508 | trail overlay | animate crossing outcome | [basic/cross-lib.bas](../src/basic/cross-lib.bas) |
| `L0.PCK` | 527 | 526→512, 158 | HGR | view at Independence | [assets/l0-pck/layout.json](../src/assets/l0-pck/layout.json) |
| `L1.PCK` | 543 | 542→528, 157→152 | HGR | view at the Kansas River crossing | [assets/l1-pck/layout.json](../src/assets/l1-pck/layout.json) |
| `L2.PCK` | 559 | 558→544, 151 | HGR | view at the Big Blue River crossing | [assets/l2-pck/layout.json](../src/assets/l2-pck/layout.json) |
| `L3.PCK` | 271 | 270→256, 150→149 | HGR | view at Fort Kearney | [assets/l3-pck/layout.json](../src/assets/l3-pck/layout.json) |
| `L4.PCK` | 255 | 254→240, 148 | HGR | view at Chimney Rock | [assets/l4-pck/layout.json](../src/assets/l4-pck/layout.json) |
| `M0.PCK` | 239 | 238→226 | HGR | trail map | [assets/m0-pck/layout.json](../src/assets/m0-pck/layout.json) |
| `TS.PCK` | 223 | 222→209 | HGR | tombstone | [assets/ts-pck/layout.json](../src/assets/ts-pck/layout.json) |
| `OREGON1.SEQ` | 207 | 206→192 | stream | eastern landmark dialogue, TALK.LIB | [assets/text/oregon1-seq.records.json](../src/assets/text/oregon1-seq.records.json) |
| `HISCORE.SEQ` | 191 | 190→189 | stream | Oregon Top Ten, management and scoring | [assets/text/hiscore-seq.records.json](../src/assets/text/hiscore-seq.records.json) |
| `TOMB.SEQ` | 175 | 174 | stream | saved gravestone records | [assets/text/tomb-seq.records.json](../src/assets/text/tomb-seq.records.json) |
| `MS0.BIN` | 147 | 146 | $CAE8 | music at Independence | [assets/music/ms0-bin.s](../src/assets/music/ms0-bin.s) |
| `MS1.BIN` | 294 | 293 | $CAE8 | music at the Kansas River crossing | [assets/music/ms1-bin.s](../src/assets/music/ms1-bin.s) |
| `MS2.BIN` | 319 | 318 | $CAE8 | music at the Big Blue River crossing | [assets/music/ms2-bin.s](../src/assets/music/ms2-bin.s) |
| `MS3.BIN` | 329 | 328→327 | $CAE8 | music at Fort Kearney | [assets/music/ms3-bin.s](../src/assets/music/ms3-bin.s) |
| `MS4.BIN` | 345 | 344 | $CAE8 | music at Chimney Rock | [assets/music/ms4-bin.s](../src/assets/music/ms4-bin.s) |
| `VAR.BIN` | 377 | 376→368, 145→144, 173→167 | $9902 | restore scalars, arrays and string heap | [assets/state/trail-state.json](../src/assets/state/trail-state.json) |
| `PT.BIN` | 395 | 394 | $0069 | install BASIC pointers before trail loop | [assets/state/trail-state.json](../src/assets/state/trail-state.json) |
| `TS.BIN` | 411 | 410 | $CAE8 | gravestone tune | [assets/music/ts-bin.s](../src/assets/music/ts-bin.s) |
| `PRAIRIE.IMA` | 425 | 424→419 | $C000 | eastern trail scenery | [assets/prairie-ima/layout.json](../src/assets/prairie-ima/layout.json) |
| `FIRST.IMA` | 445 | 444→432, 166→165 | $C000 or $2000 | opening menu and end-game scoreboard | [assets/first-ima/layout.json](../src/assets/first-ima/layout.json) |
| `EVENTS.IMA` | 460 | 459→455 | $CBE8 | load wagon and trail event artwork | [assets/events-ima/layout.json](../src/assets/events-ima/layout.json) |
| `RIVER.IMA` | 474 | 473→469 | $9204 | crossing animation | [assets/river-ima/layout.json](../src/assets/river-ima/layout.json) |
| `COMMON.LIB` | 490 | 489→485 | append at host end | shared keyboard, disk, text-window and error routines | [basic/common-lib.bas](../src/basic/common-lib.bas) |
| `MECC$$DISK` | 507 | 506 | header $4000 | cataloged identity record, no game load found | [assets/state/mecc-disk.s](../src/assets/state/mecc-disk.s) |
| `OREGON TRAIL` | 225 | 224, 208, 188→176, 164→160, 292→288, 317→304 | $0801 | journey and landmark loop | [basic/oregon-trail.bas](../src/basic/oregon-trail.bas) |
| `BUY SUPPLIES` | 326 | 325→320, 343→336, 393→385 | $0801 | Matt’s General Store | [basic/buy-supplies.bas](../src/basic/buy-supplies.bas) |
| `MENU` | 384 | 409→400, 418→416, 454→448, 468→464, 484 | $0801 | startup menu and party setup | [basic/menu.bas](../src/basic/menu.bas) |
| `MANAGEMENT` | 483 | 482→480, 505→499 | $0801 | management options (Control-A at MENU 1015) | [basic/management.bas](../src/basic/management.bas) |
| `FLIP.LIB` | 498 | 497→496 | trail overlay | Fort Laramie, change to side 2 | [basic/flip-lib.bas](../src/basic/flip-lib.bas) |

## Side 2

| File | T/S list page | Data pages in file order | Destination | Load phase or use | Editable input |
| --- | ---: | --- | --- | --- | --- |
| `OREGON.IMA` | 303 | 302→296 | $9204 or $C000 | shared menu, trail and ending images | [assets/oregon-ima/layout.json](../src/assets/oregon-ima/layout.json) |
| `PART.LIB` | 319 | 318→316 | trail overlay | broken wagon part | [basic/part-lib.bas](../src/basic/part-lib.bas) |
| `RIVER.LIB` | 335 | 334→320, 31→30 | trail overlay | river conditions and decision | [basic/river-lib.bas](../src/basic/river-lib.bas) |
| `BUY.LIB` | 351 | 350→346 | trail overlay | buy at a fort | [basic/buy-lib.bas](../src/basic/buy-lib.bas) |
| `TRADE.LIB` | 367 | 366→362 | trail overlay | trade supplies | [basic/trade-lib.bas](../src/basic/trade-lib.bas) |
| `TOMB.LIB` | 383 | 382→378 | trail overlay | gravesite display, read and write | [basic/tomb-lib.bas](../src/basic/tomb-lib.bas) |
| `PACE.LIB` | 399 | 398→394 | trail overlay | change pace | [basic/pace-lib.bas](../src/basic/pace-lib.bas) |
| `RATION.LIB` | 415 | 414→412 | trail overlay | change rations | [basic/ration-lib.bas](../src/basic/ration-lib.bas) |
| `MAP.LIB` | 431 | 430 | trail overlay | map display | [basic/map-lib.bas](../src/basic/map-lib.bas) |
| `TALK.LIB` | 447 | 446→445 | trail overlay | landmark conversation | [basic/talk-lib.bas](../src/basic/talk-lib.bas) |
| `HUNT.LIB` | 463 | 462→459 | trail overlay | hunting instructions, field and results | [basic/hunt-lib.bas](../src/basic/hunt-lib.bas) |
| `END.LIB` | 479 | 478→475 | trail overlay | Dalles decision and end of trail | [basic/end-lib.bas](../src/basic/end-lib.bas) |
| `LF.LIB` | 495 | 494→491 | trail overlay | lost or found items | [basic/lf-lib.bas](../src/basic/lf-lib.bas) |
| `CROSS.LIB` | 511 | 510→507 | trail overlay | animate crossing outcome | [basic/cross-lib.bas](../src/basic/cross-lib.bas) |
| `OREGON2.SEQ` | 527 | 526→512, 29→16, 47→41 | stream | western landmark dialogue, TALK.LIB | [assets/text/oregon2-seq.records.json](../src/assets/text/oregon2-seq.records.json) |
| `TOMB.SEQ` | 543 | 542 | stream | saved gravestone records | [assets/text/side2-tomb-seq.records.json](../src/assets/text/side2-tomb-seq.records.json) |
| `L5.PCK` | 559 | 558→546 | HGR | view at Fort Laramie | [assets/l5-pck/layout.json](../src/assets/l5-pck/layout.json) |
| `L6.PCK` | 271 | 270→256, 40→38 | HGR | view at Independence Rock | [assets/l6-pck/layout.json](../src/assets/l6-pck/layout.json) |
| `L7.PCK` | 255 | 254→240, 37 | HGR | view at South Pass | [assets/l7-pck/layout.json](../src/assets/l7-pck/layout.json) |
| `L8.PCK` | 239 | 238→225 | HGR | view at Fort Bridger | [assets/l8-pck/layout.json](../src/assets/l8-pck/layout.json) |
| `L9.PCK` | 223 | 222→208, 36→35 | HGR | view at Green River crossing | [assets/l9-pck/layout.json](../src/assets/l9-pck/layout.json) |
| `L10.PCK` | 207 | 206→192, 34 | HGR | view at Soda Springs | [assets/l10-pck/layout.json](../src/assets/l10-pck/layout.json) |
| `L11.PCK` | 191 | 190→181 | HGR | view at Fort Hall | [assets/l11-pck/layout.json](../src/assets/l11-pck/layout.json) |
| `L12.PCK` | 175 | 174→160, 33→32 | HGR | view at the Snake River crossing | [assets/l12-pck/layout.json](../src/assets/l12-pck/layout.json) |
| `L13.PCK` | 159 | 158→146 | HGR | view at Fort Boise | [assets/l13-pck/layout.json](../src/assets/l13-pck/layout.json) |
| `L16.PCK` | 143 | 142→128, 63→60 | HGR | view at The Dalles | [assets/l16-pck/layout.json](../src/assets/l16-pck/layout.json) |
| `L17.PCK` | 127 | 126→112, 59→54 | HGR | view at the Willamette Valley | [assets/l17-pck/layout.json](../src/assets/l17-pck/layout.json) |
| `L15.PCK` | 111 | 110→96, 53 | HGR | view at Fort Walla Walla | [assets/l15-pck/layout.json](../src/assets/l15-pck/layout.json) |
| `M0.PCK` | 95 | 94→82 | HGR | trail map | [assets/m0-pck/layout.json](../src/assets/m0-pck/layout.json) |
| `TS.PCK` | 79 | 78→65 | HGR | tombstone | [assets/ts-pck/layout.json](../src/assets/ts-pck/layout.json) |
| `MS5.BIN` | 52 | 51 | $CAE8 | music at Fort Laramie | [assets/music/ms5-bin.s](../src/assets/music/ms5-bin.s) |
| `MS6.BIN` | 295 | 294 | $CAE8 | music at Independence Rock | [assets/music/ms6-bin.s](../src/assets/music/ms6-bin.s) |
| `MS7.BIN` | 315 | 314 | $CAE8 | music at South Pass | [assets/music/ms7-bin.s](../src/assets/music/ms7-bin.s) |
| `MS8.BIN` | 345 | 344 | $CAE8 | music at Fort Bridger | [assets/music/ms8-bin.s](../src/assets/music/ms8-bin.s) |
| `MS9.BIN` | 361 | 360 | $CAE8 | music at Green River crossing | [assets/music/ms9-bin.s](../src/assets/music/ms9-bin.s) |
| `MS10.BIN` | 377 | 376 | $CAE8 | music at Soda Springs | [assets/music/ms10-bin.s](../src/assets/music/ms10-bin.s) |
| `MS11.BIN` | 393 | 392 | $CAE8 | music at Fort Hall | [assets/music/ms11-bin.s](../src/assets/music/ms11-bin.s) |
| `MS12.BIN` | 411 | 410 | $CAE8 | music at the Snake River crossing | [assets/music/ms12-bin.s](../src/assets/music/ms12-bin.s) |
| `MS13.BIN` | 429 | 428 | $CAE8 | music at Fort Boise | [assets/music/ms13-bin.s](../src/assets/music/ms13-bin.s) |
| `MS14.BIN` | 444 | 443 | $CAE8 | music at the Blue Mountains | [assets/music/ms14-bin.s](../src/assets/music/ms14-bin.s) |
| `MS15.BIN` | 458 | 457 | $CAE8 | music at Fort Walla Walla | [assets/music/ms15-bin.s](../src/assets/music/ms15-bin.s) |
| `MS16.BIN` | 474 | 473 | $CAE8 or $0481 | music at The Dalles | [assets/music/ms16-bin.s](../src/assets/music/ms16-bin.s) |
| `FLOAT` | 490 | 489→480, 50→48, 64, 81→80, 145→144, 180→178 | $0801 | Columbia River raft | [basic/float.bas](../src/basic/float.bas) |
| `ORSPRITE.IMA` | 506 | 505→501 | $C000 | raft, rocks and signs | [assets/orsprite-ima/layout.json](../src/assets/orsprite-ima/layout.json) |
| `TS.BIN` | 541 | 540 | $CAE8 | gravestone tune | [assets/music/ts-bin.s](../src/assets/music/ts-bin.s) |
| `MOUNTAINS.IMA` | 545 | 544, 177→176, 224, 293→288 | $C000 | western trail scenery following disk flip | [assets/mountains-ima/layout.json](../src/assets/mountains-ima/layout.json) |
| `RIVER.IMA` | 313 | 312→308 | $9204 | crossing animation | [assets/river-ima/layout.json](../src/assets/river-ima/layout.json) |
| `MECC$$DISK` | 343 | 342 | header $4000 | cataloged identity record, no game load found | [assets/state/side2-mecc-disk.s](../src/assets/state/side2-mecc-disk.s) |
| `MENU` | 359 | 358→354 | $0801 | request side 1 and reload MENU | [basic/side2-menu.bas](../src/basic/side2-menu.bas) |
| `WIN` | 375 | 374→368, 307→304, 341→336 | $0801 | arrival, points and ranking | [basic/win.bas](../src/basic/win.bas) |
| `DALLESUTIL.OBJ` | 391 | 390→384, 353→352, 409→407 | $3000 | FLOAT line 1010 installs six raft commands | [native/raft.s](../src/native/raft.s) |
| `FLIP.LIB` | 406 | 405→404 | append at host end | return to side 1 | [basic/side2-flip-lib.bas](../src/basic/side2-flip-lib.bas) |
| `COMMON.LIB` | 427 | 426→422 | append at host end | shared keyboard, disk, text-window and error routines | [basic/side2-common-lib.bas](../src/basic/side2-common-lib.bas) |
| `RIVER.PCK` | 442 | 441→439 | HGR | Columbia River raft background | [assets/river-pck/layout.json](../src/assets/river-pck/layout.json) |
| `L14.PCK` | 456 | 455→448, 403→400, 421→416, 438→437 | HGR | view at the Blue Mountains | [assets/l14-pck/layout.json](../src/assets/l14-pck/layout.json) |
| `HELLO` | 472 | 471 | $0801 | cataloged wrong-side message | [basic/side2-hello.bas](../src/basic/side2-hello.bas) |
| `MS17.BIN` | 500 | 499 | $CAE8 | music at the Willamette Valley | [assets/music/ms17-bin.s](../src/assets/music/ms17-bin.s) |
| `TEST FLOAT` | 539 | 538 | $0801 | cataloged test driver for FLOAT | [basic/test-float.bas](../src/basic/test-float.bas) |
