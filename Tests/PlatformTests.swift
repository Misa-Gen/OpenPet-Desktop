import AppKit

func runTests(_ app: AppDelegate) {
  let e = app.engine!
  let c = e.config
  let origin = app.panel.frame.origin
  let front = NSWorkspace.shared.frontmostApplication?.processIdentifier
  precondition(app.panel.isVisible && app.panel.canBecomeKey != c.window.avoidKeyboardFocus)
  precondition(app.panel.isOpaque != c.window.transparent)
  precondition(app.status.menu != nil && app.view.onMenu != nil)
  let now = app.now
  let anim = AnimationPlayer([.init(file: "one", seconds: 0.2), .init(file: "two", seconds: 0.4)])
  precondition(anim.frame(0.22, loop: false) == 1 && anim.frame(0.61, loop: true) == 0)
  let path = Journey(from: 20, to: 120, speed: 50, pause: 1)
  precondition(path.sample(1.5).stopped && path.sample(3).x == 120)
  for key in e.allowed.sorted() {
    e.reset(now)
    e.perform(key, at: now)
    precondition(e.action == key)
    if key == "idle" { continue }
    if key == "jump" {
      precondition(abs(e.lift(now + e.duration / 2) - c.animation.jumpHeight) < 0.01)
    }
    if key == "walk", let rig = e.pack.rig {
      precondition(rig.angles(distance: 3).count == app.view.art.parts.count)
      app.view.tick()
      app.view.displayIfNeeded()
    }
    let index = e.sample(now + 0.01)
    precondition(index.1 < app.view.art.frames[index.0]!.count)
    var t = now
    for _ in 0..<512 where e.action != "idle" {
      t += e.duration + 0.01
      e.tick(t, allowAuto: false)
    }
    precondition(e.action == "idle")
  }
  e.reset(now)
  if let focus = c.personality.profiles.first(where: { !$0.value.autonomous }) {
    let old = e.personality
    e.personality = focus.key
    e.tick(now + 1e6, allowAuto: true)
    precondition(e.action == "idle")
    e.personality = old
  }
  app.hide()
  precondition(!app.panel.isVisible)
  app.panel.setFrameOrigin(origin)
  app.show()
  e.automatic = false
  e.interactive = false
  e.perform("jump", at: app.now)
  DispatchQueue.main.asyncAfter(deadline: .now() + 0.29) {
    precondition(app.panel.isVisible && !app.panel.isKeyWindow && !NSApp.isActive)
    precondition(NSWorkspace.shared.frontmostApplication?.processIdentifier == front)
    print(
      "PASS ·", c.animation.mode, e.allowed.count,
      "actions · window, menus, focus, journeys, timing, idle")
    fflush(stdout)
    NSApp.terminate(nil)
  }
}
