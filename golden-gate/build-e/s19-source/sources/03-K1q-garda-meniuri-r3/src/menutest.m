// menutest.m r3 — proba AUTOMATĂ a GG-HAO-MENUGUARD r3 (K1q), GG-ISS-070. Fără pași de la Alex.
// r3: la B, C, D refacerea trece doar dacă aplicația e din nou în față ȘI fereastra ei e din nou pe ecran (WindowServer); cazurile
//   rulează legat, ca în r2 (proba K1p a arătat că după revenirea din C fereastra rămăsese în afara ecranului și D a eșuat din starea
//   asta). Caz nou G (doar INFO, nu intră în verdict): aceeași stare cu fereastra aplicației scoasă de pe ecran (ca Finder fără
//   ferestre, doar cu biroul) — spune dacă revenirea merge și fără ferestre. Verificarea refacerii: la 3,6 s (r2: 2,8 s), pentru
//   cele trei trepte de revenire ale r3.
// r2: cazurile rulează pe rând, cu pauze în care coada principală se golește (acolo rulează refacerea legăturii, ca în Finder după
//   închiderea sesiunii); după B, C, D (aplicația de probă e în față) garda trebuie să refacă legătura: aplicația iese din față și
//   revine (refaceri +1, înapoi +1, aplicația activă la verificare); F: aceeași stare cu aplicația NU în față (a cedat activarea
//   Finder-ului) — garda închide meniul, dar NU are voie să mute aplicația (refaceri +0). Pragul de 10 s între refaceri e coborât
//   la 0 doar în procesul de probă (GG_MENUGUARD_RELINK_GAP_MS=0).
// Aplicație x86_64 obișnuită, pornită pe MacBook prin `open` (sesiunea grafică a utilizatorului); încarcă biblioteca PROBATĂ
// (nu pe cea instalată: LSEnvironment GG_KEPLER_DISABLE=1) și cheamă direct gg_hao_menuguard_install().
// Testele rulează dintr-un bloc al cozii principale (dispatch), exact ca blocul MenuBarClientCore din Finder blocat: acolo
// coada principală NU se mai golește în bucla meniului, deci garda trebuie să ajungă la firul principal prin CFRunLoopPerformBlock.
// argv: <cale K1m> <fișier rezultat> <guard|control>
//   guard:   A meniu vizibil 5 s (garda NU are voie să intervină) · B fereastra meniului cu alfa 0 · C mutată în afara ecranelor
//            · D scoasă de pe ecran (orderOut, ca în captura 17:53) — la B/C/D garda trebuie să închidă sesiunea în 2,5–7 s
//            · E meniu vizibil din nou după intervenții (garda NU intervine)
//   control: B, C, D fără gardă — sesiunea trebuie să rămână agățată până la plasa de siguranță a probei (8 s): dovada că
//            starea simulată este chiar defectul, nu ceva ce AppKit închide singur
// Ieșire: linii „MT …” și „MT REZULTAT PASS|FAIL (…)”. stderr (inclusiv GG_MENUGUARD) în <fișier>.err.
#import <AppKit/AppKit.h>
#import <CoreGraphics/CoreGraphics.h>
#include <dlfcn.h>
#include <stdarg.h>
#include <time.h>

typedef int (*InstFn)(void);
typedef unsigned (*StatsFn)(unsigned *, unsigned);
static FILE *out; static NSString *mode; static StatsFn statsFn; static NSWindow *win; static NSView *view;
static int pass, fail, hangs, selfEnd; static unsigned caseId, inPopup;

static void P(const char *fmt, ...) __attribute__((format(printf,1,2)));
static void P(const char *fmt, ...) { va_list ap; va_start(ap, fmt); fputs("MT ", out); vfprintf(out, fmt, ap); fputc('\n', out); fflush(out); va_end(ap); }
static double now(void) { return clock_gettime_nsec_np(CLOCK_UPTIME_RAW) / 1e9; }
static unsigned st(int i) { unsigned v[16] = {0}; if (statsFn) statsFn(v, 16); return i < 16 ? v[i] : 0; }
static int nResign, nBecome, rlPass, rlFail, rlInfo, infoOnly;   // infoOnly: cazul G, nu intră în verdict

// Pe firul principal, în modul curent al buclei (oricare ar fi), după `sec` secunde. Același mecanism ca garda.
static void onMainAfter(double sec, void (^b)(void)) {
    void (^bc)(void) = [b copy];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(sec * 1e9)), dispatch_get_global_queue(QOS_CLASS_USER_INITIATED, 0), ^{
        CFRunLoopRef rl = CFRunLoopGetMain();
        CFStringRef cur = CFRunLoopCopyCurrentMode(rl);
        CFTypeRef modes = kCFRunLoopCommonModes; CFArrayRef arr = NULL;
        if (cur) { const void *v[2] = { cur, kCFRunLoopCommonModes }; arr = CFArrayCreate(NULL, v, 2, &kCFTypeArrayCallBacks); if (arr) modes = arr; }
        CFRunLoopPerformBlock(rl, modes, bc);
        CFRunLoopWakeUp(rl);
        if (arr) CFRelease(arr);
        if (cur) CFRelease(cur);
    });
}

// Ferestrele procesului după WindowServer: „vizibile” = același criteriu ca garda (strat ≥ 3, alfa > 0.01, ≥ 8×8, pe un ecran)
static int onAnyDisplay(CGRect r) {
    uint32_t ids[16], n = 0;
    if (CGGetActiveDisplayList(16, ids, &n) != kCGErrorSuccess || !n) return 1;
    for (uint32_t i = 0; i < n; i++) if (CGRectIntersectsRect(CGDisplayBounds(ids[i]), r)) return 1;
    return 0;
}
static NSString *wsList(int *visible) {
    NSMutableString *s = [NSMutableString string]; int vis = 0;
    CFArrayRef a = CGWindowListCopyWindowInfo(kCGWindowListOptionOnScreenOnly, kCGNullWindowID);
    for (NSDictionary *w in (__bridge NSArray *)a) {
        if ([w[(__bridge NSString *)kCGWindowOwnerPID] intValue] != getpid()) continue;
        int layer = [w[(__bridge NSString *)kCGWindowLayer] intValue]; double alpha = [w[(__bridge NSString *)kCGWindowAlpha] doubleValue];
        CGRect r = CGRectZero; CGRectMakeWithDictionaryRepresentation((__bridge CFDictionaryRef)w[(__bridge NSString *)kCGWindowBounds], &r);
        int ok = layer >= 3 && alpha > 0.01 && r.size.width >= 8 && r.size.height >= 8 && onAnyDisplay(r);
        vis |= ok;
        [s appendFormat:@"%@#%d:L%d:a%.2f:%.0f,%.0f,%.0fx%.0f%s", s.length ? @" " : @"", [w[(__bridge NSString *)kCGWindowNumber] intValue], layer, alpha,
            r.origin.x, r.origin.y, r.size.width, r.size.height, ok ? "*" : ""];
    }
    if (a) CFRelease(a);
    if (visible) *visible = vis;
    return s.length ? s : @"(niciuna)";
}
// r3: fereastra principală a probei e pe ecran după WindowServer (1/0; -1 nu se poate ști)
static int winOnScreen(void) {
    CFArrayRef a = CGWindowListCopyWindowInfo(kCGWindowListOptionOnScreenOnly, kCGNullWindowID);
    if (!a) return -1;
    int on = 0;
    for (NSDictionary *w in (__bridge NSArray *)a)
        if ([w[(__bridge NSString *)kCGWindowOwnerPID] intValue] == getpid() && [w[(__bridge NSString *)kCGWindowNumber] integerValue] == win.windowNumber) { on = 1; break; }
    CFRelease(a);
    return on;
}
static NSWindow *menuWindow(void) {
    NSWindow *best = nil;
    for (NSWindow *w in [NSApp windows]) if (w != win && w.isVisible && w.level >= 3 && (!best || w.level >= best.level)) best = w;
    if (!best) {   // rezervă: fereastra văzută de WindowServer, căutată în AppKit după număr
        CFArrayRef a = CGWindowListCopyWindowInfo(kCGWindowListOptionOnScreenOnly, kCGNullWindowID);
        for (NSDictionary *w in (__bridge NSArray *)a) {
            if ([w[(__bridge NSString *)kCGWindowOwnerPID] intValue] != getpid() || [w[(__bridge NSString *)kCGWindowLayer] intValue] < 3) continue;
            NSWindow *x = [NSApp windowWithWindowNumber:[w[(__bridge NSString *)kCGWindowNumber] integerValue]];
            if (x && x != win) { best = x; break; }
        }
        if (a) CFRelease(a);
    }
    return best;
}

static NSMenu *makeMenu(NSString *t) {
    NSMenu *m = [[NSMenu alloc] initWithTitle:t];
    for (NSString *s in @[@"Despre probă", @"Element doi", @"Element trei"]) [m addItemWithTitle:s action:NULL keyEquivalent:@""];
    return m;
}

// action: 0 nimic · 1 alfa 0 · 2 în afara ecranelor · 3 orderOut. checkAt: când se citesc ferestrele (cazurile vizibile).
static void runCase(const char *name, int action, double checkAt, double safetyAt, int expectGuard) {
    unsigned myCase = ++caseId;
    NSMenu *menu = makeMenu([NSString stringWithUTF8String:name]);
    unsigned c0 = st(5), b0 = st(1), l0 = st(2);
    __block int safety = 0, visAt = -1, visAfter = -1; __block NSString *wsAt = @"-", *wsAfter = @"-", *sab = @"-";
    if (action) onMainAfter(0.6, ^{
        if (caseId != myCase || !inPopup) return;
        NSWindow *w = menuWindow();
        if (!w) { sab = @"NEGĂSITĂ"; return; }
        sab = [NSString stringWithFormat:@"%s #%ld L%ld", object_getClassName(w), (long)w.windowNumber, (long)w.level];
        if (action == 1) w.alphaValue = 0;
        else if (action == 2) [w setFrameOrigin:NSMakePoint(-30000, -30000)];
        else [w orderOut:nil];
        onMainAfter(0.4, ^{ if (caseId == myCase && inPopup) { int v = 0; wsAfter = wsList(&v); visAfter = v; } });
    });
    if (checkAt > 0) onMainAfter(checkAt, ^{ if (caseId == myCase && inPopup) { int v = 0; wsAt = wsList(&v); visAt = v; } });
    onMainAfter(safetyAt, ^{ if (caseId == myCase && inPopup) { safety = 1; [menu cancelTrackingWithoutAnimation]; } });
    double t0 = now();
    inPopup = 1;
    if (win.isVisible) [menu popUpMenuPositioningItem:nil atLocation:NSMakePoint(30, 170) inView:view];
    else { NSRect f = NSScreen.mainScreen.frame; [menu popUpMenuPositioningItem:nil atLocation:NSMakePoint(NSMidX(f) - 100, NSMidY(f) + 100) inView:nil]; }   // G: fără fereastră
    inPopup = 0;
    double el = now() - t0; unsigned dc = st(5) - c0;
    caseId++;   // blocurile întârziate ale cazului nu mai au efect
    int ok;
    const char *expd;
    if (!expectGuard && !action) { ok = safety && dc == 0 && visAt == 1; expd = "meniu vizibil; garda nu intervine"; }
    else if (expectGuard) { ok = !safety && dc == 1 && el >= 2.5 && el <= 7.0 && ![sab isEqualToString:@"NEGĂSITĂ"] && ![sab isEqualToString:@"-"] && visAfter == 0;
                            expd = "garda închide sesiunea în 2,5–7 s"; }
    else { ok = safety && dc == 0 && visAfter == 0 && ![sab isEqualToString:@"-"]; expd = "fără gardă rămâne agățat până la plasa de siguranță"; if (ok) hangs++; }
    int na = expectGuard && !ok && !safety && dc == 0 && el < 2.5;   // AppKit a închis singur sesiunea: cazul nu probează garda
    if (infoOnly) { if (na) selfEnd++; }
    else if (na) selfEnd++;
    else if (expectGuard || action == 0) { if (ok) pass++; else fail++; }
    P("%s %s: %.2f s; închis de %s; intervenții gardă +%u; notificări +%u; bucle +%u; fereastra meniului: %s; WS la verificare: %s (vizibil=%d); WS după sabotaj: %s (vizibil=%d) [așteptat: %s]",
      infoOnly ? (ok ? "INFO-G-PASS" : "INFO-G-FAIL") : (ok ? "PASS" : (na ? "INFO-AppKit-a-inchis-singur" : (expectGuard || action == 0 ? "FAIL" : "INFO"))), name, el, safety ? "plasa probei" : (dc ? "gardă" : "altceva"), dc, st(1) - b0, st(2) - l0,
      sab.UTF8String, wsAt.UTF8String, visAt, wsAfter.UTF8String, visAfter, expd);
}

// r2: pașii rulează din coada principală, cu pauze (garda reface legătura după ce sesiunea s-a terminat, din aceeași coadă)
static NSMutableArray *steps;
static void next(double gap) {
    if (!steps.count) return;
    void (^b)(void) = steps[0]; [steps removeObjectAtIndex:0];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(gap * NSEC_PER_SEC)), dispatch_get_main_queue(), b);
}
static void add(void (^b)(void)) { [steps addObject:[b copy]]; }
// un caz cu gardă urmat de verificarea refacerii (expect: 1 = trebuie să refacă, 0 = nu are voie)
static void guardCaseWithRelink(const char *name, int action, int expect, int needInactive) {
    add(^{
        int act0 = NSApp.isActive;
        if (needInactive && act0) { P("INFO %s: aplicația de probă nu a putut ceda activarea (încă activă); cazul nu probează regula", name); rlInfo++; next(0.5); return; }
        unsigned r0 = st(12), b0 = st(13), n0 = st(14), c0 = st(5); int rs0 = nResign, bc0 = nBecome;
        runCase(name, action, 0, 10.0, 1);
        int guarded = st(5) - c0 == 1, becameActive = !expect && (nBecome - bc0 > 0 || NSApp.isActive);
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(3.6 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            unsigned dr = st(12) - r0, db = st(13) - b0, dn = st(14) - n0; int act = NSApp.isActive, won = winOnScreen(), wantWin = win.isVisible;
            int ok = expect ? (dr == 1 && db == 1 && dn == 0 && act == 1 && (!wantWin || won == 1)) : (dr == 0);
            if (!guarded) { rlInfo++; P("INFO %s refacere: garda nu a intervenit în acest caz (vezi linia cazului)", name); }
            else if (becameActive) { rlInfo++; P("INFO %s refacere: aplicația a devenit activă în timpul cazului (refaceri +%u); cazul nu probează regula „doar aplicația din față”", name, dr); }
            else { if (infoOnly) rlInfo++; else if (ok) rlPass++; else rlFail++;
                P("%s %s refacere: refaceri +%u, înapoi în față +%u, fără revenire +%u; activă la verificare=%d (la început %d); fereastra pe ecran=%d (așteptată %d); ieșiri din față +%d, reveniri +%d [așteptat: %s]",
                  infoOnly ? (ok ? "INFO-G-PASS" : "INFO-G-FAIL") : (ok ? "PASS" : "FAIL"), name, dr, db, dn, act, act0, won, wantWin, nResign - rs0, nBecome - bc0,
                  expect ? (wantWin ? "aplicația iese din față și revine, cu fereastra pe ecran (o refacere)" : "aplicația iese din față și revine (o refacere), fără fereastră")
                         : "nicio refacere (aplicația nu deținea bara)"); }
            next(0.5);
        });
    });
}
static void runAll(void) {
    NSDictionary *sess = CFBridgingRelease(CGSessionCopyCurrentDictionary());
    P("sesiune: consolă=%d ecran_blocat=%d; aplicația activă=%d; ecrane: %s", [sess[@"kCGSSessionOnConsoleKey"] intValue], [sess[@"CGSSessionScreenIsLocked"] intValue],
      NSApp.isActive, [[NSString stringWithFormat:@"%lu", (unsigned long)NSScreen.screens.count] UTF8String]);
    steps = [NSMutableArray array];
    if ([mode isEqualToString:@"guard"]) {
        P("garda: stare=%u bucla_agatata=%u (2 = armată)", st(0), st(10));
        add(^{ runCase("A-vizibil", 0, 4.0, 5.0, 0); next(1.0); });
        guardCaseWithRelink("B-alfa0", 1, 1, 0);
        guardCaseWithRelink("C-in-afara-ecranelor", 2, 1, 0);
        guardCaseWithRelink("D-orderOut", 3, 1, 0);
        add(^{ [NSApp activateIgnoringOtherApps:YES]; next(1.0); });
        add(^{ runCase("E-vizibil-dupa", 0, 1.0, 1.6, 0); next(0.5); });
        add(^{ infoOnly = 1; [win orderOut:nil]; P("G: fereastra probei scoasă de pe ecran (ca Finder fără ferestre); doar INFO"); next(1.0); });
        guardCaseWithRelink("G-fara-ferestre", 3, 1, 0);
        add(^{ infoOnly = 0; [win makeKeyAndOrderFront:nil]; [NSApp activateIgnoringOtherApps:YES]; next(1.0); });
        add(^{   // F: aplicația de probă cedează activarea Finder-ului (activare cooperativă), apoi același meniu invizibil
            NSRunningApplication *f = [NSRunningApplication runningApplicationsWithBundleIdentifier:@"com.apple.finder"].firstObject;
            if (f) { [NSApp yieldActivationToApplication:f]; [f activateFromApplication:NSRunningApplication.currentApplication options:0]; }
            P("F: Finder %s; cedez activarea", f ? "găsit" : "negăsit");
            next(1.5);
        });
        guardCaseWithRelink("F-inactiv-orderOut", 3, 0, 1);
        add(^{
            P("statistici gardă: stare=%u notificări=%u bucle=%u verificări=%u fără_fereastră=%u pas1=%u pas2=%u renunțări=%u închise=%u ws_indisponibil=%u bucla_agățată=%u văzute=%u refaceri=%u înapoi=%u fără_revenire=%u dispărute=%u",
              st(0), st(1), st(2), st(3), st(4), st(5), st(6), st(7), st(8), st(9), st(10), st(11), st(12), st(13), st(14), st(15));
            int okAll = pass >= 4 && fail == 0 && st(0) == 2 && st(7) == 0 && rlPass >= 3 && rlFail == 0;   // r3: A, E, B/C/D; toate cele 3 refaceri bune, cu fereastra
            P("REZULTAT %s (PASS=%d FAIL=%d INFO=%d; refacere PASS=%d FAIL=%d INFO=%d)", okAll ? "PASS" : "FAIL", pass, fail, selfEnd, rlPass, rlFail, rlInfo);
            [NSApp terminate:nil];
        });
    } else {
        add(^{
            runCase("B-alfa0-control", 1, 0, 8.0, 0);
            runCase("C-in-afara-ecranelor-control", 2, 0, 8.0, 0);
            runCase("D-orderOut-control", 3, 0, 8.0, 0);
            P("REZULTAT %s (agățate fără gardă: %d din 3; PASS=%d FAIL=%d)", hangs == 3 ? "PASS" : (hangs > 0 ? "PARTIAL" : "FAIL"), hangs, pass, fail);
            [NSApp terminate:nil];
        });
    }
    next(0.0);
}

@interface GGDelegate : NSObject <NSApplicationDelegate> @end
@implementation GGDelegate
- (void)applicationDidFinishLaunching:(NSNotification *)n {
    win = [[NSWindow alloc] initWithContentRect:NSMakeRect(0, 0, 420, 220) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO];
    win.title = @"GG proba gărzii de meniu r3 (se închide singură)";
    [[NSNotificationCenter defaultCenter] addObserverForName:NSApplicationDidResignActiveNotification object:nil queue:nil usingBlock:^(NSNotification *x) { nResign++; }];
    [[NSNotificationCenter defaultCenter] addObserverForName:NSApplicationDidBecomeActiveNotification object:nil queue:nil usingBlock:^(NSNotification *x) { nBecome++; }];
    [win center]; view = win.contentView;
    [win makeKeyAndOrderFront:nil]; [win orderFrontRegardless];
    [NSApp activateIgnoringOtherApps:YES];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{ runAll(); });
}
- (NSApplicationTerminateReply)applicationShouldTerminate:(NSApplication *)s { return NSTerminateNow; }
@end

int main(int argc, char **argv) {
    @autoreleasepool {
        if (argc < 4) return 2;
        out = fopen(argv[2], "w"); if (!out) return 3;
        char err[1100]; snprintf(err, sizeof err, "%s.err", argv[2]); (void)freopen(err, "w", stderr);
        mode = [NSString stringWithUTF8String:argv[3]];
        P("start pid=%d mod=%s GG_KEPLER_DISABLE=%s", getpid(), argv[3], getenv("GG_KEPLER_DISABLE") ?: "-");
        void *h = dlopen(argv[1], RTLD_NOW | RTLD_LOCAL);
        if (!h) { P("REZULTAT FAIL (dlopen: %s)", dlerror()); return 4; }
        statsFn = (StatsFn)dlsym(h, "gg_hao_menuguard_stats");
        InstFn inst = (InstFn)dlsym(h, "gg_hao_menuguard_install");
        if (!statsFn || !inst) { P("REZULTAT FAIL (exporturile gărzii lipsesc)"); return 5; }
        [NSApplication sharedApplication];
        [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular];
        if ([mode isEqualToString:@"guard"]) { setenv("GG_MENUGUARD_RELINK_GAP_MS", "0", 1); P("gg_hao_menuguard_install() = %d", inst()); }
        GGDelegate *d = [GGDelegate new]; NSApp.delegate = d;
        [NSApp run];
    }
    return 0;
}
