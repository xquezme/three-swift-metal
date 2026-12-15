import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeTextures

/// A uniform volumetric grid of light probes.
///
/// ```js
/// const grid = new LightProbeGrid( 4, 4, 4 );
/// ```
///
/// ```swift
/// let grid = LightProbeGrid(width: 4, height: 4, depth: 4)
/// ```
@MainActor
public class LightProbeGrid: Light {
    public let isLightProbeGrid = true
    public var width: CGFloat
    public var height: CGFloat
    public var depth: CGFloat
    public var resolution: Vector3
    public var boundingBox = Box3()
    public var priority: Int = 0
    public var texture: Texture?

    public required init() {
        width = 1
        height = 1
        depth = 1
        resolution = Vector3(1, 1, 1)
        super.init()
        type = "LightProbeGrid"
        color = Color(0xffffff)
        intensity = 1
        updateBoundingBox()
    }

    public init(
        width: CGFloat = 1,
        height: CGFloat = 1,
        depth: CGFloat = 1,
        widthProbes: Int? = nil,
        heightProbes: Int? = nil,
        depthProbes: Int? = nil,
    ) {
        self.width = width
        self.height = height
        self.depth = depth
        resolution = Vector3(
            CGFloat(widthProbes ?? max(1, Int(width.rounded()))),
            CGFloat(heightProbes ?? max(1, Int(height.rounded()))),
            CGFloat(depthProbes ?? max(1, Int(depth.rounded()))),
        )
        super.init()
        type = "LightProbeGrid"
        color = Color(0xffffff)
        updateBoundingBox()
    }

    /// Returns the world-space center of a probe cell.
    public func getProbePosition(_ ix: Int, _ iy: Int, _ iz: Int) -> Vector3 {
        let w = width
        let h = height
        let d = depth
        let rx = max(resolution.x, 1)
        let ry = max(resolution.y, 1)
        let rz = max(resolution.z, 1)
        return Vector3(
            position.x - w / 2 + (CGFloat(ix) + 0.5) * w / rx,
            position.y - h / 2 + (CGFloat(iy) + 0.5) * h / ry,
            position.z - d / 2 + (CGFloat(iz) + 0.5) * d / rz,
        )
    }

    public func getProbePosition(_ ix: Int, _ iy: Int, _ iz: Int, target: inout Vector3) {
        target.copy(getProbePosition(ix, iy, iz))
    }

    /// Recomputes the probe grid bounding box.
    public func updateBoundingBox() {
        boundingBox.setFromCenterAndSize(position, Vector3(width, height, depth))
    }

    /// Releases generated probe textures.
    public override func dispose() {
        texture?.dispose()
        texture = nil
    }
}
