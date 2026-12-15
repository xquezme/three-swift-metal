import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeTextures

/// A deprecated mesh wrapper around ``VOXLoader/buildMesh(_:)``.
///
/// ```js
/// const mesh = new VOXMesh( chunk );
/// ```
///
/// ```swift
/// let mesh = VOXMesh(chunk: chunk)
/// ```
@MainActor
public final class VOXMesh: Mesh {
    /// Creates a voxel mesh from a model chunk.
    public init(chunk: VOXChunk) {
        let built = VOXLoader.buildMesh(chunk)
        super.init()
        geometry = built.geometry
        material = built.material
        type = "VOXMesh"
    }

    public required init() {
        super.init()
        type = "VOXMesh"
    }
}

/// A deprecated 3D texture wrapper around ``VOXLoader/buildData3DTexture(_:)``.
@MainActor
public final class VOXData3DTexture: Data3DTexture {
    /// Creates a 3D palette texture from a model chunk.
    public init(chunk: VOXChunk) {
        let texture = VOXLoader.buildData3DTexture(chunk)
        super.init(nil, 1, 1, 1)
        image = texture.image
        format = texture.format
        minFilter = texture.minFilter
        magFilter = texture.magFilter
        unpackAlignment = texture.unpackAlignment
        needsUpdate = true
    }

    public required convenience init() {
        self.init(chunk: VOXChunk())
    }
}
