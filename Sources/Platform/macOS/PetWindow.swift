import AppKit

final class PetPanel: NSPanel {
  let passive: Bool
  override var canBecomeKey: Bool { !passive }
  override var canBecomeMain: Bool { false }
  init(_ config: PetConfig.Window) {
    passive = config.avoidKeyboardFocus
    let rect = NSRect(
      x: 0, y: 0, width: config.width * config.scale, height: config.height * config.scale)
    super.init(
      contentRect: rect, styleMask: passive ? [.borderless, .nonactivatingPanel] : [.borderless],
      backing: .buffered, defer: false)
    backgroundColor = config.transparent ? .clear : .windowBackgroundColor
    isOpaque = !config.transparent
    hasShadow = false
    hidesOnDeactivate = false
    becomesKeyOnlyIfNeeded = true
    isMovable = false
    isReleasedWhenClosed = false
    level = config.alwaysOnTop ? .floating : .normal
    collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]
    animationBehavior = .none
    isExcludedFromWindowsMenu = true
  }
}
