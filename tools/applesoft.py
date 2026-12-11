"""Lossless Applesoft listings for MECC's ampersand extensions.

Outside literal fields a space separates lexemes. In strings, DATA and REM
all bytes are significant. A single separator follows DATA or REM. Use
a backslash-x byte escape for control characters and literal ambiguities.
"""
import re
import struct

KEYWORDS = """END FOR NEXT DATA INPUT DEL DIM READ GR TEXT PR# IN# CALL PLOT HLIN VLIN
HGR2 HGR HCOLOR= HPLOT DRAW XDRAW HTAB HOME ROT= SCALE= SHLOAD TRACE NOTRACE
NORMAL INVERSE FLASH COLOR= POP VTAB HIMEM: LOMEM: ONERR RESUME RECALL STORE
SPEED= LET GOTO RUN IF RESTORE & GOSUB RETURN REM STOP ON WAIT LOAD SAVE DEF
POKE PRINT CONT LIST CLEAR GET NEW TAB( TO FN SPC( THEN AT NOT STEP + - * /
^ AND OR > = < SGN INT ABS USR FRE SCRN( PDL POS SQR RND LOG EXP COS SIN TAN
ATN PEEK LEN STR$ VAL ASC CHR$ LEFT$ RIGHT$ MID$""".split()
CODES = {word: 128 + i for i, word in enumerate(KEYWORDS)}
LONGEST_FIRST = sorted(CODES, key=len, reverse=True)


def advance_mode(mode, char):
    if mode == 'remark':
        return mode
    if char == '"':
        return {'code': 'string', 'string': 'code', 'data': 'quoted data',
                'quoted data': 'data'}[mode]
    if mode == 'data' and char == ':':
        return 'code'
    return mode


def tokenize(body):
    out = bytearray()
    mode = 'code'
    pos = 0
    while pos < len(body):
        c = body[pos]
        if body.startswith('\\x', pos):
            out.append(int(body[pos + 2:pos + 4], 16))
            pos += 4
            continue
        if mode == 'code' and c == ' ':
            pos += 1
            continue
        if mode == 'code':
            token = next((w for w in LONGEST_FIRST if body.startswith(w, pos)), None)
            if token:
                out.append(CODES[token])
                pos += len(token)
                if token in ('DATA', 'REM'):
                    mode = 'data' if token == 'DATA' else 'remark'
                    pos += int(body[pos:pos + 1] == ' ')
                continue
        out.append(ord(c))
        mode = advance_mode(mode, c)
        pos += 1
    return bytes(out)


def listing(program):
    lines = []
    pos = 0
    while program[pos:pos + 2] != b'\0\0':
        link, number = struct.unpack_from('<HH', program, pos)
        end = program.index(0, pos + 4)
        assert link == 0x801 + end + 1
        mode = 'code'
        atoms = []
        body = program[pos + 4:end]
        for i, byte in enumerate(body):
            if mode == 'code' and 128 <= byte < 128 + len(KEYWORDS):
                word = KEYWORDS[byte - 128]
                atoms.append(' ' + word + ' ')
                if word in ('DATA', 'REM'):
                    mode = 'data' if word == 'DATA' else 'remark'
                continue
            c = chr(byte)
            # Some compacted listings contain untokenized command names.
            ambiguous = mode == 'code' and any(body[i:].startswith(w.encode()) for w in KEYWORDS)
            if ambiguous or byte == 92 or not 32 <= byte < 127 or (c == ' ' and mode == 'code'):
                atoms.append(f'\\x{byte:02x}')
            else:
                atoms.append(c)
            mode = advance_mode(mode, c)
        text = ''.join(atoms).lstrip(' ')
        if mode == 'code':
            text = text.rstrip(' ')
        assert tokenize(text) == body, (number, text)
        lines.append(f'{number} {text}')
        pos = end + 1
    return '\n'.join(lines) + '\n', pos + 2


def assemble(text, origin=0x801, *, max_body=None):
    result = bytearray()
    previous = -1
    for line in text.splitlines():
        m = re.fullmatch(r'(\d+) (.*)', line)
        if not m:
            raise ValueError(f'invalid BASIC line {line!r}')
        number = int(m[1])
        if number <= previous:
            raise ValueError(f'line {number} is out of sequence')
        previous = number
        body = tokenize(m[2])
        if max_body is not None and len(body) > max_body:
            raise ValueError(f'line {number}: {len(body)} tokenized bytes exceeds {max_body}')
        result += struct.pack('<HH', origin + len(result) + len(body) + 5, number)
        result += body + b'\0'
    return result + b'\0\0'
