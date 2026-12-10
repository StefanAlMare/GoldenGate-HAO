import re,struct,sys,subprocess,json
base=sys.argv[1]
def rd(va,n): return subprocess.run(['python3','-I',S+'/dsc.py',base,hex(va),str(n)],capture_output=True).stdout
S=sys.argv[2]; out={}
for name,fva in [('macOS',0x7ff90347f620)]:
  b=rd(fva,0x80); st=0x16; old=b[st:0x75]
  pat=re.compile(rb'\x31\xc0\x89\xca\x83\xe2\x01\xff\xc2\x89\x15(.{4})\x0f\xba\xe1\x09\xba\x00\x00\x00\x00\x83\xd2\x01\x89\x15(.{4})\x0f\xba\xe1\x13\xba\x00\x00\x00\x00\x83\xd2\x01\x0f\xba\xe1\x14\xbe\x00\x00\x00\x00\x83\xd6\x01\x89\x15(.{4})\x0f\xba\xe1\x17\x83\xd0\x01\x89\x35(.{4})\x89\x05(.{4})\x41\xbf\x02\x00\x00\x00\x44\x89\x3d(.{4})\Z',re.S)
  m=pat.match(old); assert m, name
  ends=[0x25,0x37,0x55,0x62,0x68,0x75]  # next-ip of each store
  tg=[fva+e+struct.unpack('<i',m.group(i+1))[0] for i,e in enumerate(ends)]  # sse3,ssse3,sse4_1,sse4_2,popcnt,avx
  print(name,[hex(t) for t in tg])
  code=bytearray(); pc=fva+st
  def emit(bs): code.extend(bs)
  def store(reg_modrm,t):  # mov [rip+d],r32 : 89 /r
    emit(b'\x89'+bytes([reg_modrm])); emit(struct.pack('<i',t-(fva+st+len(code)+4)))
  emit(b'\x31\xc0')                                  # xor eax,eax
  emit(b'\x89\xca\x83\xe2\x01\xff\xc2'); store(0x15,tg[0])     # sse3 = (ecx&1)+1
  for bit,t in [(9,tg[1]),(0x13,tg[2]),(0x14,tg[3])]:
    emit(b'\x31\xd2\x0f\xba\xe1'+bytes([bit])+b'\x83\xd2\x01'); store(0x15,t)
  emit(b'\x0f\xba\xe1\x17\x83\xd0\x01'); store(0x05,tg[4])   # popcnt
  emit(b'\x31\xd2\x0f\xba\xe1\x1c\x83\xd2\x01'); store(0x15,tg[5])  # avx = CPUID.1:ECX[28]+1
  emit(b'\x41\xbf\x02\x00\x00\x00')                   # r15d=2 (lzcnt)
  assert len(code)<=len(old), len(code); code+=b'\x90'*(len(old)-len(code))
  out[name]={'va':hex(fva+st),'old':old.hex(),'new':bytes(code).hex()}
  open(S+'/new_'+name+'.bin','wb').write(b[:st]+bytes(code)+b[0x75:])
json.dump(out,open(S+'/patch.json','w'),indent=1)
