import ast
p='data.py'; lines=open(p,encoding='utf-8').read().split('\n')
def upd(iid, pre, col=4):
    for i,l in enumerate(lines):
        if l.strip().startswith("('%s',"%iid) or l.strip().startswith('("%s",'%iid):
            tt=list(ast.literal_eval(l.strip().rstrip(','))); tt[col]=pre+tt[col]
            lines[i]=l[:len(l)-len(l.lstrip())]+repr(tuple(tt))+','; return
    raise SystemExit(iid)
n='10.12 16:20: proba r2 16:08 — tot ce ține de K1g trece: izolare 0, DSGUARD 29/2/0, CPUGUARD 14/0, k1gtest PASS (ASTC pe 7 drumuri: blit, buffer_texture, copy_texture_both, heap_texture, upload, upload_slice, view; 16 texturi, 0 eșecuri; vederi K1g-a: 6 generice, 1 swizzle refuzat), regresia K1e PASS, K1g 275d24e9 reprodus identic. Verdict FAIL doar formal: garda de texturi a dat 22/0 în loc de 21/1, pentru că randarea NVIDIA (oprită în R3 în MTLCompiler createVertexStageAndLinkPipeline) trece acum datorită gărzii compilatorului din S3. Proba r3 19f7e993 (r2 f4e31bdc arhivat) acceptă 22/0; reevaluat offline pe raportul 16:08 = PASS. || '
upd('GG-ISS-060', n); upd('GG-ISS-061', n)
open(p,'w',encoding='utf-8').write('\n'.join(lines))
