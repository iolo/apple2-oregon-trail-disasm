"""Compile Hangul cells and two-byte message references on the host."""
from collections import Counter
import hashlib
import re
import unicodedata

from disks import ROOT

FONT = ROOT / 'localization/font'
PIN = '089d8f9cbb4f037d39f136e23827caed7001f9cf1153de5c8069835e768709a4'
LICENSE = '86a3ee9495f942f0243f18c103da9faca27adb88142613edb8bb852e56c892c1'
# Two nonzero bytes in Applesoft strings or unquoted DATA. The graphics hook
# intercepts the control lead. TREED's seven-bit mask preserves both bytes.
DIGITS = '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz'


def reference(index):
    bank, low = divmod(index, len(DIGITS))
    if bank > 13:
        raise ValueError('reference directory exceeds 14 banks')
    return chr(14 + bank) + DIGITS[low]


def read_font(required):
    raw = (FONT/'GalmuriMono7.bdf').read_bytes()
    if hashlib.sha256(raw).hexdigest() != PIN or hashlib.sha256((FONT/'LICENSE.txt').read_bytes()).hexdigest() != LICENSE:
        raise ValueError('GalmuriMono7 source or license hash mismatch')
    glyphs = {}
    for block in raw.decode().split('STARTCHAR ')[1:]:
        code = int(re.search(r'^ENCODING (-?\d+)$', block, re.M)[1])
        if code < 0:
            continue
        char = chr(code)
        if char not in required:
            continue
        w, h, x, y = map(int, re.search(r'^BBX (.*)$', block, re.M)[1].split())
        if min(x,y) < 0 or x+w > 7 or y+h > 8:
            raise ValueError(f'{char} exceeds 7x8 cell: {w,h,x,y}')
        pixels = [0]*8
        for row, value in enumerate(block.split('BITMAP\n')[1].split('ENDCHAR')[0].splitlines()):
            bits = f'{int(value,16):08b}'[:w]
            pixels[8-y-h+row] = int(bits[::-1] or '0',2) << x
        glyphs[char] = bytes(pixels)
    if set(required) != glyphs.keys():
        raise ValueError('Missing Galmuri glyphs: ' + ''.join(set(required)-glyphs.keys()))
    return glyphs


class Messages:
    def __init__(self, texts, characters, eastern=()):
        self.texts = list(dict.fromkeys(texts))
        self.indices = {text:i for i,text in enumerate(self.texts)}
        # One byte for the 120 most frequent cells; the remaining eight lead
        # values encode up to 2048 additional glyphs with a following byte.
        counts = Counter(characters)
        self.characters = sorted(counts, key=lambda c: (c not in eastern, -counts[c], ord(c)))
        if len(self.characters) > 2168:
            raise ValueError('too many Korean glyphs')
        self.glyphs = {char:i for i,char in enumerate(self.characters)}

    def pack(self, text):
        if not unicodedata.is_normalized('NFC', text):
            raise ValueError(f'draft must be NFC: {text!r}')
        result = bytearray()
        for char in text:
            if ' ' <= char <= '~':
                result.append(ord(char))
            else:
                index = self.glyphs[char]
                if index < 120:
                    result.append(128 + index)
                else:
                    page, low = divmod(index - 120, 256)
                    result.extend((248 + page, low))
        return bytes(result)

    def unpack(self, data):
        chars = []
        p = 0
        while p < len(data):
            byte = data[p]
            p += 1
            if byte < 128:
                chars.append(chr(byte))
            elif byte < 248:
                chars.append(self.characters[byte - 128])
            else:
                chars.append(self.characters[120 + ((byte - 248) << 8) + data[p]])
                p += 1
        return ''.join(chars)
