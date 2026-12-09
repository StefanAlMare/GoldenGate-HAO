#!/usr/bin/env python3
"""gg_lsinv r2 — inventarul sistemic pentru GG-HAO-ARM64-LS-SLICE r2 (09.12.2026).

Regula: LaunchServices pune semnul interzis pe orice pachet de aplicație (.app) al cărui executabil principal nu are
felie pentru procesorul Mac-ului (aici x86_64). Inventarul ia TOATE pachetele pe care le vede sistemul:
  (1) baza LaunchServices (lsregister -dump, toate căile .app),
  (2) indexul Spotlight (kMDItemContentType == com.apple.application-bundle),
  (3) locurile standard (/Applications pe 3 niveluri, uneltele din aplicații, ~/Applications, proiecțiile GoldenGate),
  (4) aplicațiile care rulează acum.
Pentru fiecare: executabilul principal (CFBundleExecutable) și arhitecturile lui (antetul Mach-O, fără a rula nimic).
Clase: ok (are x86_64 sau nu e Mach-O) · de_tratat (doar-arm64, pe volumul Data, scriibil) · fara_drept (doar-arm64,
Data, nescriibil de utilizator) · protejat (doar-arm64 pe volumul de sistem sigilat sau într-un Cryptex) ·
alt_volum (doar-arm64 pe alt volum: neatins) · alta_platforma (doar-arm64 pentru iOS/simulator sau
neexecutabil: nu e o aplicație Mac, neatins) · exclus (copii de rezervă GG, Coș, temporare: neatinse).

Subcomenzi:
  inventar OUT.tsv            clasa \t pachet \t executabil \t sha256 (sha doar pentru de_tratat)
  tipuri LANSATOR.app         tipurile de conținut din CFBundleDocumentTypes ale lansatorului (o linie fiecare)
  handler-get FISIER_TIPURI   tip \t handler-implicit-actual (sau -)
  handler-set FISIER_TIPURI BUNDLE_ID     pune BUNDLE_ID ca handler implicit (toate rolurile) pentru fiecare tip
  handler-fix FISIER_INAINTE BUNDLE_ID    readuce la BUNDLE_ID doar tipurile pe care acum le-ar lua com.apple.dt.Xcode
                                          sau pe care BUNDLE_ID le avea înainte
  handler-restore FISIER_SALVAT           readuce handler-ele salvate de handler-get (cele '-' rămân cum sunt)
"""
import ctypes, glob, hashlib, os, plistlib, re, subprocess, sys

HOME = os.path.expanduser("~")
LSREG = "/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister"
CPU_X86_64, CPU_ARM64 = 0x01000007, 0x0100000C
EXCLUS = (HOME + "/Developer/GG-LSSLICE/", HOME + "/Developer/GoldenGateToolchain-Backups/", HOME + "/.Trash/",
          "/private/var/folders/", "/private/tmp/", "/tmp/", "/var/folders/", "/.MobileBackups", "/.Spotlight-V100")


def archs(path):
    """Setul de tipuri CPU din antetul Mach-O (gras sau subțire); None dacă nu e Mach-O."""
    try:
        with open(path, "rb") as f:
            h = f.read(8)
            if len(h) < 8:
                return None
            be = int.from_bytes(h[:4], "big")
            if be in (0xCAFEBABE, 0xCAFEBABF):
                n = int.from_bytes(h[4:8], "big")
                if not 0 < n < 32:
                    return None
                rec = 20 if be == 0xCAFEBABE else 32
                out = set()
                for _ in range(n):
                    r = f.read(rec)
                    if len(r) < rec:
                        return None
                    out.add(int.from_bytes(r[:4], "big"))
                return out
            le = int.from_bytes(h[:4], "little")
            if le in (0xFEEDFACF, 0xFEEDFACE):
                return {int.from_bytes(h[4:8], "little")}
    except OSError:
        return None
    return None


def platforma(path):
    """(filetype, platforma) din felia arm64 (LC_BUILD_VERSION / LC_VERSION_MIN_*); (None, None) dacă nu se poate citi.
    Platforme: 1 macOS, 6 Mac Catalyst, 2 iOS, 7 simulator iOS etc."""
    try:
        data = open(path, "rb").read()
    except OSError:
        return None, None
    off = 0
    be = int.from_bytes(data[:4], "big")
    if be in (0xCAFEBABE, 0xCAFEBABF):
        n = int.from_bytes(data[4:8], "big")
        rec = 20 if be == 0xCAFEBABE else 32
        off = None
        for i in range(min(n, 32)):
            r = data[8 + i * rec: 8 + (i + 1) * rec]
            if int.from_bytes(r[:4], "big") == CPU_ARM64:
                off = int.from_bytes(r[8:12], "big") if rec == 20 else int.from_bytes(r[8:16], "big")
                break
        if off is None:
            return None, None
    mo = data[off:]
    if int.from_bytes(mo[:4], "little") != 0xFEEDFACF:
        return None, None
    ftype, ncmds = int.from_bytes(mo[12:16], "little"), int.from_bytes(mo[16:20], "little")
    pos, plat = 32, None
    for _ in range(min(ncmds, 4096)):
        cmd, size = int.from_bytes(mo[pos:pos + 4], "little"), int.from_bytes(mo[pos + 4:pos + 8], "little")
        if size < 8:
            break
        if cmd == 0x32:
            plat = int.from_bytes(mo[pos + 8:pos + 12], "little")
            break
        if cmd in (0x24, 0x25, 0x2F, 0x30):
            plat = {0x24: 1, 0x25: 2, 0x2F: 3, 0x30: 4}[cmd]
            break
        pos += size
    return ftype, plat


def executabil(bundle):
    for info in (os.path.join(bundle, "Contents", "Info.plist"), os.path.join(bundle, "Info.plist")):
        try:
            with open(info, "rb") as f:
                d = plistlib.load(f)
        except Exception:
            continue
        e = d.get("CFBundleExecutable")
        if not isinstance(e, str) or not e or "/" in e:
            return None
        cand = os.path.join(os.path.dirname(info), "MacOS", e) if info.endswith("Contents/Info.plist") else os.path.join(bundle, e)
        return cand
    return None


def surse():
    paths = set()
    try:
        r = subprocess.run([LSREG, "-dump"], capture_output=True, text=True, errors="replace", timeout=240)
        for line in r.stdout.splitlines():
            m = re.match(r"^path:\s+(/.*?)(?:\s+\(0x[0-9a-fA-F]+\))?\s*$", line)
            if m and m.group(1).rstrip("/").lower().endswith(".app"):
                paths.add(m.group(1).rstrip("/"))
        print("surse: LaunchServices %d" % len(paths), file=sys.stderr)
    except Exception as e:
        print("surse: LaunchServices EROARE %s" % e, file=sys.stderr)
    n0 = len(paths)
    try:
        r = subprocess.run(["/usr/bin/mdfind", "kMDItemContentType == 'com.apple.application-bundle'"],
                           capture_output=True, text=True, errors="replace", timeout=180)
        paths.update(p.rstrip("/") for p in r.stdout.splitlines() if p.startswith("/"))
        print("surse: Spotlight +%d" % (len(paths) - n0), file=sys.stderr)
    except Exception as e:
        print("surse: Spotlight EROARE %s" % e, file=sys.stderr)
    n0 = len(paths)
    for pat in ("/Applications/*.app", "/Applications/*/*.app", "/Applications/*/*/*.app",
                "/Applications/*.app/Contents/Applications/*.app", "/Applications/*.app/Contents/Developer/Applications/*.app",
                "/Applications/*.app/Contents/Library/LoginItems/*.app", "/Applications/*.app/Contents/Helpers/*.app",
                HOME + "/Applications/*.app", HOME + "/Applications/*/*.app",
                HOME + "/Library/Application Support/GoldenGate/*.app", HOME + "/Library/Application Support/GoldenGate/*/*.app",
                HOME + "/Library/Application Support/GoldenGate/*/*/*.app", HOME + "/Library/Application Support/GoldenGate/*/*/*/*.app"):
        paths.update(p.rstrip("/") for p in glob.glob(pat))
    print("surse: locuri standard +%d" % (len(paths) - n0), file=sys.stderr)
    n0 = len(paths)
    try:
        r = subprocess.run(["/bin/ps", "-axww", "-o", "args="], capture_output=True, text=True, errors="replace", timeout=30)
        for line in r.stdout.splitlines():
            for m in re.finditer(r"(/[^\0]*?\.app)/Contents/MacOS/", line):
                paths.add(m.group(1))
        print("surse: procese +%d" % (len(paths) - n0), file=sys.stderr)
    except Exception as e:
        print("surse: procese EROARE %s" % e, file=sys.stderr)
    return paths


def inventar(out):
    data_dev = os.stat("/System/Volumes/Data").st_dev
    rows, vazut = [], set()
    for b in sorted(surse()):
        if not os.path.isdir(b):
            continue
        rb = os.path.realpath(b)
        if rb in vazut:
            continue
        vazut.add(rb)
        if any((b + "/").startswith(x) or (rb + "/").startswith(x) for x in EXCLUS):
            e = executabil(b)
            a = archs(e) if e else None
            if a and CPU_ARM64 in a and CPU_X86_64 not in a:
                rows.append(("exclus", b, e, ""))
            continue
        e = executabil(b)
        if not e or not os.path.isfile(e) or os.path.islink(e):
            continue
        a = archs(e)
        if not a or CPU_X86_64 in a or CPU_ARM64 not in a:
            continue
        ftype, plat = platforma(e)
        if ftype != 2 or plat not in (1, 6):
            rows.append(("alta_platforma", b, e, "filetype=%s platforma=%s" % (ftype, plat)))
            continue
        st = os.stat(e)
        if st.st_dev == data_dev:
            if os.access(e, os.W_OK):
                h = hashlib.sha256(open(e, "rb").read()).hexdigest()
                rows.append(("de_tratat", b, e, h))
            else:
                rows.append(("fara_drept", b, e, ""))
        elif rb.startswith("/System/") or "/Cryptexes/" in rb:
            rows.append(("protejat", b, e, ""))
        else:
            rows.append(("alt_volum", b, e, ""))
    with open(out, "w") as f:
        for r in rows:
            f.write("\t".join(r) + "\n")
    from collections import Counter
    c = Counter(r[0] for r in rows)
    print("inventar: " + ", ".join("%s=%d" % (k, c.get(k, 0)) for k in ("de_tratat", "fara_drept", "protejat", "alt_volum", "alta_platforma", "exclus")),
          "(pachete văzute: %d)" % len(vazut), file=sys.stderr)


# ---- handler-ele implicite (LaunchServices, prin CoreServices; fără AppleScript, fără dialoguri)
def _ls():
    CF = ctypes.cdll.LoadLibrary("/System/Library/Frameworks/CoreFoundation.framework/CoreFoundation")
    CS = ctypes.cdll.LoadLibrary("/System/Library/Frameworks/CoreServices.framework/CoreServices")
    CF.CFStringCreateWithCString.restype = ctypes.c_void_p
    CF.CFStringCreateWithCString.argtypes = [ctypes.c_void_p, ctypes.c_char_p, ctypes.c_uint32]
    CF.CFStringGetCString.restype = ctypes.c_bool
    CF.CFStringGetCString.argtypes = [ctypes.c_void_p, ctypes.c_char_p, ctypes.c_long, ctypes.c_uint32]
    CF.CFRelease.argtypes = [ctypes.c_void_p]
    CS.LSCopyDefaultRoleHandlerForContentType.restype = ctypes.c_void_p
    CS.LSCopyDefaultRoleHandlerForContentType.argtypes = [ctypes.c_void_p, ctypes.c_uint32]
    CS.LSSetDefaultRoleHandlerForContentType.restype = ctypes.c_int32
    CS.LSSetDefaultRoleHandlerForContentType.argtypes = [ctypes.c_void_p, ctypes.c_uint32, ctypes.c_void_p]
    return CF, CS


UTF8, ROLES_ALL = 0x08000100, 0xFFFFFFFF


def _cf(CF, s):
    return CF.CFStringCreateWithCString(None, s.encode(), UTF8)


def _py(CF, r):
    if not r:
        return "-"
    buf = ctypes.create_string_buffer(1024)
    ok = CF.CFStringGetCString(r, buf, 1024, UTF8)
    CF.CFRelease(r)
    return buf.value.decode() if ok else "-"


GENERICE = {"public.data", "public.item", "public.content", "public.text", "public.plain-text", "public.folder",
            "public.directory", "public.composite-content", "public.archive", "public.image", "public.movie",
            "public.audio", "public.json", "public.xml", "com.apple.package", "com.apple.bundle", "com.apple.property-list"}


def tipuri(app):
    with open(os.path.join(app, "Contents", "Info.plist"), "rb") as f:
        d = plistlib.load(f)
    out = []
    for dt in d.get("CFBundleDocumentTypes", []) or []:
        for t in dt.get("LSItemContentTypes", []) or []:
            if isinstance(t, str) and t not in out and t not in GENERICE:
                out.append(t)
    print("\n".join(out))


def handler_get(fis):
    CF, CS = _ls()
    for t in [l.strip() for l in open(fis) if l.strip()]:
        s = _cf(CF, t)
        print("%s\t%s" % (t, _py(CF, CS.LSCopyDefaultRoleHandlerForContentType(s, ROLES_ALL))))
        CF.CFRelease(s)


def handler_set(fis, bid):
    CF, CS = _ls()
    b = _cf(CF, bid)
    rau = 0
    for t in [l.strip() for l in open(fis) if l.strip()]:
        s = _cf(CF, t)
        rc = CS.LSSetDefaultRoleHandlerForContentType(s, ROLES_ALL, b)
        now = _py(CF, CS.LSCopyDefaultRoleHandlerForContentType(s, ROLES_ALL))
        CF.CFRelease(s)
        if rc != 0 or now.lower() != bid.lower():
            rau += 1
            print("rau\t%s\trc=%d\tacum=%s" % (t, rc, now))
    print("handler-set: %s pentru tipuri, %d nereușite" % (bid, rau))
    return 1 if rau else 0


def handler_fix(inainte, bid):
    """După felia x86_64, Xcode-27.2 (com.apple.dt.Xcode) devine o aplicație executabilă și LaunchServices o poate
    prefera lansatorului. Pentru fiecare tip: dacă acum îl deschide com.apple.dt.Xcode, sau dacă înainte îl deschidea
    lansatorul și acum nu, lansatorul (BID) devine handler implicit. Restul (alegerile utilizatorului) rămân neatinse."""
    CF, CS = _ls()
    b = _cf(CF, bid)
    schimbate, rau = 0, 0
    for line in open(inainte):
        p = line.rstrip("\n").split("\t")
        if len(p) != 2:
            continue
        t, before = p
        s = _cf(CF, t)
        now = _py(CF, CS.LSCopyDefaultRoleHandlerForContentType(s, ROLES_ALL))
        if now.lower() == "com.apple.dt.xcode" or (before.lower() == bid.lower() and now.lower() != bid.lower()):
            rc = CS.LSSetDefaultRoleHandlerForContentType(s, ROLES_ALL, b)
            dupa = _py(CF, CS.LSCopyDefaultRoleHandlerForContentType(s, ROLES_ALL))
            ok = rc == 0 and dupa.lower() == bid.lower()
            schimbate += ok
            rau += not ok
            print("%s\t%s\t%s -> %s" % ("pus" if ok else "rau", t, now, dupa))
        CF.CFRelease(s)
    CF.CFRelease(b)
    print("handler-fix: %d tipuri readuse la %s, %d nereușite" % (schimbate, bid, rau))
    return 1 if rau else 0


def handler_restore(fis):
    CF, CS = _ls()
    for line in open(fis):
        p = line.rstrip("\n").split("\t")
        if len(p) != 2 or p[1] == "-":
            continue
        s, b = _cf(CF, p[0]), _cf(CF, p[1])
        CS.LSSetDefaultRoleHandlerForContentType(s, ROLES_ALL, b)
        CF.CFRelease(s); CF.CFRelease(b)
    print("handler-restore: gata")


if __name__ == "__main__":
    a = sys.argv[1:]
    if a[:1] == ["inventar"] and len(a) == 2:
        inventar(a[1])
    elif a[:1] == ["tipuri"] and len(a) == 2:
        tipuri(a[1])
    elif a[:1] == ["handler-get"] and len(a) == 2:
        handler_get(a[1])
    elif a[:1] == ["handler-set"] and len(a) == 3:
        sys.exit(handler_set(a[1], a[2]))
    elif a[:1] == ["handler-fix"] and len(a) == 3:
        sys.exit(handler_fix(a[1], a[2]))
    elif a[:1] == ["handler-restore"] and len(a) == 2:
        handler_restore(a[1])
    else:
        sys.exit(__doc__)
