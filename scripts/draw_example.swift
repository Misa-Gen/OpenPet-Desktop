// Original Sunbeam artwork · CC0. Run from the repository root on macOS.
import AppKit

let root = URL(fileURLWithPath: "examples/default-pet/assets", isDirectory: true)
let ink = 0x4D2D31
let coat = 0xFFAD55
let light = 0xFFE3A3
let cream = 0xFFF6DA
let shadow = 0xD97736
let coral = 0xFF846E
let teal = 0x119D94
var g: CGContext!
func color(_ n: Int) -> CGColor {
  CGColor(
    red: CGFloat(n >> 16) / 255, green: CGFloat((n >> 8) & 255) / 255, blue: CGFloat(n & 255) / 255,
    alpha: 1)
}
func path(_ points: [Double], _ fill: Int?, _ line: Int = ink, _ width: Double = 3) {
  g.beginPath()
  g.move(to: CGPoint(x: points[0], y: points[1]))
  for i in stride(from: 2, to: points.count, by: 6) {
    g.addCurve(
      to: CGPoint(x: points[i + 4], y: points[i + 5]),
      control1: CGPoint(x: points[i], y: points[i + 1]),
      control2: CGPoint(x: points[i + 2], y: points[i + 3]))
  }
  g.setStrokeColor(color(line))
  g.setLineWidth(width)
  if let fill {
    g.closePath()
    g.setFillColor(color(fill))
    g.drawPath(using: .fillStroke)
  } else {
    g.strokePath()
  }
}
func oval(_ x: Double, _ y: Double, _ w: Double, _ h: Double, _ fill: Int, _ border: Double = 0) {
  g.addEllipse(in: CGRect(x: x - w, y: y - h, width: w * 2, height: h * 2))
  g.setLineWidth(border)
  g.setFillColor(color(fill))
  g.setStrokeColor(color(ink))
  g.drawPath(using: border > 0 ? .fillStroke : .fill)
}
func begin() {
  g = CGContext(
    data: nil, width: 384, height: 416, bitsPerComponent: 8, bytesPerRow: 0,
    space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
  g.scaleBy(x: 2, y: -2)
  g.translateBy(x: 0, y: -208)
  g.setLineCap(.round)
  g.setLineJoin(.round)
}
func save(_ file: String) throws {
  let url = root.appendingPathComponent(file)
  try FileManager.default.createDirectory(
    at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
  let rep = NSBitmapImageRep(cgImage: g.makeImage()!)
  // Keep the PNG pixels and colour information, omit ancillary metadata.
  let png = rep.representation(using: .png, properties: [:])!
  var output = Data(png.prefix(8))
  var i = 8
  while i + 12 <= png.count {
    let size = png[i..<i + 4].reduce(0) { $0 * 256 + Int($1) }
    let tag = String(decoding: png[i + 4..<i + 8], as: UTF8.self)
    let end = i + 12 + size
    if ["IHDR", "IDAT", "IEND", "PLTE", "tRNS", "sRGB", "gAMA", "cHRM"].contains(tag) {
      output.append(png[i..<end])
    }
    i = end
  }
  try output.write(to: url)
}
func head(
  _ action: String, _ t: Double, _ x: Double, _ y: Double, _ scale: Double, _ angle: Double = 0
) {
  g.saveGState()
  defer { g.restoreGState() }
  g.translateBy(x: x, y: y)
  g.rotate(by: angle)
  g.scaleBy(x: scale, y: scale)
  let s = sin(t * .pi)
  let blink = action == "idle" ? max(0, 1 - abs(t - 0.55) * 13) : 0
  let shut = ["sleep", "happy", "petting", "stretch", "groom", "yawn"].contains(action)
  for d in [-1.0, 1.0] {
    g.saveGState()
    g.scaleBy(x: d, y: 1)
    g.translateBy(x: 36, y: -24)
    g.rotate(
      by: action == "sad"
        ? 0.69 * s : (d > 0 && action == "idle" ? 0.17 * max(0, 1 - abs(t - 0.26) * 12) : 0))
    path(
      [-21, -9, -18, -14, 4, -39, 12, -34, 20, -28, 19, -3, 17, 17, 3, 14, -13, 5, -21, -9], coat)
    path(
      [-9, -8, -2, -16, 5, -24, 9, -23, 12, -18, 12, -1, 10, 5, 3, 0, -4, -5, -9, -8], coral, coral,
      1)
    g.restoreGState()
  }
  path(
    [-55, -13, -52, -54, 49, -55, 55, -13, 68, 20, 48, 40, 0, 40, -48, 40, -68, 20, -55, -13], coat)
  path(
    [
      -55, 5, -49, 0, -27, 8, -14, -4, -7, -11, -6, -26, 0, -27, 7, -26, 7, -11, 15, -4, 25, 6, 45,
      1, 55, 5, 57, 27, 32, 37, 0, 37, -37, 37, -55, 24, -55, 5,
    ], cream, cream, 1)
  for d in [-1.0, 1.0] {
    g.saveGState()
    g.scaleBy(x: d, y: 1)
    path([13, -36, 15, -24, 22, -22, 21, -34], nil, shadow, 4)
    path([53, -10, 48, -8, 44, -8, 42, -8], nil, shadow, 4)
    oval(34, 13, 8, 4, 0xFFB08B)
    if shut || blink > 0.86 {
      path(
        [
          14, 6, 18, shut && action == "sleep" ? 11 : -2, 26, shut && action == "sleep" ? 11 : -2,
          30, 6,
        ], nil, ink, 3.6)
    } else {
      let k = 1 - blink
      oval(22, 3, 7.5, 10 * k, ink)
      oval(20, 3 - 4 * k, 2.7, 3 * k, 0xFFFFFF)
      oval(24, 3 + 4 * k, 1.6, 1.6 * k, light)
    }
    path([44, 12, 50, 11, 55, 10, 63, 10], nil, ink, 1.8)
    path([43, 18, 51, 18, 55, 20, 59, 21], nil, ink, 1.6)
    path([0, 14, 1, 18, 6, 20, 10, 15], nil, ink, 2.4)
    g.restoreGState()
  }
  if action == "yawn" || action == "happy" {
    oval(0, 19 + 3 * s, 6 * s, 9 * s, ink)
    oval(0, 20 + 6 * s, 4 * s, 3 * s, coral)
  }
  path([-4, 10, -4, 8, 4, 8, 4, 10, 4, 14, -2, 17, -4, 10], coral, ink, 1.9)
}
func tail(_ x: Double, _ y: Double, _ tilt: Double) {
  g.saveGState()
  g.translateBy(x: x, y: y)
  g.rotate(by: tilt)
  let curve = [0.0, 0, -30, 4, -46, -13, -37, -34, -33, -45, -18, -39, -24, -28]
  path(curve, nil, ink, 20)
  path(curve, nil, coat, 14)
  path([-37, -34, -33, -45, -18, -39, -24, -28], nil, cream, 13)
  path([-37, -20, -35, -20, -32, -21, -30, -21], nil, shadow, 4)
  g.restoreGState()
}
func scarf(_ x: Double, _ y: Double, _ k: Double) {
  oval(x, y, 34 * k, 9 * k, teal, 2.6)
  oval(x + 3 * k, y + 7 * k, 6 * k, 6 * k, 0xFFCF48, 2)
  oval(x + 3 * k, y + 9 * k, 1.6, 1.6, ink)
}
func step(_ action: String, _ t: Double, _ layer: String? = nil) {
  let fast = action == "run" || action == "pounce"
  let q = t * 2 * Double.pi
  let bob = layer != nil ? 0 : (fast ? -6 + 6 * cos(2 * q) : 1.5 * cos(2 * q))
  func leg(_ fore: Bool, _ far: Bool) {
    let p = (t + (far ? 0.5 : 0) + (fore ? 0 : 0.215)).truncatingRemainder(dividingBy: 1)
    let u = max(0, (p - 0.62) / 0.38)
    let shift = layer != nil ? 0 : (fast ? 25 : 20) * (0.31 - p + u * u * (3 - 2 * u)) / 0.31
    let rootX = fore ? 122.0 : 66.0
    let x = rootX + shift
    let y = layer != nil ? 177 : 177 - (fast ? 17 : 12) * sin(.pi * u)
    let pts = [rootX, 140, rootX + (fore ? -6 : 10), 162 + bob, x - 5, y - 8, x, y]
    path(pts, nil, ink, 20)
    path(pts, nil, far ? shadow : coat, 14)
    oval(x + 2, y, 9, 7, far ? light : cream, 2.6)
  }
  if layer == nil || layer == "farHind" { leg(false, true) }
  if layer == nil || layer == "farFront" { leg(true, true) }
  if layer == nil || layer == "tail" { tail(55, 133 + bob, 0.13 * sin(q)) }
  if layer == nil || layer == "body" {
    oval(94, 134 + bob, 54, 29, coat, 3)
    oval(103, 147 + bob, 34, 12, cream)
    scarf(133, 133 + bob, 0.82)
    head(action, t, 138, 104 + bob, 0.73)
  }
  if layer == nil || layer == "hind" { leg(false, false) }
  if layer == nil || layer == "front" { leg(true, false) }
}
func sitting(_ a: String, _ t: Double) {
  let k = sin(.pi * t)
  let q = 2 * t * Double.pi
  let down = a == "sleep" ? 48.0 : (a == "stretch" ? 32 * k : (a == "peek" ? 42 * k : 0))
  let x = 100.0 + (a == "look" ? 13 * k : 0)
  let y = 90.0 + down + (a == "idle" ? 1.5 * cos(q) : 0)
  if a == "roll" {
    g.translateBy(x: 96, y: 118)
    g.rotate(by: q)
    g.scaleBy(x: 1 - 0.15 * k, y: 1 - 0.15 * k)
    g.translateBy(x: -96, y: -118)
  }
  tail(71, 166, (a == "tail" ? 0.43 : 0.08) * sin(q))
  oval(100, 143 + down * 0.42, 41 + down * 0.34, 39 - down * 0.41, coat, 3)
  oval(99, 151 + down * 0.28, 26, 28 - down * 0.38, cream)
  for d in [-1.0, 1.0] {
    oval(100 + 31 * d, 174, 14, 10, light, 2.8)
    let pat = (a == "knead" ? 4 * (1 + d * sin(2 * q)) : 0)
    oval(100 + 14 * d, 176 - pat, 12, 9, cream, 2.8)
  }
  if down < 32 { scarf(100, 128 + down, 1) }
  let tilt = ["tilt", "curious", "petting"].contains(a) ? 0.24 * k : (a == "groom" ? -0.17 * k : 0)
  head(a, t, x, y + (a == "wake" ? 46 * (1 - t) : 0), 1, tilt)
  if ["wave", "groom", "curious"].contains(a) {
    let px = a == "groom" ? 74.0 : 146 + 12 * sin(2 * q) * k
    let py = 165 - 58 * k
    path([120, 154, 144, 155, px, py + 10, px, py], nil, ink, 21)
    path([120, 154, 144, 155, px, py + 10, px, py], nil, coat, 15)
    oval(px, py, 12, 13, cream, 2.5)
    oval(px, py + 1, 5, 4, coral)
  }
  if ["happy", "petting"].contains(a) {
    g.translateBy(x: 161, y: 57 - 24 * k)
    g.scaleBy(x: k + 0.04, y: k + 0.04)
    path([0, 12, -28, -6, -7, -18, 0, -7, 7, -18, 28, -6, 0, 12], 0xF8586B, ink, 2)
  }
}
for (a, count) in [
  "idle": 18, "walk": 16, "run": 12, "sleep": 1, "wake": 10, "stretch": 15, "yawn": 14, "groom": 16,
  "tail": 16, "roll": 18, "wave": 16, "happy": 12, "petting": 12, "pounce": 10, "curious": 12,
  "look": 9, "tilt": 10, "sad": 10, "knead": 16, "peek": 15,
] {
  let dir =
    ["idle", "walk", "run", "sleep", "wake", "stretch", "yawn", "groom", "tail", "roll"].contains(a)
    ? a : "interact/" + a
  for i in 0..<count {
    begin()
    let t =
      Double(i)
      / Double(["idle", "walk", "run", "tail", "knead"].contains(a) ? count : max(1, count - 1))
    if ["walk", "run", "pounce"].contains(a) { step(a, t) } else { sitting(a, t) }
    try save(dir + String(format: "/%03d.png", i))
  }
}
for layer in ["farHind", "farFront", "tail", "body", "hind", "front"] {
  begin()
  step("walk", 0, layer)
  try save("rig/" + layer + ".png")
}
