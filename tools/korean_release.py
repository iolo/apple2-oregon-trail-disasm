"""Link the Korean auxiliary resource packages and place their DOS sectors."""
import json
from pathlib import Path
import re
import subprocess

import build
from korean_probe import substitute

NATIVE = build.ROOT/'localization/native'


def link_gates(work):
    obj, labels, binary = [work/name for name in ('gates.o','gates.lbl','gates.bin')]
    subprocess.run(['ca65',NATIVE/'gates.s','-o',obj],check=True)
    subprocess.run(['ld65','-C',build.ROOT/'config/raw.cfg','-Ln',labels,'-o',binary,obj],check=True)
    return {name:int(addr,16) for addr,name in re.findall(r'al ([0-9A-Fa-f]+) \.(\w+)',labels.read_text())}


def assemble(work, filename, constants):
    source = work/filename
    source.write_text(''.join(f'{name} = {value}\n' for name,value in constants.items())
                      + (NATIVE/filename).read_text())
    return build.native(source,work)


def adapt_basic(source):
    # Korean item counters have the same form for one and many. Every
    # quantity remains numeric; cutting bytes would destroy a message ID.
    for name in ('trade-lib','lf-lib','river-lib','float'):
        path = source/f'basic/{name}.bas'
        lines = []
        for line in path.read_text().splitlines():
            number, code = line.split(' ',1)
            if number in ('50255','50260'):
                continue
            if number=='50250':
                code = 'Z$ = I$(L): RETURN' if name=='trade-lib' else 'RETURN'
            if number=='50195':
                code = code.replace(':T$(Z) =  LEFT$ (T$(Z), LEN (T$(Z)) - 2 * (Y = 1))','')
            lines.append(number+' '+code)
        path.write_text('\n'.join(lines)+'\n')

    # Events contain a variable-width party name, condition or item.
    # Reserve two lines of the trail window and restore the same rectangle.
    path = source/'basic/oregon-trail.bas'
    text = re.sub(r'(?m)^700 .*?: GOSUB 41000', '700 Y1 = 60 + G:Y2 = Y1 + 30:X1 = 7:X2 = 266: GOSUB 41000', path.read_text())
    text = re.sub(r'(?m)^260 .*', '260 Z$ = LM$(LM,0): RETURN', text)
    path.write_text(text)
    path = source/'basic/buy-supplies.bas'
    path.write_text(path.read_text().replace('& CO,199 -  LEN (Z$) * 8,ZY: PRINT Z$',
                                            '& CO,0,ZY: PRINT Z$CC$'))

    # Measure buffered advances before clearing and painting the heading.
    # $653A/$653B include the native ASCII width and the active HSP.
    path = source/'basic/buy-lib.bas'
    text = path.read_text()
    start = text.index('Z =  LEN')
    end = text.index(': INVERSE', start)
    text = (text[:start]+'PRINT LM$(LM,0);:Z = PEEK (25914) + 256 * PEEK (25915): PRINT : PRINT TD$;:X = PEEK (25914) + 256 * PEEK (25915): PRINT : PRINT CL$\n'
            +'50001 Z = Z * (Z > = X) + X * (Z < X): & BOX,137 - INT (Z / 2),1,142 + INT (Z / 2),22,3'+text[end:])
    path.write_text(text)
    path = source/'basic/win.bas'
    text = path.read_text().replace('Z = ( LEN (Z$) / 2 + .5) * 8',
        'PRINT Z$;:Z = INT ((PEEK (25914) + 256 * PEEK (25915)) / 2) + 3: PRINT : PRINT CL$')
    path.write_text(text)


def patch_runtime(source, work, refs):
    adapt_basic(source)
    labels = link_gates(work)
    path = source/'native/commands.s'
    code = path.read_text()
    code = substitute(code,'jsr  interpret_character','jsr ko_character')
    code = substitute(code,'lookup_glyph:\n        tax\n        lda  $030c','lookup_glyph:\n        tax\n        jmp route_lookup')
    code = substitute(code,'sta  $0428,x','jsr store_buffer')
    code = substitute(code,'lda  $0428,x\n        sta  $0428,y','jsr shift_buffer\n        sta  $0428,y')
    code = substitute(code,'L6381:\n        lda  $0428,x','L6381:\n        jsr read_buffer')
    start = code.index('        high_text "Press SPACE BAR')
    end = code.index('L6852:',start)
    ref = refs['commands/6834'].encode()
    code = code[:start] + f'        .byte {ref[0]|128},{ref[1]|128},$83,$81,0\n' + (NATIVE/'descriptor.s').read_text()+code[end:]
    tail = code.index('; End of the resident code.')
    code = code[:tail]+(NATIVE/'gates.s').read_text()+'\n.res $9300-*,0\n'
    path.write_text(code)
    path = source/'basic/menu.bas'
    path.write_text(substitute(path.read_text(),'LOMEM: 39958:', 'LOMEM: 39958: & RNH,"KOTEXT1":'))
    path = source/'basic/flip-lib.bas'
    path.write_text(substitute(path.read_text(),'50030 & QFH:', f'50030 CALL {labels["load_west"]}: & QFH:'))
    return labels


def make_packages(source, work, alphabet, cells, parts, labels):
    east, west = parts
    west_size = 4 + len(west['cells'])*8 + len(west['texts'])*2
    for text in west['texts']:
        packed = alphabet.pack(text)
        if packed not in west['inside']:
            west_size += len(packed)+1
    constants = dict(labels, west_pages=(west_size+255)//256, east_count=len(east['texts']), east_cells=len(east['cells']),
                     east_font=0,east_dir=0,west_font=0x5004,west_dir=0)
    dummy = assemble(work,'decoder.s',constants)
    constants['east_font'] = 0x1000 + len(dummy)
    for side,part in enumerate(parts,1):
        bank = 'east' if side==1 else 'west'
        constants[bank+'_dir'] = constants[bank+'_font'] + 8*len(part['cells'])
    decoder = assemble(work,'decoder.s',constants)
    if len(dummy)!=len(decoder):
        raise ValueError('auxiliary decoder changed size during linking')
    binaries = []
    for side,part in enumerate(parts,1):
        bank = 'east' if side==1 else 'west'
        pool_base = constants[bank+'_dir'] + 2*len(part['texts'])
        dialogue_base = 0x8000 if side==1 else 0x9600
        directory = bytearray()
        pool = bytearray()
        for text in part['texts']:
            encoded = alphabet.pack(text)
            if encoded in part['inside']:
                address = dialogue_base + part['inside'][encoded]
            else:
                address = pool_base + len(pool)
                pool.extend(encoded + bytes(1))
            directory.extend(build.word(address))
        font = b''.join(cells[c] for c in part['cells'])
        package = font + directory + pool
        if side==1:
            package = decoder + package
            pages = (len(package)+255)//256
            installer = assemble(work,'install.s',dict(labels,pages=pages))
            package = installer+package
        else:
            installer = b''
        # Include page rounding for the sector transfer and installer copy.
        limits = [('auxiliary', 0x1000 if side==1 else 0x5000, 0x5000 if side==1 else 0x8000,
                   len(package)-len(installer) if side==1 else len(package)+4)]
        if side==1:
            limits.append(('main',0x2400,0x6000,len(installer)+pages*256))
        for bank_name,base,limit,size in limits:
            required = ((size+255)//256)*256
            if required > limit-base:
                raise ValueError(f'Side {side} KOTEXT{side} load in {bank_name}: {limit-base} available, '
                                 f'{required} required, {required-(limit-base)} bytes short')
        (source/f'kotext{side}.bin').write_bytes(package)
        binaries.append(dict(pool_bytes=len(pool),directory_bytes=len(directory),font_bytes=len(font),
                             decoder_bytes=len(decoder) if side==1 else 0,installer_bytes=len(installer),
                             font_address=constants[bank+'_font'],directory_address=constants[bank+'_dir'],
                             pool_address=pool_base,aux_end=pool_base+len(pool)))
    return binaries


def place(side, source, work, layout, available, files, pages):
    layout['allocations'] = [e for e in layout['allocations'] if e['name']!='Free-sector residue']
    entries = {e['name']:e for e in layout['allocations']}
    catalogs = [s for s in layout['structures'] if s['kind']=='catalog']
    records = {r['name']:r for s in catalogs for r in s['entries'] if r}
    for f in files:
        e = entries[f['name']]
        if f['pages'] != e['pages']:
            e['pages'] = f['pages']
            for key in ('padding','padding_source','list_residue'):
                e.pop(key,None)
            records[e['name']]['count'] = 1+len(e['pages'])
    entry = dict(name=f'KOTEXT{side}',list=available[0],pages=available[1:pages],
                 parts=[dict(source=f'kotext{side}.bin')],header='binary',load=0x2400 if side==1 else 0x5004)
    layout['allocations'].append(entry)
    cat = next(s for s in catalogs if None in s['entries'])
    cat['entries'][cat['entries'].index(None)] = dict(name=entry['name'],count=pages,type=132,list=entry['list'])
    remaining = available[pages:]
    (source/'free.bin').write_bytes(bytes(256*len(remaining)))
    layout['allocations'].append(dict(name='Available sectors',pages=remaining,parts=[dict(source='free.bin')]))
    vtoc = next(s for s in layout['structures'] if s['kind']=='vtoc')
    raw = bytearray(256)
    build.restore_spans(raw,vtoc['bytes'])
    raw[56:196] = bytes(140)
    for page in remaining:
        t,s = divmod(page,16)
        raw[56+4*t+(1-s//8)] |= 1 << (s%8)
    vtoc['bytes'] = [[0,raw.hex()]]
    return entry
