import Cocoa

// PitchMatch icon: piano strip + gold target band + blue pitch trace climbing to it.
let size: CGFloat = 1024
let img = NSImage(size: NSSize(width: size, height: size))
img.lockFocus()

// background: dark vertical gradient
let bg = NSGradient(starting: NSColor(red: 0.102, green: 0.129, blue: 0.161, alpha: 1),
                    ending: NSColor(red: 0.063, green: 0.078, blue: 0.094, alpha: 1))!
bg.draw(in: NSRect(x: 0, y: 0, width: size, height: size), angle: -90)

// piano strip (within maskable safe zone: y 14%..30%)
let stripY = 0.14 * size, stripH = 0.16 * size
let stripX = 0.10 * size, stripW = 0.80 * size
let keyW = stripW / 5
for i in 0..<5 {
    let kx = stripX + CGFloat(i) * keyW
    NSColor(red: 0.875, green: 0.906, blue: 0.933, alpha: 1).setFill()
    NSBezierPath(roundedRect: NSRect(x: kx + 3, y: stripY, width: keyW - 6, height: stripH), xRadius: 6, yRadius: 6).fill()
}
// black keys: between whites 1-2, 2-3, 4-5
NSColor(red: 0.078, green: 0.102, blue: 0.129, alpha: 1).setFill()
for i in [0, 1, 3] {
    let bx = stripX + CGFloat(i + 1) * keyW - 0.03 * size
    NSBezierPath(rect: NSRect(x: bx, y: stripY + stripH * 0.42, width: 0.06 * size, height: stripH * 0.58)).fill()
}

// gold target band (y 62%..74%)
let bandRect = NSRect(x: 0.12 * size, y: 0.62 * size, width: 0.76 * size, height: 0.12 * size)
NSColor(red: 0.961, green: 0.773, blue: 0.259, alpha: 1).setFill()
NSBezierPath(roundedRect: bandRect, xRadius: 26, yRadius: 26).fill()
NSColor(red: 0.706, green: 0.545, blue: 0.145, alpha: 1).setStroke()
let bandBorder = NSBezierPath(roundedRect: bandRect.insetBy(dx: 3, dy: 3), xRadius: 24, yRadius: 24)
bandBorder.lineWidth = 6
bandBorder.stroke()

// blue pitch trace climbing into the band
let trace = NSBezierPath()
trace.lineWidth = 30
trace.lineCapStyle = .round
trace.lineJoinStyle = .round
let pts: [(CGFloat, CGFloat)] = [
    (0.16, 0.34), (0.28, 0.42), (0.40, 0.38), (0.52, 0.48), (0.64, 0.56), (0.76, 0.66), (0.82, 0.68)
]
trace.move(to: NSPoint(x: pts[0].0 * size, y: pts[0].1 * size))
for p in pts.dropFirst() { trace.line(to: NSPoint(x: p.0 * size, y: p.1 * size)) }
NSColor(red: 0.431, green: 0.757, blue: 1.0, alpha: 1).setStroke()
trace.stroke()

// arrival dot at trace end
NSColor(red: 0.431, green: 0.757, blue: 1.0, alpha: 1).setFill()
NSBezierPath(ovalIn: NSRect(x: 0.82 * size - 26, y: 0.68 * size - 26, width: 52, height: 52)).fill()

img.unlockFocus()
let tiff = img.tiffRepresentation!
let rep = NSBitmapImageRep(data: tiff)!
let png = rep.representation(using: .png, properties: [:])!
let out = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "/tmp/pitchmatch_icon.png"
try! png.write(to: URL(fileURLWithPath: out))
print("wrote \(out)")