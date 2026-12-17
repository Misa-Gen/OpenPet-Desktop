import AppKit

let base = URL(fileURLWithPath: CommandLine.arguments[1])
let input = base.appendingPathComponent("Wrapped/Contents/Resources/icon.png")
guard let image = NSBitmapImageRep(data: try Data(contentsOf: input))?.cgImage else { exit(1) }
for side in [16, 32, 128, 256, 512] {
  for scale in [1, 2] {
    let n = side * scale
    let c = CGContext(
      data: nil, width: n, height: n, bitsPerComponent: 8, bytesPerRow: 0,
      space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    let s = Double(n)
    let factor = s / Double(max(image.width, image.height))
    let w = Double(image.width) * factor
    let h = Double(image.height) * factor
    c.interpolationQuality = .high
    c.draw(image, in: CGRect(x: (s - w) / 2, y: (s - h) / 2, width: w, height: h))
    let suffix = scale == 1 ? "" : "@2x"
    let file = "OpenPet.iconset/icon_\(side)x\(side)\(suffix).png"
    let rep = NSBitmapImageRep(cgImage: c.makeImage()!)
    try rep.representation(using: .png, properties: [:])!.write(
      to: base.appendingPathComponent(file))
  }
}
