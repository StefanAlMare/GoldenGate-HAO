// GG-METAL-KEPLER-R1 — catalog of the K1 probe (loaded only after the graphics boundary).
// The rendering and pixel counting are those of Catalog.swift / Measure.swift of the E A/B (04.12):
// same private glyph bundle, same symbols, 64 x 64, scale 1, alpha > 0 counted. No NSApplication.
import AppKit
import Darwin
import Foundation
import Metal
import SwiftUI

// gg_k1_oracle / gg_k1_archive come from K1Oracle.m through the bridging header K1Oracle.h.

@MainActor func inspect<V: View>(_ name: String, _ view: V) -> Int {
    let renderer = ImageRenderer(content: view)
    renderer.scale = 1
    renderer.proposedSize = ProposedViewSize(width: 64, height: 64)
    guard let image = renderer.cgImage else { print("GG_IMAGE \(name) NIL"); return -1 }
    let w = image.width, h = image.height
    guard w == 64 && h == 64 else { print("GG_IMAGE \(name) invalid_dimensions \(w)x\(h)"); return -1 }
    guard let c = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4,
        space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.byteOrder32Big.rawValue)
    else { print("GG_IMAGE \(name) NIL"); return -1 }
    c.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))
    guard let b = c.data?.assumingMemoryBound(to: UInt8.self) else { print("GG_IMAGE \(name) NIL"); return -1 }
    let count = (0..<(w * h)).reduce(0) { $0 + (b[$1 * 4 + 3] > 0 ? 1 : 0) }
    print("GG_IMAGE \(name) \(w)x\(h) alpha=\(count)")
    return count
}

@MainActor func finderIcon() -> Int {
    let name = "Finder-AppKit", path = "/System/Library/CoreServices/Finder.app"
    guard FileManager.default.fileExists(atPath: path) else { print("GG_IMAGE \(name) MISSING"); return -1 }
    let icon = NSWorkspace.shared.icon(forFile: path)
    let side = 64
    var rect = NSRect(x: 0, y: 0, width: side, height: side)
    guard let image = icon.cgImage(forProposedRect: &rect, context: nil, hints: nil),
          let ctx = CGContext(data: nil, width: side, height: side, bitsPerComponent: 8, bytesPerRow: side * 4,
            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.byteOrder32Big.rawValue),
          let bytes = ctx.data?.assumingMemoryBound(to: UInt8.self) else { print("GG_IMAGE \(name) NIL"); return -1 }
    ctx.draw(image, in: CGRect(x: 0, y: 0, width: side, height: side))
    let count = (0..<(side * side)).reduce(0) { $0 + (bytes[$1 * 4 + 3] > 0 ? 1 : 0) }
    print("GG_IMAGE \(name) 64x64 alpha=\(count)")
    return count
}

@MainActor func catalogRun(_ oraclePath: String) -> Int32 {
    let devices = MTLCopyAllDevices()
    for d in devices { print("GG_K1_GPU id=\(d.registryID) name=\(d.name) class=\(String(cString: object_getClassName(d as AnyObject)))") }
    if let def = MTLCreateSystemDefaultDevice() { print("GG_K1_DEFAULT id=\(def.registryID) name=\(def.name)") } else { print("GG_K1_DEFAULT none") }
    let bundles = ["/System/Library/PrivateFrameworks/SFSymbols.framework/Versions/A/Resources/CoreGlyphsPrivate.bundle",
                   "/System/Library/CoreServices/CoreGlyphsPrivate.bundle"]
    guard let b = bundles.lazy.compactMap({ Bundle(path: $0) }).first else { print("GG_K1_INCOMPLETE reason=private_bundle"); return 2 }
    var symbols: [String: Int] = [:]
    for phase in ["first", "second"] {
        for name in ["bluetooth", "wifi.rounded"] {
            let sw = inspect("\(phase)-swiftui-\(name)", Image(name, bundle: b).font(.system(size: 32)).foregroundStyle(Color.white).frame(width: 64, height: 64))
            symbols["\(phase)-\(name)"] = sw
            if let img = b.image(forResource: NSImage.Name(name)) {
                _ = inspect("\(phase)-appkit-\(name)", Image(nsImage: img).resizable().scaledToFit().frame(width: 32, height: 32).frame(width: 64, height: 64))
            }
        }
    }
    let solid = inspect("solid", Rectangle().fill(Color.white).frame(width: 64, height: 64))
    let finder = finderIcon()
    print("GG_K1_SYMBOLS bluetooth=\(symbols["first-bluetooth"] ?? -1),\(symbols["second-bluetooth"] ?? -1) wifi=\(symbols["first-wifi.rounded"] ?? -1),\(symbols["second-wifi.rounded"] ?? -1) solid=\(solid) finder=\(finder)")
    for d in devices {
        let tag = d.name.contains("GT 650M") ? "nvidia" : (d.name.contains("Intel") ? "intel" : "other")
        let o = oraclePath.withCString { gg_k1_oracle($0, d) }
        print("GG_K1_ORACLE gpu=\(tag) correct_runs=\(o)/4")
        let a = gg_k1_archive(d)
        print("GG_K1_ARCHIVE gpu=\(tag) result=\(a)")
    }
    gg_k1_owners()
    return solid == 4096 && finder > 0 ? 0 : 1
}

@_cdecl("gg_k1_catalog_run")
public func gg_k1_catalog_run(_ path: UnsafePointer<CChar>) -> Int32 {
    let p = String(cString: path)
    return MainActor.assumeIsolated { catalogRun(p) }
}
