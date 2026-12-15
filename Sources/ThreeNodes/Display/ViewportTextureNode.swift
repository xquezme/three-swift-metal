import CoreGraphics
import Foundation
import ThreeCore
import ThreeTextures

/// A texture node that samples the contents of the current viewport.
///
/// The node caches one framebuffer texture for each render target or canvas target
/// reference. A node with a `referenceNode` shares the default framebuffer and cache
/// of that referenced viewport node.
@MainActor
open class ViewportTextureNode: TextureNode {
    /// Whether the node should generate mipmaps for the viewport texture.
    public var generateMipmaps: Bool = false
    /// The default framebuffer texture used when no reference is active.
    public let defaultFramebuffer: Texture
    /// Whether this node emits an output texture.
    public var isOutputTextureNode: Bool { true }
    /// An optional viewport node that owns the shared framebuffer cache.
    public var referenceNode: ViewportTextureNode?
    /// Cached textures keyed by the identity of the render reference.
    private var cacheTextures: [ObjectIdentifier: Texture] = [:]
    /// The render references that produced the cached textures.
    private var cachedReferences: [ObjectIdentifier: AnyObject] = [:]

    /// Creates a viewport texture node.
    ///
    /// - Parameters:
    ///   - uvNode: The texture coordinates to sample. Defaults to the primary UV channel.
    ///   - levelNode: An optional mip level node.
    ///   - framebufferTexture: An optional framebuffer texture. A new framebuffer texture is created when omitted.
    public init(
        uvNode: Node? = nil,
        levelNode: Node? = nil,
        framebufferTexture: Texture? = nil,
    ) {
        if let framebufferTexture {
            defaultFramebuffer = framebufferTexture
        } else {
            let framebuffer = FramebufferTexture()
            framebuffer.minFilter = LinearMipmapLinearFilter
            defaultFramebuffer = framebuffer
        }
        super.init(defaultFramebuffer, uvNode: uvNode, levelNode: levelNode)
        generateMipmaps = false
        updateBeforeType = .render
    }

    /// Returns the framebuffer texture for a render target or canvas target reference.
    public func getTextureForReference(_ reference: AnyObject? = nil) -> Texture {
        if let referenceNode {
            return referenceNode.getTextureForReference(reference)
        }
        guard let reference else {
            return defaultFramebuffer
        }
        let key = ObjectIdentifier(reference)
        if let cached = cacheTextures[key] {
            return cached
        }
        let texture = defaultFramebuffer.clone()
        cacheTextures[key] = texture
        cachedReferences[key] = reference
        return texture
    }

    /// Selects the texture for the active render target or canvas target in a frame.
    @discardableResult
    public func updateReference(_ frame: NodeFrame) -> Texture {
        let reference = currentReference(frame)
        let resolved = getTextureForReference(reference)
        self.texture = resolved
        self.value = resolved
        return resolved
    }

    private func currentReference(_ frame: NodeFrame) -> AnyObject? {
        if let renderer = frame.renderer {
            if let renderTarget = renderer.getRenderTarget() {
                return renderTarget
            }
            if let canvasTarget = renderer.getCanvasTarget() {
                return canvasTarget
            }
        }
        return frame.renderTarget ?? frame.canvasTarget
    }

    override public func updateBefore(_ frame: NodeFrame) {
        updateReference(frame)
        let reference = currentReference(frame)
        let size = viewportSize(for: reference, frame: frame)
        let framebufferTexture = getTextureForReference(reference)
        if framebufferTexture.width != size.width || framebufferTexture.height != size.height {
            framebufferTexture.image = .dimensions(
                ImageDimensions(width: size.width, height: size.height, depth: 0)
            )
            framebufferTexture.needsUpdate = true
        }
        let currentGenerateMipmaps = framebufferTexture.generateMipmaps
        framebufferTexture.generateMipmaps = generateMipmaps
        frame.renderer?.copyFramebufferToTexture(framebufferTexture)
        framebufferTexture.generateMipmaps = currentGenerateMipmaps
    }

    private func viewportSize(for reference: AnyObject?, frame: NodeFrame) -> (width: Int, height: Int) {
        if let reference {
            let width = reflectedViewportInt(reference, "width")
            let height = reflectedViewportInt(reference, "height")
            if let width, let height, width > 0, height > 0 {
                return (width, height)
            }
        }
        if let renderer = frame.renderer {
            let size = renderer.getDrawingBufferSize()
            if size.width > 0, size.height > 0 {
                return size
            }
        }
        return (0, 0)
    }

    private func reflectedViewportInt(_ object: AnyObject, _ name: String) -> Int? {
        var mirror: Mirror? = Mirror(reflecting: object)
        while let current = mirror {
            for child in current.children where child.label == name {
                if let value = child.value as? Int {
                    return value
                }
                if let value = child.value as? CGFloat {
                    return Int(value)
                }
                if let value = child.value as? Double {
                    return Int(value)
                }
            }
            mirror = current.superclassMirror
        }
        return nil
    }

    /// Returns a copy of this viewport texture node.
    public func clone() -> ViewportTextureNode {
        let copy = ViewportTextureNode(uvNode: uvNode, levelNode: levelNode, framebufferTexture: texture)
        copy.generateMipmaps = generateMipmaps
        return copy
    }
}

/// A depth texture node that samples the depth of the current viewport.
@MainActor
public final class ViewportDepthTextureNode: ViewportTextureNode {
    /// Creates a viewport depth texture node.
    ///
    /// - Parameters:
    ///   - uvNode: The texture coordinates to sample. Defaults to the primary UV channel.
    ///   - levelNode: An optional mip level node.
    ///   - depthTexture: An optional depth texture. A shared depth texture is used when omitted.
    public init(
        uvNode: Node? = nil,
        levelNode: Node? = nil,
        depthTexture: DepthTexture? = nil,
    ) {
        if let depthTexture {
            super.init(uvNode: uvNode, levelNode: levelNode, framebufferTexture: depthTexture)
        } else {
            super.init(
                uvNode: uvNode,
                levelNode: levelNode,
                framebufferTexture: ViewportDepthTextureNode.sharedDepthTexture(),
            )
        }
    }

    @MainActor
    private static var sharedDepthBuffer: DepthTexture?

    @MainActor
    private static func sharedDepthTexture() -> DepthTexture {
        if let sharedDepthBuffer {
            return sharedDepthBuffer
        }
        let texture = DepthTexture()
        sharedDepthBuffer = texture
        return texture
    }

    override public func clone() -> ViewportTextureNode {
        let copy = ViewportDepthTextureNode(
            uvNode: uvNode,
            levelNode: levelNode,
            depthTexture: texture as? DepthTexture,
        )
        copy.generateMipmaps = generateMipmaps
        return copy
    }
}

/// Creates a viewport texture node.
@MainActor
public func viewportTexture(
    _ uvNode: Node? = nil,
    levelNode: Node? = nil,
    framebufferTexture: Texture? = nil,
) -> ViewportTextureNode {
    ViewportTextureNode(uvNode: uvNode, levelNode: levelNode, framebufferTexture: framebufferTexture)
}

/// Creates a viewport texture node with mipmap generation enabled.
@MainActor
public func viewportMipTexture(
    _ uvNode: Node? = nil,
    levelNode: Node? = nil,
    framebufferTexture: Texture? = nil,
) -> ViewportTextureNode {
    let node = ViewportTextureNode(uvNode: uvNode, levelNode: levelNode, framebufferTexture: framebufferTexture)
    node.generateMipmaps = true
    return node
}

/// Creates a viewport depth texture node.
@MainActor
public func viewportDepthTexture(
    _ uvNode: Node? = nil,
    levelNode: Node? = nil,
    depthTexture: DepthTexture? = nil,
) -> ViewportDepthTextureNode {
    ViewportDepthTextureNode(uvNode: uvNode, levelNode: levelNode, depthTexture: depthTexture)
}
