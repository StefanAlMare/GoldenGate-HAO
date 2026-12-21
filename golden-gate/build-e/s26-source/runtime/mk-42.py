# MBP91 ISS-053: 42 GG-HAO-VM-TAG r1, peste L17+40+41 (L18c). Memoria anonimă a HAO poartă eticheta subsistemului ei
# (vmmap / footprint: "Memory Tag 240..244"), ca memoria unui proces sub HAO să se poată împărți pe părți. Nu schimbă
# nicio dimensiune, protecție sau adresă. Mapările făcute în numele oaspetelui (interpose.c, process_identity.c) rămân neatinse.
import re, sys
from pathlib import Path
R = Path(sys.argv[1])

(R / 'include/hao/vmtag.h').write_text('''/* GG-HAO-VM-TAG r1: the VM tags of hao's own anonymous memory, one per part of hao, so that vmmap,
 * footprint and leaks show it apart from the guest's and the native libraries' memory ("Memory Tag
 * 240" ... "Memory Tag 244"). An mmap of MAP_ANON takes the tag in its fd argument (HAO_VM_FD), a
 * mach_vm_allocate or mach_vm_map of no memory object in its flags (HAO_VM_FLAGS). Memory hao maps on
 * the guest's behalf (its mmap and mach_vm_* calls, interpose.c and process_identity.c) keeps the
 * guest's own tag. */
#ifndef HAO_VMTAG_H
#define HAO_VMTAG_H
#include <mach/vm_statistics.h>

enum {
    HAO_VM_TAG_RUNTIME = VM_MEMORY_APPLICATION_SPECIFIC_1,  /* 240: threads' guest stacks, CPU saves, traps, signals, diagnostics */
    HAO_VM_TAG_JIT,                                         /* 241: translated code, its arenas, windows and tables */
    HAO_VM_TAG_IMAGE,                                       /* 242: guest images (reservations, segments, copies), mapped AOT */
    HAO_VM_TAG_DSC,                                         /* 243: the arm64e shared cache's reservation, tables and slot pages */
    HAO_VM_TAG_TABLES,                                      /* 244: hash maps, bridge plans, ObjC records, variadic tables */
};
#define HAO_VM_FD(tag) ((int)VM_MAKE_TAG(tag))
#define HAO_VM_FLAGS(tag) ((int)VM_MAKE_TAG(tag))
#endif
''')

TAG = {'src/aot_mapped_vm.c': 'IMAGE', 'src/bridge.c': 'TABLES', 'src/code.c': 'IMAGE', 'src/commpage.c': 'RUNTIME',
       'src/dsc.c': 'DSC', 'src/gmap.c': 'TABLES', 'src/jit.c': 'JIT', 'src/macho.c': 'IMAGE', 'src/objc.c': 'TABLES',
       'src/runtime.c': 'RUNTIME', 'src/signals.c': 'RUNTIME', 'src/varsniff.c': 'TABLES', 'src/near_map.h': 'JIT'}
# the anonymous mach_vm_* calls of hao's own (file: (old, count))
MACH = {
 'src/commpage.c': [('mach_vm_allocate(mach_task_self(), &a, CP_SIZE, VM_FLAGS_FIXED)', 'mach_vm_allocate(mach_task_self(), &a, CP_SIZE, VM_FLAGS_FIXED | HAO_VM_FLAGS(HAO_VM_TAG_RUNTIME))')],
 'src/dsc.c': [('mach_vm_allocate(mach_task_self(), &r, size, VM_FLAGS_FIXED)', 'mach_vm_allocate(mach_task_self(), &r, size, VM_FLAGS_FIXED | HAO_VM_FLAGS(HAO_VM_TAG_DSC))')],
 'src/macho.c': [('mach_vm_allocate(mach_task_self(), &a, size, VM_FLAGS_FIXED)', 'mach_vm_allocate(mach_task_self(), &a, size, VM_FLAGS_FIXED | HAO_VM_FLAGS(HAO_VM_TAG_IMAGE))')],
 'src/jit.c': [('WX_WINDOW, 0, VM_FLAGS_ANYWHERE | VM_FLAGS_RANDOM_ADDR, MEMORY_OBJECT_NULL', 'WX_WINDOW, 0, VM_FLAGS_ANYWHERE | VM_FLAGS_RANDOM_ADDR | HAO_VM_FLAGS(HAO_VM_TAG_JIT), MEMORY_OBJECT_NULL'),
               ('win->len, 0, VM_FLAGS_FIXED | VM_FLAGS_OVERWRITE, MEMORY_OBJECT_NULL', 'win->len, 0, VM_FLAGS_FIXED | VM_FLAGS_OVERWRITE | HAO_VM_FLAGS(HAO_VM_TAG_JIT), MEMORY_OBJECT_NULL'),
               ('WX_WINDOW, 0, VM_FLAGS_FIXED | VM_FLAGS_OVERWRITE, MEMORY_OBJECT_NULL', 'WX_WINDOW, 0, VM_FLAGS_FIXED | VM_FLAGS_OVERWRITE | HAO_VM_FLAGS(HAO_VM_TAG_JIT), MEMORY_OBJECT_NULL')],
}
total = 0
for f, t in TAG.items():
    p = R / f; s = p.read_text(); n0 = 0
    out = []
    for line in s.split('\n'):
        if 'MAP_ANON' in line and re.search(r'MAP_ANON[^,]*, -1, 0\)', line):
            line, k = re.subn(r'(MAP_ANON[^,]*), -1, 0\)', r'\1, HAO_VM_FD(HAO_VM_TAG_%s), 0)' % t, line); n0 += k
        elif 'MAP_ANON' in line and 'bytes ? -1 : fd' in line:
            line = line.replace('bytes ? -1 : fd', 'bytes ? HAO_VM_FD(HAO_VM_TAG_%s) : fd' % t); n0 += 1
        out.append(line)
    s = '\n'.join(out)
    for a, b in MACH.get(f, []):
        assert s.count(a) == 1, (f, a); s = s.replace(a, b); n0 += 1
    # continuation lines: "MAP_PRIVATE | MAP_FIXED | MAP_ANON, -1, 0);" already handled above (same line)
    assert n0, f
    # the header, after the first include of hao's own
    m = re.search(r'#include "(hao/[a-z_]+\.h|near_map\.h)"\n', s) if f != 'src/near_map.h' else re.search(r'#include <[^>]+>\n', s)
    assert m, f
    s = s[:m.end()] + '#include "hao/vmtag.h"\n' + s[m.end():]
    p.write_text(s); total += n0
    print(f, n0)
print('total', total)
