"""Physical sector identity, WOZ creation, and independent release comparison."""
import argparse
import hashlib
import json
from pathlib import Path
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
PROFILE = ROOT / 'config/format.json'
RANGE = ['-t', 'sec', '-f', '0..35,0,0..16', '--pro', str(PROFILE)]
SKEW = (0, 13, 11, 9, 7, 5, 3, 1, 14, 12, 10, 8, 6, 4, 2, 15)
SIZE = 35 * 16 * 256
REFERENCES = ('3f6d23081f7ab6dd38c9bd33cdeee4bae6550dc6e450939da51ce185427224c6',
              'd8bd451ba6db81d0d6e0754fbd83e7a799e989f983f5afcdea87bba8d3f3af4e')


def sha(data):
    return hashlib.sha256(data).hexdigest()


def physical_index(logical):
    track, sector = divmod(logical, 16)
    if not 0 <= track < 35:
        raise ValueError(f'invalid disk address {logical}')
    return 16 * track + SKEW[sector]


def sectors(image):
    data = subprocess.check_output(['a2kit', 'get', '-d', image, *RANGE])
    if len(data) != SIZE:
        raise ValueError(f'{image}: expected {SIZE} decoded bytes, got {len(data)}')
    return data


def create(image, data):
    if len(data) != SIZE:
        raise ValueError('incomplete disk')
    with tempfile.TemporaryDirectory(dir=image.parent) as tmp:
        fresh = Path(tmp) / 'fresh.woz'
        subprocess.run(['a2kit', 'mkdsk', '-t', 'woz2', '--empty', '-v', '254',
                        '-k', '5.25in-apple-16', '--pro', PROFILE, '-d', fresh], check=True)
        subprocess.run(['a2kit', 'put', '-d', fresh, *RANGE], input=data, check=True)
        fresh.replace(image)


def tracks(image):
    data = image.read_bytes()
    idx = 12
    chunks = {}
    while idx < len(data):
        length = int.from_bytes(data[idx+4:idx+8], 'little')
        chunks[data[idx:idx+4]] = data[idx+8:idx+8+length]
        idx += 8 + length
    out = []
    for track in range(35):
        pos = 8 * chunks[b'TMAP'][track * 4]
        desc = chunks[b'TRKS'][pos:pos+8]
        start = 512 * int.from_bytes(desc[:2], 'little')
        bits = int.from_bytes(desc[4:], 'little')
        out.append((bits, sha(data[start:start+(bits+7)//8])))
    return out


def compare(reference, image, side, work):
    expected = sectors(reference)
    work.mkdir(parents=True, exist_ok=True)
    (work / f'side{side}.sec').write_bytes(expected)
    actual = sectors(image)
    differences = [divmod(i, 16) for i in range(560)
                   if expected[256*i:256*i+256] != actual[256*i:256*i+256]]
    ref_tracks, new_tracks = tracks(reference), tracks(image)
    return dict(side=side, reference=sha(reference.read_bytes()), image=sha(image.read_bytes()),
                sector_sha256=sha(actual), matching_sectors=560-len(differences),
                different_sectors=differences, different_track_streams=[t for t in range(35)
                if ref_tracks[t] != new_tracks[t]], reference_bit_counts=[x[0] for x in ref_tracks],
                image_bit_counts=[x[0] for x in new_tracks])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('action', choices=['compare', 'rehearse'])
    parser.add_argument('directory', type=Path)
    parser.add_argument('--reference-dir', type=Path, default=ROOT)
    args = parser.parse_args()
    args.directory.mkdir(exist_ok=True, parents=True)
    reports = []
    for side in (1, 2):
        ref = args.reference_dir / f'oregon-disk{side}.woz'
        image = args.directory / f'side{side}.woz'
        if sha(ref.read_bytes()) != REFERENCES[side-1]:
            raise ValueError(f'unexpected reference {ref}')
        if args.action == 'rehearse':
            create(image, sectors(ref))
        reports.append(compare(ref, image, side, args.directory / 'comparison'))
    print(json.dumps(reports, indent=2))
    return int(any(r['different_sectors'] for r in reports))


if __name__ == '__main__':
    raise SystemExit(main())
