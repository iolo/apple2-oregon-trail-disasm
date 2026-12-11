"""Build the fixed-allocation game disks from the source placement maps."""
import argparse
import json
from pathlib import Path
import struct
import subprocess
import tempfile

import applesoft
import pictures
import trail_state
from disks import ROOT, SIZE, create, physical_index, sha


def word(value):
    return struct.pack('<H', value)


def address(page):
    return bytes(divmod(page, 16))


def restore_spans(buffer, spans):
    for pos, raw in spans:
        data = bytes.fromhex(raw)
        if not 0 <= pos <= len(buffer) - len(data):
            raise ValueError('saved bytes outside allocation')
        buffer[pos:pos+len(data)] = data


def native(path, work):
    obj, binary = work / 'module.o', work / 'module.bin'
    subprocess.run(['ca65', path, '-o', obj], check=True)
    subprocess.run(['ld65', '-C', ROOT / 'config/raw.cfg', obj, '-o', binary], check=True)
    return binary.read_bytes()


def records(path):
    result = bytearray()
    for record in json.loads(path.read_text()):
        content = record['text'].encode('latin1')
        size = record['size']
        if len(content) > size:
            raise ValueError(f'{path}: record exceeds {size} bytes')
        result.extend(content.ljust(size, b'\0'))
    return result


def compile_part(part, source, work):
    path = source / part['source']
    if path.name == 'trail-state.json':
        return trail_state.assemble(json.loads(path.read_text()), part['view'] == 'pointers')
    if path.suffix == '.s':
        return native(path, work)
    if path.suffix == '.bas':
        return applesoft.assemble(path.read_text())
    if path.name == 'layout.json':
        return pictures.assemble(path)
    if path.name.endswith('.records.json'):
        return records(path)
    if path.suffix == '.bin':
        return path.read_bytes()
    raise ValueError(f'unknown source format {path}')


def payload(entry, source, work):
    data = bytearray()
    for part in entry['parts']:
        if 'offset' in part:
            if len(data) > part['offset']:
                raise ValueError(f"{entry['name']} overlaps {part['source']}")
            data.extend(bytes(part['offset'] - len(data)))
        data += compile_part(part, source, work)
    data.extend(bytes.fromhex(entry.get('trailer', '')))
    header = b''
    if entry.get('header') == 'basic':
        header = word(len(data))
    if entry.get('header') == 'binary':
        header = word(entry['load']) + word(len(data))
    return header + data


def build_side(layout, source, work):
    result = bytearray(SIZE)
    occupied = {}

    def place(page, data, owner):
        if len(data) != 256 or page in occupied:
            raise ValueError(f'{owner}: invalid placement at {divmod(page, 16)}, overlaps {occupied.get(page)}')
        occupied[page] = owner
        start = physical_index(page) * 256
        result[start:start+256] = data

    for sector in layout['structures']:
        data = bytearray(256)
        restore_spans(data, sector.get('bytes', []))
        if sector['kind'] == 'catalog':
            data[1:3] = address(sector['next'])
            for slot, entry in enumerate(sector['entries']):
                if entry is None:
                    continue
                name = entry['name']
                start = 11 + 35 * slot
                data[start:start+35] = (address(entry['list']) + bytes([entry['type']])
                                        + bytes(c | 128 for c in name.ljust(30).encode('ascii'))
                                        + word(entry['count']))
        place(sector['page'], data, sector['kind'])

    for entry in layout['allocations']:
        if 'list' in entry:
            ts = bytearray(256)
            restore_spans(ts, entry.get('list_residue', []))
            for i, page in enumerate(entry['pages']):
                ts[12+2*i:14+2*i] = address(page)
            place(entry['list'], ts, entry['name'] + ' T/S list')
        content = payload(entry, source, work)
        capacity = 256 * len(entry['pages'])
        if len(content) > capacity:
            raise ValueError(f"{entry['name']} needs {len(content)} bytes in {capacity}-byte allocation")
        allocated = bytearray(capacity)
        if 'padding_source' in entry:
            tail = (source / entry['padding_source']).read_bytes()
            if len(tail) > capacity:
                raise ValueError(f"{entry['name']}: padding exceeds allocation")
            allocated[capacity-len(tail):] = tail
        restore_spans(allocated, entry.get('padding', []))
        allocated[:len(content)] = content
        for i, page in enumerate(entry['pages']):
            place(page, allocated[256*i:256*i+256], entry['name'])
    if len(occupied) != 560:
        raise ValueError(f'map describes {len(occupied)} of 560 sectors')
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--source', type=Path, default=ROOT / 'src')
    parser.add_argument('--output', type=Path, default=ROOT / 'build/disks')
    args = parser.parse_args()
    args.output.mkdir(exist_ok=True, parents=True)
    with tempfile.TemporaryDirectory(dir=args.output) as scratch:
        work = Path(scratch)
        for side in (1, 2):
            layout = json.loads((args.source / f'side{side}.json').read_text())
            data = build_side(layout, args.source, work)
            image = work / f'side{side}.woz'
            create(image, data)
        for image in sorted(work.glob('*.woz')):
            print(sha(image.read_bytes()), image.name)
            image.replace(args.output / image.name)


if __name__ == '__main__':
    main()
