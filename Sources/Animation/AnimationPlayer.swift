import Foundation

struct AnimationPlayer {
  let ends: [Double]
  var duration: Double { ends.last ?? 0 }
  init(_ list: [Pack.Frame]) {
    var sum = 0.0
    ends = list.map {
      sum += $0.seconds
      return sum
    }
  }
  func frame(_ elapsed: Double, loop: Bool) -> Int {
    guard duration > 0 else { return 0 }
    let t = loop ? max(0, elapsed).truncatingRemainder(dividingBy: duration) : max(0, elapsed)
    return ends.firstIndex { $0 > t } ?? ends.count - 1
  }
  static func smooth(_ x: Double) -> Double {
    let t = min(1, max(0, x))
    return t * t * (3 - 2 * t)
  }
}
