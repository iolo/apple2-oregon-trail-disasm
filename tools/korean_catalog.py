"""Extract translator rows from the two source placement maps."""
import argparse
import csv
import io
import json
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
SRC = ROOT / 'src'
CATALOG = ROOT / 'localization/catalog.tsv'
FIELDS = 'id sides english korean handling context window keys controls code_change variables'.split()

# Ordered regions refer to coordinates in the editable indexed PNGs.
ART = {
    'boot-title/page': [('title', 'The Oregon Trail'), ('logo', 'MECC'),
                        ('credit', 'minnesota educational computing corporation'),
                        ('copyright', 'COPYRIGHT 1985')],
    'first-ima/image-01': [('banner', 'The Oregon Trail')],
    'first-ima/image-04': [('banner', 'The Oregon Top Ten')],
    'first-ima/image-05': [('banner', 'On Arriving in Oregon')],
    'm0-pck/page': [(s, t) for s, t in zip(
        ('title', 'west', 'east', 'key1', 'key2', 'key3', 'key4', 'key5'),
        ('Map of the Oregon Trail', 'FINISH', 'START', 'Forts', 'Landmarks',
         'Your route', 'Rivers', 'Mountains'))],
    'l6-pck/page': [('signatures', 'Zeke, Phillips, Charlie, De Smet, Johnson (rock inscriptions)')],
    'oregon-ima/image-08': [('keyboard', 'I O P / K ; / , . /')],
    'orsprite-ima/image-07': [('sign', 'Directional arrow')],
}
QSTRING = re.compile(r'"([^"]*)(?:"|$)')
NOTES = {
    ('buy-lib', 50000): 'Center box on the larger rendered width of landmark and date.',
    ('trade-lib', 50250): 'Choose the item label from L and quantity F (one or multiple).',
    ('trade-lib', 50255): 'Replace English byte slicing with quantity-aware wording.',
    ('trade-lib', 50260): 'Replace English byte slicing with quantity-aware wording.',
    ('river-lib', 50005): 'Preserve RW (width) and RD (depth), both in feet. Green River replay: 407 and 21.1.',
}


def row(key, sides, en, handling, context, window='', keys='', controls='', change=''):
    return dict(zip(FIELDS, (key, ','.join(map(str, sorted(sides))), en, '', handling,
                             context, window, keys, controls, change, '')))


def basic_rows(path, sides, filenames):
    for line in path.read_text().splitlines():
        number, code = line.split(' ', 1)
        if code.startswith('REM'):
            continue
        name = path.stem
        change = NOTES.get((name, int(number)), '')
        data = code.startswith('DATA ')
        if data:
            literals = [(i, s.strip().strip('"'), '') for i, s in enumerate(code[5:].split(','), 1)]
        else:
            literals = [(i, m[1], code[:m.start()].rsplit(':', 1)[-1])
                        for i, m in enumerate(QSTRING.finditer(code), 1)]
        masked = QSTRING.sub('""', code)
        if not change and re.search(r'(LEFT\$|MID\$|RIGHT\$|LEN)\s*\(', masked):
            change = 'Check byte indexing or padding at this expression.'
        controls = ' '.join(sorted(set(re.findall(r'\b(?:CC\$|CE\$|CF\$|CL\$|CM\$|INVERSE|NORMAL|CHR\$\s*\(\d+\))', masked))))
        keys = 'Y/N' if 'GOSUB 30100' in masked else 'Space' if 'GOSUB 30000' in masked else ''
        masks = re.findall(r'& INP,[^:]*?"([^"]+)"', code)
        if masks:
            keys = ', '.join(masks)
        window = ' / '.join(re.findall(r'& (?:DFW|WIND)\b[^:]*', code)) or 'HGR (caller)'
        if name == 'river-lib' and number == '50005':
            window = 'WIND 7, DFW 7 AT 20,60,220,119 (50001)'
        if name == 'side2-hello':
            window, keys = 'TEXT', 'key latch'
        variables = ', '.join(dict.fromkeys(re.findall(r'\b[A-Z][0-9A-Z]?(?:\$|%)?(?![A-Z0-9])', masked)))
        for i, en, prefix in literals:
            handling = 'translate'
            if name in ('hello', 'side2-hello'):
                handling = 'keep: hardware text'
            elif name == 'test-float' or (name == 'menu' and number == '29000'):
                handling = 'keep: test or ASCII input'
            elif re.search(r'\b(?:PN|QN)\$ = $|& (?:APP|DUN|OPEN|RFL|RNH),', prefix) or en.rstrip() in filenames or en in ('MS', '.PCK', '.BIN', '.SEQ', 'OREGON'):
                handling = 'keep: file or disk identity'
            elif en in ('Y', 'N', '-1', 'L') or '& INP,' in prefix or '& TWRITE,' in prefix:
                handling = 'keep: key or protocol'
            elif not en.strip() or re.fullmatch(r'[-+]?\d+(\.\d+)?', en):
                handling = 'keep: structural or numeric'
            elif re.search(r'\\x[0-9a-f]{2}', en):
                handling = 'inspect encoded bytes'
            if name in ('buy-supplies', 'oregon-trail', 'win') and number in ('200', '250') and 'RIGHT$' in code and en == '.':
                handling = 'keep: decimal formatter'
            if data and name == 'management' and number in ('20000', '20010') and i % 3 == 1:
                handling = 'review name'
            entry = row(f'{name}/{number}/{"data" if data else "str"}{i}', sides, en,
                      handling, code, window, keys, controls, change)
            entry['variables'] = variables
            yield entry
        if not literals and change and (name, int(number)) in NOTES:
            yield row(f'{name}/{number}/expression', sides, '', 'adapt expression',
                      code, window, keys, controls, change)


def record_rows(path, sides):
    for slot, record in enumerate(json.loads(path.read_text())):
        fields = record['text'].split('\r')
        for i, en in enumerate(fields):
            if path.name.startswith('oregon'):
                context = 'TALK.LIB 50010: ' + fields[0] + ' tells you: "' + fields[1] + '"'
                handling = ['review name', 'translate'][i] if i < 2 else 'keep: slot residue'
                window = 'DFW 7 AT 20,40,230,151'
            elif path.name.startswith('hiscore'):
                context = f'Top Ten place {i // 3 + 1}, field {i % 3 + 1}'
                handling = ('review name', 'keep: score', 'translate')[i % 3] if i < 30 else 'keep: stream residue'
                window = 'MENU 2005-2015; WIN 530'
            else:
                context, handling, window = '49-byte tombstone slot or sector tail', 'keep: saved game', ''
            yield row(f'{path.name}/slot{slot}/field{i}', sides, en, handling, context,
                      window, controls='CR; fixed seek stride' if 'hiscore' not in path.name else 'CR stream')


def extract():
    sources = {}
    names = set()
    for side in (1, 2):
        layout = json.loads((SRC / f'side{side}.json').read_text())
        for sector in layout['structures']:
            for i, record in enumerate(sector.get('entries', [])):
                if record and record['type'] == 1:
                    yield row(f'side{side}/catalog/{sector["page"]}/{i}', [side], record['name'],
                              'keep: disk identity', 'CDN reads catalog name, MID$ tests title and side digit.')
        for item in layout['allocations']:
            names.add(item['name'])
            for part in item['parts']:
                sources.setdefault(SRC / part['source'], set()).add(side)
    for path, sides in sorted(sources.items()):
        if path.suffix == '.bas':
            yield from basic_rows(path, sides, names)
        elif path.name.endswith('.records.json'):
            yield from record_rows(path, sides)
        elif path.name == 'trail-state.json':
            for key, value in json.loads(path.read_text())['heap'].items():
                keep = key.startswith(('unused_', 'WC$')) or value.isnumeric() or re.fullmatch(r'[\d.]+', value) or key in ('PN$', 'CF$', 'CE$', 'CM$', 'CL$', 'CC$', 'D$')
                yield row('VAR.BIN/' + key, sides, value, 'keep: state bytes' if keep else 'translate',
                          'Trail state string ' + key, 'HGR (trail and overlays)')
        elif path.name == 'layout.json':
            for file in sorted(path.parent.glob('*.png')):
                asset = f'{path.parent.name}/{file.stem}'
                for region, en in ART.get(asset, [('image', '')]):
                    yield row(f'{asset}/{region}', sides, en, 'review artwork' if en else 'keep: scenery or sprite',
                              str(file.relative_to(ROOT)), 'HGR artwork')
        elif path.suffix == '.s':
            for line in path.read_text().splitlines():
                m = re.search(r'^\s*(?:high_text|\.byte)\s+[^";]*"([^"]+)"', line)
                if not m:
                    continue
                en = m[1]
                address = re.search(r'; \$(\w+)', line)
                suffix = re.search(r"'(.)' \| \$80", line)
                label = address[1] if address else en.strip() + (suffix[1] if suffix else '')
                if path.name == 'commands.s' and label == '6834':
                    handling, window, keys = 'translate', 'HGR SPACE', 'Space'
                elif path.name == 'side2.s' or (path.name in ('hello-loader.s', 'side1.s', 'load-system.s') and any(w in en.lower() for w in ('requires', 'error', 'ram', 'drive'))):
                    handling, window, keys = 'keep: hardware text', 'TEXT', ''
                else:
                    handling, window, keys = 'keep: native table or protocol', '', ''
                yield row(f'{path.stem}/{label}', sides, en, handling, line.strip(), window, keys)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--check', action='store_true')
    parser.add_argument('--output', type=Path, default=CATALOG)
    args = parser.parse_args()
    rows = list(extract())
    ids = {r['id'] for r in rows}
    if len(ids) != len(rows):
        raise ValueError('duplicate source ID')
    if args.output.exists():
        with args.output.open(newline='') as stream:
            for old in csv.DictReader(stream, delimiter='\t'):
                if old['korean']:
                    match = next((r for r in rows if r['id'] == old['id']), None)
                    if not match or match['english'] != old['english']:
                        sys.exit('Edited source for translated entry ' + old['id'])
                    match['korean'] = old['korean']
    out = io.StringIO(newline='')
    writer = csv.DictWriter(out, FIELDS, delimiter='\t', lineterminator='\r\n')
    writer.writeheader()
    writer.writerows(rows)
    encoded = out.getvalue().encode('utf-8')
    if args.check:
        if args.output.read_bytes() != encoded:
            sys.exit('Catalog differs from current sources')
    else:
        args.output.write_bytes(encoded)
    print(f'{len(rows)} unique catalog entries')


if __name__ == '__main__':
    main()
