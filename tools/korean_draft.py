"""Compile the catalog and lay out both disk sides, optionally writing playable images."""
import argparse
import csv
import hashlib
import json
import math
from pathlib import Path
import re
import shutil
import tempfile

import applesoft
import build
import korean_art
import korean_release
from korean_catalog import CATALOG, QSTRING, extract
from korean_text import Messages, read_font, reference

ROOT = build.ROOT
OUT = ROOT/'build/korean-review'


def encoded_sources(source, replacements):
    """Substitute references in temporary copies, preserving all BASIC controls."""
    for path in (source/'basic').glob('*.bas'):
        lines = []
        for line in path.read_text().splitlines():
            number, code = line.split(' ',1)
            key = f'{path.stem}/{number}'
            if code.startswith('DATA '):
                fields = code[5:].split(',')
                code = 'DATA ' + ','.join(replacements.get(f'{key}/data{i}', field)
                                           for i,field in enumerate(fields,1))
            elif not code.startswith('REM'):
                matches = list(QSTRING.finditer(code))
                for i,m in reversed(list(enumerate(matches,1))):
                    replacement = replacements.get(f'{key}/str{i}')
                    if replacement is not None:
                        code = code[:m.start(1)] + replacement + code[m.end(1):]
            lines.append(number+' '+code)
        text = '\n'.join(lines)+'\n'
        applesoft.assemble(text,max_body=250)
        path.write_text(text)
    path = source/'assets/state/trail-state.json'
    state = json.loads(path.read_text())
    for key, text in state['heap'].items():
        state['heap'][key] = replacements.get('VAR.BIN/'+key,text)
    path.write_text(json.dumps(state))


def records(source, refs, messages, side):
    # Keep both direct-seek fields. Store their encoded messages in the same
    # slot tail when they fit, otherwise the ordinary side pool serves them.
    path = source/f'assets/text/oregon{side}-seq.records.json'
    slots = json.loads(path.read_text())
    inside = {}
    for i, slot in enumerate(slots):
        fields = slot['text'].split('\r')
        prefix = ''.join(refs[f'{path.name}/slot{i}/field{j}']+'\r' for j in range(2))
        data = bytearray(prefix.encode('ascii'))
        for j in (0,1):
            key = f'{path.name}/slot{i}/field{j}'
            text = messages[key]
            payload = text + b'\0'
            if text not in inside and len(data)+len(payload) <= slot['size']:
                inside[text] = i*256 + len(data)
                data.extend(payload)
        slot['text'] = data.decode('latin1')
        if slot['size'] != 256 or len(fields) < 2:
            raise ValueError(f'{path}: unexpected slot {i}')
    if len(slots) != (15 if side==1 else 36):
        raise ValueError('unexpected dialogue count')
    path.write_text(json.dumps(slots))
    packed = build.records(path)
    for i in range(len(slots)):
        got = packed[i*256:].split(b'\r',2)[:2]
        if got != [refs[f'{path.name}/slot{i}/field{j}'].encode() for j in range(2)]:
            raise ValueError(f'bad direct seek to slot {i}')
    return inside


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--images', type=Path, help='also emit both playable WOZ images')
    parser.add_argument('--fixture', choices=['journey','tomb'], help='exercise late game paths on disposable disks')
    parser.add_argument('--synthetic', action='store_true', help='use distinguishable diagnostic cells of the same size')
    parser.add_argument('--report-dir', type=Path, default=OUT)
    args = parser.parse_args()
    out = args.report_dir
    approved = '1c41f7f7a63f26d2d74ca4001e6896339fbcb2d33b738cc75c349985c3ce8eb6'
    if args.images and hashlib.sha256(CATALOG.read_bytes()).hexdigest() != approved:
        raise ValueError('Korean images require wording reviewed against the catalog hash')
    if (args.synthetic or args.fixture) and args.images and args.images.resolve() == ROOT/'build/korean':
        raise ValueError('use a disposable output directory for diagnostic images')
    out.mkdir(parents=True,exist_ok=True)
    with CATALOG.open(newline='') as stream:
        rows = {r['id']:r for r in csv.DictReader(stream,delimiter='\t')}
    for row in extract():
        if rows[row['id']]['english'] != row['english']:
            raise ValueError('stale English ' + row['id'])
    active = [r for r in rows.values() if r['handling'] in ('translate','review name')]
    if missing := [r['id'] for r in active if not r['korean']]:
        raise ValueError(f'missing draft entries: {missing}')
    # Each distinct message first lives on the earliest side that needs it.
    active.sort(key=lambda r:r['sides'][0])
    texts = [r['korean'] for r in active if r['korean'] != '∅' and not r['korean'].isascii()]
    chars = [c for t in texts for c in t if ord(c)>127]
    eastern = {c for r in active if '1' in r['sides'] for c in r['korean']}
    alphabet = Messages(texts,chars,eastern)
    artchars = {c for asset,items in korean_art.REGIONS.items() for k in items
                for c in rows[f'{asset}/{k}']['korean'] if ord(c)>127}
    artchars.update(c for c in rows['l6-pck/page/signatures']['korean'] if ord(c)>127)
    cells = read_font(set(chars)|artchars)
    # Literal ASCII and grammatical omissions stay inline. The decoder only
    # needs a reference for messages containing at least one bitmap cell.
    refs, blobs = {}, {}
    for r in active:
        text = r['korean']
        if text == '∅':
            value = ''
        elif text.isascii():
            value = text
        else:
            value = reference(alphabet.indices[text])
        refs[r['id']] = value
        encoded = alphabet.pack('' if text=='∅' else text)
        if alphabet.unpack(encoded) != ('' if text=='∅' else text):
            raise ValueError('codec round trip: '+r['id'])
        blobs[r['id']] = encoded
    report = {'catalog_sha256':hashlib.sha256(CATALOG.read_bytes()).hexdigest(),
              'cells':len(alphabet.characters), 'bitmap_bytes':8*len(alphabet.characters),
              'sides':[]}
    with tempfile.TemporaryDirectory(dir=out) as temp:
        work = Path(temp)
        source = work/'src'
        shutil.copytree(ROOT/'src',source)
        encoded_sources(source,refs)
        korean_art.prepare(source,rows,cells,out)
        score = source/'assets/text/hiscore-seq.records.json'
        values = json.loads(score.read_text())
        fields = values[0]['text'].split('\r')
        for i in range(30):
            fields[i] = refs.get(f'{score.name}/slot0/field{i}', fields[i])
        values[0]['text'] = '\r'.join(fields)
        score.write_text(json.dumps(values))
        labels = korean_release.patch_runtime(source,work,refs)
        (out/'messages.json').write_text(json.dumps(dict(texts=alphabet.texts, cells=alphabet.characters,
                                                      gates=labels),ensure_ascii=False))
        parts = []
        used = set()
        for side in (1,2):
            inside = records(source,refs,blobs,side)
            needed = {r['korean'] for r in active if str(side) in r['sides']} - used
            strings = [t for t in alphabet.texts if t in needed]
            selected = [c for c in alphabet.characters if (c in eastern)==(side==1)]
            parts.append(dict(inside=inside,texts=strings,cells=selected))
            used.update(strings)
        if parts[0]['texts'] + parts[1]['texts'] != alphabet.texts:
            raise ValueError('noncontiguous message banks')
        if args.fixture:
            trail = source/'basic/oregon-trail.bas'
            if args.fixture == 'journey':
                branch = '1011 IF LM = 5 THEN LM = 16: GOTO 1020'
                trade = source/'basic/trade-lib.bas'
                trade.write_text(trade.read_text().replace('\n50010 ', '\n50002 & WIND: PRINT CL$:L = 2: FOR F = 1 TO 2: GOSUB 50250: PRINT F" "Z$: NEXT : GOSUB 30000\n50010 '))
            else:
                branch = '1011 IF LM = 5 THEN NP = 1:Q = 0: GOSUB 8000'
                tomb = source/'basic/tomb-lib.bas'
                tomb.write_text(re.sub(r'^50040 .*', '50040 PRINT : GOSUB 30000:LN = 0: GOTO 50100', tomb.read_text(), flags=re.M))
            trail.write_text(trail.read_text().replace('\n1015 ', '\n'+branch+'\n1015 '))
        if args.synthetic:
            cells = {c: bytes(((i+1) >> (r%4) ^ (i+1)*(r+1)) & 127 for r in range(8))
                     for i,c in enumerate(alphabet.characters)}
        for path in (source/'basic').glob('*.bas'):
            applesoft.assemble(path.read_text(),max_body=250)
        binaries = korean_release.make_packages(source,work,alphabet,cells,parts,labels)
        for side, binary in enumerate(binaries,1):
            part = parts[side-1]
            layout = json.loads((source/f'side{side}.json').read_text())
            available, files = [], []
            for e in layout['allocations']:
                if e['name']=='Free-sector residue':
                    available.extend(e['pages'])
                if 'list' not in e:
                    if e['name']=='Boot title':
                        title_size = len(build.payload(e,source,work))
                        if title_size>256*len(e['pages']):
                            raise ValueError(f'boot title needs {title_size}, has {256*len(e["pages"])} bytes')
                    continue
                size = len(build.payload(e,source,work))
                pages = math.ceil(size/256)
                if pages > len(e['pages']):
                    raise ValueError(f'{e["name"]} needs an expanded allocation')
                files.append(dict(name=e['name'],stored=size,ts=e['list'],pages=e['pages'][:pages],
                                  original_data_sectors=len(e['pages']),released_pages=e['pages'][pages:]))
                available.extend(e['pages'][pages:])
            stored = 4 + (source/f'kotext{side}.bin').stat().st_size
            pages = 1 + math.ceil(stored/256)
            side_report = dict(side=side, files=files, free_after_repack=available,
                     messages=len(part['texts']), new_cells=len(part['cells']),
                     dialogue_embedded=len(part['inside']), **binary, binary_header=4,
                     required_stored=stored, required_sectors=pages,
                     available_sectors=len(available), sector_balance=len(available)-pages)
            report['sides'].append(side_report)
            if len(available)<pages:
                side_report['deficit_after_ts_bytes'] = stored - (len(available)-1)*256
                break
            entry = korean_release.place(side,source,work,layout,available,files,pages)
            side_report['resource'] = entry
            raw = build.build_side(layout,source,work)
            side_report['raw_sha256'] = build.sha(raw)
            package = (source/f'kotext{side}.bin').read_bytes()
            immutable = package[binary['installer_bytes']+binary['decoder_bytes']:]
            side_report['aux_data_sha256'] = build.sha(immutable)
            side_report['aux_dialogue_sha256'] = build.sha(build.records(source/f'assets/text/oregon{side}-seq.records.json'))
            if args.images:
                (out/f'side{side}.sec').write_bytes(raw)
                build.create(work/f'side{side}.woz',raw)
        if args.images and len(report['sides'])==2 and all(s['sector_balance']>=0 for s in report['sides']):
            args.images.mkdir(parents=True,exist_ok=True)
            for side in (1,2):
                (work/f'side{side}.woz').replace(args.images/f'side{side}.woz')
    (out/'capacity.json').write_text(json.dumps(report,indent=2)+'\n')
    for side in report['sides']:
        print(f"Side {side['side']}: {side['required_stored']} stored bytes, "
              f"{side['required_sectors']} sectors with T/S list, {side['available_sectors']} available.")
    if any(s['sector_balance']<0 for s in report['sides']):
        raise SystemExit('Capacity stop. See build/korean-review/capacity.json.')


if __name__=='__main__':
    main()
