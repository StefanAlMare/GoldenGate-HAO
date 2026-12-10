import ast
p='data.py'; s=open(p,encoding='utf-8').read()
lines=s.split('\n')
def upd(iid, log_pre):
    for i,l in enumerate(lines):
        if l.strip().startswith("('%s',"%iid) or l.strip().startswith('("%s",'%iid):
            t=list(ast.literal_eval(l.strip().rstrip(','))); t[4]=log_pre+t[4]
            lines[i]=l[:len(l)-len(l.lstrip())]+repr(tuple(t))+','; return
    raise SystemExit(iid)
upd('GG-ISS-052','REAPARE PE S2 09.12 23:32 (GG-Harta-052 r1 2c4e77f7, doar citire, rapoarte/Harta-052-20261209-233201): Alex a deschis Vremea (meniul principal, mini-harta) la 23:26:28; 11 căderi MTLCompilerService în 18 s (23:27:08–23:27:26, pid 5860…5891, coaliția com.apple.weather, responsibleProc Weather), toate la aceeași instrucțiune: GPF în llvm::parseBitcodeFile(MemoryBufferRef, LLVMContext&)+0x5a (libLLVM 3802 aabc070c, +0x153c96) ← LLVMParseBitcodeInContext+0x9a ← GeForceAIRPlugin MTLCompilerBuildRequestWithSerializedBitcode+0xd8 (învelișul PSP: LLVMContextCreate, LLVMCreateMemoryBufferWithMemoryRangeCopy(bitcode, mărime), LLVMParseBitcodeInContext) ← MTLCompiler 32023 (din cache) MTLCodeGenServiceBuildRequest ← libMTLRestore buildLegacyAIR ← compileRequestMain. rdx = mărimea bitcode-ului (0xc55b0–0xf6fa0), rsi/rax valori fără sens care diferă la fiecare cădere (0x3000000000000000, 0x9000000000000000, 0x138, 0x0…) = un câmp citit greșit, nu o adresă. Alex: harta arată normal „ca de fiecare dată”, deci căderea nu se vede, dar fiecare pornire a Vremii doboară serviciul de ~11 ori. Cauza exactă la +0x5a nedovedită (cere dezasamblarea libLLVM 3802, componentă PSP, doar citire). Intră pe lista S3 ca reparație, cu forma stabilită după analiza statică. || ')
open(p,'w',encoding='utf-8').write('\n'.join(lines))
q='profile.py'; t=open(q,encoding='utf-8').read()
o='USDZ R14 Diag pregătit 23:30, neexecutat)'
assert t.count(o)==1; t=t.replace(o,'USDZ R14 Diag pornit 23:31; Harta-052 23:32: MTLCompilerService cade de 11 ori la pornirea Vremii și pe S2 (ISS-052), harta arată normal)'); open(q,'w',encoding='utf-8').write(t)
print('ok')
