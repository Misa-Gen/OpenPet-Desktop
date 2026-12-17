import Foundation

struct BehaviorScheduler {
  var action = Double.infinity, sleep = Double.infinity, walk = Double.infinity
  var chase = 0.0
  mutating func reset(_ now: Double, _ p: Personality.Profile) {
    action = now + p.actionIntervalSeconds.sample
    walk = now + p.walkIntervalSeconds.sample
    sleep = p.sleepAfterSeconds > 0 ? now + p.sleepAfterSeconds : .infinity
    chase = now + p.pounceCooldownSeconds
  }
  mutating func due(_ now: Double, profile p: Personality.Profile, allowed: Set<String>) -> String?
  {
    guard p.autonomous else { return nil }
    if now >= sleep && allowed.contains("sleep") {
      sleep = .infinity
      return "sleep"
    }
    if now >= walk {
      walk = now + p.walkIntervalSeconds.sample
      if allowed.contains("walk") { return "walk" }
    }
    if now >= action {
      action = now + p.actionIntervalSeconds.sample
      return p.choose(allowed, roll: Double.random(in: 0..<1))
    }
    return nil
  }
}
