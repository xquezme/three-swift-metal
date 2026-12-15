import CoreGraphics
import Foundation

struct ComponentIndexError: Error, CustomStringConvertible {
    let typeName: String
    let index: Int

    var description: String {
        "THREE.\(typeName): index is out of range: \(index)"
    }
}

extension Array where Element == CGFloat {
    package mutating func ensureSize(_ count: Int) {
        if self.count < count {
            append(contentsOf: Array(repeating: 0, count: count - self.count))
        }
    }
}

func jsRound(_ value: CGFloat) -> CGFloat {
    (value + 0.5).rounded(.down)
}
