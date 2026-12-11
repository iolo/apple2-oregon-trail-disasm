"""Approved lettering regions on the game's indexed HGR artwork."""
import json
from PIL import Image

import pictures

# left, top, right-exclusive, bottom-exclusive, light ink. The map title
# occupies two rows above the state border. Legend symbols sit to the left.
REGIONS = {
    'boot-title/page': {'title': (57,47,225,73,False),
                        'credit': (0,160,280,169,True)},
    'first-ima/image-01': {'banner': (0,0,280,24,True)},
    'first-ima/image-04': {'banner': (0,0,175,12,True)},
    'first-ima/image-05': {'banner': (0,0,196,12,True)},
    'm0-pck/page': {
        'title': (110,0,237,28,False), 'west': (3,69,39,78,False),
        'east': (244,126,274,135,False), 'key1': (201,144,280,151,False),
        'key2': (201,151,280,158,False), 'key3': (201,158,280,165,False),
        'key4': (201,165,280,172,False), 'key5': (201,172,280,180,False)},
}


def paint(image, rect, text, cells, scale=1):
    left, top, right, bottom, ink = rect
    # Preserve the per-seven-pixel phase bit for every touched pixel.
    for y in range(top,bottom):
        for x in range(left,right):
            image.putpixel((x,y), (image.getpixel((x,y)) & 2) | (not ink))
    width = scale * sum(3 if c==' ' else 7 for c in text)
    if width > right-left:
        raise ValueError(f'{text}: {width} pixels in {right-left}')
    x = left + (right-left-width)//2
    y = top + (bottom-top-7*scale)//2
    for c in text:
        if c==' ':
            x += 3*scale
            continue
        for j, bits in enumerate(cells[c][1:]):
            for i in range(7):
                if bits & (1<<i):
                    for dy in range(scale):
                        for dx in range(scale):
                            pos = (x+i*scale+dx,y+j*scale+dy)
                            image.putpixel(pos,(image.getpixel(pos)&2) | ink)
        x += 7*scale


INSCRIPTIONS = [(245,106,276,117,False), (231,115,270,125,False),
                (156,131,218,144,False), (118,141,190,154,False),
                (211,141,267,154,False)]


def prepare(source, rows, cells, preview):
    rock = 'l6-pck/page'
    names = rows[rock+'/signatures']['korean'].split(', ')
    with Image.open(source/'assets'/(rock+'.png')) as image:
        for area, name in zip(INSCRIPTIONS, names, strict=True):
            paint(image, area, name, cells)
        image.save(source/'assets'/(rock+'.png'))
        image.save(preview/'l6-pck-page.png')
    for asset, regions in REGIONS.items():
        path = source / 'assets' / (asset + '.png')
        with Image.open(path) as image:
            for key, rect in regions.items():
                scale = {('boot-title/page','title'):3, ('first-ima/image-01','banner'):2}.get((asset,key),1)
                paint(image, rect, rows[f'{asset}/{key}']['korean'], cells, scale)
            if asset == 'boot-title/page':
                # The original year is already lettered in this panel.
                if rows[asset+'/copyright']['korean'] != '© 1985':
                    raise ValueError('copyright artwork needs a new layout')
                paint(image, (185,174,251,181,False), '', {})
                paint(image, (240,174,251,181,False), '©', {'©': bytes([0,62,65,93,69,93,65,62])})
            image.save(path)
            image.save(preview / (asset.replace('/','-') + '.png'))
    for layout in (source/'assets').glob('*/layout.json'):
        spec = json.loads(layout.read_text())
        if spec.get('raw'):
            continue
        items = [(spec,'page.png')] if spec.get('page') else [(d,d['file']) for d in spec['images']]
        for desc, filename in items:
            _, _, pixels = pictures.read_png(layout.parent/filename, columns=True)
            desc['packets'] = pictures.smallest_recipe(pixels)
            encoded = pictures.pack(pixels,desc['packets']) + b'\xc0'
            if pictures.unpack(encoded)[0] != pixels:
                raise ValueError('Repacked picture mismatch: ' + str(layout.parent/filename))
        layout.write_text(json.dumps(spec))
