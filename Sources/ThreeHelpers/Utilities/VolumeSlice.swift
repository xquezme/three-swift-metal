import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeTextures

/// Holds a slice extracted from a volume.
///
/// ```js
/// const slice = volume.extractSlice( 'z', 0 );
/// scene.add( slice.mesh );
/// ```
///
/// ```swift
/// let slice = volume.extractSlice(axis: "z", index: 0)
/// scene.add(slice.mesh)
/// ```
@MainActor
public final class VolumeSlice {
    public let volume: Volume
    public var index: Int
    public var axis: String
    public var geometryNeedsUpdate = true
    public var mesh: Mesh
    public var geometry = PlaneGeometry(1, 1)
    public var material = MeshBasicMaterial()
    public var texture = DataTexture()
    public var iLength = 0
    public var jLength = 0
    public var matrix = Matrix4()

    public init(volume: Volume, index: Int = 0, axis: String = "z") {
        self.volume = volume
        self.index = index
        self.axis = axis
        material.side = DoubleSide
        material.map = texture
        mesh = Mesh(geometry, material)
        repaint()
    }

    public func setIndex(_ value: Int) -> VolumeSlice {
        if value != index {
            index = value
            geometryNeedsUpdate = true
        }
        return self
    }

    public func setAxis(_ value: String) -> VolumeSlice {
        if value != axis {
            axis = value
            geometryNeedsUpdate = true
        }
        return self
    }

    public func repaint() {
        if geometryNeedsUpdate {
            updateGeometry()
        }
        let width = max(1, iLength)
        let height = max(1, jLength)
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        let range = max(1, volume.max - volume.min)
        for j in 0..<height {
            for i in 0..<width {
                let coordinate = sliceCoordinate(i: i, j: j)
                let value = volume.getData(coordinate.0, coordinate.1, coordinate.2)
                if value < volume.lowerThreshold || value > volume.upperThreshold {
                    continue
                }
                let normalized = UInt8(max(0, min(255, (value - volume.min) / range * 255)))
                let offset = (j * width + i) * 4
                bytes[offset] = normalized
                bytes[offset + 1] = normalized
                bytes[offset + 2] = normalized
                bytes[offset + 3] = 255
            }
        }
        texture = DataTexture(TypedArray.uint8(bytes), width, height)
        texture.needsUpdate = true
        material.map = texture
        geometryNeedsUpdate = false
    }

    public func updateGeometry() {
        switch axis {
        case "x":
            iLength = volume.zLength
            jLength = volume.yLength
            matrix.identity()
            var rotation = Matrix4()
            rotation.makeRotationY(CGFloat.pi / 2)
            matrix.multiply(rotation)
            geometry = PlaneGeometry(CGFloat(iLength), CGFloat(jLength))
        case "y":
            iLength = volume.xLength
            jLength = volume.zLength
            geometry = PlaneGeometry(CGFloat(iLength), CGFloat(jLength))
        default:
            iLength = volume.xLength
            jLength = volume.yLength
            geometry = PlaneGeometry(CGFloat(iLength), CGFloat(jLength))
        }
        mesh.geometry = geometry
        geometryNeedsUpdate = false
    }

    private func sliceCoordinate(i: Int, j: Int) -> (Int, Int, Int) {
        switch axis {
        case "x":
            return (min(index, volume.xLength - 1), volume.yLength - 1 - j, volume.zLength - 1 - i)
        case "y":
            return (i, min(index, volume.yLength - 1), j)
        default:
            return (i, volume.yLength - 1 - j, min(index, volume.zLength - 1))
        }
    }
}
