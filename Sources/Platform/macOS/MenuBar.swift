import AppKit

extension AppDelegate: NSMenuDelegate {
  func label(_ key: String) -> String {
    guard let path = Bundle.main.path(forResource: config.pet.language, ofType: "lproj"),
      let bundle = Bundle(path: path)
    else { return key }
    return bundle.localizedString(forKey: key, value: key, table: nil)
  }
  func menu() -> NSMenu {
    let menu = NSMenu(title: config.pet.name)
    menu.delegate = self
    menu.autoenablesItems = false
    populate(menu)
    return menu
  }
  func populate(_ menu: NSMenu) {
    menu.removeAllItems()
    func item(_ title: String, _ command: String, _ on: Bool = false) -> NSMenuItem {
      let obj = NSMenuItem(title: title, action: #selector(selected(_:)), keyEquivalent: "")
      obj.representedObject = command
      obj.target = self
      obj.state = on ? .on : .off
      return obj
    }
    let title = NSMenuItem(title: config.pet.name, action: nil, keyEquivalent: "")
    title.isEnabled = false
    menu.addItem(title)
    menu.addItem(item(label(panel.isVisible ? "Hide" : "Show"), "visibility"))
    let actions = NSMenu()
    for action in engine.allowed.sorted() {
      guard let clip = config.actions[action] else { continue }
      let text =
        config.pet.language == "en" && clip.title.contains(where: { !$0.isASCII })
        ? action.capitalized : clip.title
      actions.addItem(item(text, "action." + action))
    }
    if engine.allowed.isSuperset(of: ["walk", "sleep"]) {
      actions.addItem(item(label("Find bed"), "bed"))
    }
    let play = NSMenuItem(title: label("Actions"), action: nil, keyEquivalent: "")
    play.submenu = actions
    menu.addItem(play)
    menu.addItem(.separator())
    let profiles = NSMenu()
    for (id, p) in config.personality.profiles.sorted(by: { $0.key < $1.key }) {
      let text =
        config.pet.language == "en" && p.title.contains(where: { !$0.isASCII })
        ? id.capitalized : p.title
      profiles.addItem(item(text, "profile." + id, engine.personality == id))
    }
    let modes = NSMenuItem(title: label("Personality"), action: nil, keyEquivalent: "")
    modes.submenu = profiles
    menu.addItem(modes)
    menu.addItem(item(label("Automatic"), "automatic", engine.automatic))
    menu.addItem(item(label("Interaction"), "interactive", engine.interactive))
    menu.addItem(.separator())
    menu.addItem(item(label("Quit"), "quit"))
  }
  func menuNeedsUpdate(_ menu: NSMenu) { populate(menu) }
  func menuWillOpen(_ menu: NSMenu) { view.menuOpen = true }
  func menuDidClose(_ menu: NSMenu) { view.menuOpen = false }
  @objc func selected(_ sender: NSMenuItem) {
    guard let cmd = sender.representedObject as? String else { return }
    switch cmd {
    case "quit": NSApp.terminate(nil)
    case "visibility": panel.isVisible ? hide() : show()
    case "automatic":
      engine.automatic.toggle()
      preferences.store.set(engine.automatic, forKey: cmd)
      engine.reset(now)
    case "interactive":
      engine.interactive.toggle()
      preferences.store.set(engine.interactive, forKey: cmd)
      engine.reset(now)
    default:
      if cmd.hasPrefix("profile.") {
        engine.personality = String(cmd.dropFirst(8))
        preferences.store.set(engine.personality, forKey: "profile")
        engine.reset(now)
      } else {
        if !panel.isVisible { show() }
        engine.reset(now)
        let bed = cmd == "bed"
        engine.perform(bed ? "sleep" : String(cmd.dropFirst(7)), at: now, toBed: bed)
      }
    }
  }
}
