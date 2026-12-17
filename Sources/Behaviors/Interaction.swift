import Foundation

struct PointerResponse {
  var since: Double?
  var inside = false
  var next = 0.0
  mutating func update(now: Double, over: Bool, nearby: Bool, engine: PetEngine, roll: Double) {
    let options = engine.config.interaction
    defer { inside = nearby }
    guard engine.interactive && engine.action == "idle" && !engine.dragging else {
      since = nil
      return
    }
    if over {
      if since == nil { since = now }
      if now >= next && now - (since ?? now) >= options.hoverDelaySeconds {
        engine.perform(options.hover, at: now)
        next = now + options.interactionCooldownSeconds
        since = nil
      }
      return
    }
    since = nil
    guard engine.profile.autonomous, options.followCursor, nearby else { return }
    if !inside && engine.automatic && engine.profile.pounceCooldownSeconds > 0
      && now >= engine.scheduler.chase && roll < options.pounceProbability
      && engine.allowed.contains("pounce")
    {
      engine.scheduler.chase = now + engine.profile.pounceCooldownSeconds
      engine.perform("pounce", at: now)
    } else if !inside {
      engine.perform("look", at: now)
    }
  }
}
