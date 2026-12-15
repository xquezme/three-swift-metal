import CoreGraphics
import simd

/// Packs Swift uniform values into Metal float32 buffer layout.
enum GPUUniformPacker {
    private static func align(_ offset: Int, _ alignment: Int) -> Int {
        (offset + alignment - 1) / alignment * alignment
    }

    private static func alignment(of value: Any) -> Int {
        if value is CGFloat || value is Double || value is Int32 || value is UInt32 || value is Int || value is UInt {
            return 4
        }
        if value is SIMD4<Double> || value is SIMD3<Double> || value is SIMD4<UInt32> || value is simd_double4x4
            || value is simd_double3x3
        {
            return 16
        }
        if value is SIMD2<Double> || value is SIMD2<UInt32> || value is simd_double2x2 {
            return 8
        }
        let mirror = Mirror(reflecting: value)
        guard !mirror.children.isEmpty else { return 4 }
        return mirror.children.map { alignment(of: $0.value) }.max() ?? 4
    }

    private static func appendFloat(_ value: CGFloat, to bytes: inout [UInt8], offset: inout Int) {
        offset = align(offset, 4)
        while bytes.count < offset { bytes.append(0) }
        let bits = Float(value).bitPattern.littleEndian
        withUnsafeBytes(of: bits) { bytes.append(contentsOf: $0) }
        offset += 4
    }

    private static func appendFloat(_ value: Double, to bytes: inout [UInt8], offset: inout Int) {
        appendFloat(CGFloat(value), to: &bytes, offset: &offset)
    }

    private static func appendUInt32(_ value: UInt32, to bytes: inout [UInt8], offset: inout Int) {
        offset = align(offset, 4)
        while bytes.count < offset { bytes.append(0) }
        let bits = value.littleEndian
        withUnsafeBytes(of: bits) { bytes.append(contentsOf: $0) }
        offset += 4
    }

    private static func pad(_ bytes: inout [UInt8], offset: inout Int, to alignment: Int) {
        offset = align(offset, alignment)
        while bytes.count < offset { bytes.append(0) }
    }

    private static func write(_ value: Any, to bytes: inout [UInt8], offset: inout Int) {
        if let value = value as? simd_double4x4 {
            pad(&bytes, offset: &offset, to: 16)
            for column in 0..<4 {
                for row in 0..<4 {
                    appendFloat(value[column][row], to: &bytes, offset: &offset)
                }
            }
            return
        }
        if let value = value as? simd_double3x3 {
            pad(&bytes, offset: &offset, to: 16)
            let start = offset
            for column in 0..<3 {
                offset = start + column * 16
                while bytes.count < offset { bytes.append(0) }
                for row in 0..<3 {
                    appendFloat(value[column][row], to: &bytes, offset: &offset)
                }
            }
            offset = start + 48
            return
        }
        if let value = value as? simd_double2x2 {
            pad(&bytes, offset: &offset, to: 8)
            let start = offset
            for column in 0..<2 {
                offset = start + column * 8
                while bytes.count < offset { bytes.append(0) }
                for row in 0..<2 {
                    appendFloat(value[column][row], to: &bytes, offset: &offset)
                }
            }
            offset = start + 16
            return
        }
        if let value = value as? SIMD4<Double> {
            pad(&bytes, offset: &offset, to: 16)
            for index in 0..<4 { appendFloat(value[index], to: &bytes, offset: &offset) }
            return
        }
        if let value = value as? SIMD3<Double> {
            pad(&bytes, offset: &offset, to: 16)
            let start = offset
            for index in 0..<3 { appendFloat(value[index], to: &bytes, offset: &offset) }
            offset = start + 16
            return
        }
        if let value = value as? SIMD2<Double> {
            pad(&bytes, offset: &offset, to: 8)
            for index in 0..<2 { appendFloat(value[index], to: &bytes, offset: &offset) }
            return
        }
        if let value = value as? SIMD4<UInt32> {
            pad(&bytes, offset: &offset, to: 16)
            for index in 0..<4 { appendUInt32(value[index], to: &bytes, offset: &offset) }
            return
        }
        if let value = value as? SIMD3<UInt32> {
            pad(&bytes, offset: &offset, to: 16)
            let start = offset
            for index in 0..<3 { appendUInt32(value[index], to: &bytes, offset: &offset) }
            offset = start + 16
            return
        }
        if let value = value as? SIMD2<UInt32> {
            pad(&bytes, offset: &offset, to: 8)
            for index in 0..<2 { appendUInt32(value[index], to: &bytes, offset: &offset) }
            return
        }
        if let value = value as? CGFloat {
            appendFloat(value, to: &bytes, offset: &offset)
            return
        }
        if let value = value as? Double {
            appendFloat(value, to: &bytes, offset: &offset)
            return
        }
        if let value = value as? Float {
            appendFloat(CGFloat(value), to: &bytes, offset: &offset)
            return
        }
        if let value = value as? UInt32 {
            appendUInt32(value, to: &bytes, offset: &offset)
            return
        }
        if let value = value as? Int32 {
            appendUInt32(UInt32(bitPattern: value), to: &bytes, offset: &offset)
            return
        }
        let mirror = Mirror(reflecting: value)
        let childAlignment = alignment(of: value)
        pad(&bytes, offset: &offset, to: childAlignment)
        for child in mirror.children {
            write(child.value, to: &bytes, offset: &offset)
        }
    }

    static func fieldOffsets<T>(of value: T) -> [String: Int] {
        var bytes: [UInt8] = []
        var offset = 0
        var result: [String: Int] = [:]
        let mirror = Mirror(reflecting: value)
        pad(&bytes, offset: &offset, to: alignment(of: value))
        for child in mirror.children {
            pad(&bytes, offset: &offset, to: alignment(of: child.value))
            if let label = child.label {
                result[label] = offset
            }
            write(child.value, to: &bytes, offset: &offset)
        }
        return result
    }

    static func bytes<T>(of value: T) -> [UInt8] {
        var bytes: [UInt8] = []
        var offset = 0
        write(value, to: &bytes, offset: &offset)
        let total = align(offset, alignment(of: value))
        while bytes.count < total { bytes.append(0) }
        return bytes
    }
}
