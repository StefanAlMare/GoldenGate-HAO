#!/usr/bin/env python3
"""Build the historical lowerer in a new scratch directory on an authorized macOS host. No installation."""
import argparse, hashlib, json, shutil, subprocess, sys
from pathlib import Path
HERE=Path(__file__).resolve().parent
REPO=HERE.parents[3]
def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
def run(*a, cwd=None): return subprocess.check_output(a, cwd=cwd, text=True, stderr=subprocess.STDOUT)
def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('output',type=Path);a=p.parse_args();out=a.output.resolve()
    if sys.platform!='darwin': raise SystemExit('macOS with authorized SDK required')
    if out.exists() or out.is_relative_to(REPO) or REPO.is_relative_to(out): raise SystemExit('Choose new directory outside checkout')
    m=json.loads((HERE/'AUDIT.json').read_text());contract=m['build_contract']
    cc=run('xcrun','--find','clang').strip();cxx=run('xcrun','--find','clang++').strip()
    version=run(cc,'--version');sdk=run('xcrun','--sdk','macosx','--show-sdk-version').strip();ld=subprocess.run(['xcrun','ld','-v'],text=True,stdout=subprocess.PIPE,stderr=subprocess.STDOUT).stdout
    if 'clang-2100.1.1.101' not in version or sdk!='26.5' or '1267' not in ld: raise SystemExit('Historical toolchain does not match; do not claim exact reproduction')
    out.mkdir(mode=0o700,parents=False)
    for r in m['source_members']+[{'name':'exports.txt',**contract['export_list']}]:
        src=REPO/r['public_path']
        if sha(src)!=r['public_sha256']: raise SystemExit('Source digest mismatch: '+r['name'])
        shutil.copyfile(src,out/r['name'])
    flags=['-arch','x86_64','-mmacosx-version-min=13.0','-O2','-fobjc-arc','-fblocks']
    cmds=[[cc,*flags,'-DFB_SYSTEM=1','-c','encoder.m','-o','encoder.o'],[cxx,*flags,'-std=c++17','-dynamiclib','frontend.mm','lower.cpp','encoder.o','-framework','Foundation','-install_name',contract['install_name'],'-Wl,-headerpad_max_install_names','-Wl,-exported_symbols_list,'+str(out/'exports.txt'),'-o','libmetal-framebuffer.dylib'],['codesign','--force','--sign','-','--timestamp=none','-i',contract['signing_identifier'],'libmetal-framebuffer.dylib'],['codesign','--verify','--strict','libmetal-framebuffer.dylib']]
    log=[]
    for cmd in cmds:
        log.append({'argv':cmd,'output':run(*cmd,cwd=out)})
    dest=out/'libmetal-framebuffer.dylib';got=sha(dest);exports=sorted(run('xcrun','nm','-gjU',str(dest)).splitlines());want=sorted((out/'exports.txt').read_text().splitlines());matched=(got==contract['expected_output_sha256'] and dest.stat().st_size==contract['expected_output_bytes'] and exports==want)
    receipt={'compiler':version,'sdk':sdk,'ld':ld,'commands':log,'output_sha256':got,'output_bytes':dest.stat().st_size,'exports_match':exports==want,'dependencies':run('xcrun','otool','-L',str(dest)),'install_name':run('xcrun','otool','-D',str(dest)),'exact_match':matched,'installed':False}
    (out/'BUILD-RECEIPT.json').write_text(json.dumps(receipt,indent=2)+'\n')
    print(json.dumps({k:receipt[k] for k in ('output_sha256','output_bytes','exports_match','exact_match','installed')},indent=2))
    if not matched: raise SystemExit('Historical digest/size/export mismatch: retain receipt, do not install')
if __name__=='__main__':main()
