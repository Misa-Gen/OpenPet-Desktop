import Foundation

struct Quadruped: Decodable, RigProtocol {
  struct Layer: Decodable {
    let file: String
    let pivot: [Double]
    let degrees, phase: Double
  }
  let stride: Double
  let layers: [Layer]
  func angles(distance: Double) -> [Double] {
    layers.map {
      sin(2 * Double.pi * (distance / stride + $0.phase)) * $0.degrees * Double.pi / 180
    }
  }
}
