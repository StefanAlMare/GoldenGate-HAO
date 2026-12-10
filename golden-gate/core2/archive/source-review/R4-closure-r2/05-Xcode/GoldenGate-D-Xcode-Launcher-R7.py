#!/usr/bin/env python3
"""Repair only the migrated Golden Gate Xcode Finder launcher on booted D.
No sudo, no installation of Apple packages, no System or EFI writes.
Run from iMac: /opt/local/bin/python3 -B GoldenGate-D-Xcode-Launcher-R7.py
"""
import subprocess
import sys

REMOTE = r'''
import hashlib
import os
from pathlib import Path
import plistlib
import stat
import subprocess as sp
import tempfile
import sys

APP = Path('/Applications/Xcode.app')
DATA = Path('/System/Volumes/Data')
D = '78030DEB-47F2-404B-821D-FF5F538757E3'
SNAP = 'EB8A5BD9-FD0C-4D39-9384-52BD83CD2A65'
OLD_BIN = 'aae49b4fdb28fa42a832864aebb331563348c7bf928897dd5560eaf352b86bd7'
OLD_ASSIGN = 'DARWIN_TEMP = Path("/var/folders/4w/6fz0bqsx3wjc744gf78jzq980000gn/T")'
OLD_GUARD = ''' + repr('''    if not reported or not DARWIN_TEMP.samefile(reported):
        raise RuntimeError("Calea temporară Darwin diferă de cea măsurată pe MacBook.")
    private_dir(DARWIN_TEMP)''') + r'''
NEW_GUARD = ''' + repr('''    if not reported or not Path(reported).is_absolute():
        raise RuntimeError("Directorul temporar Darwin nu a putut fi determinat.")
    DARWIN_TEMP = Path(reported).resolve(strict=True)
    private_dir(DARWIN_TEMP)''') + r'''
ANCHOR = 'def validate(pid, bundle, session):\n'

def need(ok, msg):
    if not ok:
        raise RuntimeError(msg)

def cmd(*args):
    return sp.check_output([str(a) for a in args], timeout=60)

def disk(p):
    return plistlib.loads(cmd('/usr/sbin/diskutil', 'info', '-plist', p))

def sha(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()

def signed(p):
    sp.run(['/usr/bin/codesign','--verify','--strict','--verbose=2',str(p)],check=True,timeout=60)

def regular(p, uid):
    s = p.lstat()
    need(stat.S_ISREG(s.st_mode) and s.st_uid == uid and s.st_nlink == 1,
         'Fisier neasteptat: '+str(p))

def patch_source(source):
    need(source.count(OLD_ASSIGN) == source.count(OLD_GUARD) == source.count(ANCHOR) == 1,
         'prepare.py nu este versiunea exacta citita in raport; nu modific.')
    out = source.replace(OLD_ASSIGN, 'DARWIN_TEMP = None', 1)
    out = out.replace(ANCHOR, ANCHOR+'    global DARWIN_TEMP\n', 1)
    out = out.replace(OLD_GUARD, NEW_GUARD, 1)
    compile(out, 'prepare.py', 'exec')
    return out

def main():
    root = disk('/')
    need(root.get('APFSVolumeGroupID','').upper()==D and root.get('APFSSnapshot') is True
         and root.get('Internal') is False and root.get('APFSSnapshotUUID','').upper()==SNAP,
         'Nu este pornit snapshotul Golden D CLT R3.')
    need(disk(DATA).get('APFSVolumeGroupID','').upper()==D, 'Data D neconfirmat.')
    need(cmd('/usr/bin/sw_vers','-buildVersion').strip()==b'26B131' and
         cmd('/usr/sbin/sysctl','-n','hw.model').strip()==b'MacBookPro9,1', 'Build sau model diferit.')
    uid=os.getuid()
    need(uid==501 and uid==os.geteuid() and uid==os.stat('/dev/console').st_uid,
         'Ruleaza ca alex in sesiunea locala activa, nu cu sudo.')
    need(APP.is_dir() and not APP.is_symlink() and APP.samefile(DATA/'Applications/Xcode.app'),
         'Lansatorul D nu este confirmat.')
    info=APP/'Contents/Info.plist'
    exe=APP/'Contents/MacOS/GoldenGateStart'
    src=APP/'Contents/Resources/GoldenGate/prepare.py'
    icon=APP/'Contents/Resources/Xcode.icns'
    for p in (info,exe,src,icon):
        need(p.resolve().is_relative_to(APP.resolve()), 'Cale externa: '+str(p))
    regular(exe,uid); regular(src,uid)
    pl=plistlib.loads(info.read_bytes())
    need(pl.get('CFBundleIdentifier')=='ro.goldengate.xcode-single' and
         pl.get('CFBundleExecutable')=='GoldenGateStart' and pl.get('GoldenGateSingleEntry')==2,
         'Nu este lansatorul Xcode-Unic-v2.')
    signed(APP)
    source=src.read_text(encoding='utf-8')
    if OLD_ASSIGN not in source and NEW_GUARD in source and 'DARWIN_TEMP = None' in source:
        print('GG_XCODE_LAUNCHER_R7_ALREADY_READY',flush=True)
        return
    need(sha(exe)==OLD_BIN,'Binarul lansatorului difera de R2.')
    descr=sp.run(['/usr/bin/codesign','-d','--verbose=4',str(APP)],capture_output=True,text=True,timeout=30)
    need(descr.returncode==0 and 'Signature=adhoc' in descr.stdout+descr.stderr,
         'Semnatura originala nu este ad-hoc; nu o schimb.')
    # Do not replace a launcher or an Xcode session that is still alive.
    ps=cmd('/bin/ps','-axo','pid=,uid=,command=').decode(errors='replace').splitlines()
    hits=[l for l in ps if any(x in l for x in ('/Contents/MacOS/GoldenGateStart',
         '/Contents/MacOS/Xcode', '/Resources/GoldenGate/prepare.py'))]
    need(not hits,'Inchide Xcode si asteapta iesirea monitorului:\n'+'\n'.join(hits[:10]))
    reported=cmd('/usr/bin/getconf','DARWIN_USER_TEMP_DIR').decode().strip()
    need(reported and Path(reported).is_absolute(),'DARWIN_USER_TEMP_DIR invalid.')
    temp=Path(reported).resolve(strict=True)
    ts=temp.lstat()
    need(stat.S_ISDIR(ts.st_mode) and ts.st_uid==uid and not ts.st_mode & 0o022,
         'Director temporar Darwin nesigur.')
    print('GG_DARWIN_TEMP',temp,flush=True)
    patched=patch_source(source)
    before={p:sha(p) for p in (info,icon,exe,src)}
    backup_parent=Path.home()/'Developer/GoldenGateToolchain'
    need(backup_parent.is_dir() and backup_parent.stat().st_uid==uid,
         'Directorul GoldenGateToolchain nu este confirmat.')
    backup=Path(tempfile.mkdtemp(prefix='.Xcode-Launcher-R7-',dir=backup_parent))/'Xcode.app'
    sp.run(['/usr/bin/ditto',str(APP),str(backup)],check=True,timeout=60)
    signed(backup)
    for p,h in before.items():
        need(sha(backup/p.relative_to(APP))==h,'Backup diferit: '+str(p))
    print('GG_XCODE_LAUNCHER_BACKUP',backup,flush=True)
    try:
        src.write_text(patched,encoding='utf-8')
        sp.run(['/usr/bin/codesign','--force','--sign','-',
                '--preserve-metadata=identifier,entitlements,flags,runtime',str(APP)],
               check=True,timeout=60)
        signed(APP)
        need(sha(info)==before[info] and sha(icon)==before[icon], 'Info.plist sau icoana difera.')
        need(src.read_text(encoding='utf-8')==patched,'prepare.py nu corespunde.')
    except BaseException:
        print('GG_XCODE_LAUNCHER_RESTORE',flush=True)
        sp.run(['/usr/bin/ditto',str(backup),str(APP)],check=True,timeout=60)
        signed(APP)
        need(all(sha(p)==h for p,h in before.items()),'Backup incomplet restaurat.')
        raise
    print('GG_XCODE_LAUNCHER_R7_READY',flush=True)
    print('Deschide Xcode din Applications pe MacBook. Fara restart.',flush=True)

if __name__=='__main__':
    try:
        main()
    except Exception as exc:
        print('STOP:',exc,file=sys.stderr,flush=True)
        sys.exit(1)
'''

if __name__=='__main__':
    if len(sys.argv)==2 and sys.argv[1]=='--selftest':
        n={'__name__':'gg_test'}
        exec(compile(REMOTE,'remote','exec'),n)
        sample='from pathlib import Path\n'+n['OLD_ASSIGN']+'\n'+n['ANCHOR']+'    reported = "/tmp"\n'+n['OLD_GUARD']+'\n'
        out=n['patch_source'](sample)
        assert n['OLD_ASSIGN'] not in out and n['NEW_GUARD'] in out
        assert 'global DARWIN_TEMP' in out and 'DARWIN_TEMP = None' in out
        for bad in (sample.replace(n['OLD_ASSIGN'],'DARWIN_TEMP = None'),sample.replace(n['OLD_GUARD'],'    pass'),sample+sample):
            try: n['patch_source'](bad)
            except RuntimeError: pass
            else: raise AssertionError('bad input accepted')
        print('PASS syntax, exact replacement, 3 negative tests')
    elif len(sys.argv)==1:
        sys.exit(subprocess.run(['/usr/bin/ssh','-T','OWNER@<IP-LAN>',
                                 '/usr/local/lib/hao/python/bin/python3.12 -I -B -S -u -'],
                                input=REMOTE.encode('utf-8')).returncode)
    else:
        sys.exit('Usage: GoldenGate-D-Xcode-Launcher-R7.py')
