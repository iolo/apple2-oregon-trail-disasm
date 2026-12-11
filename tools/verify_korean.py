"""Verify the Korean WOZ pair, replay the native paths, and audit saved copies."""
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile

from disks import ROOT, physical_index, sectors, sha
from verify import files, require

OUT = ROOT/'build/korean-validation'
RELEASE = ROOT/'build/korean'
REVIEW = ROOT/'build/korean-review'


def compile_images(directory, *options):
    subprocess.run([sys.executable, ROOT/'tools/korean_draft.py', '--images', directory,
                    '--report-dir', directory, *options], check=True)


def run(mode, images, directory, report_dir=None):
    env = os.environ.copy()
    if report_dir:
        env['KOREAN_REPORT'] = str(report_dir)
    else:
        env.pop('KOREAN_REPORT', None)
    subprocess.run(['node', ROOT/'tools/replay.cjs', mode, *images, directory], env=env, check=True)
    return json.loads((directory/'run.json').read_text())


def image_pair(directory):
    return [directory/f'side{side}.woz' for side in (1,2)]


def allocation(image, side, spec):
    """Walk the actual directory and check every sector against the compiler's map."""
    raw = sectors(image)
    expected = (REVIEW/f'side{side}.sec').read_bytes()
    original = sectors(ROOT/f'oregon-disk{side}.woz')
    require(raw == expected and sha(raw) == spec['raw_sha256'], f'side {side} placed sector mismatch')
    def sector(page):
        start = 256*physical_index(page)
        return raw[start:start+256]
    vtoc = sector(272)
    free = [p for p in range(560) if vtoc[56 + 4*(p//16) + 1-(p%16)//8] & (1 << (p%8))]
    assigned = spec['resource']
    require(free == sorted(spec['free_after_repack'][spec['required_sectors']:]), 'free bitmap mismatch')
    listed = {}
    link = vtoc[1:3]
    while link[0]:
        cat = sector(link[0]*16+link[1])
        for offset in range(11,256,35):
            t,s,flag = cat[offset:offset+3]
            if t in (0,255) or flag==1:
                continue
            name = bytes(x&127 for x in cat[offset+3:offset+33]).decode().rstrip()
            listed[name] = (16*t+s,int.from_bytes(cat[offset+33:offset+35],'little'))
        link = cat[1:3]
    payloads = dict(files(raw))
    for f in [*spec['files'],dict(name=assigned['name'],ts=assigned['list'],
                                  pages=assigned['pages'],stored=spec['required_stored'])]:
        ts,count = listed.pop(f['name'])
        require(ts==f['ts'] and count==1+len(f['pages']), 'catalog allocation '+f['name'])
        index = sector(ts)
        actual = [16*index[i]+index[i+1] for i in range(12,256,2) if index[i:i+2]!=bytes(2)]
        require(actual==f['pages'] and not index[1], 'T/S allocation '+f['name'])
        # OREGON2.SEQ carries a DOS binary type but holds headerless raw
        # dialogue slots. The game addresses the full extent directly.
        if f['name']=='OREGON2.SEQ':
            require(len(actual)*256==f['stored']==36*256, 'western dialogue extent')
        else:
            require(len(payloads[f['name']])==f['stored'], 'file size '+f['name'])
    require(not listed, 'unaccounted catalog records')
    changed = [p for p in range(560) if sector(p)!=original[256*physical_index(p):256*(physical_index(p)+1)]]
    return dict(sha256=sha(image.read_bytes()), sector_sha256=sha(raw), changed_logical_sectors=changed,
                files=len(payloads), free=free)


def saved_records(directory, report, tomb=False):
    side,name = (2,'TOMB.SEQ') if tomb else (1,'HISCORE.SEQ')
    def read(image):
        return dict(files(sectors(image)))[name]
    old = read(directory/f'side{side}.woz')
    new = read(directory/'observed'/f'saved-side{side}.woz')
    if tomb:
        fields = new.split(b'\r',4)[:4]
        require(old[49:]==new[49:] and fields[2:]==[b'Alexandra',b'Beyond the river'], 'tomb slot boundaries')
        require(all(x.isdigit() for x in fields[:2]) and b'\r'.join(fields)+b'\r' in new[:49], 'tomb numeric fields')
        return [x.decode() for x in fields]
    fields = new.decode('latin1').split('\r')
    rows = [fields[i:i+3] for i in range(0,30,3)]
    require(len(fields)>30 and rows==report['savedRows'], 'disk score stream differs from MENU reader')
    old_rows = old.decode('latin1').split('\r')[:30]
    expected = [old_rows[i:i+3] for i in range(0,30,3)]
    saved = next(row for row in rows if row[0]=='Korean Trail')
    expected.append(saved)
    expected.sort(key=lambda row:int(row[1]),reverse=True)
    require(int(saved[1])==report['savedScore'] and expected[:10]==rows, 'score insertion changed another field')
    return dict(name=saved[0],points=int(saved[1]),fields=30)


def main():
    OUT.mkdir(parents=True,exist_ok=True)
    report = json.loads((REVIEW/'capacity.json').read_text())
    images = image_pair(RELEASE)
    results = {'catalog':report['catalog_sha256'],'disks':[], 'paths':{}, 'hardware':{}}
    with tempfile.TemporaryDirectory(dir=OUT) as tmp:
        independent = Path(tmp)
        compile_images(independent)
        for side,(a,b,spec) in enumerate(zip(images,image_pair(independent),report['sides']),1):
            require(a.read_bytes()==b.read_bytes(), f'side {side} clean build differs')
            results['disks'].append(allocation(a,side,spec))
    originals = [ROOT/f'oregon-disk{s}.woz' for s in (1,2)]
    for mode in ['side2','hello','disk-error','ram-error','rom-error']:
        base = run(mode,originals,OUT/('english-'+mode))
        actual = run(mode,images,OUT/mode)
        for key,entry in base['checkpoints'].items():
            screen = actual['checkpoints'][key]
            require(entry['text'] and 'hgr' not in screen and entry['text']==screen['text'], 'hardware '+key)
        results['hardware'][mode] = {k:v['text'] for k,v in actual['checkpoints'].items()}
    cases = [('route',images,REVIEW),('hunt',images,REVIEW),('management',images,REVIEW),('map',images,REVIEW),('atlas',images,REVIEW)]
    for name in ['journey','tomb','synthetic']:
        fixture = OUT/name
        mode = 'tomb' if name=='tomb' else 'journey'
        options = ['--fixture',mode]
        if name=='synthetic':
            options.append('--synthetic')
        compile_images(fixture,*options)
        cases.append((name,image_pair(fixture),fixture))
        if name=='synthetic':
            cases.append(('synthetic-hunt',image_pair(fixture),fixture))
    for name,pair,report_dir in cases:
        mode = {'synthetic':'journey','synthetic-hunt':'hunt'}.get(name,name)
        dest = OUT/name/'observed'
        result = run(mode,pair,dest,report_dir)
        runtime = result['koreanRuntime']
        require(not runtime['windowOverruns'], name+' has a glyph outside its window')
        results['paths'][name] = dict(images=result['images'], frames={k:v['hgr'] for k,v in result['checkpoints'].items()},
                                     runtime=runtime, emulator=result['apple2ts'])
        if name=='route':
            river = result['greenRiver'].copy()
            river['depth']=round(river['depth'],1)
            require(river==dict(width=407,depth=21.1,year=1848,month=5,day=17,landmark=9),'seeded river')
            require(all(r.get('checked') for r in runtime['river']), 'river overlay guard')
            results['green_river'] = river
        if name=='atlas':
            require(len(runtime['messageIDs'])==sum(s['messages'] for s in report['sides']), 'native message coverage')
        if name in ['journey','tomb']:
            results[name+'_record'] = saved_records(report_dir,result,tomb=(name=='tomb'))
    (OUT/'release.json').write_text(json.dumps(results,indent=2)+'\n')
    print('Verified both Korean images, native text, hardware screens and remounted save records.')


if __name__=='__main__':
    main()
