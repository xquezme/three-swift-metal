import CoreGraphics
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeRenderMetal

/// Base class for all post-processing passes.
///
/// A pass reads from the composer's read buffer, writes its result to the write buffer or the
/// canvas, and tells the composer through `needsSwap` whether the buffers should be exchanged.
/// Subclasses override ``render(renderer:writeBuffer:readBuffer:deltaTime:maskActive:)``,
/// ``setSize(width:height:)``, and ``dispose()``.
@MainActor
@ThreeFlag("isPass")
open class Pass {
    /// Whether the pass is processed by the composer. Defaults to `true`.
    public var enabled: Bool = true

    /// Whether the pass asks the composer to swap the read and write buffers after rendering.
    /// Defaults to `true`.
    public var needsSwap: Bool = true

    /// Whether the pass clears its destination before rendering. Defaults to `false`.
    public var clear: Bool = false

    /// Whether the pass renders its result to the canvas instead of an internal buffer.
    ///
    /// The composer sets this property before each render; the last enabled pass in the chain
    /// renders to the canvas when the composer's `renderToScreen` is `true`.
    public var renderToScreen: Bool = false

    /// Creates a pass with the default settings.
    public init() {}

    /// Sets the size of the pass in pixels.
    ///
    /// - Parameters:
    ///   - width: The effective width in pixels.
    ///   - height: The effective height in pixels.
    open func setSize(width: Int, height: Int) {}

    /// Runs the pass.
    ///
    /// - Parameters:
    ///   - renderer: The renderer executing the pass chain.
    ///   - writeBuffer: The buffer a swap-enabled pass writes its result into.
    ///   - readBuffer: The buffer holding the result of the previous pass.
    ///   - deltaTime: The elapsed time in seconds since the previous frame.
    ///   - maskActive: Whether a mask is currently active.
    open func render(
        renderer: MetalRenderer,
        writeBuffer: MetalRenderTarget,
        readBuffer: MetalRenderTarget,
        deltaTime: CGFloat,
        maskActive: Bool,
    ) {}

    /// Releases the GPU resources owned by the pass.
    open func dispose() {}
}

/// A reusable full-screen quad helper for passes that fill the viewport.
///
/// The helper renders a `Mesh` with a `PlaneGeometry(2, 2)` through an orthographic camera
/// spanning clip space. Set the active render target on the renderer before calling
/// ``render(_:)``.
///
/// Metal stores render-target rows top-first. The quad flips its texture coordinates when the
/// material is a `ShaderMaterial` or samples a render-target texture as a `MeshBasicMaterial`
/// map, so shader passes sample the read buffer upright like Three.js. Shaders that use `vUv`
/// as a screen-space position see `v = 0` at the top of the image.
///
/// ```js
/// const fsQuad = new FullScreenQuad( material );
/// fsQuad.render( renderer );
/// ```
///
/// ```swift
/// let fsQuad = FullScreenQuad(material: material)
/// fsQuad.render(renderer)
/// ```
@MainActor
public final class FullScreenQuad {
    private let mesh: Mesh
    private let scene: Scene
    private let camera: OrthographicCamera
    private var isUVFlipped = false

    /// Creates a full-screen quad that renders the given material.
    ///
    /// - Parameter material: The material used for the quad.
    public convenience init(material: Material) {
        self.init(material: material, flipVerticalUV: false)
    }

    init(material: Material, flipVerticalUV: Bool) {
        let mesh = Mesh(PlaneGeometry(2, 2), material)
        self.mesh = mesh
        let scene = Scene()
        scene.add(mesh)
        self.scene = scene
        self.camera = OrthographicCamera(-1, 1, 1, -1, 0, 1)
        setFlipVerticalUV(flipVerticalUV)
    }

    /// The quad's material.
    public var material: Material {
        get { mesh.material }
        set { mesh.material = newValue }
    }

    /// Renders the quad into the renderer's active target or canvas.
    ///
    /// - Parameter renderer: The renderer used for the draw.
    public func render(_ renderer: MetalRenderer) {
        updateUVOrientation()
        renderer.render(scene, camera)
    }

    /// Disposes the quad geometry.
    public func dispose() {
        mesh.geometry.dispose()
    }

    private func updateUVOrientation() {
        if let basic = material as? MeshBasicMaterial {
            setFlipVerticalUV(basic.map?.isRenderTargetTexture ?? true)
        } else {
            setFlipVerticalUV(true)
        }
    }

    private func setFlipVerticalUV(_ flip: Bool) {
        guard flip != isUVFlipped,
            let uv = mesh.geometry.attributes["uv"] as? BufferAttribute
        else { return }
        for index in 0..<uv.count {
            uv.setXY(index, uv.getX(index), 1 - uv.getY(index))
        }
        uv.needsUpdate = true
        isUVFlipped = flip
    }
}
