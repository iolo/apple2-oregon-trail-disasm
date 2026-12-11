"""Audit two independent builds, DOS file extents, WOZ sectors and gameplay edits."""
import argparse
import json
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile

from PIL import Image, ImageChops

from build import native, payload
from disks import ROOT, PROFILE, REFERENCES, compare, create, sectors, sha, physical_index


def require(condition, message):
    if not condition:
        raise ValueError(message)


def build(project, target):
    subprocess.run([sys.executable, project / 'tools/build.py', '--output', target],
                   cwd=project, check=True)


def files(raw):
    """Walk the released catalog and T/S lists independently of the placement map."""
    def read(pair):
        t, s = pair
        if not (0 <= t < 35 and 0 <= s < 16):
            raise ValueError(f'bad T/S {t}/{s}')
        offset = 256 * physical_index(16*t+s)
        return raw[offset:offset+256]
    link = read((17, 0))[1:3]
    visited = set()
    while link[0]:
        require(link not in visited, 'catalog cycle')
        visited.add(link)
        sector = read(link)
        link = sector[1:3]
        for pos in range(11, 256, 35):
            track, sec, flags = sector[pos:pos+3]
            if track in (0, 255) or flags == 1:
                continue
            name = bytes(c & 127 for c in sector[pos+3:pos+33]).decode('ascii').rstrip()
            page = bytes([track, sec])
            chain = set()
            blocks = []
            while page[0]:
                require(page not in chain, f'{name}: allocation cycle')
                chain.add(page)
                index = read(page)
                for i in range(12, 256, 2):
                    if index[i:i+2] != bytes(2):
                        blocks.append(read(index[i:i+2]))
                page = index[1:3]
            data = b''.join(blocks)
            kind = flags & 127
            header_size = {0:0, 2:2, 4:4}[kind]
            if header_size:
                size = int.from_bytes(data[header_size-2:header_size], 'little')
                data = data[:header_size+size]
            yield name, data


def file_checks(reference, source, work, side):
    layout = json.loads((source/f'side{side}.json').read_text())
    entries = {e['name']:e for e in layout['allocations'] if 'list' in e}
    checks = {}
    for name, stored in files(reference):
        data = payload(entries.pop(name), source, work)
        require(stored == data, f'side {side} {name}: stored payload differs')
        checks[name] = dict(bytes=len(data), sha256=sha(data))
    require(not entries, 'missing catalog files ' + str(entries.keys()))
    return checks


def insert_side2_boot(rehearsal, source, work, output):
    sector = native(source/'boot/side2.s', work)
    original = sectors(rehearsal)
    require(sector == original[:256], 'side 2 assembled boot sector differs')
    shutil.copyfile(rehearsal, output)
    subprocess.run(['a2kit', 'put', '-t', 'sec', '-f', '0,0,0', '--pro', PROFILE,
                    '-d', output], input=sector, check=True)
    require(sectors(output) == original, 'side 2 boot insertion changed sector payloads')
    return {'bytes': len(sector), 'sector_sha256': sha(sector), 'image': sha(output.read_bytes())}


def change_assets(source):
    def change(file, before, after):
        p = source / file
        text = p.read_text()
        require(before in text, f'{file}: expected original text')
        p.write_text(text.replace(before, after, 1))

    # Isolate the side 2 listing so reaching a side 1 river cannot pass this check.
    side2 = source / 'side2.json'
    layout = json.loads(side2.read_text())
    river = next(e for e in layout['allocations'] if e['name'] == 'RIVER.LIB')
    original = source / river['parts'][0]['source']
    branch = 'basic/side2-river-edit.bas'
    shutil.copyfile(original, source / branch)
    river['parts'][0]['source'] = branch
    side2.write_text(json.dumps(layout))
    change(branch, 'You must cross the river', 'Our party must cross here')
    change('assets/text/hiscore-seq.records.json', 'Stephen Meek', 'Source Party')
    change('assets/state/trail-state.json', '"Green River crossing"', '"Green River ford"')
    change('assets/music/ms0-bin.s', 'note 27,  45', 'note 32,  45')
    font = source / 'assets/trail-font.inc'
    text = font.read_text()
    pos = text.index('glyph_3f:')
    end = text.index('glyph_40:', pos)
    glyph = re.sub(r'%([01]{8})', lambda m: '%' + format(int(m[1], 2)^31, '08b'), text[pos:end])
    font.write_text(text[:pos]+glyph+text[end:])
    images = ['boot-title/page.png', 'l0-pck/page.png', 'first-ima/image-01.png']
    images += [str(p.relative_to(source/'assets')) for p in (source/'assets/action-shapes').glob('*.png')]
    for name in images:
        p = source / 'assets' / name
        with Image.open(p) as im:
            im.load()
        im.putdata(bytes(i ^ 1 for i in im.tobytes()))
        im.save(p)


def run(mode, images, output):
    subprocess.run(['node', ROOT/'tools/replay.cjs', mode, *images, output], check=True)
    return json.loads((output/'run.json').read_text())


def compare_runs(reference, actual):
    for name, ref in reference['checkpoints'].items():
        observed = actual['checkpoints'][name]
        for field in ('text','side','hgr'):
            require(ref.get(field) == observed.get(field), f'{name}: different {field}')
    require(reference['speakerEdges'] == actual['speakerEdges'], 'different first-note timing')
    require(reference.get('directBoot') == actual.get('directBoot'), 'different direct boot reads')
    if actual['mode'] == 'route':
        river = actual['riverEntries'][-1]
        require((river['side'], river['line'], river['target'], river['entryLine']) ==
                (2, 3500, 0x2ece, 50000), 'side 2 river overlay entry differs')
        screen = actual['checkpoints']['green-river']['text']
        require(all(s in screen for s in ['May 17, 1848','407 feet across','21.1 feet deep']),
                'unexpected Green River encounter')


def changed_region(a, b, rect=None):
    with Image.open(a) as first, Image.open(b) as second:
        diff = ImageChops.difference(first, second)
    if rect:
        diff = diff.crop(rect)
    require(diff.getbbox(), f'{b}: expected pixels to change')
    return diff.getbbox()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--runtime', action='store_true', help='also replay the reference, rehearsal, builds and edits')
    parser.add_argument('--output', type=Path, default=ROOT/'build/validation')
    args = parser.parse_args()
    out = args.output.resolve()
    out.mkdir(parents=True, exist_ok=True)
    originals = [ROOT/f'oregon-disk{i}.woz' for i in (1,2)]
    report = {'files': []}
    with tempfile.TemporaryDirectory(prefix='oregon-source-') as tmp:
        tmp = Path(tmp)
        pairs = []
        for name in ['first','second']:
            project = tmp / name
            for directory in ['src','config','tools']:
                shutil.copytree(ROOT/directory, project/directory, ignore=shutil.ignore_patterns('__pycache__'))
            if name == 'first':
                # Check the encoded file (header through EOF) before placing it on disk.
                for side, reference in enumerate(originals, 1):
                    require(sha(reference.read_bytes()) == REFERENCES[side-1], f'unexpected reference side {side}')
                    report['files'].append(file_checks(sectors(reference), project/'src', tmp, side))
            target = project/'out'
            build(project,target)
            pairs.append([target/f'side{i}.woz' for i in (1,2)])
        report['clean_builds'] = [[sha(p.read_bytes()) for p in pair] for pair in pairs]
        require(report['clean_builds'][0] == report['clean_builds'][1], 'build hashes differ')
        report['disks'] = []
        rehearsal = []
        for side, (reference, image) in enumerate(zip(originals, pairs[0]),1):
            result = compare(reference,image,side,out/'comparison')
            require(result['matching_sectors'] == 560, f'side {side}: {result["different_sectors"]}')
            report['disks'].append(result)
            raw = (out/'comparison'/f'side{side}.sec').read_bytes()
            fresh = out/f'rehearsal-{side}.woz'
            create(fresh,raw)
            require(sectors(fresh) == raw, f'rehearsal side {side} mismatch')
            rehearsal.append(fresh)
        boot_image = out/'rehearsal-assembled-boot.woz'
        report['side2_boot'] = insert_side2_boot(rehearsal[1], tmp/'first/src', tmp, boot_image)
        if args.runtime:
            route = {}
            for name, pair in [('original',originals),('rehearsal',rehearsal),('source',pairs[0])]:
                route[name] = {mode:run(mode,pair,out/f'{name}-{mode}') for mode in ['side2','route']}
                for mode in route[name]:
                    compare_runs(route['original'][mode],route[name][mode])
            rebuilt_prompt = run('side2', [rehearsal[0], boot_image], out/'assembled-boot-side2')
            compare_runs(route['original']['side2'], rebuilt_prompt)
            hunt = run('hunt',pairs[0],out/'source-hunt')
            edit_project = tmp/'second'
            change_assets(edit_project/'src')
            build(edit_project,edit_project/'out')
            edited = run('route',pairs[1],out/'edit-route')
            edited_hunt = run('hunt',pairs[1],out/'edit-hunt')
            checks = edited['checkpoints']
            require('Our party must cross here' in checks['green-river']['text'] and
                    'Green River ford' in checks['green-river']['text'], 'edited river or trail state missing')
            require('Source Party' in checks['scores']['text'], 'edited score missing')
            original = route['source']['route']
            require(edited['firstNote']['pitch'] == 32 and original['firstNote']['pitch'] == 27 and
                    edited['speakerEdges'] != original['speakerEdges'], 'expected speaker period change')
            regions = {'title':('title',None), 'landmark':('store',(0,0,280,65)),
                       'menu_banner':('menu',(0,8,280,36)), 'question_glyph':('menu',(0,131,260,166))}
            report['edit_regions'] = {name:changed_region(out/'source-route'/(frame+'.png'),
                                         out/'edit-route'/(frame+'.png'),area) for name,(frame,area) in regions.items()}
            report['edit_regions']['raw_hunt_sprites'] = changed_region(out/'source-hunt/hunt-field.png',
                                                                      out/'edit-hunt/hunt-field.png')
            require(hunt['checkpoints']['hunt-field']['hgr'] != edited_hunt['checkpoints']['hunt-field']['hgr'],
                    'expected field change')
            # Restore the source in the same checkout and rerun both the encoder and disk formatter.
            shutil.copytree(tmp/'first/src',edit_project/'src',dirs_exist_ok=True)
            (edit_project/'src/basic/side2-river-edit.bas').unlink()
            build(edit_project,edit_project/'out')
            require([sha(p.read_bytes()) for p in pairs[1]] == report['clean_builds'][0], 'restoration failed')
            report['runtime'] = 'reference, rehearsal, source, edited source and restored source verified'
    (out/'audit.json').write_text(json.dumps(report,indent=2)+'\n')
    print(f'Verified both disks and {sum(map(len, report["files"]))} catalog files. Report in {out}/audit.json')


if __name__ == '__main__':
    main()
