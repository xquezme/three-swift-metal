import Foundation
import ThreeMath

/// Returns the smallest value in a numeric array, or positive infinity when empty.
public func arrayMin<T: BinaryFloatingPoint>(_ array: [T]) -> T {
    guard let first = array.first else { return .infinity }
    var minimum = first
    for value in array.dropFirst() where value < minimum {
        minimum = value
    }
    return minimum
}

/// Returns the largest value in a numeric array, or negative infinity when empty.
public func arrayMax<T: BinaryFloatingPoint>(_ array: [T]) -> T {
    guard let first = array.first else { return -.infinity }
    var maximum = first
    for value in array.dropFirst() where value > maximum {
        maximum = value
    }
    return maximum
}

/// Creates a typed array for a JavaScript constructor name and backing byte buffer.
public func getTypedArray(_ name: String, _ buffer: Data = Data()) -> TypedArray? {
    let kind: MathUtils.TypedArrayKind
    switch name {
    case "Int8Array": kind = .int8
    case "Uint8Array": kind = .uint8
    case "Uint8ClampedArray": kind = .uint8Clamped
    case "Int16Array": kind = .int16
    case "Uint16Array": kind = .uint16
    case "Int32Array": kind = .int32
    case "Uint32Array": kind = .uint32
    case "Float32Array": kind = .float32
    case "Float64Array": kind = .float64
    default: return nil
    }
    let length = buffer.count / kind.elementSize
    return TypedArray(kind: kind, length: length)
}
