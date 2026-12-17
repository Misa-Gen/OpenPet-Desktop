import Foundation

enum ConfigLoader {
  static func load(_ url: URL) throws -> Pack {
    let pack = try JSONDecoder().decode(Pack.self, from: Data(contentsOf: url))
    guard pack.config.schemaVersion == 1, pack.clips["idle"]?.isEmpty == false,
      pack.config.personality.profiles[pack.config.personality.active] != nil
    else {
      throw CocoaError(.fileReadCorruptFile)
    }
    return pack
  }
}
