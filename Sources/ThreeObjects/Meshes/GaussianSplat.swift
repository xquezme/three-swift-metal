import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMath

/// A mesh that stores 3D Gaussian splat geometry.
///
/// ```js
/// const splats = new GaussianSplat( geometry );
/// scene.add( splats );
/// ```
///
/// ```swift
/// let splats = GaussianSplat(geometry)
/// scene.add(splats)
/// ```
@MainActor
@ThreeFlag("isGaussianSplat")
open class GaussianSplat: Mesh {
    /// Options for creating a Gaussian splat mesh.
    @ThreeMemberwiseInit
    public struct Options: Sendable {
        /// Whether to sort splats automatically before rendering.
        @ThreeInit(default: true)
        public var autoSort: Bool
    }

    /// The source splat geometry.
    public var splatGeometry: BufferGeometry
    /// The bounding box of the splats, or `nil` until computed.
    public var boundingBox: Box3?
    /// The bounding sphere of the splats, or `nil` until computed.
    public var boundingSphere: Sphere?
    /// Whether splats sort automatically before rendering.
    public var autoSort: Bool

    /// Creates a Gaussian splat mesh from a splat geometry.
    public convenience init(_ splatGeometry: BufferGeometry, options: Options = Options()) {
        self.init()
        self.splatGeometry = splatGeometry
        self.autoSort = options.autoSort
        self.geometry = splatGeometry
    }

    public required init() {
        splatGeometry = BufferGeometry()
        boundingBox = nil
        boundingSphere = nil
        autoSort = true
        super.init()
        type = "GaussianSplat"
    }

    /// Computes the bounding box from the stored splat positions.
    public func computeBoundingBox() {
        splatGeometry.computeBoundingBox()
        boundingBox = splatGeometry.boundingBox
    }

    /// Computes the bounding sphere from the stored splat positions.
    public func computeBoundingSphere() {
        splatGeometry.computeBoundingSphere()
        boundingSphere = splatGeometry.boundingSphere
    }
}
