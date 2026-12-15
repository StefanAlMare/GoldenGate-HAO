// MenuGuard.m — GG-HAO-MENUGUARD r3 (GG-ISS-070), modul al libGGKeplerFramebuffer (K1q = K1o + acest fișier în locul lui r1; KeplerHAO.m neschimbat).
// r3 (15.12.2026), după proba K1p (r2) pe MacBook, 15.12 03:21: garda a închis meniul invizibil în toate cazurile, refacerea a mers
//   în 2 din 3. Dovada din probă: după revenirea din cazul C aplicația era activă, dar fereastra ei NU mai era pe ecran
//   (WindowServer kCGWindowIsOnscreen=0, AppKit isVisible=1, ocluzie fără „vizibil”); în cazul D, pornit din starea asta, cererile
//   de revenire au fost refuzate. r3, cu aceleași criterii de detectare, închidere și declanșare ca r2:
//   - ține minte ferestrele obișnuite (strat 0) vizibile ale aplicației înainte să cedeze activarea și, după revenire, le readuce pe
//     ecran (orderFrontRegardless, iar fereastra-cheie makeKeyAndOrderFront), dacă WindowServer nu le arată;
//   - revenirea are trei trepte, la 600 ms una de alta: activate; activateIgnoringOtherApps + ferestrele readuse; activateWithOptions
//     (toate ferestrele) + ferestrele readuse; jurnalul spune treapta și câte ferestre sunt înapoi pe ecran („win=k/n”).
// r2 (15.12.2026), după jurnalul păstrat al ambelor blocaje din Finder (14.12 16:32 în S15, 15.12 01:16 în S16; GG-ISS070-Citire r1):
//   clic pe meniul Apple → fereastra meniului apare și DISPARE de pe ecran în 0,4–0,9 s, cu sesiunea de urmărire încă deschisă;
//   legătura MenuBarAgent → aplicație se rupe atunci, ÎNAINTEA gărzii (01:16:10 „Failed to trigger menu action”, garda la 01:16:13),
//   deci închiderea meniului invizibil (r1) nu o poate reface. Singura refacere dovedită: aplicația iese din față și revine (Alex,
//   de fiecare dată). r2 adaugă, fără să schimbe criteriile r1:
//   - REFACEREA LEGĂTURII: după ce garda a închis meniul invizibil al aplicației care deține bara (activă la intervenție), când
//     sesiunea s-a terminat, aplicația cedează activarea (API-ul de activare cooperativă) aplicației cu prima fereastră obișnuită de
//     pe ecran (ca ⌘ Tab), sau se dezactivează dacă nu există alta, și cere activarea înapoi după 300 ms; verifică după 600 ms și
//     încă o dată; scrie „GG_MENUGUARD relink …”. Cel mult o dată la 10 s; nu atinge un meniu deschis; nu face nimic dacă aplicația
//     nu mai e în față (atunci revenirea utilizatorului reface legătura). O aplicație care nu deține bara (ex. Weather 02:17:37)
//     nu e atinsă.
//   - DOVEZI AUTOMATE pentru cauza de fond: titlul meniului urmărit și momentul în care fereastra meniului, văzută pe ecran, a
//     dispărut cu sesiunea deschisă („GG_MENUGUARD vanished …”).
// r1 (11.12) — descrierea de mai jos rămâne valabilă pentru detectare și închidere.
// Defectul (captura din starea blocată, 11.12 17:53, S8): după o tranziție a barei de meniu (Mission Control, blocare/deblocare
//   ecran), un clic pe bară deschide meniul în aplicație: MenuBarAgent → -[NSMenuBarItemManagerDelegate menuBarItemManager:
//   triggerActionForItemID:…] → +[NSMenu(MenuBarAgent) _triggerActionForItemID:…] → -[NSCocoaMenuImpl openWithOptions:] →
//   -[NSMenuTrackingSession startRunningMenuEventLoop:] → _DPSNextEvent → mach_msg. Fereastra meniului NU e pe ecran (WindowServer:
//   Finder are doar fereastra biroului, strat -2147483603). Bucla de urmărire așteaptă la nesfârșit, completionHandler-ul către
//   MenuBarAgent nu mai vine, iar orice clic următor pe bară dă „Failed to trigger menu action: BSServiceConnectionErrorDomain (3)”
//   până la schimbarea aplicației.
// Garda (sistemică: orice proces AppKit în care K1 e armat, orice meniu — bara, contextual, pop-up):
//   - sesiunea de urmărire e văzută din două surse: notificările publice NSMenuDid{Begin,End}TrackingNotification și, dacă
//     există exact cu o semnătură de un argument întreg/pointer, bucla privată -[NSMenuTrackingSession startRunningMenuEventLoop:]
//     (cadrul în care stă Finder blocat; doar numărare la intrare/ieșire, apelul original neschimbat);
//   - un ceas pe o coadă proprie (250 ms, doar cât durează o sesiune) întreabă WindowServer (CGWindowListCopyWindowInfo, doar
//     ferestrele de pe ecran) dacă procesul are o fereastră de meniu vizibilă: strat ≥ 3, alfa > 0.01, ≥ 8×8, pe un ecran activ;
//   - dacă sesiunea durează ≥ 3 s și de ≥ 2 s nu există nicio astfel de fereastră, sesiunea se închide pe firul principal
//     (pasul 1: -cancelTrackingWithoutAnimation pe meniul urmărit; pasul 2 după încă 1 s: și pe meniul principal + Escape;
//     pasul 3 după încă 1,5 s: renunță și o notează). Închiderea cheamă completionHandler-ul, deci MenuBarAgent își revine;
//   - la fiecare intervenție scrie în jurnalul unificat „GG_MENUGUARD …” ferestrele procesului (WindowServer + AppKit), ca
//     dovadă automată pentru cauza de fond, fără pași de la Alex. Prima fereastră de meniu văzută într-un proces e notată o dată.
// Un meniu vizibil nu e atins niciodată. Dacă WindowServer nu poate fi întrebat, garda nu face nimic.
// Nimic nu rulează la încărcare: gg_hao_menuguard_install() e chemată o dată pe proces de gg_hao_kepler_arm().
// GG_MENUGUARD_DISABLE=1 o oprește (doar probe). Fără dependențe noi: AppKit și CoreGraphics doar prin runtime/dlsym.
// Compilat FĂRĂ ARC.
#import <Foundation/Foundation.h>
#include <CoreFoundation/CoreFoundation.h>
#include <dispatch/dispatch.h>
#include <dlfcn.h>
#include <objc/message.h>
#include <objc/runtime.h>
#include <os/log.h>
#include <pthread.h>
#include <stdarg.h>
#include <stdatomic.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <unistd.h>

#define GG_PUBLIC __attribute__((visibility("default")))

#define MG_TICK_MS        250
#define MG_MIN_SESSION_MS 3000
#define MG_INVISIBLE_MS   2000
#define MG_STEP2_MS       1000
#define MG_GIVEUP_MS      1500
#define MG_MIN_LAYER      3
#define MG_LOG_MAX        64
#define MG_RELINK_GAP_MS  10000
#define MG_RELINK_BACK_MS 300
#define MG_RELINK_CHECK_MS 600

// Doar declarații (fără legare de AppKit): mesajele se trimit prin runtime, către obiecte obținute prin runtime.
@interface NSObject (GGMenuGuardAppKit)
- (void)cancelTrackingWithoutAnimation;
- (id)mainMenu;
- (NSArray *)windows;
- (NSInteger)level;
- (BOOL)isVisible;
- (NSRect)frame;
- (NSInteger)windowNumber;
- (CGFloat)alphaValue;
- (NSUInteger)occlusionState;
- (BOOL)isActive;
- (void)postEvent:(id)event atStart:(BOOL)atStart;
- (NSString *)title;
- (id)windowWithWindowNumber:(NSInteger)n;
- (NSArray *)orderedWindows;
- (void)orderFrontRegardless;
- (void)makeKeyAndOrderFront:(id)sender;
- (id)keyWindow;
- (id)mainWindow;
- (BOOL)isMiniaturized;
- (void)deactivate;
- (void)activate;
- (void)activateIgnoringOtherApps:(BOOL)flag;
- (void)yieldActivationToApplication:(id)app;
+ (id)runningApplicationWithProcessIdentifier:(pid_t)pid;
+ (id)currentApplication;
- (NSInteger)activationPolicy;
- (BOOL)isHidden;
- (BOOL)activateWithOptions:(NSUInteger)options;
- (BOOL)activateFromApplication:(id)app options:(NSUInteger)options;
+ (id)sharedWorkspace;
- (id)frontmostApplication;
- (pid_t)processIdentifier;
+ (id)keyEventWithType:(NSUInteger)type location:(NSPoint)location modifierFlags:(NSUInteger)flags timestamp:(NSTimeInterval)time
          windowNumber:(NSInteger)wn context:(id)ctx characters:(NSString *)chars charactersIgnoringModifiers:(NSString *)chars2
             isARepeat:(BOOL)rep keyCode:(unsigned short)code;
@end

typedef CFArrayRef (*MGWinListFn)(uint32_t option, uint32_t relativeTo);
typedef int32_t (*MGDispListFn)(uint32_t max, uint32_t *ids, uint32_t *count);
typedef CGRect (*MGDispBoundsFn)(uint32_t display);
typedef uintptr_t (*MGLoopFn)(id self, SEL _cmd, uintptr_t arg);

static MGWinListFn mgWinList;
static MGDispListFn mgDispList;
static MGDispBoundsFn mgDispBounds;
static MGLoopFn mgLoopOrig;
static id *mgAppVar;                      // &NSApp (AppKit), citit doar pe firul principal
static int mgLoopHooked, mgNotif;
static pid_t mgPid;

static _Atomic int mgState;               // 0 nimic, 1 ocupat, 2 armat, <0 refuzat
static _Atomic int mgNotifDepth, mgLoopDepth;
static _Atomic uint64_t mgGen, mgBeginMs, mgReqDone;
static _Atomic unsigned mgBegins, mgLoops, mgChecks, mgInvis, mgCancel1, mgCancel2, mgGiveUp, mgEnded, mgCgFail, mgLogN, mgSeen;
static dispatch_queue_t mgQueue;
static dispatch_source_t mgTimer;         // doar pe mgQueue
static int mgTimerOn;                     // doar pe mgQueue
static uint64_t qGen, qInvisSince, qStepAt; static int qStep;  // doar pe mgQueue
static id mgMenu;                         // doar pe firul principal (reținut)
static char mgTitle[64] = "-";            // doar pe firul principal: titlul meniului urmărit (dovadă)
static int mgRelinkWanted;                // doar pe firul principal: garda a închis meniul aplicației din față
static uint64_t mgRelinkLast;             // doar pe firul principal
static uint64_t mgRelinkGap = MG_RELINK_GAP_MS;
static _Atomic unsigned mgRelinks, mgRelinkBack, mgRelinkNoBack, mgVanish;
static int qWasVis, qVanLogged;           // doar pe mgQueue
static NSInteger mgRlWin[8], mgRlKey;     // r3, doar pe firul principal: ferestrele obișnuite vizibile înainte de refacere (de sus în jos)
static int mgRlWinN;

static uint64_t mgNow(void) { return clock_gettime_nsec_np(CLOCK_UPTIME_RAW) / 1000000ull; }

static void mgLog(const char *fmt, ...) __attribute__((format(printf,1,2)));
static void mgLog(const char *fmt, ...) {
    if (atomic_fetch_add_explicit(&mgLogN, 1, memory_order_relaxed) >= MG_LOG_MAX) return;
    char line[1000];
    va_list ap; va_start(ap, fmt); vsnprintf(line, sizeof line, fmt, ap); va_end(ap);
    os_log_with_type(OS_LOG_DEFAULT, OS_LOG_TYPE_DEFAULT, "GG_MENUGUARD %{public}s", line);
    fprintf(stderr, "GG_MENUGUARD %s\n", line);
}

static int mgActive(void) { return atomic_load(&mgNotifDepth) + atomic_load(&mgLoopDepth) > 0; }

// ---- WindowServer: are procesul o fereastră de meniu vizibilă? 1 da, 0 nu, -1 nu se poate ști (atunci garda nu face nimic)
static double mgNum(NSDictionary *d, NSString *k, double dflt) { id v = [d objectForKey:k]; return [v respondsToSelector:@selector(doubleValue)] ? [v doubleValue] : dflt; }
static int mgOnDisplay(double x, double y, double w, double h) {
    uint32_t ids[16], n = 0;
    if (!mgDispList || !mgDispBounds || mgDispList(16, ids, &n) != 0 || n == 0) return 1;   // fără listă: nu refuzăm pe criteriul ăsta
    for (uint32_t i = 0; i < n; i++) {
        CGRect b = mgDispBounds(ids[i]);
        if (x < b.origin.x + b.size.width && x + w > b.origin.x && y < b.origin.y + b.size.height && y + h > b.origin.y) return 1;
    }
    return 0;
}
static int mgVisible(char *diag, size_t dn, int all) {
    if (!mgWinList) return -1;
    int found = 0, k = 0; size_t used = 0;
    if (diag && dn) diag[0] = 0;
    @autoreleasepool {
        CFArrayRef list = mgWinList(all ? 0u /*All*/ : 1u /*OnScreenOnly*/, 0u);
        if (!list) return -1;
        for (NSDictionary *w in (NSArray *)list) {
            if ((pid_t)mgNum(w, @"kCGWindowOwnerPID", -1) != mgPid) continue;
            int layer = (int)mgNum(w, @"kCGWindowLayer", 0);
            double alpha = mgNum(w, @"kCGWindowAlpha", 1);
            id on = [w objectForKey:@"kCGWindowIsOnscreen"];
            NSDictionary *b = [w objectForKey:@"kCGWindowBounds"];
            double x = mgNum(b, @"X", 0), y = mgNum(b, @"Y", 0), ww = mgNum(b, @"Width", 0), hh = mgNum(b, @"Height", 0);
            int ok = layer >= MG_MIN_LAYER && alpha > 0.01 && ww >= 8 && hh >= 8 && mgOnDisplay(x, y, ww, hh) && (!all || [on boolValue]);
            if (ok) found = 1;
            if (diag && k < 10 && used + 96 < dn) {
                int r = snprintf(diag + used, dn - used, "%s#%d:L%d:on%d:a%.2f:%.0f,%.0f,%.0fx%.0f%s", k ? " " : "", (int)mgNum(w, @"kCGWindowNumber", 0),
                                 layer, on ? [on boolValue] : (all ? 0 : 1), alpha, x, y, ww, hh, ok ? "*" : "");
                if (r > 0) used += (size_t)r;
                k++;
            }
        }
        CFRelease(list);
    }
    return found;
}

// ---- firul principal: ce vede AppKit (diagnostic), închiderea sesiunii
static id mgApp(void) { return mgAppVar ? *mgAppVar : nil; }
static void mgAppKitWindows(char *out, size_t n) {
    out[0] = 0; size_t used = 0; int k = 0;
    @autoreleasepool {
        NSObject *app = mgApp();
        NSArray *ws = [app respondsToSelector:@selector(windows)] ? [app windows] : nil;
        for (NSObject *w in ws) {
            if (k >= 10 || used + 120 >= n) break;
            NSInteger lvl = [w respondsToSelector:@selector(level)] ? [w level] : 0;
            if (lvl < MG_MIN_LAYER && ![w isVisible]) continue;
            NSRect f = [w frame];
            int r = snprintf(out + used, n - used, "%s%s:#%ld:L%ld:vis%d:occ%lu:a%.2f:%.0f,%.0f,%.0fx%.0f", k ? " " : "", object_getClassName(w),
                             (long)[w windowNumber], (long)lvl, (int)[w isVisible],
                             (unsigned long)([w respondsToSelector:@selector(occlusionState)] ? [w occlusionState] : 0),
                             (double)[w alphaValue], f.origin.x, f.origin.y, f.size.width, f.size.height);
            if (r > 0) used += (size_t)r;
            k++;
        }
    }
}
static void mgCancelMenu(NSObject *m) { if (m && [m respondsToSelector:@selector(cancelTrackingWithoutAnimation)]) [m cancelTrackingWithoutAnimation]; }
static void mgPostEscape(void) {
    NSObject *app = mgApp(); Class ev = objc_lookUpClass("NSEvent");
    if (!app || !ev || ![app respondsToSelector:@selector(postEvent:atStart:)]) return;
    for (NSUInteger type = 10; type <= 11; type++) {   // NSEventTypeKeyDown, NSEventTypeKeyUp
        id e = [(id)ev keyEventWithType:type location:NSZeroPoint modifierFlags:0 timestamp:0 windowNumber:0 context:nil
                             characters:@"\x1b" charactersIgnoringModifiers:@"\x1b" isARepeat:NO keyCode:53];
        if (e) [app postEvent:e atStart:NO];
    }
}

// ---- r2: refacerea legăturii barei de meniu (firul principal). Ca ⌘ Tab înainte și înapoi: aplicația cedează activarea
// aplicației cu prima fereastră obișnuită de pe ecran (sau se dezactivează, dacă nu există alta) și cere activarea înapoi.
static int mgIsActive(NSObject *app) { return app && [app respondsToSelector:@selector(isActive)] ? (int)[app isActive] : -1; }
static pid_t mgFrontPid(void) {
    Class wsc = objc_lookUpClass("NSWorkspace");
    NSObject *ws = wsc && [(id)wsc respondsToSelector:@selector(sharedWorkspace)] ? [(id)wsc sharedWorkspace] : nil;
    NSObject *fa = ws && [ws respondsToSelector:@selector(frontmostApplication)] ? [ws frontmostApplication] : nil;
    return fa && [fa respondsToSelector:@selector(processIdentifier)] ? [fa processIdentifier] : -1;
}
// prima fereastră de pe ecran (de sus în jos) a altei aplicații obișnuite, neascunse: ținta lui ⌘ Tab; 0 = niciuna
static pid_t mgNextApp(id *outApp) {
    *outApp = nil;
    Class rac = objc_lookUpClass("NSRunningApplication");
    if (!mgWinList || !rac) return 0;
    pid_t found = 0;
    @autoreleasepool {
        CFArrayRef list = mgWinList(1u /*OnScreenOnly*/ | 16u /*ExcludeDesktopElements*/, 0u);
        if (!list) return 0;
        for (NSDictionary *w in (NSArray *)list) {
            pid_t p = (pid_t)mgNum(w, @"kCGWindowOwnerPID", -1);
            if (p <= 0 || p == mgPid || (int)mgNum(w, @"kCGWindowLayer", -1) != 0 || mgNum(w, @"kCGWindowAlpha", 1) <= 0.01) continue;
            NSDictionary *b = [w objectForKey:@"kCGWindowBounds"];
            if (mgNum(b, @"Width", 0) < 50 || mgNum(b, @"Height", 0) < 50) continue;
            id ra = [(id)rac runningApplicationWithProcessIdentifier:p];
            if (!ra || ![ra respondsToSelector:@selector(activationPolicy)] || [ra activationPolicy] != 0 /*Regular*/) continue;
            if ([ra respondsToSelector:@selector(isHidden)] && [ra isHidden]) continue;
            found = p; *outApp = [ra retain]; break;
        }
        CFRelease(list);
    }
    return found;
}
static void mgActivateSelf(NSObject *app, int strong) {
    if (!strong && [app respondsToSelector:@selector(activate)]) [app activate];
    else if ([app respondsToSelector:@selector(activateIgnoringOtherApps:)]) [app activateIgnoringOtherApps:YES];
}
// r3: ferestrele obișnuite (strat 0) vizibile, neminimizate, de sus în jos, și fereastra-cheie; doar firul principal
static void mgRlWinSave(NSObject *app) {
    mgRlWinN = 0; mgRlKey = 0;
    @autoreleasepool {
        NSArray *ws = [app respondsToSelector:@selector(orderedWindows)] ? [app orderedWindows] : ([app respondsToSelector:@selector(windows)] ? [app windows] : nil);
        for (NSObject *w in ws) {
            if (mgRlWinN >= 8) break;
            if (![w respondsToSelector:@selector(level)] || [w level] != 0 || ![w isVisible]) continue;
            if ([w respondsToSelector:@selector(isMiniaturized)] && [w isMiniaturized]) continue;
            mgRlWin[mgRlWinN++] = [w windowNumber];
        }
        NSObject *k = [app respondsToSelector:@selector(keyWindow)] ? [app keyWindow] : nil;
        if (!k && [app respondsToSelector:@selector(mainWindow)]) k = [app mainWindow];
        if (k && [k respondsToSelector:@selector(level)] && [k level] == 0) mgRlKey = [k windowNumber];
    }
}
// câte dintre ele arată WindowServer pe ecran; -1 nu se poate ști
static int mgRlWinOn(void) {
    if (!mgRlWinN) return 0;
    if (!mgWinList) return -1;
    int n = 0;
    @autoreleasepool {
        CFArrayRef list = mgWinList(1u /*OnScreenOnly*/, 0u);
        if (!list) return -1;
        for (NSDictionary *w in (NSArray *)list) {
            if ((pid_t)mgNum(w, @"kCGWindowOwnerPID", -1) != mgPid) continue;
            NSInteger num = (NSInteger)mgNum(w, @"kCGWindowNumber", 0);
            for (int i = 0; i < mgRlWinN; i++) if (mgRlWin[i] == num) { n++; break; }
        }
        CFRelease(list);
    }
    return n;
}
// le readuce pe ecran de jos în sus (ordinea de dinainte rămâne), fereastra-cheie ultima; doar ferestrele încă vizibile pentru AppKit
static int mgRlWinRestore(NSObject *app) {
    if (!mgRlWinN || !app || ![app respondsToSelector:@selector(windowWithWindowNumber:)]) return 0;
    NSObject *key = nil; int k = 0;
    for (int i = mgRlWinN - 1; i >= 0; i--) {
        NSObject *w = [app windowWithWindowNumber:mgRlWin[i]];
        if (!w || ![w isVisible]) continue;
        if (mgRlWin[i] == mgRlKey) { key = w; continue; }
        if ([w respondsToSelector:@selector(orderFrontRegardless)]) { [w orderFrontRegardless]; k++; }
    }
    if (key && [key respondsToSelector:@selector(makeKeyAndOrderFront:)]) { [key makeKeyAndOrderFront:nil]; k++; }
    return k;
}
static void mgActivateAll(void) {
    Class rac = objc_lookUpClass("NSRunningApplication");
    id me = rac && [(id)rac respondsToSelector:@selector(currentApplication)] ? [(id)rac currentApplication] : nil;
    if (me && [me respondsToSelector:@selector(activateWithOptions:)]) [me activateWithOptions:1u /*NSApplicationActivateAllWindows*/];
}
static void mgRelinkReport(uint64_t t0, int how, pid_t other, int left, int round, int act, int restored) {
    int on = mgRlWinOn();
    mgLog("relink pid=%d how=%s other=%d left=%d back=%d rounds=%d win=%d/%d restored=%d ms=%llu%s", (int)mgPid, how == 1 ? "yield" : "deactivate", (int)other, left,
          act == 1, round, on, mgRlWinN, restored, (unsigned long long)(mgNow() - t0),
          act == 1 ? (on >= 0 && on < mgRlWinN ? " (activă, dar nu toate ferestrele sunt pe ecran)" : "") : " (aplicația a rămas în spate: un clic pe ea reface legătura)");
}
static void mgRelinkVerify(uint64_t t0, int how, pid_t other, int left, int round) {
    NSObject *app = mgApp(); int act = mgIsActive(app);
    if (act != 1 && round < 3) {   // treapta 2: API-ul vechi + ferestrele; treapta 3: toate ferestrele (fără efect dacă sistemul refuză)
        if (round == 1) mgActivateSelf(app, 1); else mgActivateAll();
        mgRlWinRestore(app);
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)MG_RELINK_CHECK_MS * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{ mgRelinkVerify(t0, how, other, left, round + 1); });
        return;
    }
    int restored = 0;
    if (act == 1 && mgRlWinN) { int on = mgRlWinOn(); if (on >= 0 && on < mgRlWinN) restored = mgRlWinRestore(app); }
    if (act == 1) atomic_fetch_add(&mgRelinkBack, 1); else atomic_fetch_add(&mgRelinkNoBack, 1);
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)300 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{ mgRelinkReport(t0, how, other, left, round, act, restored); });
}
static void mgRelinkBackStep(uint64_t t0, int how, pid_t other) {
    NSObject *app = mgApp();
    pid_t fp = mgFrontPid(); int left = fp > 0 && fp != mgPid;
    mgActivateSelf(app, 0);
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)MG_RELINK_CHECK_MS * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{ mgRelinkVerify(t0, how, other, left, 1); });
}
static void mgRelinkStart(int force) {
    NSObject *app = mgApp(); uint64_t now = mgNow();
    if (!app) return;
    if (mgRelinkLast && now - mgRelinkLast < mgRelinkGap) { mgLog("relink_skip pid=%d (alta acum %llu ms)", (int)mgPid, (unsigned long long)(now - mgRelinkLast)); return; }
    if (!force && mgActive()) { mgLog("relink_skip pid=%d (un meniu nou e deschis)", (int)mgPid); return; }
    if (mgIsActive(app) != 1) { mgLog("relink_skip pid=%d (aplicația nu mai e în față: revenirea în ea reface legătura)", (int)mgPid); return; }
    mgRelinkLast = now; atomic_fetch_add(&mgRelinks, 1);
    mgRlWinSave(app);   // r3: ce trebuie să fie din nou pe ecran după revenire
    id ra = nil; pid_t other = mgNextApp(&ra); int how = 2;
    if (other && ra && [app respondsToSelector:@selector(yieldActivationToApplication:)]) {
        [app yieldActivationToApplication:ra];
        Class rac = objc_lookUpClass("NSRunningApplication");
        id me = rac && [(id)rac respondsToSelector:@selector(currentApplication)] ? [(id)rac currentApplication] : nil;
        if (me && [ra respondsToSelector:@selector(activateFromApplication:options:)]) [ra activateFromApplication:me options:0];
        else if ([ra respondsToSelector:@selector(activateWithOptions:)]) [ra activateWithOptions:0];
        how = 1;
    } else if ([app respondsToSelector:@selector(deactivate)]) [app deactivate];
    [ra release];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)MG_RELINK_BACK_MS * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{ mgRelinkBackStep(now, how, other); });
}
static void mgRelinkLater(int force) {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)200 * NSEC_PER_MSEC), dispatch_get_main_queue(), ^{ mgRelinkStart(force); });
}
static void mgAct(uint64_t gen, int step) {
    if (atomic_load(&mgGen) != gen || !mgActive()) { mgLog("act_skip step=%d (sesiunea s-a închis singură)", step); return; }
    NSObject *app = mgApp(); NSObject *mm = [app respondsToSelector:@selector(mainMenu)] ? [app mainMenu] : nil;
    char ws[1100], ak[1300];
    if (step == 1) {
        atomic_fetch_add(&mgCancel1, 1);
        mgVisible(ws, sizeof ws, 1); mgAppKitWindows(ak, sizeof ak);
        int act = mgIsActive(app);
        mgRelinkWanted = act == 1;   // r2: doar aplicația care deține bara
        mgLog("cancel step=1 pid=%d session_ms=%llu notif=%d loop=%d menu=%s title=%s active_app=%d relink=%s ws=[%s]", (int)mgPid,
              (unsigned long long)(mgNow() - atomic_load(&mgBeginMs)), atomic_load(&mgNotifDepth), atomic_load(&mgLoopDepth),
              mgMenu ? object_getClassName(mgMenu) : (mm ? "mainMenu" : "-"), mgTitle, act, mgRelinkWanted ? "planned" : "no", ws);
        mgLog("appkit pid=%d [%s]", (int)mgPid, ak);
        mgCancelMenu(mgMenu ? mgMenu : mm);
    } else if (step == 2) {
        atomic_fetch_add(&mgCancel2, 1);
        mgLog("cancel step=2 pid=%d loop=%d (meniul principal + Escape în buclă)", (int)mgPid, atomic_load(&mgLoopDepth));
        mgCancelMenu(mgMenu); if (mm != mgMenu) mgCancelMenu(mm);
        if (atomic_load(&mgLoopDepth) > 0) mgPostEscape();   // Escape doar dacă bucla de meniu rulează sigur (altfel ar ajunge la o fereastră)
    } else {
        atomic_fetch_add(&mgGiveUp, 1);
        mgLog("give_up pid=%d notif=%d loop=%d loop_hooked=%d", (int)mgPid, atomic_load(&mgNotifDepth), atomic_load(&mgLoopDepth), mgLoopHooked);
        if (atomic_load(&mgLoopDepth) == 0) {   // doar notificări (fără buclă activă): nu lăsăm o numărătoare blocată
            atomic_store(&mgNotifDepth, 0);
            if (mgMenu) { [mgMenu release]; mgMenu = nil; }
        }
        if (mgRelinkWanted) { mgRelinkWanted = 0; mgRelinkLater(1); }   // r2
    }
}
static void mgOnMain(uint64_t gen, int step) {
    uint64_t req = (gen << 2) | (uint64_t)step;
    void (^b)(void) = ^{ if (atomic_exchange(&mgReqDone, req) != req) mgAct(gen, step); };
    CFRunLoopRef rl = CFRunLoopGetMain();
    CFStringRef cur = CFRunLoopCopyCurrentMode(rl);
    CFTypeRef modes = kCFRunLoopCommonModes;
    CFArrayRef arr = NULL;
    if (cur) { const void *v[2] = { cur, kCFRunLoopCommonModes }; arr = CFArrayCreate(NULL, v, 2, &kCFTypeArrayCallBacks); if (arr) modes = arr; }
    CFRunLoopPerformBlock(rl, modes, b);   // în modul curent al buclei de meniu, oricare ar fi
    CFRunLoopWakeUp(rl);
    dispatch_async(dispatch_get_main_queue(), b);   // a doua cale; se execută o singură dată (mgReqDone)
    if (arr) CFRelease(arr);
    if (cur) CFRelease(cur);
}

// ---- ceasul (coada proprie)
static void mgStopTimer(void) { if (mgTimerOn) { dispatch_suspend(mgTimer); mgTimerOn = 0; } }
static void mgTick(void *ctx) {
    (void)ctx;
    if (!mgActive()) { mgStopTimer(); qGen = 0; return; }
    uint64_t g = atomic_load(&mgGen), now = mgNow();
    if (g != qGen) { qGen = g; qInvisSince = 0; qStep = 0; qStepAt = 0; qWasVis = 0; qVanLogged = 0; }
    if (qStep >= 3) return;
    atomic_fetch_add(&mgChecks, 1);
    int vis = mgVisible(NULL, 0, 0);
    if (vis < 0) { atomic_fetch_add(&mgCgFail, 1); return; }
    if (vis > 0) {
        if (atomic_fetch_add(&mgSeen, 1) == 0) {
            char ws[1100]; mgVisible(ws, sizeof ws, 0);
            mgLog("first_visible pid=%d after_ms=%llu ws=[%s]", (int)mgPid, (unsigned long long)(now - atomic_load(&mgBeginMs)), ws);
        }
        qWasVis = 1; qInvisSince = 0; qStep = 0; return;
    }
    if (qWasVis && !qVanLogged) {   // r2: fereastra meniului a fost pe ecran și a dispărut cu sesiunea deschisă
        qVanLogged = 1; atomic_fetch_add(&mgVanish, 1);
        char ws[1100]; mgVisible(ws, sizeof ws, 1);
        mgLog("vanished pid=%d after_ms=%llu ws=[%s]", (int)mgPid, (unsigned long long)(now - atomic_load(&mgBeginMs)), ws);
    }
    if (!qInvisSince) { qInvisSince = now; atomic_fetch_add(&mgInvis, 1); }
    if (qStep == 0) {
        if (now - atomic_load(&mgBeginMs) >= MG_MIN_SESSION_MS && now - qInvisSince >= MG_INVISIBLE_MS) { qStep = 1; qStepAt = now; mgOnMain(g, 1); }
    } else if (qStep == 1 && now - qStepAt >= MG_STEP2_MS) { qStep = 2; qStepAt = now; mgOnMain(g, 2); }
    else if (qStep == 2 && now - qStepAt >= MG_GIVEUP_MS) { qStep = 3; mgOnMain(g, 3); }
}
static void mgStartTimer(void *ctx) {
    (void)ctx;
    if (mgTimerOn || !mgActive()) return;
    if (!mgTimer) {
        mgTimer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, mgQueue);
        if (!mgTimer) return;
        dispatch_source_set_event_handler_f(mgTimer, mgTick);
    }
    dispatch_source_set_timer(mgTimer, dispatch_time(DISPATCH_TIME_NOW, (int64_t)MG_TICK_MS * NSEC_PER_MSEC), (uint64_t)MG_TICK_MS * NSEC_PER_MSEC, 20 * NSEC_PER_MSEC);
    dispatch_resume(mgTimer); mgTimerOn = 1;
}

// ---- sursele sesiunii (doar firul principal)
static void mgEnter(_Atomic int *depth) {
    int before = atomic_load(&mgNotifDepth) + atomic_load(&mgLoopDepth);
    atomic_fetch_add(depth, 1);
    if (before == 0) { atomic_store(&mgBeginMs, mgNow()); atomic_fetch_add(&mgGen, 1); dispatch_async_f(mgQueue, NULL, mgStartTimer); }
}
static void mgLeave(_Atomic int *depth) {
    int before = atomic_load(&mgNotifDepth) + atomic_load(&mgLoopDepth);
    if (atomic_load(depth) > 0) atomic_fetch_sub(depth, 1);
    if (before > 0 && !mgActive()) {
        atomic_fetch_add(&mgEnded, 1);
        if (mgMenu) { [mgMenu release]; mgMenu = nil; }
        if (mgRelinkWanted) { mgRelinkWanted = 0; mgRelinkLater(0); }   // r2: după ce sesiunea închisă de gardă s-a terminat
    }
}
static uintptr_t mgLoopHook(id self, SEL _cmd, uintptr_t arg) {
    int main = pthread_main_np();
    if (main) { atomic_fetch_add(&mgLoops, 1); mgEnter(&mgLoopDepth); }
    uintptr_t r = mgLoopOrig(self, _cmd, arg);
    if (main) {
        mgLeave(&mgLoopDepth);
        // bucla e sursa sigură: când s-a terminat ultima, nicio notificare rătăcită nu ține sesiunea deschisă
        if (atomic_load(&mgLoopDepth) == 0 && atomic_load(&mgNotifDepth) > 0) { atomic_store(&mgNotifDepth, 1); mgLeave(&mgNotifDepth); }
    }
    return r;
}
static int mgPlainType(const char *t) {
    while (t && *t && strchr("rnNoORV", *t)) t++;
    return t && *t && strchr("@#:*^qQiIlLsScCB", *t) != NULL;
}
static int mgHookLoop(void) {
    Class c = objc_lookUpClass("NSMenuTrackingSession");
    SEL s = sel_registerName("startRunningMenuEventLoop:");
    Method m = c ? class_getInstanceMethod(c, s) : NULL;
    if (!m) return 0;
    if (method_getNumberOfArguments(m) != 3) return -1;
    char ret[32] = "", arg[32] = "";
    method_getReturnType(m, ret, sizeof ret); method_getArgumentType(m, 2, arg, sizeof arg);
    if (!(ret[0] == 'v' || mgPlainType(ret)) || !mgPlainType(arg)) { mgLog("loop_hook_skipped types=%s/%s", ret, arg); return -2; }
    mgLoopOrig = (MGLoopFn)method_setImplementation(m, (IMP)mgLoopHook);
    return mgLoopOrig ? 1 : -3;
}

GG_PUBLIC int gg_hao_menuguard_install(void) {
    int expected = 0;
    if (!atomic_compare_exchange_strong(&mgState, &expected, 1)) return atomic_load(&mgState);
    if (getenv("GG_MENUGUARD_DISABLE")) { atomic_store(&mgState, -1); return -1; }
    const char *gap = getenv("GG_MENUGUARD_RELINK_GAP_MS");   // doar probe (aplicația de probă rulează cazurile la câteva secunde)
    if (gap && *gap) { long v = strtol(gap, NULL, 10); if (v >= 0 && v <= 60000) mgRelinkGap = (uint64_t)v; }
    if (!objc_lookUpClass("NSApplication") || !objc_lookUpClass("NSMenu")) { atomic_store(&mgState, -2); return -2; }   // nu e proces AppKit
    mgPid = getpid();
    mgWinList = (MGWinListFn)dlsym(RTLD_DEFAULT, "CGWindowListCopyWindowInfo");
    mgDispList = (MGDispListFn)dlsym(RTLD_DEFAULT, "CGGetActiveDisplayList");
    mgDispBounds = (MGDispBoundsFn)dlsym(RTLD_DEFAULT, "CGDisplayBounds");
    mgAppVar = (id *)dlsym(RTLD_DEFAULT, "NSApp");
    if (!mgWinList || !mgAppVar) { atomic_store(&mgState, -3); mgLog("refused pid=%d cg=%d nsapp=%d", (int)mgPid, mgWinList != NULL, mgAppVar != NULL); return -3; }
    dispatch_queue_attr_t qa = dispatch_queue_attr_make_with_qos_class(DISPATCH_QUEUE_SERIAL, QOS_CLASS_USER_INITIATED, 0);
    mgQueue = dispatch_queue_create("gg.hao.menuguard", qa);
    @autoreleasepool {
    NSNotificationCenter *nc = [NSNotificationCenter defaultCenter];
    [nc addObserverForName:@"NSMenuDidBeginTrackingNotification" object:nil queue:nil usingBlock:^(NSNotification *n) {
        if (!pthread_main_np()) return;
        atomic_fetch_add(&mgBegins, 1);
        if (atomic_load(&mgNotifDepth) == 0) {
            id o = [n object]; if (o != mgMenu) { [mgMenu release]; mgMenu = [o retain]; }
            NSString *t = [o respondsToSelector:@selector(title)] ? [o title] : nil;   // r2: dovadă (ex. „Apple”)
            const char *u = [t isKindOfClass:[NSString class]] ? [t UTF8String] : NULL;
            snprintf(mgTitle, sizeof mgTitle, "%s", u && *u ? u : "-");
            for (char *c = mgTitle; *c; c++) if (*c == ' ' || *c == ']') *c = '_';
        }
        mgEnter(&mgNotifDepth);
    }];
    [nc addObserverForName:@"NSMenuDidEndTrackingNotification" object:nil queue:nil usingBlock:^(NSNotification *n) {
        (void)n; if (!pthread_main_np()) return;
        mgLeave(&mgNotifDepth);
    }];
    }
    mgNotif = 1;
    mgLoopHooked = mgHookLoop() == 1;
    atomic_store(&mgState, 2);
    mgLog("armed r3 pid=%d notif=%d loop=%d cg=%d displays=%d relink_gap_ms=%llu", (int)mgPid, mgNotif, mgLoopHooked, mgWinList != NULL, mgDispList != NULL, (unsigned long long)mgRelinkGap);
    return 2;
}

// Starea, pentru probe: [0] stare [1] notificări de început [2] intrări în buclă [3] verificări [4] sesiuni fără fereastră
// [5] intervenții pas 1 [6] pas 2 [7] renunțări [8] sesiuni închise [9] WindowServer indisponibil [10] bucla agățată [11] ferestre văzute
// r2: [12] refaceri pornite [13] refaceri cu aplicația înapoi în față [14] refaceri fără revenire [15] ferestre de meniu dispărute
GG_PUBLIC unsigned gg_hao_menuguard_stats(unsigned *out, unsigned n) {
    unsigned v[16] = { (unsigned)atomic_load(&mgState), atomic_load(&mgBegins), atomic_load(&mgLoops), atomic_load(&mgChecks), atomic_load(&mgInvis),
                       atomic_load(&mgCancel1), atomic_load(&mgCancel2), atomic_load(&mgGiveUp), atomic_load(&mgEnded), atomic_load(&mgCgFail),
                       (unsigned)mgLoopHooked, atomic_load(&mgSeen), atomic_load(&mgRelinks), atomic_load(&mgRelinkBack), atomic_load(&mgRelinkNoBack),
                       atomic_load(&mgVanish) };
    for (unsigned i = 0; out && i < n && i < 16; i++) out[i] = v[i];
    return 16;
}
