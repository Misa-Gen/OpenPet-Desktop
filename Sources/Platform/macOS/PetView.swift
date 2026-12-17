import AppKit
import QuartzCore

final class PetView: NSView {
  let engine: PetEngine
  let art: AssetManager
  var onMenu: (() -> NSMenu)?
  var menuOpen = false
  private var pointer = PointerResponse()
  private var press: NSPoint?
  private var origin = NSPoint.zero
  private var lastPoint = NSPoint.zero
  private var lastTime = 0.0
  private var stopTimer: (() -> Void)?
  private var displayed = ("idle", 0)
  private var previous: AssetManager.Sprite?
  private var wasWest = false, flip = false
  private var switched = 0.0, mix = 1.0
  private var stamp = 0.0
  private var lastAction = ""
  private var bubble = ""
  private var until = 0.0
  private var config: PetConfig { engine.config }
  private var now: Double { ProcessInfo.processInfo.systemUptime }
  private var rigging: Bool { engine.action == "walk" && engine.pack.rig != nil && !engine.paused }
  private var sprite: AssetManager.Sprite { art.frames[displayed.0]![displayed.1] }
  override var isOpaque: Bool { false }
  override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
  override func shouldDelayWindowOrdering(for event: NSEvent) -> Bool { true }

  init(engine: PetEngine, art: AssetManager, size: NSSize) {
    self.engine = engine
    self.art = art
    super.init(frame: NSRect(origin: .zero, size: size))
    wantsLayer = true
    layerContentsRedrawPolicy = .onSetNeedsDisplay
    setAccessibilityElement(true)
    setAccessibilityLabel(engine.config.pet.name)
    setAccessibilityRole(.image)
  }
  required init?(coder: NSCoder) { fatalError() }
  func say(_ text: String) {
    bubble = text
    until = now + max(1.5, min(6, Double(text.count) / 5))
  }
  func resume() {
    guard stopTimer == nil else { return }
    engine.reset(now)
    tick()
    let fps = config.animation.renderFPS
    if #available(macOS 14.0, *), fps >= 30 {
      let link = displayLink(target: self, selector: #selector(refresh(_:)))
      link.preferredFrameRateRange = CAFrameRateRange(
        minimum: Float(fps), maximum: Float(fps), preferred: Float(fps))
      link.add(to: .main, forMode: .common)
      stopTimer = { link.invalidate() }
    } else {
      let clock = Timer(timeInterval: 1 / Double(fps), repeats: true) { [weak self] _ in
        self?.tick()
      }
      RunLoop.main.add(clock, forMode: .common)
      stopTimer = { clock.invalidate() }
    }
  }
  @objc private func refresh(_ link: AnyObject) { tick() }
  func pause() {
    stopTimer?()
    stopTimer = nil
    press = nil
    pointer = PointerResponse()
    engine.reset(now)
    previous = nil
    bubble = ""
  }

  private func hitPet(_ point: NSPoint, time: Double) -> Bool {
    let rect = canvas(time)
    guard rigging, let rig = engine.pack.rig else {
      return sprite.covers(point, rect: rect, mirror: flip)
    }
    let angles = rig.angles(distance: engine.distance)
    let x = flip ? rect.midX * 2 - point.x : point.x
    for (i, layer) in rig.layers.enumerated() {
      let px = rect.minX + layer.pivot[0] * rect.width / config.animation.frameWidth
      let py = rect.maxY - layer.pivot[1] * rect.height / config.animation.frameHeight
      let dx = x - px
      let dy = point.y - py
      let co = cos(angles[i])
      let si = sin(angles[i])
      let local = NSPoint(x: px + dx * co + dy * si, y: py + dy * co - dx * si)
      if art.parts[i].covers(local, rect: rect, mirror: false) { return true }
    }
    return false
  }
  private func canvas(_ time: Double) -> NSRect {
    let a = config.animation
    let headroom = min(bounds.height * 0.20, a.jumpHeight * config.window.scale)
    let scale = min(bounds.width / a.frameWidth, (bounds.height - headroom) / a.frameHeight)
    let w = a.frameWidth * scale
    let h = a.frameHeight * scale
    let breath =
      ["sleep", "idle"].contains(engine.action)
      ? (1 - cos(time * 2 * Double.pi / config.sleep.breathingPeriodSeconds)) / 2 * a.breathingDepth
      : 0
    let foot = max(0, bounds.height - h - headroom) * 0.12
    let dy = min(max(0, bounds.height - h - foot), engine.lift(time) * config.window.scale)
    return NSRect(
      x: (bounds.width - w) * a.anchor.x, y: foot - h * breath * (1 - a.anchor.y) + dy,
      width: w, height: h * (1 + breath))
  }
  func tick() {
    guard let window, !menuOpen else { return }
    let t = now
    let local = convert(window.mouseLocationOutsideOfEventStream, from: nil)
    let hit = hitPet(local, time: t)
    if press == nil {
      if window.ignoresMouseEvents == hit { window.ignoresMouseEvents = !hit }
      let dx = local.x - bounds.midX
      let nearby = hypot(dx, local.y - bounds.midY) < config.interaction.cursorRange
      if engine.action == "idle" && config.interaction.followCursor && engine.interactive && nearby
      {
        engine.west = dx < 0
      }
      pointer.update(
        now: t, over: hit, nearby: nearby, engine: engine, roll: Double.random(in: 0..<1))
      engine.tick(t, allowAuto: !hit)
    }
    let next = engine.sample(t)
    let oldMix = mix
    if next.0 != displayed.0 {
      previous = sprite
      switched = t
      wasWest = flip
    }
    let duration = config.animation.transitionDurationMs / 1000
    mix = duration > 0 ? AnimationPlayer.smooth((t - switched) / duration) : 1
    if mix >= 1 { previous = nil }
    let mirrored = engine.west && config.actions[engine.action]?.mirrorLeft == true
    let changed =
      displayed != next || flip != mirrored || oldMix != mix || lastAction != engine.action
    lastAction = engine.action
    displayed = next
    flip = mirrored
    let breath = ["idle", "sleep"].contains(engine.action) && config.animation.breathingDepth > 0
    if changed || rigging || !bubble.isEmpty || engine.lift(t) > 0
      || (breath && t - stamp >= 1.0 / 24)
    {
      stamp = t
      if t >= until { bubble = "" }
      needsDisplay = true
    }
  }

  override func draw(_ dirtyRect: NSRect) {
    guard let cg = NSGraphicsContext.current?.cgContext else { return }
    cg.clear(dirtyRect)
    cg.interpolationQuality = .high
    let rect = canvas(stamp)
    func drawSprite(
      _ s: AssetManager.Sprite, _ west: Bool, _ opacity: Double, _ rotation: Double = 0,
      _ pivot: [Double] = []
    ) {
      cg.saveGState()
      if west {
        cg.translateBy(x: rect.midX * 2, y: 0)
        cg.scaleBy(x: -1, y: 1)
      }
      if !pivot.isEmpty {
        let x = rect.minX + pivot[0] * rect.width / config.animation.frameWidth
        let y = rect.maxY - pivot[1] * rect.height / config.animation.frameHeight
        cg.translateBy(x: x, y: y)
        cg.rotate(by: rotation)
        cg.translateBy(x: -x, y: -y)
      }
      s.image.draw(in: rect, from: .zero, operation: .sourceOver, fraction: opacity)
      cg.restoreGState()
    }
    if rigging, let rig = engine.pack.rig {
      let angles = rig.angles(distance: engine.distance)
      for (i, layer) in rig.layers.enumerated() {
        drawSprite(art.parts[i], flip, 1, angles[i], layer.pivot)
      }
    } else {
      if let previous { drawSprite(previous, wasWest, 1 - mix) }
      drawSprite(sprite, flip, mix)
    }
    if !bubble.isEmpty {
      let box = NSRect(x: 3, y: bounds.height - 29, width: bounds.width - 6, height: 26)
      NSColor.windowBackgroundColor.withAlphaComponent(0.95).setFill()
      NSBezierPath(roundedRect: box, xRadius: 12, yRadius: 12).fill()
      let style = NSMutableParagraphStyle()
      style.alignment = .center
      style.lineBreakMode = .byTruncatingTail
      (bubble as NSString).draw(
        in: box.insetBy(dx: 6, dy: 5),
        withAttributes: [
          .font: NSFont.systemFont(ofSize: 12), .paragraphStyle: style,
          .foregroundColor: NSColor.labelColor,
        ])
    }
  }
  private func point(_ e: NSEvent) -> NSPoint {
    e.window?.convertPoint(toScreen: e.locationInWindow) ?? NSEvent.mouseLocation
  }
  override func mouseDown(with event: NSEvent) {
    if event.modifierFlags.contains(.control) {
      rightMouseDown(with: event)
      return
    }
    NSApp.preventWindowOrdering()
    engine.reset(now)
    press = point(event)
    lastPoint = point(event)
    lastTime = now
    origin = window?.frame.origin ?? .zero
  }
  override func mouseDragged(with event: NSEvent) {
    guard let press, let window else { return }
    let p = point(event)
    let t = now
    let dx = p.x - press.x
    let dy = p.y - press.y
    guard engine.dragging || hypot(dx, dy) > 3 else { return }
    let change = p.x - lastPoint.x
    let speed = abs(change) / max(0.001, t - lastTime)
    let lifted =
      engine.interactive && dy > 12 && abs(dx) < dy * 0.8 && engine.allowed.contains("lift")
    let key =
      lifted
      ? "lift" : (speed > config.movement.dragRunThreshold ? config.interaction.drag : "walk")
    engine.drag(key, west: change == 0 ? engine.west : change < 0, at: t)
    engine.distance += abs(change)
    lastPoint = p
    lastTime = t
    window.setFrameOrigin(NSPoint(x: origin.x + dx, y: origin.y + dy))
  }
  override func mouseUp(with event: NSEvent) {
    guard press != nil else { return }
    press = nil
    let moved = engine.dragging
    engine.reset(now)
    if moved {
      engine.host?.arrived(bed: engine.favorite)
    } else if event.clickCount == 2 {
      engine.perform(config.interaction.doubleClick, at: now)
    }
    tick()
  }
  override func rightMouseDown(with event: NSEvent) {
    if let menu = onMenu?() { NSMenu.popUpContextMenu(menu, with: event, for: self) }
  }
}
