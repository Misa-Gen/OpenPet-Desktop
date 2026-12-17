import Foundation

final class Preferences {
  let store: UserDefaults
  init(_ pet: String) {
    store = UserDefaults(suiteName: (Bundle.main.bundleIdentifier ?? "org.openpet") + "." + pet)!
  }
  func apply(_ engine: PetEngine) {
    if let p = store.string(forKey: "profile"), engine.config.personality.profiles[p] != nil {
      engine.personality = p
    }
    if let enabled = store.object(forKey: "automatic") as? Bool { engine.automatic = enabled }
    if let enabled = store.object(forKey: "interactive") as? Bool { engine.interactive = enabled }
    if let favorite = store.object(forKey: "bed") as? Double,
      engine.config.movement.bedPositions.contains(favorite)
    {
      engine.favorite = favorite
    }
  }
}
