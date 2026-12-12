import AppKit
final class D: NSObject, NSApplicationDelegate {
  var w: NSWindow!
  func applicationDidFinishLaunching(_ n: Notification) {
    w = NSWindow(contentRect: NSRect(x: 200, y: 200, width: 360, height: 160), styleMask: [.titled, .closable], backing: .buffered, defer: false)
    w.title = "GG-C2-57"; let t = NSTextField(labelWithString: "Golden Gate · Core 2 · AppKit"); t.frame = NSRect(x: 20, y: 60, width: 320, height: 30)
    w.contentView?.addSubview(t); w.makeKeyAndOrderFront(nil)
    DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
      let ok = self.w.isVisible && self.w.contentView?.subviews.count == 1
      try? "OK_GG app fereastră=\(ok) arch=\(MemoryLayout<Int>.size == 8 ? (ProcessInfo.processInfo.machineHardwareName) : "?")".write(toFile: "/tmp/ggapp-\(NSUserName()).ok", atomically: true, encoding: .utf8)
      NSApp.terminate(nil) } }
}
extension ProcessInfo { var machineHardwareName: String { var u = utsname(); uname(&u); return withUnsafePointer(to: &u.machine) { $0.withMemoryRebound(to: CChar.self, capacity: 256) { String(cString: $0) } } } }
let a = NSApplication.shared; let d = D(); a.delegate = d; a.setActivationPolicy(.regular); a.run()
