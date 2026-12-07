#!/opt/local/bin/python3
"""Golden D: restore the previously tested WeatherKit HAO interface only.
No EFI access, no replacement of libhao, GPUCompiler, kernel or wireless files.
"""
import base64, fcntl, hashlib, json, os, plistlib, re, stat, struct, subprocess, sys, tempfile, types, uuid
from pathlib import Path

STATE=Path('/private/var/db/GoldenGate-D-209')
TX=STATE/'weatherkit-interface-v1'
WIFI=STATE/'wifi-native-pair-v1/transaction.json'
WORK=Path('/Users/gg-user/Documents/Codex/2026-11-27/vad-c-nu-reu-e-ti/work')
SNAPSHOT_SHA='a728a2f53f2a163b145871b1ffcfbbd5104205adcfea614f3da040cb969b1a6b'
GROUP='78030DEB-0000-0000-0000-000000000000'
KC='cb1086d5ff4f908d81fc6637f63af6f094a34da76fa14d4c145717edb75ec42f'
FB='50d01dadc4be156fc109619c913acb5031f0d39a5e42cb4b90a488e0ddf34c7b'
AIRPORT='920460b03b0cae627d54031fa4069dc3dd51f014c2b1c2582c7c87206a04b29e'
CORE='System/Library/PrivateFrameworks/CoreWiFi.framework/Versions/A/'
RUNTIME_UUID='73D4E803-0F48-3EDC-A6E5-3B6D70583E32'
IF_UUID='e87ba82e89d6375fa93b64bde904a68d'
REL='usr/lib/hao/if/'+IF_UUID
EXPECTED='c1d7ccf983d239d054af26138a8052ea27670717a16af0755b023b5ff0ec9572'
PACKED='SEFPSUYwMQACAAAAQAAAAOh7qC6J1jdfqTtkvekEpo0EAAAAGAAAAKAAAABQCgAA8AoAAAAAAACMACdrcPtAnAEAAABvAwAA0gMAAAAAAAAAAAJLAAAAAG0EAABxBQAAzgUAAAAAAAAAAAJLAAAAAEsGAABbBwAAxAcAAAAAAAAAAAJLAAAAAEEIAABeCQAA0wkAAAAAAAAAAAJLAAAAAABfJHMxMFdlYXRoZXJLaXQwN0N1cnJlbnRBMFY0ZGF0ZTEwY2xvdWRDb3ZlcjBlRjNMb3cwZUYzTWlkMGVGNEhpZ2gwZUYxMEJ5QWx0aXR1ZGU5Y29uZGl0aW9uMTBzeW1ib2xOYW1lOGRld1BvaW50OGh1bWlkaXR5MjJwcmVjaXBpdGF0aW9uSW50ZW5zaXR5OHByZXNzdXJlMFQ1VHJlbmQxNHJhaW5mYWxsQW1vdW50MDhzbm93ZmFsbFcwMDIxcGFzdEhvdXJQcmVjaXBpdGF0aW9ud0o0VHlwZTB5MjFTaXhIb3Vyc1ByZWNpcGl0YXRpb253SjRUeXBlMHkyOFR3ZW50eUZvdXJIb3Vyc1ByZWNpcGl0YXRpb253SjRUeXBlMDRuZXh0ejEzUHJlY2lwaXRhdGlvbndKNFR5cGUwMjVuZXh0U2l4SG91cnNQcmVjaXBpdGF0aW9ud0o0VHlwZTAzMm5leHRUd2VudHlGb3VySG91cnNQcmVjaXBpdGF0aW9ud0o0VHlwZTAyMWFwcGFyZW50UHJlY2lwaXRhdGlvblMwMTBpc0RheWxpZ2h0MTF0ZW1wZXJhdHVyZTE5YXBwYXJlbnRUZW1wZXJhdHVyZTE1aGlnaFRlbXBlcmF0dXJlMTRsb3dUZW1wZXJhdHVyZTd1dkluZGV4MTB2aXNpYmlsaXR5NHdpbmQ4bWV0YWRhdGFBQzEwRm91bmRhdGlvbjREYXRlVl9TNGRBQTA1Q2xvdWRmakswVkFBMEE5Q29uZGl0aW9uT1NTQTdfMTFNZWFzdXJlbWVudFZ5U28xN05TVW5pdFRlbXBlcmF0dXJlQ0dTZEExNV95U28xMU5TVW5pdFNwZWVkQ0dBMTVfeVNvMTROU1VuaXRQcmVzc3VyZUNHQUEwOFByZXNzdXJlVTBPQUEwMTNQcmVjaXBpdGF0aW9uVzBWQTI4X0FBMDEzUHJlY2lwaXRhdGlvbndKNFR5cGVWQTMwX0EzMF9BMzBfQTMwX0EzMF9BQTAyMUFwcGFyZW50UHJlY2lwaXRhdGlvblMwVlNiQTE4X0ExOF9BMThfU2dBMzNfQUE3VVZJbmRleFZBMTVfeVNvMTJOU1VuaXRMZW5ndGhDR0FBNFdpbmRWQUEwQThNZXRhZGF0YVZ0Y2ZDADAuOCw4LjgsMTYuOCwyNC44LDMyLjgsNDAuOCw0OC44LDU2LjgsNjQuOCw3Mi44LDgwLjEsODguOCw5Ni44LDEwNC44LDExMi44LDEyMC44LDEyOC44LDEzNi44LDE0NC44ADI2QjEzMSBDdXJyZW50V2VhdGhlci5pbml0OiAxOSBBUk02NCBzdGFjayBpbnB1dHMsIHdpdGggaXNEYXlsaWdodCBhIGJ5dGUgYXQgb2Zmc2V0IDgwOyBJbnRlbCBjb25zdW1lcyB2aXNpYmlsaXR5LCB3aW5kIGFuZCBtZXRhZGF0YSBhdCBuYXRpdmUgc2xvdHMgMTgtMjAAXyRzMTBXZWF0aGVyS2l0MEE3U2VydmljZUMwNWZldGNoQTAzZm9yOWluY2x1ZGluZ19fX19fX19fX183b3B0aW9uczEwY29tcGxldGlvbnlTbzEwQ0xMb2NhdGlvbkNfQUEwQTVRdWVyeVZ5eEdBTHlxX0dBTHlxMF9HQUx5cTFfR0FMeXEyX0dBTHlxM19HQUx5cTRfR0FMeXE1X0dBTHlxNl9HQUx5cTdfR0FMeXE4X0dBQTBhQzEyRmV0Y2hPcHRpb25zVnlzNlJlc3VsdE95eF9xX3EwX3ExX3EyX3EzX3E0X3E1X3E2X3E3X3E4X3RzNUVycm9yX3BHY3RyOV9sRgAwLjgsOC44LDE2LjgsMjQuOCwzMi44LDQwLjgsNDguOCw1Ni44LDY0LjgsNzIuOCw4MC44LDg4LjgsOTYuOCwxMDQuOCwxMTIuOCwxMjAuOCwxMjguOCwxMzYuOABtYnA5MS13ZWF0aGVyLXN0YWNrLXRyaWFsOiAxMS1xdWVyeSBvdmVybG9hZDsgbmF0aXZlIGNvZGUgcmVhZHMgMjAgYWxpZ25lZCA4LWJ5dGUgc3RhY2sgd29yZHM7IHByZXNlcnZlIDE4IGd1ZXN0IHN0YWNrIHdvcmRzAF8kczEwV2VhdGhlcktpdDBBN1NlcnZpY2VDMDVmZXRjaEEwM2ZvcjlpbmNsdWRpbmdfX19fX19fX19fXzdvcHRpb25zMTBjb21wbGV0aW9ueVNvMTBDTExvY2F0aW9uQ19BQTBBNVF1ZXJ5Vnl4R0FMeXFfR0FMeXEwX0dBTHlxMV9HQUx5cTJfR0FMeXEzX0dBTHlxNF9HQUx5cTVfR0FMeXE2X0dBTHlxN19HQUx5cThfR0FMeXE5X0dBQTBhQzEyRmV0Y2hPcHRpb25zVnlzNlJlc3VsdE95eF9xX3EwX3ExX3EyX3EzX3E0X3E1X3E2X3E3X3E4X3E5X3RzNUVycm9yX3BHY3RyMTBfbEYAMC44LDguOCwxNi44LDI0LjgsMzIuOCw0MC44LDQ4LjgsNTYuOCw2NC44LDcyLjgsODAuOCw4OC44LDk2LjgsMTA0LjgsMTEyLjgsMTIwLjgsMTI4LjgsMTM2LjgsMTQ0LjgsMTUyLjgAbWJwOTEtd2VhdGhlci1zdGFjay10cmlhbDogMTItcXVlcnkgb3ZlcmxvYWQ7IG5hdGl2ZSBjb2RlIHJlYWRzIDIyIGFsaWduZWQgOC1ieXRlIHN0YWNrIHdvcmRzOyBwcmVzZXJ2ZSAyMCBndWVzdCBzdGFjayB3b3JkcwBfJHMxMFdlYXRoZXJLaXQwQTdTZXJ2aWNlQzA1ZmV0Y2hBMDNmb3I5aW5jbHVkaW5nX19fX19fX19fX19fN29wdGlvbnMxMGNvbXBsZXRpb255U28xMENMTG9jYXRpb25DX0FBMEE1UXVlcnlWeXhHQUx5cV9HQUx5cTBfR0FMeXExX0dBTHlxMl9HQUx5cTNfR0FMeXE0X0dBTHlxNV9HQUx5cTZfR0FMeXE3X0dBTHlxOF9HQUx5cTlfR0FMeXExMF9HQUEwYUMxMkZldGNoT3B0aW9uc1Z5czZSZXN1bHRPeXhfcV9xMF9xMV9xMl9xM19xNF9xNV9xNl9xN19xOF9xOV9xMTBfdHM1RXJyb3JfcEdjdHIxMV9sRgAwLjgsOC44LDE2LjgsMjQuOCwzMi44LDQwLjgsNDguOCw1Ni44LDY0LjgsNzIuOCw4MC44LDg4LjgsOTYuOCwxMDQuOCwxMTIuOCwxMjAuOCwxMjguOCwxMzYuOCwxNDQuOCwxNTIuOCwxNjAuOCwxNjguOABtYnA5MS13ZWF0aGVyLXN0YWNrLXRyaWFsOiAxMy1xdWVyeSBvdmVybG9hZDsgbmF0aXZlIGNvZGUgcmVhZHMgMjQgYWxpZ25lZCA4LWJ5dGUgc3RhY2sgd29yZHM7IHByZXNlcnZlIDIyIGd1ZXN0IHN0YWNrIHdvcmRzAA=='

def need(ok,msg):
    if not ok: raise RuntimeError(msg)

def sha(p):
    with Path(p).open('rb') as f: return hashlib.file_digest(f,'sha256').hexdigest()

def run(*args):
    p=subprocess.run(list(map(str,args)),capture_output=True,timeout=30)
    need(p.returncode==0,f'{args[0]}: exit={p.returncode}\n'+p.stderr.decode(errors='replace')[-3000:])
    return p.stdout.decode(errors='replace').strip()

def regular(root,rel):
    p=root/rel
    need(p.is_file() and not p.is_symlink() and p.resolve().is_relative_to(root.resolve()),'Fisier absent sau redirectionat: '+rel)
    return p

def private_json(path):
    st=path.lstat()
    need(stat.S_ISREG(st.st_mode) and st.st_uid==0 and not st.st_mode&0o022 and path.resolve()==path,'Jurnal nesigur: '+str(path))
    return json.loads(path.read_bytes())

def wifi_baseline():
    w=private_json(WIFI)
    need(w.get('group')==GROUP and w.get('phase')=='applied' and w.get('baseline')=='1EE06AEB-0000-0000-0000-000000000000','Tranzactia Wi-Fi nu este cea validata.')
    need(w.get('framebuffer')==FB,'Reper framebuffer diferit.')
    return str(uuid.UUID(w['candidate'])).upper()

def load_transaction():
    p=WORK/'desktop2-209/reader/snapshot.py'
    need(sha(p)==SNAPSHOT_SHA,'Utilitar snapshot diferit de Work5.')
    t=types.ModuleType('gg_weather_snapshot');t.__file__=str(p)
    # Only change the final human-readable message. Exact transaction code unchanged.
    s=p.read_text().replace('Adaptorul Metal 3802 este instalat și verificat. Snapshot nou:', 'Interfata WeatherKit este instalata si verificata. Snapshot nou:')
    exec(compile(s,str(p),'exec'),t.__dict__)
    t.STATE=TX
    need(t.GROUP==GROUP and t.KC_HASH==KC,'Contractul tranzactiei nu corespunde D.')
    t.state_dir()
    return t

def payload():
    b=base64.b64decode(PACKED,validate=True)
    need(len(b)==2800 and hashlib.sha256(b).hexdigest()==EXPECTED,'Unitate Work4 alterata.')
    need(b[:8]==b'HAOIF01\0' and struct.unpack_from('<I',b,8)[0]==2 and b[16:32].hex()==IF_UUID and struct.unpack_from('<I',b,32)[0]==4,'Antet WeatherKit diferit.')
    return b

def system_guard(t,root):
    v=plistlib.loads(regular(root,'System/Library/CoreServices/SystemVersion.plist').read_bytes())
    need(v.get('ProductBuildVersion')=='26B131' and v.get('ProductVersion')=='27.2.1','Versiunea Golden difera.')
    for rel,h in [(t.KC,KC),('usr/lib/libmetal-framebuffer.dylib',FB),('usr/libexec/airportd',AIRPORT)]:
        need(sha(regular(root,rel))==h,'Reper functional schimbat: '+rel)
    for n in ('CoreWiFi','CoreWiFiTahoe.dylib'):
        need(not os.path.lexists(root/(CORE+n)),'Override Wi-Fi reaparut: '+n)
    lib=regular(root,'usr/lib/hao/libhao.dylib')
    uid=run('/usr/bin/dwarfdump','--uuid',lib)
    need(any(RUNTIME_UUID in l.upper() and '(x86_64)' in l for l in uid.splitlines()),'Runtime diferit de crashurile Weather: '+uid)
    d=root/'usr/lib/hao/if'
    need(d.is_dir() and d.resolve().is_relative_to(root.resolve()) and not d.is_symlink(),'Director HAOIF neasteptat.')
    formats={}
    for p in d.iterdir():
        if not p.is_file() or p.is_symlink():continue
        with p.open('rb') as f:h=f.read(12)
        if len(h)==12 and h[:8]==b'HAOIF01\0':
            ver=struct.unpack_from('<I',h,8)[0];formats[ver]=formats.get(ver,0)+1
    need(formats.get(2,0)>0,'Formatul HAOIF v2 nu este confirmat de unitatile instalate.')
    return {'runtime_sha256':sha(lib),'runtime_uuid':RUNTIME_UUID,'if_formats':formats}

def validate_journal(j,base):
    need(j['group']==GROUP and j['baseline']==base and base in j['catalog'],'Jurnal strain.')
    need(len(j['rows'])==1,'Numar de fisiere neasteptat.')
    r=j['rows'][0]
    need(r['role']=='System' and r['path']==REL and r['old'] is None and r['new']==EXPECTED and r['mode']==0o644 and Path(r['source']).is_relative_to(TX),'Cale de jurnal straina.')

def main():
    need(sys.platform=='darwin' and os.geteuid()==0,'Ruleaza pe iMac cu sudo.')
    need(run('/usr/sbin/sysctl','-n','hw.model')!='MacBookPro9,1','Nu rula pe MacBook.')
    need(sys.argv[1:] in ([],['--revino']),'Optiune necunoscuta.')
    os.umask(0o077)
    b=payload();base=wifi_baseline();t=load_transaction();jp=TX/'transaction.json'
    with (STATE/'build.lock').open('a') as lock:
        fcntl.flock(lock,fcntl.LOCK_EX|fcntl.LOCK_NB)
        ids=t.discover()
        if sys.argv[1:]:
            j=private_json(jp);validate_journal(j,base);t.BASE_NAME=j['catalog'][base]
            with t.views(readonly=False,expected=ids) as roots:t.rollback(roots,ids,j)
            return
        need(not jp.exists(),'Exista deja jurnalul WeatherKit; nu repet tranzactia.')
        with t.views(readonly=True,expected=ids) as roots:
            cat,active=t.cat_snapshot(roots['System'],ids['System'])
            need(active==base,'Snapshotul activ nu este cel cu Wi-Fi restaurat: '+active)
            t.BASE_NAME=cat[base]
            with t.snapshot_view(roots['System'],cat[base]) as frozen:
                guard=system_guard(t,frozen)
                target=frozen/REL
                if os.path.lexists(target):
                    need(target.is_file() and not target.is_symlink(),'Unitate WeatherKit redirectionata.')
                    present=sha(target)
                    print('GG_WEATHER_ALREADY_PRESENT',present,flush=True)
                    raise RuntimeError('WeatherKit exista deja. Nu il suprascriu; trebuie analizata incarcarea sa de runtime.')
            need(system_guard(t,roots['System'])==guard,'System nesincronizat cu snapshotul selectat.')
            stage=Path(tempfile.mkdtemp(prefix='candidate-',dir=TX));source=stage/IF_UUID
            source.write_bytes(b);source.chmod(0o644)
            print('Snapshot Wi-Fi protejat:',base,flush=True)
            print('GG_WEATHER_IF_PRECHECK_PASS',guard,flush=True)
            rows=[dict(role='System',path=REL,old=None,new=EXPECTED,mode=0o644,source=str(source))]
            devices={role:path.stat().st_dev for role,path in roots.items()}
            t.baseline(roots,devices,rows);boot=t.boot_files(roots,devices)
            j=dict(version=1,id=uuid.uuid4().hex,group=GROUP,phase='prepared',baseline=base,catalog=cat,rows=rows,boot_files=boot,guard=guard)
            t.verify_snapshot(roots['System'],cat[base],j,'old')
            t.backups(roots,devices,rows+boot);t.save(jp,j)
        with t.views(readonly=False,expected=ids) as roots:t.activate(roots,ids,j)
        with t.views(readonly=True,expected=ids) as roots:
            cat,active=t.cat_snapshot(roots['System'],ids['System'])
            need(active==j['candidate'] and base in cat,'Selectarea noua nu este confirmata.')
            with t.snapshot_view(roots['System'],cat[active]) as frozen:
                after=system_guard(t,frozen)
                need(after['runtime_sha256']==guard['runtime_sha256'] and sha(regular(frozen,REL))==EXPECTED,'Verificarea finala WeatherKit a esuat.')
        print('GG_WEATHER_IF_READY',active,flush=True)
        print('EFI neatins. Revenire: aceeasi comanda --revino. Snapshot pastrat:',base,flush=True)

if __name__=='__main__':
    try:main()
    except (Exception,KeyboardInterrupt) as e:
        print('STOP:',str(e) or type(e).__name__,file=sys.stderr,flush=True);sys.exit(1)
