import CoreGraphics
import ThreeCore
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeRenderMetal
import ThreeTextures

/// A post-processing pass that applies a depth-of-field bokeh effect.
///
/// The pass renders the scene with a depth material into an internal RGBA-packed depth target,
/// then blurs the read buffer using the bokeh shader controlled by `focus`, `aperture`, and
/// `maxblur`.
///
/// ```js
/// const bokehPass = new BokehPass( scene, camera, {
///   focus: 500,
///   aperture: 5,
///   maxblur: 0.01
/// } );
/// composer.addPass( bokehPass );
/// ```
///
/// ```swift
/// let bokehPass = BokehPass(scene: scene, camera: camera, focus: 500, aperture: 5, maxblur: 0.01)
/// composer.addPass(bokehPass)
/// ```
@MainActor
public final class BokehPass: Pass {
    /// The scene to render depth for.
    public let scene: Scene

    /// The camera providing near and far clip planes.
    public var camera: Camera

    /// The pass uniforms: `tColor`, `tDepth`, `focus`, `aspect`, `aperture`, `maxblur`,
    /// `nearClip`, and `farClip`.
    public var uniforms: [String: Uniform] {
        materialBokeh.uniforms
    }

    /// The bokeh composite material.
    public let materialBokeh: ShaderMaterial

    private let depthMaterial: ShaderMaterial
    private let fsQuad: FullScreenQuad
    private var renderTargetDepth: MetalRenderTarget?
    private var depthWidth = 1
    private var depthHeight = 1

    /// Creates a bokeh pass.
    ///
    /// - Parameters:
    ///   - scene: The scene to render depth for.
    ///   - camera: The camera.
    ///   - focus: The focus distance along the camera view direction. Defaults to `1`.
    ///   - aperture: The aperture controlling depth of field. Defaults to `0.025`.
    ///   - maxblur: The maximum blur amount. Defaults to `1`.
    public init(
        scene: Scene,
        camera: Camera,
        focus: CGFloat = 1.0,
        aperture: CGFloat = 0.025,
        maxblur: CGFloat = 1.0,
    ) {
        self.scene = scene
        self.camera = camera

        let depthTarget = Self.makeDepthTarget(width: 1, height: 1)
        let bokehUniforms = BokehShader().uniforms
        bokehUniforms["tDepth"]?.value = depthTarget?.texture ?? Texture()
        bokehUniforms["focus"]?.value = focus
        bokehUniforms["aperture"]?.value = aperture
        bokehUniforms["maxblur"]?.value = maxblur
        let initialAspect: CGFloat
        if let perspective = camera as? PerspectiveCamera {
            initialAspect = perspective.aspect
        } else {
            initialAspect = 1
        }
        bokehUniforms["aspect"]?.value = initialAspect
        if let perspective = camera as? PerspectiveCamera {
            bokehUniforms["nearClip"]?.value = perspective.near
            bokehUniforms["farClip"]?.value = perspective.far
        } else if let orthographic = camera as? OrthographicCamera {
            bokehUniforms["nearClip"]?.value = orthographic.near
            bokehUniforms["farClip"]?.value = orthographic.far
        }

        let material = ShaderMaterial(
            parameters: .init(
                name: BokehShader().name,
                defines: BokehShader.defaultDefines,
                uniforms: bokehUniforms,
                vertexShader: CopyShader.defaultVertexShader,
                fragmentShader: BokehShader.defaultFragmentShader,
            )
        )
        let depthMaterial = ShaderMaterial(
            parameters: .init(
                name: "BokehDepthMaterial",
                uniforms: [
                    "nearClip": Uniform(CGFloat(1)),
                    "farClip": Uniform(CGFloat(1000)),
                ],
                vertexShader: """
                    uniform mat4 modelViewMatrix;
                    uniform mat4 projectionMatrix;
                    attribute vec3 position;
                    varying float vViewZ;
                    void main() {
                        vViewZ = (modelViewMatrix * vec4(position, 1.0)).z;
                        gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
                    }
                    """,
                fragmentShader: """
                    uniform float nearClip;
                    uniform float farClip;
                    varying float vViewZ;
                    void main() {
                        float depth = ((nearClip + vViewZ) * farClip) / ((farClip - nearClip) * vViewZ);
                        if (depth <= 0.0) {
                            gl_FragColor = vec4(0.0, 0.0, 0.0, 0.0);
                        } else if (depth >= 1.0) {
                            gl_FragColor = vec4(1.0, 1.0, 1.0, 1.0);
                        } else {
                            float x = depth * 16777216.0;
                            float vuf1 = floor(x);
                            float af = x - vuf1;
                            float y = vuf1 * (1.0 / 256.0);
                            float vuf2 = floor(y);
                            float bf = y - vuf2;
                            float z = vuf2 * (1.0 / 256.0);
                            float vuf3 = floor(z);
                            float gf = z - vuf3;
                            gl_FragColor = vec4(
                                vuf3 / 255.0,
                                gf * (256.0 / 255.0),
                                bf * (256.0 / 255.0),
                                af
                            );
                        }
                    }
                    """,
            )
        )

        self.materialBokeh = material
        self.depthMaterial = depthMaterial
        self.fsQuad = FullScreenQuad(material: material)
        self.renderTargetDepth = depthTarget
        super.init()
    }

    /// Renders packed depth, then composites the bokeh blur.
    ///
    /// - Parameters:
    ///   - renderer: The renderer executing the chain.
    ///   - writeBuffer: The destination buffer when not rendering to the canvas.
    ///   - readBuffer: The buffer holding the previous pass result.
    ///   - deltaTime: The elapsed time in seconds.
    ///   - maskActive: Whether a mask is currently active.
    public override func render(
        renderer: MetalRenderer,
        writeBuffer: MetalRenderTarget,
        readBuffer: MetalRenderTarget,
        deltaTime: CGFloat,
        maskActive: Bool,
    ) {
        let oldClearColor = renderer.getClearColor()
        let oldClearAlpha = renderer.getClearAlpha()
        let oldBackground = scene.background
        var overridden: [(mesh: Mesh, material: Material)] = []
        scene.traverse { object in
            guard let mesh = object as? Mesh, mesh.materialArray == nil else { return }
            overridden.append((mesh, mesh.material))
            mesh.material = depthMaterial
        }
        defer {
            for entry in overridden {
                entry.mesh.material = entry.material
            }
            scene.background = oldBackground
            renderer.setClearColor(oldClearColor, alpha: oldClearAlpha)
        }
        scene.background = nil
        renderer.setClearColor(Color(1, 1, 1), alpha: 1)

        let nearClip: CGFloat
        let farClip: CGFloat
        if let perspective = camera as? PerspectiveCamera {
            nearClip = perspective.near
            farClip = perspective.far
        } else if let orthographic = camera as? OrthographicCamera {
            nearClip = orthographic.near
            farClip = orthographic.far
        } else {
            nearClip = (uniforms["nearClip"]?.value as? CGFloat) ?? 1
            farClip = (uniforms["farClip"]?.value as? CGFloat) ?? 1000
        }
        depthMaterial.uniforms["nearClip"]?.value = nearClip
        depthMaterial.uniforms["farClip"]?.value = farClip

        if let renderTargetDepth {
            renderer.setRenderTarget(renderTargetDepth)
            renderer.clear()
            renderer.render(scene, camera)
            uniforms["tDepth"]?.value = renderTargetDepth.texture
        }

        uniforms["tColor"]?.value = readBuffer.texture
        uniforms["nearClip"]?.value = nearClip
        uniforms["farClip"]?.value = farClip
        fsQuad.material = materialBokeh

        if renderToScreen {
            renderer.setRenderTarget(nil)
            fsQuad.render(renderer)
        } else {
            renderer.setRenderTarget(writeBuffer)
            fsQuad.render(renderer)
        }
    }

    /// Resizes the depth target and updates the aspect uniform.
    ///
    /// - Parameters:
    ///   - width: The effective width in pixels.
    ///   - height: The effective height in pixels.
    public override func setSize(width: Int, height: Int) {
        let newWidth = max(1, width)
        let newHeight = max(1, height)
        guard newWidth != depthWidth || newHeight != depthHeight || renderTargetDepth == nil else { return }
        depthWidth = newWidth
        depthHeight = newHeight
        renderTargetDepth?.dispose()
        renderTargetDepth = Self.makeDepthTarget(width: newWidth, height: newHeight)
        if let renderTargetDepth {
            uniforms["tDepth"]?.value = renderTargetDepth.texture
        }
        uniforms["aspect"]?.value = CGFloat(newWidth) / CGFloat(newHeight)
    }

    /// Disposes the depth target, materials, and quad geometry.
    public override func dispose() {
        renderTargetDepth?.dispose()
        depthMaterial.dispose()
        materialBokeh.dispose()
        fsQuad.dispose()
    }

    private static func makeDepthTarget(width: Int, height: Int) -> MetalRenderTarget? {
        guard
            let target = try? MetalRenderTarget(
                width: max(1, width),
                height: max(1, height),
                pixelFormat: .rgba16Float,
                depthFormat: .depth32Float,
            )
        else {
            return nil
        }
        target.texture.name = "BokehPass.depth"
        target.texture.minFilter = .nearest
        target.texture.magFilter = .nearest
        return target
    }
}
