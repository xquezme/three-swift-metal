import Foundation
import Synchronization

@MainActor
package final class IDCounter {
    private let value: Mutex<Int>

    package init(_ start: Int = 0) {
        value = Mutex(start)
    }

    package func next() -> Int {
        value.withLock { current in
            let id = current
            current += 1
            return id
        }
    }
}

@MainActor
package enum IDCounters {
    package static let object3D = IDCounter()
    package static let bufferAttribute = IDCounter()
    package static let uniformsGroup = IDCounter()
    package static let material = IDCounter()
    package static let texture = IDCounter()
    package static let textureSource = IDCounter()
}
