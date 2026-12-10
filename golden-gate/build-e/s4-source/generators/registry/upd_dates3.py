import ast
p='data.py'; s=open(p,encoding='utf-8').read()
lines=s.split('\n')
def upd(iid, log_pre):
    for i,l in enumerate(lines):
        if l.strip().startswith("('%s',"%iid) or l.strip().startswith('("%s",'%iid):
            t=list(ast.literal_eval(l.strip().rstrip(','))); t[4]=log_pre+t[4]
            lines[i]=l[:len(l)-len(l.lstrip())]+repr(tuple(t))+','; return
    raise SystemExit(iid)
upd('GG-ISS-052','DATE 09.12 23:15 (GG-Date-S3 r1 009b4a45, rapoarte/Date-S3-20261209-231512, doar citire): pe S2 (pornire 21:56) 0 căderi MTLCompilerService; în DiagnosticReports doar 013757 (R6E) și 130343 (R6E, 13:03), ambele aceeași semnătură: GPF în llvm::parseBitcodeFile+0x5a (libLLVM 3802) ← LLVMParseBitcodeInContext ← GeForceAIRPlugin+0x708 (învelișul „3802 serialized adapter”: dlopen libLLVM 3802 + _real, LLVMContextCreate, LLVMCreateMemoryBufferWithMemoryRangeCopy(bitcode ~0xe4080–0xe6f60 B), LLVMParseBitcodeInContext) ← MTLCompiler 32023 MTLCompilerPluginInterface ← libMTLRestore „Metal3802 restore” buildLegacyAIR (copiază cererea, +0x34=0, cheamă MTLCodeGenServiceBuildRequest 32023 prin dlsym) ← MTLCompilerService; rax/rsi gunoi (0x900007fe…, 0x4000000000000000). libMTLRestore 32.224 B (b83b0bef, nesemnat de echipă) și învelișul GeForceAIRPlugin = componente PSP, neatinse; binarele copiate pe iMac (Date-S3…/bin, cu dezasamblare). IPOTEZĂ: bitcode-ul AIR al Vremii, produs de front-end-ul 32023/32024, nu e citibil de LLVM 3802, care cade în loc să întoarcă eroare. Candidat (doar dacă reapare pe S2): poarta GG în cache pe MTLCodeGenServiceBuildRequest (exportul MTLCompiler din cache, rezolvat prin dlsym de libMTLRestore): cererile cu bitcode mai nou decât acceptă pluginul 3802 primesc eroare curată, serviciul nu mai cade. || ')
upd('GG-ISS-053','DATE 09.12 23:15 (GG-Date-S3): pe S2 WallpaperAgent 0 căderi de la pornire; findmylocateagent O cădere la 22:03:16 (pid 951): KERN_INVALID_ADDRESS la 0 în cod oaspete (rip 0x143bfbffd, rax=rdi=0) ← run_loop ← hao_run ← callback_swift_run ← hao_callback_entry ← libswiftCore NATIV _debugPrint_unlocked ← _debugPrint ← Optional.debugDescription.getter: runtime-ul Swift nativ tipărește un Optional al unui tip oaspete și cheamă înapoi un martor de conformanță oaspete, care citește 0. De analizat cu .ips-ul (Date-S3…/ips). || ')
new57=('GG-ISS-057','Jurnalul unificat nu poate citi mesajele bibliotecilor din cache-ul GG („<compose failure [shared UUID]>”), de la R6C încoace [canonic: încă fără corespondent]',
 'pe MacBook, o treime din jurnalul întregului sistem e ilizibil (23:15: 13.244 din 38.764 linii în 2 min); mesajele cadrelor din cache (inclusiv GG_E_GLPIN, camera, Vremea, Continuity Camera) nu se pot citi, deci diagnosticul se face doar din rapoarte .ips și stderr',
 'DOVEDIT (GG-Date-S3 09.12 23:15): /private/var/db/uuidtext/dsc are doar 2 fișiere de șiruri ale cache-urilor: 262FA161… (03.12 01:50, cache-ul Apple) și 8B9DEF43… (03.12 22:59, cache-ul R7R4, 187.216.758 B, antet hcsd v2: 6495 intervale, 3946 UUID-uri). Pentru cache-urile GG de după (R6C 392981e9, R6D, R6E, S2 537AE900…) fișierul LIPSEȘTE; log show nu poate compune mesajele lor. Producătorul R7R4 nu generează fișierul (generalize.py doar golește uuidtext); cel pentru 8B9DEF43 l-a făcut macOS, dar pentru cache-urile ulterioare nu (motiv nedovedit).',
 'DESCHIS — reparație propusă 09.12 23:20, neconstruită: GG-DIAG-DSC-UUIDTEXT r1 = generatorul fișierului de șiruri (format hcsd v2) din familia construită; verificare diferențială pe perechea R7R4R1 (familia de pe iMac ↔ fișierul 8B9DEF43 făcut de macOS, de adus pe iMac, doar citire); apoi fișierul pentru S2 537AE900 (un fișier pe Data, root:wheel 0644, scos prin ștergere; doar cu GO-ul lui Alex) și, în construirea unică S3, pentru cache-ul S3. Nu schimbă comportamentul sistemului (metadate de jurnal).',
 '— (propus: GG-DIAG-DSC-UUIDTEXT r1, strat Data, metadate de jurnal; necontabilizat ca patch HAO)',
 'GG-ETAPA2/rapoarte/Date-S3-20261209-231512/raport.txt')
new58=('GG-ISS-058','Adaptorul GG din cache scrie diagnosticul (GG_E_GLPIN, GG_E_R4_ABI, GG_E_KEPLER_NATIVE) în stderr-ul oricărui proces care încarcă Metal [canonic: încă fără corespondent]',
 'Alex 09.12 23:16: la sfârșitul probei GG-Date-S3 apar pe ecran „GG_E_GLPIN INSTALLED r4 trie” și „GG_E_R4_ABI R4R1 METHOD_ABI_OK tag=MTLRenderPipelineDescriptorPrivate …” din python3 (CLT, prin HAO), după încărcarea VideoToolbox/Metal',
 'DOVEDIT din sursă (GG-ETAPA2/adapter/diag.h): gg_diag scrie fiecare linie (până la 48 pe proces) în __crash_info, în os_log ȘI cu fprintf(stderr), necondiționat. Orice unealtă de linie de comandă sau script care atinge Metal primește liniile în ieșirea de erori (zgomot, poate strica ieșirea capturată).',
 'DESCHIS — propus pentru construirea unică S3: GG-METAL-ABI-DIAG-QUIET r1 (stderr doar cu GG_DIAG_STDERR=1; __crash_info și os_log rămân; probele de calificare setează variabila). Cere adaptor nou, deci și identitatea care îl admite, în aceeași tranzacție cu libhao L1.',
 '— (propus: GG-METAL-ABI-DIAG-QUIET r1, adaptorul din cache)',
 'GG-ETAPA2/rapoarte/Date-S3-20261209-231512/raport.txt; GG-ETAPA2/adapter/diag.h')
i=[k for k,l in enumerate(lines) if l.strip().startswith("('GG-ISS-056',")][0]
assert lines[i+1].strip()==']'
lines.insert(i+1,'    '+repr(new58)+',')
lines.insert(i+1,'    '+repr(new57)+',')
open(p,'w',encoding='utf-8').write('\n'.join(lines))
q='profile.py'; t=open(q,encoding='utf-8').read()
o='Preview cade mai departe, în desenarea 3D)'
assert t.count(o)==1; t=t.replace(o,'Preview cade mai departe, în desenarea 3D; Date-S3 23:15: jurnal ilizibil = fișierul de șiruri al cache-ului lipsește (ISS-057), stderr-ul adaptorului (ISS-058))'); open(q,'w',encoding='utf-8').write(t)
print('ok')
