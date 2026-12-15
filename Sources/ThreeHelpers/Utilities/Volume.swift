import CoreGraphics
import Foundation
import ThreeCore
import ThreeMath
import ThreeObjects

/// Holds a 3D volume of scalar voxel data.
///
/// ```js
/// const volume = new Volume( xLength, yLength, zLength, 'uint8', buffer );
/// ```
///
/// ```swift
/// let volume = try Volume(xLength: 2, yLength: 2, zLength: 2, type: "uint8", data: TypedArray.uint8([0, 1, 2, 3, 4, 5, 6, 7]))
/// ```
@MainActor
public final class Volume {
    public let xLength: Int
    public let yLength: Int
    public let zLength: Int
    public var data: TypedArray
    public var spacing: [CGFloat] = [1, 1, 1]
    public var offset: [CGFloat] = [0, 0, 0]
    public var matrix = Matrix3()
    public var inverseMatrix = Matrix3()
    public var sliceList: [VolumeSlice] = []
    public var segmentation = false
    public var RASDimensions: [CGFloat] = []
    public var min: CGFloat = 0
    public var max: CGFloat = 0

    public var lowerThreshold: CGFloat = -CGFloat.infinity {
        didSet { for slice in sliceList { slice.geometryNeedsUpdate = true } }
    }

    public var upperThreshold: CGFloat = CGFloat.infinity {
        didSet { for slice in sliceList { slice.geometryNeedsUpdate = true } }
    }

    public init(
        xLength: Int,
        yLength: Int,
        zLength: Int,
        type: String = "",
        data: TypedArray,
    ) throws {
        guard xLength > 0, yLength > 0, zLength > 0,
            data.length == xLength * yLength * zLength
        else {
            throw VolumeError.invalidDimensions
        }
        self.xLength = xLength
        self.yLength = yLength
        self.zLength = zLength
        self.data = data
        matrix.identity()
        inverseMatrix.identity()
        RASDimensions = [CGFloat(xLength), CGFloat(yLength), CGFloat(zLength)]
    }

    public func getData(_ i: Int, _ j: Int, _ k: Int) -> CGFloat {
        data[access(i, j, k)]
    }

    public func access(_ i: Int, _ j: Int, _ k: Int) -> Int {
        k * xLength * yLength + j * xLength + i
    }

    public func reverseAccess(_ index: Int) -> [Int] {
        let plane = xLength * yLength
        let z = index / plane
        let remainder = index - z * plane
        let y = remainder / xLength
        let x = remainder - y * xLength
        return [x, y, z]
    }

    @discardableResult
    public func map(_ transform: (CGFloat, Int) -> CGFloat) -> Volume {
        for index in 0..<data.length {
            data[index] = transform(data[index], index)
        }
        return self
    }

    public func computeMinMax() -> [CGFloat] {
        var minimum = CGFloat.infinity
        var maximum = -CGFloat.infinity
        for index in 0..<data.length {
            let value = data[index]
            if !value.isNaN {
                minimum = Swift.min(minimum, value)
                maximum = Swift.max(maximum, value)
            }
        }
        min = minimum
        max = maximum
        return [minimum, maximum]
    }

    public func extractSlice(axis: String, index: Int) -> VolumeSlice {
        let slice = VolumeSlice(volume: self, index: index, axis: axis)
        sliceList.append(slice)
        return slice
    }

    public func repaintAllSlices() {
        for slice in sliceList {
            slice.repaint()
        }
    }
}

public enum VolumeError: Error, Equatable, Sendable {
    case invalidDimensions
}
