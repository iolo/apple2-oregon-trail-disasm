"""Build disposable text-path fixtures from the English source disks."""
import json
import shutil
import tempfile
from pathlib import Path

import applesoft
import build
import pictures

ROOT = build.ROOT
PROBE = ROOT / 'localization/probe'
OUT = ROOT / 'build/korean-probe'
FONT = bytes([0x7f, 0x41, 0x49, 0x55, 0x55, 0x49, 0x41, 0x7f,
              0x7f, 0x08, 0x1c, 0x3e, 0x7f, 0x3e, 0x1c, 0x08])
CELL0 = bytes([0x80, 0])
CELL1 = bytes([0x80, 1])
MESSAGES = [b'1 ' + CELL0 + CELL1 + b' 23', b'AB ' * 79 + b'AB' + CELL1 + b' END',
            CELL1 + b' ' + CELL0]


def substitute(text, old, new):
    if text.count(old) != 1:
        raise ValueError(f'expected one occurrence of {old!r}')
    return text.replace(old, new)


def package(source, work):
    (source / 'font.bin').write_bytes(FONT)
    data = bytearray()
    offsets = []
    for message in MESSAGES:
        offsets.append(0x3030 + len(data))
        data.extend(message + b'\0')
    (source / 'messages.bin').write_bytes(data)
    (source / 'offsets.inc').write_text(
        f'entries = {len(offsets)}\nlow: .byte ' + ','.join(str(p % 256) for p in offsets)
        + '\nhigh: .byte ' + ','.join(str(p // 256) for p in offsets) + '\n')
    shutil.copy(PROBE / 'install.s', source)
    binary = build.native(source / 'install.s', work)
    (source / 'probe.bin').write_bytes(binary)
    return len(binary)


def patch_engine(source):
    path = source / 'native/commands.s'
    text = substitute(path.read_text(), 'jsr  interpret_character', 'jsr  probe_character')
    text = substitute(text, 'lookup_glyph:\n        tax\n        lda  $030c',
                      'lookup_glyph:\n        jmp probe_lookup\n        nop')
    tail = text.index('; End of the resident code.')
    path.write_text(text[:tail] + (PROBE / 'renderer.s').read_text()
                    + '\n.res $9300-*,0\n')


def patch_basic(source):
    path = source / 'basic/menu.bas'
    text = substitute(path.read_text(), 'LOMEM: 39958:', 'LOMEM: 39958: & RNH,"KOTEXT":')
    text = substitute(text, 'GOTO 1000\n500', '''GOSUB 150: GOTO 1000
150 & OPEN,"OREGON1.SEQ": & TPTR,2560: & TREED,CM$,A$: & TREED,CM$,B$,Z: & TREED,CM$,C$: PRINT B$;C$: & TPTR,2816: & TREED,CM$,A$: PRINT A$: & TPTR,0: & TREED,CM$,A$: & TREED,CM$,B$: & CLOSE
151 & WIND: PRINT B$: PRINT "\\x0eB": PRINT CL$: & DFW,7 AT 40,50,30,120: & WIND,7: INVERSE : PRINT "\\x0eA"CC$: NORMAL
152 & WIND: & CO: PRINT "\\x0eA";:Z = PEEK (25914): PRINT : & BOX,139 - INT (Z / 2) - 2,1,139 + INT ((Z + 1) / 2) + 2,22,3: & CO,,4: INVERSE : PRINT "\\x0eA"CC$: NORMAL
153 FOR F = 1 TO 2: IF F = 1 THEN Z$ = "\\x0eA"
154 IF F > 1 THEN Z$ = "\\x0eC"
155 PRINT F" "Z$: NEXT : RETURN
500''')
    text = substitute(text, 'PRINT "You may:": PRINT\n1010', 'PRINT "\\x0eA": PRINT\n1010')
    path.write_text(text)
    path = source / 'basic/river-lib.bas'
    path.write_text(substitute(path.read_text(), '50005 PRINT : PRINT "', '50005 PRINT "\\x0eC": PRINT "'))
    path = source / 'assets/text/oregon1-seq.records.json'
    slots = json.loads(path.read_text())
    slots[0]['text'] = 'Fixture speaker\r\x0eA\r'
    path.write_text(json.dumps(slots))
    for path in (source / 'basic').glob('*.bas'):
        applesoft.assemble(path.read_text(), max_body=250)


def allocate(layout, source, work):
    entries = {e['name']: e for e in layout['allocations']}
    slots = [s for s in layout['structures'] if s['kind'] == 'catalog']
    records = {r['name']: r for s in slots for r in s['entries'] if r}
    pages = []
    changes = []
    page_path = source / 'assets/l0-pck/layout.json'
    page_spec = json.loads(page_path.read_text())
    _, _, pixels = pictures.read_png(page_path.parent / 'page.png', columns=True)
    page_spec['packets'] = pictures.smallest_recipe(pixels)
    page_path.write_text(json.dumps(page_spec))
    if pictures.unpack(pictures.assemble(page_path))[0] != pixels:
        raise ValueError('L0.PCK recompression changed pixels')
    for name in ('L2.PCK', 'COMMON.LIB', 'OREGON TRAIL', 'L0.PCK'):
        entry = entries[name]
        size = len(build.payload(entry, source, work))
        required = (size + 255) // 256
        tail = entry['pages'][required:]
        pages.extend(tail)
        changes.append(dict(file=name, stored_bytes=size, released=tail))
        entry['pages'] = entry['pages'][:required]
        records[name]['count'] = 1 + required
        # Padding beyond the new EOF is disposable for this localized file.
        entry.pop('padding', None)
    menu = entries['MENU']
    while len(build.payload(menu, source, work)) > 256 * len(menu['pages']):
        menu['pages'].append(pages.pop())
        records['MENU']['count'] += 1
    index, *data = pages
    entry = dict(name='KOTEXT', list=index, pages=data, load=0x3000, header='binary',
                 parts=[dict(source='probe.bin')])
    stored = len(build.payload(entry, source, work))
    if (stored + 255) // 256 != len(data):
        raise ValueError(f'fixture needs {stored} stored bytes; proposed data pages {data}')
    sector = next(s for s in slots if None in s['entries'])
    slot = sector['entries'].index(None)
    sector['entries'][slot] = dict(name='KOTEXT', list=index, type=132, count=len(pages))
    layout['allocations'].append(entry)
    return dict(reclaimed=changes, file=entry['name'], stored_bytes=stored, ts_list=index,
                data_pages=data, catalog_page=sector['page'], slot=slot, free_sectors=0,
                vtoc_changed=False)


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=OUT) as temp:
        work = Path(temp)
        source = work / 'src'
        shutil.copytree(ROOT / 'src', source)
        size = package(source, work)
        patch_basic(source)
        patch_engine(source)
        report = dict(glyphs=2, bitmap_bytes=len(FONT), message_bytes=sum(len(m)+1 for m in MESSAGES),
                      package_bytes=size, files=[])
        for side in (1, 2):
            layout = json.loads((source / f'side{side}.json').read_text())
            if side == 1:
                report['placement'] = allocate(layout, source, work)
            for e in layout['allocations']:
                if e['name'] in ('MENU', 'OREGON1.SEQ', 'RIVER.LIB'):
                    report['files'].append(dict(side=side, file=e['name'], pages=e['pages'],
                                                stored_bytes=len(build.payload(e, source, work))))
            raw = build.build_side(layout, source, work)
            build.create(OUT / f'side{side}.woz', raw)
        (OUT / 'placement.json').write_text(json.dumps(report, indent=2) + '\n')


if __name__ == '__main__':
    main()
