import Foundation
import ThreeCore
import ThreeMath

enum CurveJSON {
    static func vector2(_ value: Any?) -> Vector2? {
        guard let values = JSONSupport.floats(value), values.count >= 2 else { return nil }
        return Vector2(values[0], values[1])
    }

    static func vector3(_ value: Any?) -> Vector3? {
        guard let values = JSONSupport.floats(value), values.count >= 3 else { return nil }
        return Vector3(values[0], values[1], values[2])
    }

    static func vectors2(_ value: Any?) -> [Vector2]? {
        guard let items = JSONSupport.array(value) else { return nil }
        var result: [Vector2] = []
        result.reserveCapacity(items.count)
        for item in items {
            guard let point = vector2(item) else { return nil }
            result.append(point)
        }
        return result
    }

    static func vectors3(_ value: Any?) -> [Vector3]? {
        guard let items = JSONSupport.array(value) else { return nil }
        var result: [Vector3] = []
        result.reserveCapacity(items.count)
        for item in items {
            guard let point = vector3(item) else { return nil }
            result.append(point)
        }
        return result
    }
}
