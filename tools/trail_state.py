"""Build the Applesoft variables restored at the beginning of trail play."""
import math
import struct


def real(value):
    """Applesoft's five-byte number has an explicit exponent and implicit leading 1."""
    if not value:
        return bytes(5)
    fraction, exponent = math.frexp(abs(value))
    mantissa = round(fraction * (1 << 32))
    if mantissa == 1 << 32:
        exponent += 1
        mantissa >>= 1
    fraction_bits = (mantissa & 0x7fffffff) | (0x80000000 if value < 0 else 0)
    if not 0 < exponent + 128 < 256:
        raise ValueError(f'Applesoft number out of range: {value}')
    return bytes([exponent + 128]) + fraction_bits.to_bytes(4, 'big')


def assemble(spec, pointers=False):
    heap = bytearray()
    strings = {}
    for name, value in spec['heap'].items():
        data = value.encode('latin1')
        strings[name] = len(heap), len(data)
        heap += data
    base = spec['origin']
    top = spec['memory_top']
    first_string = top - len(heap)
    variables = bytearray()
    array_base = None
    for var in spec['variables']:
        name = var['name'].rstrip('%$')
        a, b = name.encode('ascii').ljust(2, b'\0')
        kind = var['name'][-1]
        tag = bytes([a | (128 if kind == '%' else 0), b | (128 if kind in '%$' else 0)])
        content = bytearray()
        for item in var['values']:
            if kind == '$':
                if item is None:
                    content += bytes(3)
                else:
                    offset, size = strings[item]
                    content += struct.pack('<BH', size, first_string + offset)
            elif kind == '%':
                content += int(item).to_bytes(2, 'big', signed=True)
            else:
                content += real(item)
        if 'dimensions' in var:
            if array_base is None:
                array_base = base + len(variables)
            dims = var['dimensions']
            if math.prod(dims) != len(var['values']):
                raise ValueError(f'{name}: inconsistent array dimensions')
            shape = bytes([len(dims)]) + b''.join(x.to_bytes(2, 'big') for x in dims)
            variables += tag + struct.pack('<H', 4 + len(shape) + len(content)) + shape + content
        else:
            if array_base is not None or len(var['values']) != 1:
                raise ValueError(f'{name}: unexpected scalar')
            variables += tag + content.ljust(5, b'\0')
    end = base + len(variables)
    if end > first_string:
        raise ValueError('variables extend into the string heap')
    if pointers:
        # FRESPC in the shipped snapshot points above the live heap floor.
        return struct.pack('<6H', base, array_base, end, first_string,
                           first_string + spec['scratch_offset'], top)
    return variables + bytes(first_string - end) + heap
