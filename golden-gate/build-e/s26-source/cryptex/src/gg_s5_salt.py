"""MBP91 - Cryptex S5: cele doua salturi AVConference -> garda. Doar octeti; nu citeste si nu scrie nimic.
   lea orig(%rip),<ultimul argument> ; lea 2f(%rip),%r11 ; 2: movabs $(tinta-2b),%r10 ; add %r10,%r11 ; jmp *%r11   (30 de octeti)
   rcx = al 4-lea argument (setup: self, _cmd, blob, orig); r8 = al 5-lea (neg: self, _cmd, cfg, blob, orig). r10/r11 sunt libere la apel.
   Toate distantele sunt relative, deci nu depind de adresa la care se incarca cache-ul si nu cer relocari."""
import struct
LEN = 30
LEA = {'setup': b'\x48\x8d\x0d', 'neg': b'\x4c\x8d\x05'}
def salt(at, target, orig, kind):
    rel = orig - (at + 7)
    if not -2**31 <= rel < 2**31: raise ValueError('originalul e la peste 2 GB de salt')
    b = (LEA[kind] + struct.pack('<i', rel) + b'\x4c\x8d\x1d' + bytes(4) + b'\x49\xba' + struct.pack('<q', target - (at + 14))
         + b'\x4d\x01\xd3' + b'\x41\xff\xe3')
    assert len(b) == LEN
    return b
def citeste(at, b):
    """(fel, tinta, original) din octetii unui salt; ValueError daca nu e exact forma de mai sus."""
    kind = {v: k for k, v in LEA.items()}.get(bytes(b[:3]))
    if len(b) != LEN or not kind or b[7:16] != b'\x4c\x8d\x1d\0\0\0\0\x49\xba' or b[24:] != b'\x4d\x01\xd3\x41\xff\xe3':
        raise ValueError('nu e un salt GG')
    return kind, at + 14 + struct.unpack('<q', b[16:24])[0], at + 7 + struct.unpack('<i', b[3:7])[0]
if __name__ == '__main__':          # pentru testul C: at, setup, orig_setup, neg, orig_neg -> doua randuri hex
    import sys
    a, s, os_, n, on = (int(x, 0) for x in sys.argv[1:6])
    print(salt(a, s, os_, 'setup').hex()); print(salt(a + LEN, n, on, 'neg').hex())
