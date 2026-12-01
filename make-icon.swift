// 生成 AppIcon.icns：白色圆角底 + SF Symbol computermouse 描边鼠标。
// 用法: swift make-icon.swift [输出路径，默认 ./Icon.icns]
import AppKit
import Foundation

let outPath = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "Icon.icns"
let iconset = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("MouseBattery.iconset")

try? FileManager.default.removeItem(at: iconset)
try FileManager.default.createDirectory(at: iconset, withIntermediateDirectories: true)

let sizes = [16, 32, 64, 128, 256, 512, 1024]

func render(_ px: Int) -> Data {
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px,
                               bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true,
                               isPlanar: false, colorSpaceName: .deviceRGB,
                               bytesPerRow: 0, bitsPerPixel: 0)!
    rep.size = NSSize(width: px, height: px)
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)

    let s = CGFloat(px)
    // Big Sur 图标网格：1024 画布里 824 的内容区，圆角 185
    let inset = s * 100 / 1024
    let rect = NSRect(x: inset, y: inset, width: s - inset * 2, height: s - inset * 2)
    let radius = s * 185 / 1024

    let bg = NSBezierPath(roundedRect: rect, xRadius: radius, yRadius: radius)
    let top = NSColor(srgbRed: 1, green: 1, blue: 1, alpha: 1)
    let bottom = NSColor(srgbRed: 0.93, green: 0.94, blue: 0.96, alpha: 1)
    NSGradient(starting: top, ending: bottom)?.draw(in: bg, angle: -90)

    // 细描边，深色桌面上也不至于糊成一块白
    NSColor(srgbRed: 0.78, green: 0.79, blue: 0.82, alpha: 1).setStroke()
    bg.lineWidth = max(1, s / 512)
    bg.stroke()

    let cfg = NSImage.SymbolConfiguration(pointSize: s * 0.46, weight: .regular)
    if let symbol = NSImage(systemSymbolName: "computermouse", accessibilityDescription: nil)?
        .withSymbolConfiguration(cfg) {
        let sz = symbol.size
        let scale = min((s * 0.52) / sz.width, (s * 0.52) / sz.height, 1.4)
        let drawSize = NSSize(width: sz.width * scale, height: sz.height * scale)
        let origin = NSPoint(x: (s - drawSize.width) / 2, y: (s - drawSize.height) / 2)
        symbol.draw(in: NSRect(origin: origin, size: drawSize))
    }

    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])!
}

let names: [(Int, String)] = [
    (16, "icon_16x16.png"), (32, "icon_16x16@2x.png"),
    (32, "icon_32x32.png"), (64, "icon_32x32@2x.png"),
    (128, "icon_128x128.png"), (256, "icon_128x128@2x.png"),
    (256, "icon_256x256.png"), (512, "icon_256x256@2x.png"),
    (512, "icon_512x512.png"), (1024, "icon_512x512@2x.png"),
]
for (px, name) in names {
    try render(px).write(to: iconset.appendingPathComponent(name))
}

let proc = Process()
proc.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
proc.arguments = ["-c", "icns", iconset.path, "-o", outPath]
try proc.run()
proc.waitUntilExit()
if proc.terminationStatus != 0 { exit(proc.terminationStatus) }
print("wrote \(outPath)")
