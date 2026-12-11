"""Verify native keyboard replay, buffered characters, captured pixels and disk placement."""
import json

from PIL import Image
import applesoft
from disks import ROOT, sectors, physical_index
from korean_probe import OUT, FONT
from verify import files, require


def check_pixels(run, screen, line, side, inverse=False):
    events = [d for d in run['probe']['draws'] if d['line'] == line and
              d['side'] == side and d['inverse'] == inverse]
    require({d['glyph'] for d in events} == {30, 31}, f'{screen}: missing cell')
    with Image.open(OUT/'observed'/f'{screen}.png') as image:
        for d in events:
            rows = FONT[8*(d['glyph']-30):8*(d['glyph']-29)]
            require(bytes(d['rows']) == rows, f'{screen}: staging bitmap')
            for y, row in enumerate(rows):
                for x in range(7):
                    dot = bool(image.getpixel((d['x']+x, d['y']+y)))
                    require(dot == (bool(row & (1 << x)) ^ inverse), f'{screen}: pixel {x},{y}')


def main():
    for n in [250, 251]:
        try:
            applesoft.assemble('10 REM ' + 'a'*(n-1), max_body=250)
        except ValueError as exc:
            require(n == 251 and '251 tokenized bytes' in str(exc), str(exc))
        else:
            require(n == 250, 'accepted oversized line')
    run = json.loads((OUT/'observed/run.json').read_text())
    trace = run['probe']
    slots = json.loads((ROOT/'src/assets/text/oregon1-seq.records.json').read_text())
    speech = slots[10]['text'].split('\r')[1]
    speaker = slots[11]['text'].split('\r')[0]
    require(len(speech) == 245 and trace['dialogue'] == f'{speech}\r{speaker}\r', 'TREED continuation')
    a = b'1 \x1e\x1f 23'
    require(bytes(trace['decoded']) == a + b'AB '*79 + b'AB\x1f END' + a, 'decoded message stream')
    require(0x9f in trace['wraps'], 'inverse cell at wrap boundary')
    for screen, line, side, inverse in [('menu',1005,1,False),('probe-wrap',151,1,True),
                                       ('probe-heading',152,1,True),('probe-trade',155,1,False),
                                       ('green-river',50005,2,False)]:
        check_pixels(run, screen, line, side, inverse)
    require(trace['headingWidth'] == 58, 'heading pixel width')
    with Image.open(OUT/'observed/probe-heading.png') as heading:
        for x in range(100, 180):
            require(bool(heading.getpixel((x, 2))) == (108 <= x <= 170), 'heading box edges')
    require(all(r['checkedAtPrompt'] and r['end'] + r['guardBytes'] == r['page'] == 0x4000
                for r in trace['rivers']) and {r['side'] for r in trace['rivers']} == {1,2}, 'river guard')
    require(run['greenRiver']['width'] == 407 and round(run['greenRiver']['depth'],1) == 21.1, 'river values')
    require('May 17, 1848' in run['checkpoints']['green-river']['text'], 'seeded date')
    placement = json.loads((OUT/'placement.json').read_text())['placement']
    raw = sectors(OUT/'side1.woz')
    content = dict(files(raw))
    require(len(content['KOTEXT']) == placement['stored_bytes'], 'catalog size')
    require(content['OREGON1.SEQ'][:18] == b'Fixture speaker\r\x0eA', 'slot reference')
    vtoc = physical_index(272)*256
    original = sectors(ROOT/'oregon-disk1.woz')
    require(raw[vtoc:vtoc+256] == original[vtoc:vtoc+256], 'VTOC')
    print('Verified cold boot, menu/river glyph pixels, wrap, heading, quantities and dialogue.')


if __name__ == '__main__':
    main()
