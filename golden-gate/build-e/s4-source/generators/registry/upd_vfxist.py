import ast
p='data.py'; lines=open(p,encoding='utf-8').read().split('\n')
def upd(iid, pre, col=4):
    for i,l in enumerate(lines):
        if l.strip().startswith("('%s',"%iid) or l.strip().startswith('("%s",'%iid):
            tt=list(ast.literal_eval(l.strip().rstrip(','))); tt[col]=pre+tt[col]
            lines[i]=l[:len(l)-len(l.lstrip())]+repr(tuple(tt))+','; return
    raise SystemExit(iid)
n=('10.12 17:55 ISTORIC VERIFICAT (Alex: „am reparat fundalul în istoric”): (1) Build C (Work3/Work4, 22–23.11): fundalul animat a FUNCȚIONAT (confirmat de Alex) cu cele 13 modificări (10 metallib rescrise de Lythka r24/r25 inclusiv VFX/default.metallib, metalold-selectors, libargbuf, iCBE, corecția ColorRamps 1D); DAR biblioteca VFX rescrisă din C (ebf6ac90) conține tot air.amplification_id (19×) ⇒ C nu a reparat amplificarea; Vremea pornea pe Intel HD 4000, al cărui compilator nu are eroarea (GG-VFX-Date r1: doar GeForceAIRPlugin_real o conține). '
   '(2) Build D (Golden3/Golden4, R12–R13): exact eroarea „Unhandled metadata type: air.amplification_id” identificată, prioritatea 3 în R13 („de tratat în conversia AIR în HAO”); R14.5/RT1: fundal animat NU, 67/68 cereri AIR respinse; R14.6-AIR planificat, neînchis. '
   '(3) Instrumentul upstream compat.c (producer/cache/metallib/lib/runtime, „compiler-entry translation”, opt-in, neinstalat): același mecanism (dlsym pe intrarea pluginului 3802 + clonarea modulului cu LLVM 3802), pentru pluginul Intel, fără trecere de amplificare. '
   'Rândul „Build C: … 10× default.metallib — NEPORTABIL pe E (P4), funcția reimplementată în K1d/K1e” e CORECTAT: K1d/K1e/K1g acoperă texturile/rampa, NU shaderele/amplificarea. Strategia E a ratat la început căutarea în istoricul ChatGPT. || ')
upd('GG-ISS-060', n)
s='\n'.join(lines)
old='NEPORTABIL pe E (P4) — funcția reimplementată în K1d/K1e'
c=s.count(old); s=s.replace(old,'NEPORTABIL pe E (P4) — texturile/rampa reimplementate în K1d/K1e/K1g; shaderele VFX (air.amplification_id pe GeForce) NEACOPERITE, vezi GG-ISS-060')
open(p,'w',encoding='utf-8').write(s); print('inlocuiri',c)
