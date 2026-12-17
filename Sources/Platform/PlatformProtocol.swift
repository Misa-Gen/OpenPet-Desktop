import Foundation

struct Desktop {
  var x, minX, maxX: Double
  var pointerX: Double?
}

protocol PetHost: AnyObject {
  var desktop: Desktop { get }
  func move(to x: Double)
  func activated(_ action: String)
  func arrived(bed: Double?)
}
