import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate, PetHost {
  var panel: PetPanel!
  var view: PetView!
  var engine: PetEngine!
  var preferences: Preferences!
  var status: NSStatusItem!
  var sound: NSSound?
  var config: PetConfig { engine.config }
  var now: Double { ProcessInfo.processInfo.systemUptime }

  func applicationDidFinishLaunching(_ notification: Notification) {
    do {
      guard let root = Bundle.main.resourceURL else { throw CocoaError(.fileNoSuchFile) }
      let pack = try ConfigLoader.load(root.appendingPathComponent("pack.json"))
      engine = PetEngine(pack)
      engine.host = self
      preferences = Preferences(config.pet.id)
      preferences.apply(engine)
      panel = PetPanel(config.window)
      panel.title = config.pet.name
      let art = try AssetManager(pack: pack, root: root)
      view = PetView(engine: engine, art: art, size: panel.frame.size)
      panel.contentView = view
      view.onMenu = { [weak self] in self?.menu() ?? NSMenu() }
      status = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
      if let button = status.button {
        button.image = NSImage(
          systemSymbolName: "pawprint.fill", accessibilityDescription: config.pet.name)
        button.image?.isTemplate = true
        if button.image == nil { button.title = config.pet.name }
        button.toolTip = [
          config.pet.name, config.pet.species, config.pet.breed, config.pet.description,
        ]
        .filter { !$0.isEmpty }.joined(separator: " · ")
      }
      if config.window.rememberPosition, let saved = preferences.store.string(forKey: "position") {
        panel.setFrameOrigin(NSPointFromString(saved))
      } else if let area = NSScreen.main?.visibleFrame {
        panel.setFrameOrigin(
          NSPoint(x: area.maxX - panel.frame.width - config.movement.edgeInset, y: area.minY))
      }
      show()
      status.menu = menu()
      #if TESTING
        DispatchQueue.main.async { runTests(self) }
      #endif
    } catch {
      #if TESTING
        fatalError(error.localizedDescription)
      #else
        let alert = NSAlert(error: error)
        alert.messageText = "OpenPet · 资源读取失败 / Unable to load resources"
        alert.runModal()
        NSApp.terminate(nil)
      #endif
    }
  }
  private var area: NSRect {
    let screen = panel.screen ?? NSScreen.main
    let bounds = screen?.visibleFrame ?? panel.frame
    let margin: CGFloat = config.movement.avoidScreenEdges ? config.movement.edgeInset : 0
    return bounds.insetBy(
      dx: min(margin, max(0, bounds.width - panel.frame.width) / 2),
      dy: min(margin, max(0, bounds.height - panel.frame.height) / 2))
  }
  var desktop: Desktop {
    let f = panel.frame
    let a = area
    return Desktop(
      x: f.minX, minX: a.minX, maxX: a.maxX - f.width,
      pointerX: NSEvent.mouseLocation.x - f.width / 2)
  }
  func move(to x: Double) {
    panel.setFrameOrigin(NSPoint(x: x.rounded(), y: panel.frame.minY))
  }
  func arrived(bed: Double?) {
    let f = panel.frame
    let a = area
    panel.setFrameOrigin(
      NSPoint(
        x: max(a.minX, min(a.maxX - f.width, f.minX)),
        y: max(a.minY, min(a.maxY - f.height, f.minY))))
    if config.window.rememberPosition {
      preferences.store.set(NSStringFromPoint(panel.frame.origin), forKey: "position")
    }
    if config.movement.rememberFavoriteSpot, let bed { preferences.store.set(bed, forKey: "bed") }
  }
  func activated(_ action: String) {
    if config.audio.enabled, let file = config.audio.sounds[action],
      let url = Bundle.main.resourceURL?.appendingPathComponent(file)
    {
      sound?.stop()
      sound = NSSound(contentsOf: url, byReference: false)
      sound?.volume = Float(config.audio.volume)
      sound?.play()
    }
    if config.dialogue.enabled, let line = config.dialogue.messages[action]?.randomElement() {
      view.say(line)
    }
  }
  func show() {
    arrived(bed: nil)
    panel.orderFrontRegardless()
    view.resume()
  }
  func hide() {
    view.pause()
    sound?.stop()
    panel.orderOut(nil)
  }
  func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool
  {
    show()
    return true
  }
  func applicationDidChangeScreenParameters(_ notification: Notification) {
    if view != nil {
      engine.reset(now)
      arrived(bed: nil)
    }
  }
}
