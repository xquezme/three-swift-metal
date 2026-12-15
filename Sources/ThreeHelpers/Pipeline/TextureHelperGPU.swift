import CoreGraphics
import Foundation
import ThreeCore
import ThreeObjects
import ThreeTextures

/// Displays a texture as a debug plane or box with a node-compatible API.
///
/// ```js
/// const helper = new TextureHelperGPU( texture, 2, 1 );
/// scene.add( helper );
/// ```
///
/// ```swift
/// let helper = TextureHelperGPU(texture, width: 2, height: 1)
/// scene.add(helper)
/// ```
@MainActor
public final class TextureHelperGPU: TextureHelper {
    public override init(_ texture: Texture, width: CGFloat = 1, height: CGFloat = 1, depth: CGFloat = 1) {
        super.init(texture, width: width, height: height, depth: depth)
    }

    public required init() {
        fatalError("Use init(_:width:height:depth:)")
    }
}
