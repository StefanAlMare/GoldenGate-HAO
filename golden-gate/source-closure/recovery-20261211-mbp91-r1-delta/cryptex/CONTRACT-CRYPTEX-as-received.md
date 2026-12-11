# Contract Cryptex/ABI comun (PRODUS, partial)

Extras mecanic din jurnalul R7R6 si din scripturile existente. Nu e un contract validat.

## 1. Comenzile instalatorului R7R6, in ordinea rularii

1. `/usr/sbin/diskutil apfs list -plist` -> rc=0
2. `/usr/sbin/diskutil info -plist /` -> rc=0
3. `/usr/sbin/diskutil info -plist disk10` -> rc=0
4. `/usr/sbin/diskutil apfs listSnapshots disk11s2 -plist` -> rc=0
5. `/usr/sbin/diskutil info -plist disk11s2` -> rc=0
6. `/usr/sbin/diskutil info -plist disk11s3` -> rc=0
7. `/usr/sbin/diskutil mount -mountOptions nobrowse disk11s3` -> rc=0
8. `/usr/sbin/diskutil info -plist disk11s3` -> rc=0
9. `/usr/sbin/diskutil apfs list -plist` -> rc=0
10. `/usr/sbin/diskutil info -plist /` -> rc=0
11. `/usr/sbin/diskutil info -plist disk10` -> rc=0
12. `/usr/sbin/diskutil info -plist disk11s3` -> rc=0
13. `/usr/sbin/diskutil apfs list -plist` -> rc=0
14. `/usr/sbin/diskutil info -plist /` -> rc=0
15. `/usr/sbin/diskutil info -plist disk10` -> rc=0
16. `/usr/sbin/diskutil info -plist disk11s3` -> rc=0
17. `/usr/sbin/diskutil apfs listSnapshots disk11s2 -plist` -> rc=0
18. `/usr/sbin/diskutil apfs list -plist` -> rc=0
19. `/usr/sbin/diskutil info -plist /` -> rc=0
20. `/usr/sbin/diskutil info -plist disk10` -> rc=0
21. `/usr/sbin/diskutil info -plist disk11s3` -> rc=0
22. `/usr/sbin/diskutil apfs listSnapshots disk11s2 -plist` -> rc=0
23. `/usr/sbin/diskutil apfs list -plist` -> rc=0
24. `/usr/sbin/diskutil info -plist /` -> rc=0
25. `/usr/sbin/diskutil info -plist disk10` -> rc=0
26. `/usr/sbin/diskutil info -plist disk11s3` -> rc=0
27. `/usr/sbin/diskutil info -plist disk11s3` -> rc=0
28. `/usr/sbin/diskutil unmount disk11s3` -> rc=0

Stare finala: `GG_E_R7R6_CRYPTEX_INSTALLED_PROVENANCE_HOLD`; ramas: `Strict upstream provenance remains HOLD; same install-name disk provider still present; do not boot as-is.`.

## 2. Linkarea ingress

```bash
#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
basis="${1:-$HOME/Desktop/Golden/GoldenGate-E-Login-ABI-R4-20261203-032612-61126/private-candidate}"
sdk="$(/usr/bin/xcrun --sdk macosx --show-sdk-path)"
clang="$(/usr/bin/xcrun --find clang)"
"$clang" -arch x86_64 -isysroot "$sdk" -mmacosx-version-min=13.0 -O2 -Wall -Wextra -Werror -fvisibility=hidden -dynamiclib -install_name /usr/lib/hao/libGGMetalABIIngress.dylib source/gate4.c source/cache_namespace.c source/trampoline.s "$basis/SkyLight.link-only.dylib" "$basis/libGGMetalABI.dylib" -Wl,-not_for_dyld_shared_cache -Wl,-needed_framework,Metal -Wl,-needed_framework,Foundation -o libGGMetalABIIngress.dylib
/usr/bin/codesign --force --sign - --timestamp=none libGGMetalABIIngress.dylib
/usr/bin/codesign --verify --strict libGGMetalABIIngress.dylib
```

## 3. SkyLight.link-only si gate (din GoldenGate-E-Login-ABI-R4.command)

```python
            m=info_meta(safe(root,rel));need(m['type']=='dir' and m['uid']==0 and m['gid']==0 and m['mode']==0o755,'HAO access repair not preserved: '+rel)
    def build_route(self):
        for n,s in SOURCES.items():(self.src/n).write_text(s,encoding='utf-8')
        need(sha(self.src/'convert.h')==CONVERTER_SHA and sha(self.src/'profile.h')==PROFILE_SHA,'R2 converter/profile modified')
        uid=self.ws_info['uuid'];u=','.join('0x'+uid[i:i+2] for i in range(0,32,2))
        (self.src/'gg_ws_profile.h').write_text('#define GG_WS_PATH "/'+WS+'"\nstatic const unsigned char gg_ws_uuid[16]={'+u+'};\n')
        clang=self.cmd('/usr/bin/xcrun','--find','clang').decode().strip()
        sdk=self.cmd('/usr/bin/xcrun','--sdk','macosx','--show-sdk-path').decode().strip()
        need(Path(clang).is_file() and Path(sdk).is_dir(),'Toolchain unavailable')
        flags=[clang,'-arch','x86_64','-isysroot',sdk,'-mmacosx-version-min=13.0','-O2','-Wall','-Wextra','-Werror']
        def dylib(name,install,*files,options=()):
            target=self.build/name
            self.cmd(*flags,'-dynamiclib','-install_name',install,*files,*options,'-o',target)
            self.cmd('/usr/bin/codesign','--force','--sign','-',target)
            self.cmd('/usr/bin/codesign','--verify','--strict',target)
            return target
        # No rerun of R2's eight conversion tests. New bounded retry gate only.
        test=self.build/'test-retry';self.cmd(*flags,self.src/'test-retry.c','-o',test)
        need(b'retry gate 6/6 PASS' in self.cmd(test),'New retry gate test failed')
        self.abi=dylib('libGGMetalABI.dylib','/'+ABI,self.src/'adapter.m',options=('-lobjc',))
        # Reuse R3R2's exact link-only stub; never install the stub.
        sky=dylib('SkyLight.link-only.dylib',SKY,self.src/'skylight_stub.c')
        self.gate=dylib('libGGMetalABIIngress.dylib','/'+GATE,self.src/'gate4.c',self.src/'trampoline.s',sky,self.abi,
            options=('-Wl,-not_for_dyld_shared_cache','-Wl,-needed_framework,Metal','-Wl,-needed_framework,Foundation'))
        ai=inspect_macho(self.abi.read_bytes());gi=inspect_macho(self.gate.read_bytes())
        need(ai['filetype']==6 and gi['filetype']==6,'Wrong candidate types')
        need(not any('/Metal.framework/' in x or '/Foundation.framework/' in x for x in ai['deps']),'Converter library unexpectedly eager')
        need(gi['deps'].count('/'+ABI)==1 and SKY in gi['deps'] and any('/Metal.framework/' in x for x in gi['deps']) and any('/Foundation.framework/' in x for x in gi['deps']),'Ingress missing required dependencies')
        need(any(sec=='__interpose' for seg,sec in gi['sections']),'R3 retry route missing')
        need(any(sec in ('__mod_init_func','__init_offsets') for seg,sec in gi['sections']),'Constructor entry missing')
        need(all(any(sec=='__crash_info' for seg,sec in z['sections']) for z in (ai,gi)),'Crash annotation missing')
        self.candidates={ABI:self.abi,GATE:self.gate}
        for rel,z in ((ABI,ai),(GATE,gi)):
            # A candidate must keep its own established install name, not a local staging path.
            ids=[q[24:].split(b'\0',1)[0].decode('utf-8') for c,q in z['commands'] if c==0xd and struct.unpack_from('<I',q,8)[0]==24]
            need(ids==['/'+rel],'Candidate install name differs: '+rel)
        self.report['source_hashes']={x.name:sha(x) for x in self.src.iterdir() if x.is_file()}
        self.report['new_tests']='Retry gate 6/6; unchanged converter and profile hashes; native clang/link/sign/dependency/constructor/annotation checks PASS.'
```

## Ce nu acopera
Manifestul complet al intrarilor producatorului R7R4 (recuperat de Core2) si procedura de verificare/rollback unificata.
