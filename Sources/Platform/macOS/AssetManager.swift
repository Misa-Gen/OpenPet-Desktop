import AppKit

final class AssetManager {
  struct Sprite {
    let image: NSImage
    let rep: NSBitmapImageRep
    init(_ url: URL) throws {
      guard let r = NSBitmapImageRep(data: try Data(contentsOf: url)), let cg = r.cgImage else {
        throw CocoaError(.fileReadCorruptFile)
      }
      rep = r
      image = NSImage(cgImage: cg, size: NSSize(width: cg.width, height: cg.height))
    }
    func covers(_ point: NSPoint, rect: NSRect, mirror: Bool) -> Bool {
      guard rect.contains(point) else { return false }
      let x = min(
        rep.pixelsWide - 1, Int((point.x - rect.minX) / rect.width * Double(rep.pixelsWide)))
      let y = min(
        rep.pixelsHigh - 1, Int((rect.maxY - point.y) / rect.height * Double(rep.pixelsHigh)))
      return (rep.colorAt(x: mirror ? rep.pixelsWide - 1 - x : x, y: y)?.alphaComponent ?? 0) > 0.07
    }
  }
  let frames: [String: [Sprite]]
  let parts: [Sprite]
  init(pack: Pack, root: URL) throws {
    frames = try pack.clips.mapValues { list in
      try list.map { try Sprite(root.appendingPathComponent($0.file)) }
    }
    parts = try (pack.rig?.layers ?? []).map { try Sprite(root.appendingPathComponent($0.file)) }
  }
}
