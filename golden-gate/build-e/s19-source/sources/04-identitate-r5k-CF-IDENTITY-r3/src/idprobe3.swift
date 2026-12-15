// GG-CFID sonda de identitate 3 r2 (15.12.2026) — GG-ISS-010 / ISS-009 / ISS-011. Program arm64 mic, rulat sub lansatoarele HAO de test
// (copii identice ale lui /usr/libexec/hao: hao-sj cu identitatea instalată r5j, hao-sk cu candidatul r5k). Nu scrie nimic: arată ce vede CoreFoundation (Bundle.main, _CFProcessPath,
// numele procesului) față de drumul programului, plus argumentele așa cum le dau CommandLine și ProcessInfo (informativ). Nu scrie pe disc.
import Foundation
import Darwin

func p(_ k: String, _ v: String) { print("IDSONDA3 \(k)=\(v)") }
let def = UnsafeMutableRawPointer(bitPattern: -2)
var buf = [CChar](repeating: 0, count: 4096); var sz = UInt32(buf.count)
let g = _NSGetExecutablePath(&buf, &sz) == 0 ? String(cString: buf) : "eroare"
p("G_NSGetExecutablePath", g)
p("issetugid", String(issetugid()))
typealias RF = @convention(c) () -> Bool
if let s = dlsym(def, "dyld_process_is_restricted") { p("dyld_process_is_restricted", String(unsafeBitCast(s, to: RF.self)())) }
typealias CSOPS = @convention(c) (pid_t, UInt32, UnsafeMutableRawPointer?, Int) -> Int32
if let s = dlsym(def, "csops") {
    var fl: UInt32 = 0
    let r = withUnsafeMutablePointer(to: &fl) { unsafeBitCast(s, to: CSOPS.self)(getpid(), 0, UnsafeMutableRawPointer($0), 4) }
    p("csflags", r == 0 ? "0x" + String(fl, radix: 16) : "eroare")
}
p("N_Bundle.main.executablePath", Bundle.main.executablePath ?? "nil")
p("N_Bundle.main.bundlePath", Bundle.main.bundlePath)
if let u = CFBundleCopyExecutableURL(CFBundleGetMainBundle()) { p("N_CFBundleCopyExecutableURL", (u as URL).path) } else { p("N_CFBundleCopyExecutableURL", "nil") }
typealias PF = @convention(c) () -> UnsafePointer<CChar>?
if let s = dlsym(def, "_CFProcessPath") { p("N__CFProcessPath", unsafeBitCast(s, to: PF.self)().map { String(cString: $0) } ?? "nil") }
p("A_processName", ProcessInfo.processInfo.processName)
let ca = CommandLine.arguments, pa = ProcessInfo.processInfo.arguments
p("A_CommandLine.count", String(ca.count)); p("A_CommandLine.arguments0", ca.first ?? "nil")
p("A_ProcessInfo.count", String(pa.count)); p("A_ProcessInfo.arguments0", pa.first ?? "nil")
p("A_ProcessInfo.restul_la_fel", pa.dropFirst().elementsEqual(ca.dropFirst()) ? "da" : "nu")
let exe = Bundle.main.executablePath ?? ""
let name = (g as NSString).lastPathComponent
p("VERDICT", exe == g && ProcessInfo.processInfo.processName == name ? "LA_FEL (Bundle.main și numele = programul)" : "DIFERIT (Bundle.main=\(exe) nume=\(ProcessInfo.processInfo.processName) oaspete=\(g))")
if CommandLine.arguments.count > 1 && CommandLine.arguments[1] == "dorm" { sleep(4) }  // doar ca să se poată vedea din afară ce biblioteci are procesul
print("IDSONDA3 SFARSIT")
