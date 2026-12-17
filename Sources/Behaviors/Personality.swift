import Foundation

struct Personality: Decodable {
  struct Profile: Decodable {
    let title: String
    let autonomous: Bool
    let sleepAfterSeconds, pounceCooldownSeconds: Double
    let actionIntervalSeconds, walkIntervalSeconds: [Double]
    let actionWeights: [String: Double]
    func choose(_ allowed: Set<String>, roll: Double) -> String? {
      let list = actionWeights.filter { allowed.contains($0.key) && $0.value > 0 }.sorted {
        $0.key < $1.key
      }
      var target = roll * list.reduce(0) { $0 + $1.value }
      for (key, weight) in list {
        if target < weight { return key }
        target -= weight
      }
      return list.last?.key
    }
  }
  let active: String
  let profiles: [String: Profile]
}
extension Array where Element == Double {
  var sample: Double { Double.random(in: self[0]...self[1]) }
}
