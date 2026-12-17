import Foundation

struct Pack: Decodable {
  let config: PetConfig
  let clips: [String: [Frame]]
  let rig: Quadruped?
  struct Frame: Decodable {
    let file: String
    let seconds: Double
  }
}

struct PetConfig: Decodable {
  struct Identity: Decodable {
    let id, name, species, breed, description, language: String
  }
  struct Window: Decodable {
    let width, height, scale: Double
    let transparent, alwaysOnTop, avoidKeyboardFocus, rememberPosition: Bool
  }
  struct Animation: Decodable {
    struct Anchor: Decodable { let x, y: Double }
    let mode: String
    let renderFPS: Int
    let frameWidth, frameHeight, transitionDurationMs, defaultFPS: Double
    let breathingDepth, jumpHeight, jumpSeconds: Double
    let anchor: Anchor
  }
  struct Action: Decodable {
    let title, directory, next: String
    let loop, mirrorLeft, required: Bool
    let durationSecondsOverride: Double?
  }
  struct Movement: Decodable {
    let enabled, rememberFavoriteSpot, avoidScreenEdges: Bool
    let walkSpeed, runSpeed, maxWalkDistance, pauseSeconds, pauseProbability, dragRunThreshold,
      edgeInset: Double
    let bedPositions: [Double]
  }
  struct Sleep: Decodable {
    let enabled: Bool
    let durationSeconds: [Double]
    let breathingPeriodSeconds: Double
    let wakeSequence: [String]
  }
  struct Interaction: Decodable {
    let enabled, followCursor: Bool
    let doubleClick, drag, hover: String
    let hoverDelaySeconds, cursorRange, pounceProbability, interactionCooldownSeconds: Double
  }
  struct Audio: Decodable {
    let enabled: Bool
    let volume: Double
    let sounds: [String: String]
  }
  struct Dialogue: Decodable {
    let enabled: Bool
    let messages: [String: [String]]
  }
  let schemaVersion: Int
  let pet: Identity
  let window: Window
  let animation: Animation
  let automatic: Bool
  let movement: Movement
  let sleep: Sleep
  let interaction: Interaction
  let personality: Personality
  let audio: Audio
  let dialogue: Dialogue
  let actions: [String: Action]
}
