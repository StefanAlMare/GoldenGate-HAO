"""Verify matching native export, decision branch and latch against the actual E cache."""
import sys,struct,uuid
from pathlib import Path
w=Path.home()/'Documents/Codex/2026-11-27/vad-c-nu-reu-e-ti/work'
sys.path.insert(0,str(w/'golden-209/kit/assembly-source/tahoe-donors/cache-dylib'))
from dsc import Cache
g=Path.home()/'Desktop/Golden'
fam=next(g.glob('GG-E-R7R4R1-ASSEMBLY-RESUME-*/family/dyld_shared_cache_x86_64')).parent
db=Cache(fam,'x86_64');im=db.image('/System/Library/Frameworks/Metal.framework/Versions/A/Metal');a=im.address
assert [uuid.UUID(bytes=cmd[8:24]) for k,cmd in im.commands if k==0x1b]==[uuid.UUID('48f171cd-face-36bc-b493-35d09729952e')]
assert im.exports()['_MTLShouldEnableNewCompilerScheduler'][1]==0xcdc52
assert im.exports()['_MTLCreateCompilerConnectionManager'][1]==0x1d09e
def data(x,n):return db.read(a+x,n)
def target(x):
 b=data(x,5);assert b[0]==0xe8
 return x+5+struct.unpack('<i',b[1:])[0]
assert target(0x1d0d9)==target(0xcdc77)==0xcdc96
arguments=bytes.fromhex('bf01000000beffffffff')
assert data(0x1d0cf,10)==data(0xcdc6d,10)==arguments
# Factory tests env result, falls back to system feature only for -1.
assert data(0x1d0e0,21)==bytes.fromhex('83f8010f94c183f8ff410fb6c40f44c880f9017527')
assert data(0x1d11c,5)==bytes.fromhex('bfa0080000')
assert data(0x1d0fc,5)==bytes.fromhex('bf20010000')
# Both getter and factory therefore read one identical function-local static.
cold=target(0xcdcd3)
b=data(cold,55)
def rip7(x,n):
 return x+7+struct.unpack('<i',n[3:7])[0]
load=data(0xcdcb5,7);assert load[:3]==bytes.fromhex('488b3d')
store=b.find(b'\x48\x89\x05');assert store>=0
assert rip7(0xcdcb5,load)==rip7(cold+store,b[store:])
print('E factory and probe call Metal+0xcdc96 with identical (true,-1).')
name_insn=b.find(bytes.fromhex('488d3d'),7)
assert name_insn>=0
name=db.cstring(a+rip7(cold+name_insn,b[name_insn:]))
assert name==b'MTL_COMPILER_SCHEDULER_VERSION'
print('Both read the same saved environment pointer at +'+hex(rip7(0xcdcb5,load)), name.decode(), 'factory branches at +0x1d0f3 to +0x1d11c for 0.')
print('Native constructor targets new',hex(target(0x1d115)),'classic',hex(target(0x1d135)))
