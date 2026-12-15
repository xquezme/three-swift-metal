import CoreGraphics
import Foundation
import ThreeMacros

/// A rectangle packed into a near-square container.
@ThreeMemberwiseInit
public struct PotpackBox: Sendable, Equatable {
    /// The rectangle width.
    public var w: CGFloat
    /// The rectangle height.
    public var h: CGFloat
    /// The packed rectangle x coordinate.
    @ThreeInit(default: 0)
    public var x: CGFloat
    /// The packed rectangle y coordinate.
    @ThreeInit(default: 0)
    public var y: CGFloat
}

/// The dimensions and fill ratio of a packed container.
@ThreeMemberwiseInit
public struct PotpackResult: Sendable, Equatable {
    /// The container width.
    public var width: CGFloat
    /// The container height.
    public var height: CGFloat
    /// The fraction of container area covered by boxes.
    public var fill: CGFloat
}

/// Packs 2D rectangles into a near-square container.
///
/// Based on the potpack algorithm by Mapbox under the ISC license.
public func potpack(_ boxes: inout [PotpackBox]) -> PotpackResult {
    struct Space {
        var x: CGFloat
        var y: CGFloat
        var w: CGFloat
        var h: CGFloat
    }

    var area: Double = 0
    var maxWidth: CGFloat = 0
    for box in boxes {
        area += Double(box.w) * Double(box.h)
        maxWidth = max(maxWidth, box.w)
    }
    boxes.sort { $0.h > $1.h }
    let startWidthValue = max(ceil(sqrt(area / 0.95)), Double(maxWidth))
    let startWidth = CGFloat(startWidthValue)
    var spaces = [Space(x: 0, y: 0, w: startWidth, h: .infinity)]
    var width: CGFloat = 0
    var height: CGFloat = 0

    for index in boxes.indices {
        for spaceIndex in stride(from: spaces.count - 1, through: 0, by: -1) {
            var space = spaces[spaceIndex]
            if boxes[index].w > space.w || boxes[index].h > space.h {
                continue
            }
            boxes[index].x = space.x
            boxes[index].y = space.y
            height = max(height, boxes[index].y + boxes[index].h)
            width = max(width, boxes[index].x + boxes[index].w)
            if boxes[index].w == space.w && boxes[index].h == space.h {
                let last = spaces.removeLast()
                if spaceIndex < spaces.count {
                    spaces[spaceIndex] = last
                }
            } else if boxes[index].h == space.h {
                space.x += boxes[index].w
                space.w -= boxes[index].w
                spaces[spaceIndex] = space
            } else if boxes[index].w == space.w {
                space.y += boxes[index].h
                space.h -= boxes[index].h
                spaces[spaceIndex] = space
            } else {
                spaces.append(
                    Space(
                        x: space.x + boxes[index].w,
                        y: space.y,
                        w: space.w - boxes[index].w,
                        h: boxes[index].h,
                    )
                )
                space.y += boxes[index].h
                space.h -= boxes[index].h
                spaces[spaceIndex] = space
            }
            break
        }
    }
    let containerArea = width * height
    let fill = containerArea > 0 ? CGFloat(area / Double(containerArea)) : 0
    return PotpackResult(width: width, height: height, fill: fill)
}
