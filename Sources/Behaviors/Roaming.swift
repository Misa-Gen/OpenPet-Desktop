import Foundation

struct Journey {
  let origin, destination, seconds, pause: Double
  var duration: Double { seconds + pause }
  init(from: Double, to: Double, speed: Double, pause: Double) {
    origin = from
    destination = to
    self.pause = pause
    seconds = max(0.1, abs(to - from) / speed)
  }
  // Integrate a trapezoidal velocity profile. Brake before a pause.
  func sample(_ t: Double) -> (x: Double, stopped: Bool) {
    func ease(_ u: Double) -> Double {
      let p = max(0, min(1, u))
      let edge = min(0.24, 0.25 / seconds)
      if p < edge { return p * p / (2 * edge * (1 - edge)) }
      if p > 1 - edge { return 1 - (1 - p) * (1 - p) / (2 * edge * (1 - edge)) }
      return (p - edge / 2) / (1 - edge)
    }
    let f: Double
    let half = seconds / 2
    if pause == 0 {
      f = ease(t / seconds)
    } else if t < half {
      f = ease(t / half) / 2
    } else if t < half + pause {
      return ((origin + destination) / 2, true)
    } else {
      f = 0.5 + ease((t - half - pause) / half) / 2
    }
    return (origin + (destination - origin) * f, false)
  }
}
