import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeTextures

/// Displays a texture as a debug plane or box.
///
/// ```js
/// const helper = new TextureHelper( texture, 2, 1 );
/// scene.add( helper );
/// ```
///
/// ```swift
/// let helper = TextureHelper(texture, width: 2, height: 1)
/// scene.add(helper)
/// ```
@MainActor
public class TextureHelper: Mesh {
    public let texture: Texture
    public let width: CGFloat
    public let height: CGFloat
    public let depth: CGFloat
    private let helperMaterial: MeshBasicMaterial

    public init(_ texture: Texture, width: CGFloat = 1, height: CGFloat = 1, depth: CGFloat = 1) {
        self.texture = texture
        self.width = width
        self.height = height
        self.depth = depth
        let basicMaterial = MeshBasicMaterial()
        basicMaterial.map = texture
        basicMaterial.side = DoubleSide
        basicMaterial.transparent = true
        helperMaterial = basicMaterial
        super.init()
        if texture is Data3DTexture || texture is DataArrayTexture {
            geometry = BoxGeometry(width, height, depth)
        } else {
            geometry = PlaneGeometry(width, height)
        }
        material = basicMaterial
        type = "TextureHelper"
    }

    public required init() {
        fatalError("Use init(_:width:height:depth:)")
    }

    public override func dispose() {
        geometry.dispose()
        helperMaterial.dispose()
    }
}
