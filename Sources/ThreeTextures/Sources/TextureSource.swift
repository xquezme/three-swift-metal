import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros
import ThreeMath

/// The data source of a texture.
///
/// The source decouples the image data from the texture settings so one source can be shared by
/// multiple textures.
///
/// ```js
/// const source = new THREE.TextureSource( image );
/// const size = source.getSize( new THREE.Vector3() );
/// ```
///
/// ```swift
/// let source = TextureSource(.cgImage(cgImage))
/// var size = Vector3()
/// source.getSize(&size)
/// ```
@MainActor
@ThreeFlag("isTextureSource")
open class TextureSource {
    /// The ID of the source.
    public let id: Int

    /// The UUID of the source.
    public var uuid: String

    /// The image data of the source.
    public var data: ImageSource?

    /// Whether the data is ready to be transferred to the GPU.
    public var dataReady: Bool = true

    /// Incremented whenever `needsUpdate` is set to `true`.
    public private(set) var version: Int = 0

    public init(_ data: ImageSource? = nil) {
        id = IDCounters.textureSource.next()
        uuid = MathUtils.generateUUID()
        self.data = data
    }

    /// Indicates that the source data must be uploaded again.
    public var needsUpdate: Bool {
        get { false }
        set {
            if newValue { version += 1 }
        }
    }

    /// Writes the dimensions of the source into the given target vector.
    ///
    /// ```js
    /// const target = new THREE.Vector3();
    /// source.getSize( target );
    /// ```
    ///
    /// ```swift
    /// var target = Vector3()
    /// source.getSize(&target)
    /// ```
    @discardableResult
    public func getSize(_ target: inout Vector3) -> Vector3 {
        let size = data?.size ?? ImageDimensions()
        target.set(CGFloat(size.width), CGFloat(size.height), CGFloat(size.depth))
        return target
    }
}

/// Deprecated alias for `TextureSource`.
@available(*, deprecated, renamed: "TextureSource")
public typealias Source = TextureSource
