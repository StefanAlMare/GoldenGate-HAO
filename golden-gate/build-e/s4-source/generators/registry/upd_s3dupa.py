import ast,re
p='data.py'; t=open(p,encoding='utf-8').read()
D='ACCEPTAT FIZIC 10.12 13:57–14:07 (GG-S3-Dupa 7635ac7e, rapoarte/Dupa-S3-20261210-135743.txt: GG_S3_DUPA=PASS, PASS 23 / FAIL 0 / NOT_VERIFIED 2; snapshot CC484768, Cryptex S3 run-s3-20261210-120349 = cache CFA34DA5; 0 căderi cmio, MTLCompilerService, Vremea, avconferenced, WindowServer, WallpaperAgent, Dock, Safari, SecurityAgent de la pornire; fundal vizibil; camera Photo Booth + FaceTime cu pastila verde care dispare; Vremea: răspunsul vizual al lui Alex NOT_VERIFIED, dar 0 căderi)'
def st(rid, new, cont=None):
    global t
    m=re.search(r'rec\(id="%s",.*?stare="'%re.escape(rid), t)
    assert m, rid
    i=m.end(); t=t[:i]+new+' || '+t[i:]
    if cont is not None:
        j=t.index('contabilizat=',i); k=t.index(',',j)
        t=t[:j]+'contabilizat='+cont+t[k:]
st('GG-METAL-COMPILER-GUARD','ACTIV r1c — '+D+'; nicio cerere conținută în sesiune (compilatorul n-a căzut).','True')
st('GG-LIVE-LIBSYSTEM','ACTIV r2 — '+D+'.','True')
st('GG-METAL-ABI-DIAG-QUIET','ACTIV r1 — '+D+'; linia ARMED nu apare în jurnal fără GG_DIAG_STDERR (comportament așteptat).','True')
st('GG-HAO-IDENTITY-ADMIT','ACTIV r5g dccce48d (revizie de identitate, necontabilizată) — '+D+'.')
st('GG-S3-EXPORTS','APLICAT în cache-ul activ CFA34DA5 (unealtă de construire, necontabilizată) — '+D+'.')
open(p,'w',encoding='utf-8').write(t)
lines=t.split('\n')
def upd(iid, pre, col=4):
    for i,l in enumerate(lines):
        if l.strip().startswith("('%s',"%iid):
            tt=list(ast.literal_eval(l.strip().rstrip(','))); tt[col]=pre+tt[col]
            lines[i]=l[:len(l)-len(l.lstrip())]+repr(tuple(tt))+','; return
    raise SystemExit(iid)
upd('GG-ISS-052','ÎNCHIS PE S3 (cu rezervă vizuală): '+D+'; MTLCompilerService 0 căderi de la deschiderea Vremii (pe S2: 11 în 18 s). || ')
upd('GG-ISS-028','ÎNCHIS PE S3: '+D+'; registerassistantservice 0 căderi în probă, în cele 3 minute de după și de la pornire. || ')
upd('GG-ISS-043','S3 10.12: pastila verde dispare după ⌘Q (Alex, GG-S3-Dupa PASS). Observație Alex 14:10: în Photo Booth și FaceTime imaginea pare inversată stânga-dreapta = previzualizarea în oglindă, COMPORTAMENT NATIV APPLE, fără patch (ca iconița Ethernet/Wi-Fi). || ')
upd('GG-ISS-058','ÎNCHIS PE S3: DIAG-QUIET r1 activ în cache-ul CFA34DA5 (GG-S3-Dupa PASS 10.12 14:07). || ')
upd('GG-ISS-051','S3 10.12: fără regresie (fundal vizibil, 0 crash-uri _tlv_bootstrap_error, avconferenced 0; GG-S3-Dupa PASS 14:07). || ')
upd('GG-ISS-039','S3 10.12 14:07: libhao L1 fbafeff5 (cu ERRBOX) activ; AirDrop de reverificat de Alex; corewifi_compat de evaluat. || ')
open(p,'w',encoding='utf-8').write('\n'.join(lines))
q='profile.py'; s=open(q,encoding='utf-8').read()
o='acceptanța GG-S3-Dupa în curs)'; assert s.count(o)==1
s=s.replace(o,'ACCEPTAT 10.12 14:07: GG-S3-Dupa PASS 23 / FAIL 0 / NOT_VERIFIED 2, rapoarte/Dupa-S3-20261210-135743.txt; IP-ul MacBook-ului acum <lan-ip>)')
o='"snapshot_pornire": "F237AE10'; assert s.count(o)==1
s=s.replace(o,'"snapshot_pornire": "CC484768-DCE5-4D4C-873D-14E4EA254383 (S3, GG-S3-Instalare 10.12 13:08–13:27, RootTo: identitatea r5g dccce48d, libhao L1 fbafeff5, Cryptex S3 os.dmg 5e52428f = cache CFA34DA5 cu adaptorul F68F36C2 (GLPIN r5, garda compilatorului r1c, GG-LIVE-LIBSYSTEM r2, DIAG-QUIET r1); ACCEPTAT 10.12 14:07 GG-S3-Dupa PASS 23/0/2; rollback: GG-S3-Instalare --revenire-cryptex, apoi GG-SNAPSHOT-S3 --rollback --approve <token>). ÎNAINTE: F237AE10')
open(q,'w',encoding='utf-8').write(s)
