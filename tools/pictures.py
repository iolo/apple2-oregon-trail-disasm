"""MECC HGR pages and image tables. PNG palette indexes carry dot and phase bits."""
import argparse
import json
import struct
from pathlib import Path

from PIL import Image

PALETTE = [0, 0, 0, 248, 248, 248, 16, 16, 16, 255, 255, 255]


def write_png(path, data, width, height, columns=False):
    if len(data) != width * height:
        raise ValueError(f'{path}: unexpected raster size {len(data)}')
    dots = bytearray()
    for y in range(height):
        for x in range(width):
            cell = data[x * height + y if columns else y * width + x]
            dots.extend(((cell >> 6) & 2) | ((cell >> bit) & 1) for bit in range(7))
    image = Image.frombytes('P', (width * 7, height), bytes(dots))
    image.putpalette(PALETTE)
    image.save(path, optimize=True)


def read_png(path, columns=False):
    with Image.open(path) as image:
        width, height = image.size
        if image.mode != 'P' or width % 7:
            raise ValueError(f'{path}: expected indexed pixels in groups of seven')
        pixels = image.tobytes()
    cells = bytearray()
    for start in range(0, len(pixels), 7):
        group = pixels[start:start + 7]
        phase = group[0] >> 1
        if phase > 1 or any(p >> 1 != phase for p in group):
            raise ValueError(f'{path}: inconsistent phase at pixel {start % width},{start // width}')
        cells.append(phase * 128 + sum((p & 1) << b for b, p in enumerate(group)))
    if columns:
        cells = b''.join(cells[i::width // 7] for i in range(width // 7))
    return width // 7, height, cells


def unpack(data):
    controls = bytearray()
    result = bytearray()
    pos = 0
    while True:
        control = data[pos]
        pos += 1
        mode = control >> 6
        if mode == 3:
            return result, controls.hex(), pos
        controls.append(control)
        copies = (control & 63) + 1
        size = copies if mode == 0 else mode
        part = data[pos:pos + size]
        result.extend(part if mode == 0 else part * copies)
        pos += size


def pack(pixels, recipe):
    result = bytearray()
    pos = 0
    for control in bytes.fromhex(recipe):
        mode = control >> 6
        copies = (control & 63) + 1
        size = copies * (2 if mode == 2 else 1)
        part = pixels[pos:pos + size]
        if mode == 0 or part == part[:mode] * copies:
            result.append(control)
            result.extend(part if mode == 0 else part[:mode])
        else:
            # A painted dot can split a saved run. Literal packets allow any edit.
            for i in range(0, len(part), 64):
                chunk = part[i:i + 64]
                result.append(len(chunk) - 1)
                result.extend(chunk)
        pos += size
    if pos != len(pixels):
        raise ValueError('picture dimensions disagree with packet layout')
    return result


def smallest_recipe(pixels):
    """Find the minimum encoded size using the three native packet types."""
    end = len(pixels)
    cost = [0] * (end + 1)
    choice = [None] * end
    for pos in reversed(range(end)):
        best = end * 2 + 2
        for mode, step in ((0, 1), (1, 1), (2, 2)):
            for count in range(1, min(64, (end - pos) // step) + 1):
                after = pos + step * count
                if mode and pixels[after-step:after] != pixels[pos:pos+step]:
                    break
                size = 1 + (mode or count) + cost[after]
                if size < best:
                    best = size
                    choice[pos] = ((mode << 6) + count - 1, after)
        cost[pos] = best
    result = bytearray()
    pos = 0
    while pos < end:
        control, pos = choice[pos]
        result.append(control)
    return result.hex()


def extract(directory, data, page):
    directory.mkdir(parents=True, exist_ok=True)
    entries = []
    if page:
        pixels, recipe, end = unpack(data)
        height, rem = divmod(len(pixels), 40)
        if rem:
            raise ValueError('incomplete HGR column')
        write_png(directory / 'page.png', pixels, 40, height, True)
        spec = dict(page=True, packets=recipe, end=data[end-1:].hex())
    else:
        count, = struct.unpack_from('<H', data)
        words = struct.unpack_from(f'<{count + 1}H', data, 2)
        pos = 4 + 2 * count
        offsets = {}
        raw = any(w & 0x8000 for w in words)
        while pos < len(data):
            offsets[pos] = len(entries) + 1
            width, height = data[pos:pos + 2]
            name = f'image-{len(entries)+1:02}.png'
            entry = dict(file=name)
            pos += 2
            if raw:
                size = width * height
                pixels = data[pos:pos + size]
                pos += size
            else:
                pixels, entry['packets'], consumed = unpack(data[pos:])
                pos += consumed
                entry['end'] = data[pos-1:pos+1].hex()
                pos += 1
            write_png(directory / name, pixels, width, height, columns=not raw)
            entries.append(entry)
        offsets[pos] = 'end'
        indexes = [offsets[w & 0x7fff] if w else None for w in words]
        spec = dict(slots=indexes[:-1], end=indexes[-1], raw=raw, images=entries)
    (directory / 'layout.json').write_text(json.dumps(spec, indent=2) + '\n')


def assemble(layout):
    directory = layout.parent
    spec = json.loads(layout.read_text())
    if spec.get('page'):
        _, _, cells = read_png(directory / 'page.png', columns=True)
        return pack(cells, spec['packets']) + bytes.fromhex(spec['end'])
    data = bytearray()
    base = 4 + 2 * len(spec['slots'])
    offsets = {None: 0}
    for index, entry in enumerate(spec['images'], 1):
        offsets[index] = base + len(data)
        width, height, raster = read_png(directory / entry['file'], columns=not spec['raw'])
        data.extend([width, height])
        if spec['raw']:
            data.extend(raster)
        else:
            data += pack(raster, entry['packets']) + bytes.fromhex(entry['end'])
    offsets['end'] = base + len(data)
    words = [len(spec['slots'])]
    for index in spec['slots'] + [spec['end']]:
        value = offsets[index]
        if spec['raw'] and isinstance(index, int):
            value |= 0x8000
        words.append(value)
    return struct.pack(f'<{len(words)}H', *words) + data


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('operation', choices=['unpack-page', 'unpack-table', 'pack'])
    parser.add_argument('input', type=Path, help='headerless payload or layout.json')
    parser.add_argument('output', type=Path, help='asset directory or headerless payload')
    args = parser.parse_args()
    if args.operation == 'pack':
        args.output.write_bytes(assemble(args.input))
    else:
        extract(args.output, args.input.read_bytes(), args.operation == 'unpack-page')
