import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMath

@ThreeMemberwiseInit
struct ExportError: Error, CustomStringConvertible, Sendable, Equatable {
    @ThreeInit(label: "_")
    let message: String

    var description: String {
        message
    }
}

func exportNumber(_ value: CGFloat) -> String {
    if value == 0 {
        return "0"
    }
    if value.isFinite, value == value.rounded(), abs(value) < 1e15 {
        return String(Int64(value))
    }
    return String(Double(value))
}

@MainActor
func attributeComponent(_ attribute: any GeometryAttribute, _ index: Int, _ component: Int) -> CGFloat {
    switch component {
    case 0:
        return attribute.getX(index)
    case 1:
        return attribute.getY(index)
    case 2:
        return attribute.getZ(index)
    case 3:
        return attribute.getW(index)
    default:
        return attribute.array[index * attribute.itemSize + component]
    }
}

@MainActor
func attributeColor(_ attribute: any GeometryAttribute, _ index: Int) -> Color {
    Color(attribute.getX(index), attribute.getY(index), attribute.getZ(index))
}

func colorToSRGB(_ color: inout Color) {
    ColorManagement.workingToColorSpace(&color, SRGBColorSpace)
}

@MainActor
func transformedPosition(
    _ attribute: any GeometryAttribute,
    _ index: Int,
    _ matrixWorld: Matrix4,
) -> Vector3 {
    var position = Vector3()
    position.set(attribute.getX(index), attribute.getY(index), attribute.getZ(index))
    position.applyMatrix4(matrixWorld)
    return position
}

struct LittleEndianBuffer {
    var bytes: [UInt8]

    init(capacity: Int = 0) {
        bytes = []
        if capacity > 0 {
            bytes.reserveCapacity(capacity)
        }
    }

    var count: Int {
        bytes.count
    }

    mutating func append(_ value: UInt8) {
        bytes.append(value)
    }

    mutating func append(_ value: UInt16) {
        bytes.append(UInt8(truncatingIfNeeded: value))
        bytes.append(UInt8(truncatingIfNeeded: value >> 8))
    }

    mutating func append(_ value: UInt32) {
        bytes.append(UInt8(truncatingIfNeeded: value))
        bytes.append(UInt8(truncatingIfNeeded: value >> 8))
        bytes.append(UInt8(truncatingIfNeeded: value >> 16))
        bytes.append(UInt8(truncatingIfNeeded: value >> 24))
    }

    mutating func append(_ value: UInt64) {
        for index in 0..<8 {
            bytes.append(UInt8(truncatingIfNeeded: value >> UInt64(index * 8)))
        }
    }

    mutating func append(_ value: CGFloat) {
        append(value.floatBitPattern)
    }

    mutating func append(_ other: [UInt8]) {
        bytes.append(contentsOf: other)
    }

    mutating func pad(to alignment: Int, byte: UInt8 = 0) {
        let remainder = bytes.count % alignment
        if remainder != 0 {
            bytes.append(contentsOf: [UInt8](repeating: byte, count: alignment - remainder))
        }
    }
}

func cappedDimension(_ value: Int, maxTextureSize: CGFloat) -> Int {
    guard maxTextureSize.isFinite else { return value }
    return min(value, max(1, Int(maxTextureSize)))
}
