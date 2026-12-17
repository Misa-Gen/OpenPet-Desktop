import Foundation

final class PetEngine {
  let pack: Pack
  var config: PetConfig { pack.config }
  let timelines: [String: AnimationPlayer]
  weak var host: PetHost?
  var automatic: Bool
  var interactive: Bool
  var personality: String
  var profile: Personality.Profile { config.personality.profiles[personality]! }
  private(set) var action = "idle"
  private(set) var began = 0.0
  private(set) var duration = Double.infinity
  private(set) var queue: [String] = []
  private(set) var journey: Journey?
  private(set) var paused = false
  var favorite: Double?
  var west = false
  var scheduler = BehaviorScheduler()
  var distance = 0.0
  var dragging = false
  var allowed: Set<String> {
    var set = Set(pack.clips.keys)
    if config.actions["jump"] != nil { set.insert("jump") }
    if pack.rig != nil { set.insert("walk") }
    if !config.movement.enabled { set.subtract(["walk", "run", "pounce"]) }
    if !config.sleep.enabled { set.remove("sleep") }
    return set
  }
  init(_ pack: Pack) {
    self.pack = pack
    timelines = pack.clips.mapValues(AnimationPlayer.init)
    personality = pack.config.personality.active
    automatic = pack.config.automatic
    interactive = pack.config.interaction.enabled
  }
  func reset(_ now: Double) {
    queue = []
    dragging = false
    start("idle", now)
    scheduler.reset(now, profile)
  }
  func perform(_ key: String, at now: Double, toBed: Bool = false) {
    guard allowed.contains(key) else { return }
    queue = []
    if toBed && key == "sleep" && allowed.contains("walk") {
      queue = ["sleep"]
      start("walk", now, toBed: true)
    } else {
      start(key, now)
    }
  }
  func drag(_ key: String, west: Bool, at now: Double) {
    let target = allowed.contains(key) ? key : (allowed.contains("walk") ? "walk" : "idle")
    if target != action || !dragging { start(target, now) }
    dragging = true
    self.west = west
  }
  private var bed: Double?
  private func start(_ key: String, _ now: Double, toBed: Bool = false) {
    action = key
    began = now
    paused = false
    distance = 0
    bed = nil
    journey = nil
    duration =
      config.actions[key]?.durationSecondsOverride ?? timelines[key]?.duration
      ?? config.animation.jumpSeconds
    if key == "idle" {
      duration = .infinity
      west = false
    }
    if key == "sleep" {
      duration = config.sleep.durationSeconds.sample
      queue = config.sleep.wakeSequence.filter {
        allowed.contains($0) && !["sleep", "idle"].contains($0)
          && (automatic && profile.autonomous || !["walk", "run", "pounce"].contains($0))
      }
    }
    if ["walk", "run", "pounce"].contains(key), let desktop = host?.desktop {
      let m = config.movement
      let low = desktop.minX
      let high = max(low, desktop.maxX)
      let here = desktop.x
      var goal: Double
      if toBed {
        let favorite = m.rememberFavoriteSpot ? self.favorite : nil
        let spot = favorite ?? m.bedPositions.randomElement()!
        bed = spot
        goal = low + (high - low) * spot
      } else if key == "pounce", let pointer = desktop.pointerX {
        goal = here + max(-m.maxWalkDistance, min(m.maxWalkDistance, pointer - here))
      } else {
        let reach = min(m.maxWalkDistance, high - low)
        let extent = Double.random(in: (reach / 2)...reach)
        let direction =
          here - extent < low ? 1.0 : (here + extent > high ? -1.0 : (Bool.random() ? -1.0 : 1.0))
        goal = here + direction * extent
        if abs(max(low, min(high, goal)) - here) < reach / 3 {
          goal = here - direction * extent
        }
      }
      goal = max(low, min(high, goal))
      west = goal < here
      let pause =
        key == "walk" && !toBed && abs(goal - here) > 2 * m.walkSpeed
          && Double.random(in: 0..<1) < m.pauseProbability ? m.pauseSeconds : 0
      let leg = Journey(
        from: here, to: goal, speed: key == "walk" ? m.walkSpeed : m.runSpeed, pause: pause)
      duration = leg.duration
      if !dragging { journey = leg }
    }
    if key != "idle" { host?.activated(key) }
  }
  func tick(_ now: Double, allowAuto: Bool) {
    guard !dragging else { return }
    if action == "idle" {
      if allowAuto && automatic,
        let key = scheduler.due(now, profile: profile, allowed: allowed.subtracting(["idle"]))
      {
        perform(key, at: now, toBed: key == "sleep")
      }
      return
    }
    let elapsed = now - began
    if let journey {
      let sample = journey.sample(elapsed)
      distance = abs(sample.x - journey.origin)
      paused = sample.stopped
      host?.move(to: sample.x)
    }
    guard elapsed >= duration else { return }
    if journey != nil {
      if let bed, config.movement.rememberFavoriteSpot { favorite = bed }
      host?.arrived(bed: favorite)
    }
    if action == "sleep" { scheduler.reset(now, profile) }
    let next = queue.isEmpty ? config.actions[action]?.next ?? "idle" : queue.removeFirst()
    start(allowed.contains(next) ? next : "idle", now)
  }
  func sample(_ now: Double) -> (String, Int) {
    let key = paused || timelines[action] == nil ? "idle" : action
    let player = timelines[key]!
    var t = max(0, now - began)
    if action == "walk" || action == "run" {
      if journey != nil || dragging {
        t = distance / (action == "walk" ? config.movement.walkSpeed : config.movement.runSpeed)
      }
    }
    return (key, player.frame(t, loop: dragging || config.actions[key]?.loop == true))
  }
  func lift(_ now: Double) -> Double {
    guard action == "jump" || action == "pounce" else { return 0 }
    let p = max(0, min(1, (now - began) / duration))
    return 4 * p * (1 - p) * config.animation.jumpHeight
  }
}
