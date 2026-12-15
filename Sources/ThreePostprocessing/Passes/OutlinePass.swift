import CoreGraphics
import Foundation
import Metal
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeRenderMetal
import ThreeTextures

/// A post-processing pass that renders outlines around selected objects.
///
/// The pass renders a packed depth buffer for unselected geometry, a mask for
/// selected geometry, detects edges, blurs them at full and half resolution, and
/// composites the result over the read buffer.
///
/// ```js
/// const outlinePass = new OutlinePass( resolution, scene, camera );
/// composer.addPass( outlinePass );
/// ```
///
/// ```swift
/// let outlinePass = OutlinePass(resolution: resolution, scene: scene, camera: camera)
/// composer.addPass(outlinePass)
/// ```
@MainActor
public final class OutlinePass: Pass {
    /// Horizontal blur direction.
    public static let blurDirectionX = Vector2(1, 0)
    /// Vertical blur direction.
    public static let blurDirectionY = Vector2(0, 1)

    /// The scene to render.
    public var renderScene: Scene
    /// The camera used to render.
    public var renderCamera: Camera
    /// The selected objects that receive an outline.
    public var selectedObjects: [Object3D]
    /// The visible edge color.
    public var visibleEdgeColor: Color
    /// The hidden edge color.
    public var hiddenEdgeColor: Color
    /// The edge glow multiplier.
    public var edgeGlow: CGFloat = 0
    /// Whether to apply a pattern texture inside the mask.
    public var usePatternTexture: Bool = false
    /// The optional pattern texture.
    public var patternTexture: Texture?
    /// The edge thickness.
    public var edgeThickness: CGFloat = 1
    /// The edge strength.
    public var edgeStrength: CGFloat = 3
    /// The downsampling divisor.
    public var downSampleRatio: CGFloat = 2 {
        didSet { setSize(width: resolution.width > 0 ? Int(resolution.x) : 1, height: Int(resolution.y)) }
    }
    /// The pulse period in seconds; `0` disables pulsing.
    public var pulsePeriod: CGFloat = 0
    /// The effect resolution.
    public var resolution: Vector2

    /// The full-resolution mask buffer.
    public private(set) var renderTargetMaskBuffer: MetalRenderTarget
    /// The packed depth buffer.
    public private(set) var renderTargetDepthBuffer: MetalRenderTarget
    /// The downsampled mask buffer.
    public private(set) var renderTargetMaskDownSampleBuffer: MetalRenderTarget
    /// The first blur buffer.
    public private(set) var renderTargetBlurBuffer1: MetalRenderTarget
    /// The second blur buffer.
    public private(set) var renderTargetBlurBuffer2: MetalRenderTarget
    /// The first edge buffer.
    public private(set) var renderTargetEdgeBuffer1: MetalRenderTarget
    /// The second edge buffer.
    public private(set) var renderTargetEdgeBuffer2: MetalRenderTarget

    /// The material used to render packed depth.
    public let depthMaterial: MeshDepthMaterial
    /// The material used to prepare the selection mask.
    public let prepareMaskMaterial: ShaderMaterial
    /// The edge detection material.
    public let edgeDetectionMaterial: ShaderMaterial
    /// The full-resolution separable blur material.
    public let separableBlurMaterial1: ShaderMaterial
    /// The half-resolution separable blur material.
    public let separableBlurMaterial2: ShaderMaterial
    /// The additive overlay material.
    public let overlayMaterial: ShaderMaterial
    /// The copy material used to downsample the mask and finish the pass.
    public let materialCopy: ShaderMaterial
    /// The copy material uniforms.
    public let copyUniforms: [String: Uniform]

    private let fsQuad: FullScreenQuad
    private var oldClearAlpha: CGFloat = 1
    private var selectionCache: Set<ObjectIdentifier> = []
    private var selectionMeshes: [ObjectIdentifier: Object3D] = [:]
    private var visibilityCache: [ObjectIdentifier: Bool] = [:]
    private var tempPulseColor1 = Color()
    private var tempPulseColor2 = Color()
    private var textureMatrix = Matrix4()

    /// Creates an outline pass.
    ///
    /// - Parameters:
    ///   - resolution: The effect resolution. Defaults to `256 x 256`.
    ///   - scene: The scene to render.
    ///   - camera: The camera used to render.
    ///   - selectedObjects: The objects that receive an outline.
    public init(
        resolution: Vector2? = nil,
        scene: Scene,
        camera: Camera,
        selectedObjects: [Object3D] = [],
    ) {
        self.renderScene = scene
        self.renderCamera = camera
        self.selectedObjects = selectedObjects
        self.resolution = resolution?.clone() ?? Vector2(256, 256)
        self.visibleEdgeColor = Color(1, 1, 1)
        self.hiddenEdgeColor = Color(0.1, 0.04, 0.02)

        let resx = max(1, Int((self.resolution.x / self.downSampleRatio).rounded()))
        let resy = max(1, Int((self.resolution.y / self.downSampleRatio).rounded()))

        let monitorName = "OutlinePass.mask"
        let maskTarget = Self.makeTarget(
            width: Int(self.resolution.x),
            height: Int(self.resolution.y),
            format: .rgba8Unorm,
        )
        maskTarget.texture.name = monitorName
        renderTargetMaskBuffer = maskTarget

        let depthMaterial = MeshDepthMaterial()
        depthMaterial.side = DoubleSide
        depthMaterial.depthPacking = RGBADepthPacking
        depthMaterial.blending = NoBlending
        self.depthMaterial = depthMaterial

        let prepareMaskMaterial = Self.makePrepareMaskMaterial(camera: camera)
        prepareMaskMaterial.side = DoubleSide
        self.prepareMaskMaterial = prepareMaskMaterial

        let depthTarget = Self.makeTarget(
            width: Int(self.resolution.x),
            height: Int(self.resolution.y),
            format: .rgba16Float,
        )
        depthTarget.texture.name = "OutlinePass.depth"
        renderTargetDepthBuffer = depthTarget

        let maskDown = Self.makeTarget(width: resx, height: resy, format: .rgba16Float, depth: false)
        maskDown.texture.name = "OutlinePass.depthDownSample"
        renderTargetMaskDownSampleBuffer = maskDown

        let blur1 = Self.makeTarget(width: resx, height: resy, format: .rgba16Float, depth: false)
        blur1.texture.name = "OutlinePass.blur1"
        renderTargetBlurBuffer1 = blur1

        let blur2 = Self.makeTarget(
            width: max(1, Int((CGFloat(resx) / 2).rounded())),
            height: max(1, Int((CGFloat(resy) / 2).rounded())),
            format: .rgba16Float,
            depth: false,
        )
        blur2.texture.name = "OutlinePass.blur2"
        renderTargetBlurBuffer2 = blur2

        let edgeMaterial = Self.makeEdgeDetectionMaterial()
        self.edgeDetectionMaterial = edgeMaterial

        let edge1 = Self.makeTarget(width: resx, height: resy, format: .rgba16Float, depth: false)
        edge1.texture.name = "OutlinePass.edge1"
        renderTargetEdgeBuffer1 = edge1

        let edge2 = Self.makeTarget(
            width: max(1, Int((CGFloat(resx) / 2).rounded())),
            height: max(1, Int((CGFloat(resy) / 2).rounded())),
            format: .rgba16Float,
            depth: false,
        )
        edge2.texture.name = "OutlinePass.edge2"
        renderTargetEdgeBuffer2 = edge2

        let blurMaterial1 = Self.makeSeparableBlurMaterial(maxRadius: 4)
        blurMaterial1.uniforms["texSize"]?.value = Vector2(CGFloat(resx), CGFloat(resy))
        blurMaterial1.uniforms["kernelRadius"]?.value = CGFloat(1)
        self.separableBlurMaterial1 = blurMaterial1

        let blurMaterial2 = Self.makeSeparableBlurMaterial(maxRadius: 4)
        blurMaterial2.uniforms["texSize"]?.value = Vector2(
            CGFloat(max(1, Int((CGFloat(resx) / 2).rounded()))),
            CGFloat(max(1, Int((CGFloat(resy) / 2).rounded()))),
        )
        blurMaterial2.uniforms["kernelRadius"]?.value = CGFloat(4)
        self.separableBlurMaterial2 = blurMaterial2

        let overlay = Self.makeOverlayMaterial()
        self.overlayMaterial = overlay

        let copyUniforms: [String: Uniform] = [
            "tDiffuse": Uniform(Texture()),
            "opacity": Uniform(CGFloat(1)),
        ]
        self.copyUniforms = copyUniforms
        let copyShader = CopyShader()
        let copyMaterial = ShaderMaterial(
            parameters: .init(
                name: "OutlineCopy",
                blending: NoBlending,
                depthTest: false,
                depthWrite: false,
                uniforms: copyUniforms,
                vertexShader: copyShader.vertexShader,
                fragmentShader: copyShader.fragmentShader,
            )
        )
        self.materialCopy = copyMaterial
        self.fsQuad = FullScreenQuad(material: copyMaterial)
        super.init()
        needsSwap = false
    }

    /// Releases the render targets, materials, and quad geometry.
    public override func dispose() {
        renderTargetMaskBuffer.dispose()
        renderTargetDepthBuffer.dispose()
        renderTargetMaskDownSampleBuffer.dispose()
        renderTargetBlurBuffer1.dispose()
        renderTargetBlurBuffer2.dispose()
        renderTargetEdgeBuffer1.dispose()
        renderTargetEdgeBuffer2.dispose()
        depthMaterial.dispose()
        prepareMaskMaterial.dispose()
        edgeDetectionMaterial.dispose()
        separableBlurMaterial1.dispose()
        separableBlurMaterial2.dispose()
        overlayMaterial.dispose()
        materialCopy.dispose()
        fsQuad.dispose()
    }

    /// Resizes all internal buffers and updates blur size uniforms.
    ///
    /// - Parameters:
    ///   - width: The new width in pixels.
    ///   - height: The new height in pixels.
    public override func setSize(width: Int, height: Int) {
        let w = max(1, width)
        let h = max(1, height)
        resolution.set(CGFloat(w), CGFloat(h))
        renderTargetMaskBuffer.dispose()
        renderTargetDepthBuffer.dispose()
        renderTargetMaskBuffer = Self.makeTarget(width: w, height: h, format: .rgba8Unorm)
        renderTargetMaskBuffer.texture.name = "OutlinePass.mask"
        renderTargetDepthBuffer = Self.makeTarget(width: w, height: h, format: .rgba16Float)
        renderTargetDepthBuffer.texture.name = "OutlinePass.depth"

        let resx = max(1, Int((CGFloat(w) / downSampleRatio).rounded()))
        let resy = max(1, Int((CGFloat(h) / downSampleRatio).rounded()))
        replaceTarget(
            &renderTargetMaskDownSampleBuffer,
            width: resx,
            height: resy,
            name: "OutlinePass.depthDownSample",
        )
        replaceTarget(&renderTargetBlurBuffer1, width: resx, height: resy, name: "OutlinePass.blur1")
        replaceTarget(&renderTargetEdgeBuffer1, width: resx, height: resy, name: "OutlinePass.edge1")
        separableBlurMaterial1.uniforms["texSize"]?.value = Vector2(CGFloat(resx), CGFloat(resy))

        let qx = max(1, Int((CGFloat(resx) / 2).rounded()))
        let qy = max(1, Int((CGFloat(resy) / 2).rounded()))
        replaceTarget(&renderTargetBlurBuffer2, width: qx, height: qy, name: "OutlinePass.blur2")
        replaceTarget(&renderTargetEdgeBuffer2, width: qx, height: qy, name: "OutlinePass.edge2")
        separableBlurMaterial2.uniforms["texSize"]?.value = Vector2(CGFloat(qx), CGFloat(qy))
    }

    /// Runs the outline effect and composites it over the read buffer.
    ///
    /// - Parameters:
    ///   - renderer: The renderer executing the pass chain.
    ///   - writeBuffer: The write buffer.
    ///   - readBuffer: The read buffer holding the previous pass result.
    ///   - deltaTime: The elapsed time in seconds.
    ///   - maskActive: Whether a mask is active.
    public override func render(
        renderer: MetalRenderer,
        writeBuffer: MetalRenderTarget,
        readBuffer: MetalRenderTarget,
        deltaTime: CGFloat,
        maskActive: Bool,
    ) {
        guard !selectedObjects.isEmpty else {
            if renderToScreen {
                fsQuad.material = materialCopy
                copyUniforms["tDiffuse"]?.value = readBuffer.texture
                renderer.setRenderTarget(nil)
                fsQuad.render(renderer)
            }
            return
        }

        let oldClearColor = renderer.getClearColor()
        let oldClearAlpha = renderer.getClearAlpha()
        let oldAutoClear = renderer.autoClear
        renderer.autoClear = false
        renderer.setClearColor(Color(0xffffff), alpha: 1)
        updateSelectionCache()
        changeVisibilityOfSelectedObjects(false)

        let currentBackground = renderScene.background
        let currentOverrideMaterial = renderScene.overrideMaterial
        renderScene.background = nil

        withOverrideMaterial(depthMaterial) {
            renderer.setRenderTarget(renderTargetDepthBuffer)
            renderer.clear()
            renderer.render(renderScene, renderCamera)
        }

        changeVisibilityOfSelectedObjects(true)
        visibilityCache.removeAll(keepingCapacity: true)
        updateTextureMatrix()
        changeVisibilityOfNonSelectedObjects(false)

        withOverrideMaterial(prepareMaskMaterial) {
            let nearFar = cameraNearFar(renderCamera)
            prepareMaskMaterial.uniforms["cameraNearFar"]?.value = Vector2(nearFar.0, nearFar.1)
            prepareMaskMaterial.uniforms["depthTexture"]?.value = renderTargetDepthBuffer.texture
            prepareMaskMaterial.uniforms["textureMatrix"]?.value = textureMatrix
            renderer.setRenderTarget(renderTargetMaskBuffer)
            renderer.clear()
            renderer.render(renderScene, renderCamera)
        }

        changeVisibilityOfNonSelectedObjects(true)
        visibilityCache.removeAll(keepingCapacity: true)
        selectionCache.removeAll(keepingCapacity: true)
        selectionMeshes.removeAll(keepingCapacity: true)
        renderScene.background = currentBackground
        renderScene.overrideMaterial = currentOverrideMaterial

        fsQuad.material = materialCopy
        copyUniforms["tDiffuse"]?.value = renderTargetMaskBuffer.texture
        renderer.setRenderTarget(renderTargetMaskDownSampleBuffer)
        renderer.clear()
        fsQuad.render(renderer)

        tempPulseColor1.copy(visibleEdgeColor)
        tempPulseColor2.copy(hiddenEdgeColor)
        if pulsePeriod > 0 {
            let now = CGFloat(Date().timeIntervalSince1970 * 1000)
            let scalar = (1 + 0.25) / 2 + cos(now * 0.01 / pulsePeriod) * (1 - 0.25) / 2
            tempPulseColor1.multiplyScalar(scalar)
            tempPulseColor2.multiplyScalar(scalar)
        }

        fsQuad.material = edgeDetectionMaterial
        edgeDetectionMaterial.uniforms["maskTexture"]?.value = renderTargetMaskDownSampleBuffer.texture
        edgeDetectionMaterial.uniforms["texSize"]?.value = Vector2(
            CGFloat(renderTargetMaskDownSampleBuffer.width),
            CGFloat(renderTargetMaskDownSampleBuffer.height),
        )
        edgeDetectionMaterial.uniforms["visibleEdgeColor"]?.value = tempPulseColor1
        edgeDetectionMaterial.uniforms["hiddenEdgeColor"]?.value = tempPulseColor2
        renderer.setRenderTarget(renderTargetEdgeBuffer1)
        renderer.clear()
        fsQuad.render(renderer)

        fsQuad.material = separableBlurMaterial1
        separableBlurMaterial1.uniforms["colorTexture"]?.value = renderTargetEdgeBuffer1.texture
        separableBlurMaterial1.uniforms["direction"]?.value = OutlinePass.blurDirectionX
        separableBlurMaterial1.uniforms["kernelRadius"]?.value = CGFloat(edgeThickness)
        renderer.setRenderTarget(renderTargetBlurBuffer1)
        renderer.clear()
        fsQuad.render(renderer)
        separableBlurMaterial1.uniforms["colorTexture"]?.value = renderTargetBlurBuffer1.texture
        separableBlurMaterial1.uniforms["direction"]?.value = OutlinePass.blurDirectionY
        renderer.setRenderTarget(renderTargetEdgeBuffer1)
        renderer.clear()
        fsQuad.render(renderer)

        fsQuad.material = separableBlurMaterial2
        separableBlurMaterial2.uniforms["colorTexture"]?.value = renderTargetEdgeBuffer1.texture
        separableBlurMaterial2.uniforms["direction"]?.value = OutlinePass.blurDirectionX
        renderer.setRenderTarget(renderTargetBlurBuffer2)
        renderer.clear()
        fsQuad.render(renderer)
        separableBlurMaterial2.uniforms["colorTexture"]?.value = renderTargetBlurBuffer2.texture
        separableBlurMaterial2.uniforms["direction"]?.value = OutlinePass.blurDirectionY
        renderer.setRenderTarget(renderTargetEdgeBuffer2)
        renderer.clear()
        fsQuad.render(renderer)

        fsQuad.material = overlayMaterial
        overlayMaterial.uniforms["maskTexture"]?.value = renderTargetMaskBuffer.texture
        overlayMaterial.uniforms["edgeTexture1"]?.value = renderTargetEdgeBuffer1.texture
        overlayMaterial.uniforms["edgeTexture2"]?.value = renderTargetEdgeBuffer2.texture
        overlayMaterial.uniforms["patternTexture"]?.value = patternTexture ?? Texture()
        overlayMaterial.uniforms["edgeStrength"]?.value = CGFloat(edgeStrength)
        overlayMaterial.uniforms["edgeGlow"]?.value = CGFloat(edgeGlow)
        overlayMaterial.uniforms["usePatternTexture"]?.value = usePatternTexture
        renderer.setRenderTarget(readBuffer)
        fsQuad.render(renderer)

        renderer.setClearColor(oldClearColor, alpha: oldClearAlpha)
        renderer.autoClear = oldAutoClear

        if renderToScreen {
            fsQuad.material = materialCopy
            copyUniforms["tDiffuse"]?.value = readBuffer.texture
            renderer.setRenderTarget(nil)
            fsQuad.render(renderer)
        }
    }

    // MARK: - Selection helpers

    private func updateSelectionCache() {
        selectionCache.removeAll(keepingCapacity: true)
        selectionMeshes.removeAll(keepingCapacity: true)
        for selected in selectedObjects {
            selected.traverse { object in
                if object is Mesh {
                    let id = ObjectIdentifier(object)
                    selectionCache.insert(id)
                    selectionMeshes[id] = object
                }
            }
        }
    }

    private func changeVisibilityOfSelectedObjects(_ visible: Bool) {
        for id in selectionCache {
            guard let object = selectionMeshes[id] else { continue }
            if visible {
                if let cached = visibilityCache[id] { object.visible = cached }
            } else {
                visibilityCache[id] = object.visible
                object.visible = false
            }
        }
    }

    private func changeVisibilityOfNonSelectedObjects(_ visible: Bool) {
        renderScene.traverse { object in
            if object is Points || object is Line {
                let id = ObjectIdentifier(object)
                if visible {
                    if let cached = visibilityCache[id] { object.visible = cached }
                } else {
                    visibilityCache[id] = object.visible
                    object.visible = false
                }
            } else if object is Mesh || object is Sprite {
                let id = ObjectIdentifier(object)
                if !selectionCache.contains(id) {
                    let previous = object.visible
                    if !visible || visibilityCache[id] == true {
                        object.visible = visible
                    }
                    visibilityCache[id] = previous
                }
            }
        }
    }

    private func updateTextureMatrix() {
        textureMatrix.set(
            0.5,
            0,
            0,
            0.5,
            0,
            0.5,
            0,
            0.5,
            0,
            0,
            0.5,
            0.5,
            0,
            0,
            0,
            1,
        )
        textureMatrix.multiply(renderCamera.projectionMatrix)
        textureMatrix.multiply(renderCamera.matrixWorldInverse)
    }

    private func withOverrideMaterial(_ material: Material, _ body: () -> Void) {
        var overridden: [(Mesh, Material)] = []
        renderScene.traverse { object in
            guard let mesh = object as? Mesh, mesh.materialArray == nil else { return }
            overridden.append((mesh, mesh.material))
            mesh.material = material
        }
        body()
        for entry in overridden {
            entry.0.material = entry.1
        }
    }

    private func cameraNearFar(_ camera: Camera) -> (CGFloat, CGFloat) {
        if let perspective = camera as? PerspectiveCamera { return (perspective.near, perspective.far) }
        if let orthographic = camera as? OrthographicCamera { return (orthographic.near, orthographic.far) }
        return (0.1, 2000)
    }

    private static func makeTarget(
        width: Int,
        height: Int,
        format: MTLPixelFormat = .rgba8Unorm,
        depth: Bool = true,
    ) -> MetalRenderTarget {
        try! MetalRenderTarget(
            width: max(1, width),
            height: max(1, height),
            pixelFormat: format,
            depthFormat: depth ? .depth32Float : .invalid,
        )
    }

    private func replaceTarget(_ target: inout MetalRenderTarget, width: Int, height: Int, name: String) {
        target.dispose()
        target = Self.makeTarget(width: width, height: height, format: .rgba16Float, depth: false)
        target.texture.name = name
    }

    // MARK: - Materials

    private static func makePrepareMaskMaterial(camera: Camera) -> ShaderMaterial {
        let depthFunction = camera is PerspectiveCamera ? "perspectiveDepthToViewZ" : "orthographicDepthToViewZ"
        let fragment = """
            #include <packing>
            varying vec4 vPosition;
            varying vec4 projTexCoord;
            uniform sampler2D depthTexture;
            uniform vec2 cameraNearFar;
            void main() {
                float depth = unpackRGBAToDepth(texture2DProj(depthTexture, projTexCoord));
                float viewZ = - \(depthFunction)(depth, cameraNearFar.x, cameraNearFar.y);
                float depthTest = (-vPosition.z > viewZ) ? 1.0 : 0.0;
                gl_FragColor = vec4(0.0, depthTest, 1.0, 1.0);
            }
            """
        let vertex = """
            varying vec4 projTexCoord;
            varying vec4 vPosition;
            uniform mat4 textureMatrix;
            void main() {
                vec4 worldPosition = modelMatrix * vec4(position, 1.0);
                vec4 mvPosition = viewMatrix * worldPosition;
                vPosition = mvPosition;
                projTexCoord = textureMatrix * worldPosition;
                gl_Position = projectionMatrix * mvPosition;
            }
            """
        return ShaderMaterial(
            parameters: .init(
                name: "OutlinePrepareMask",
                uniforms: [
                    "depthTexture": Uniform(Texture()),
                    "cameraNearFar": Uniform(Vector2(0.5, 0.5)),
                    "textureMatrix": Uniform(Matrix4()),
                ],
                vertexShader: vertex,
                fragmentShader: fragment,
            )
        )
    }

    private static func makeEdgeDetectionMaterial() -> ShaderMaterial {
        let vertex = """
            varying vec2 vUv;
            void main() {
                vUv = uv;
                gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
            }
            """
        let fragment = """
            varying vec2 vUv;
            uniform sampler2D maskTexture;
            uniform vec2 texSize;
            uniform vec3 visibleEdgeColor;
            uniform vec3 hiddenEdgeColor;
            void main() {
                vec2 invSize = 1.0 / texSize;
                vec4 uvOffset = vec4(1.0, 0.0, 0.0, 1.0) * vec4(invSize, invSize);
                vec4 c1 = texture2D(maskTexture, vUv + uvOffset.xy);
                vec4 c2 = texture2D(maskTexture, vUv - uvOffset.xy);
                vec4 c3 = texture2D(maskTexture, vUv + uvOffset.yw);
                vec4 c4 = texture2D(maskTexture, vUv - uvOffset.yw);
                float diff1 = (c1.r - c2.r) * 0.5;
                float diff2 = (c3.r - c4.r) * 0.5;
                float d = length(vec2(diff1, diff2));
                float a1 = min(c1.g, c2.g);
                float a2 = min(c3.g, c4.g);
                float visibilityFactor = min(a1, a2);
                vec3 edgeColor = 1.0 - visibilityFactor > 0.001 ? visibleEdgeColor : hiddenEdgeColor;
                gl_FragColor = vec4(edgeColor, 1.0) * vec4(d);
            }
            """
        return ShaderMaterial(
            parameters: .init(
                name: "OutlineEdgeDetection",
                uniforms: [
                    "maskTexture": Uniform(Texture()),
                    "texSize": Uniform(Vector2(0.5, 0.5)),
                    "visibleEdgeColor": Uniform(Color(1, 1, 1)),
                    "hiddenEdgeColor": Uniform(Color(1, 1, 1)),
                ],
                vertexShader: vertex,
                fragmentShader: fragment,
            )
        )
    }

    private static func makeSeparableBlurMaterial(maxRadius: Int) -> ShaderMaterial {
        let vertex = """
            varying vec2 vUv;
            void main() {
                vUv = uv;
                gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
            }
            """
        let fragment = """
            #include <common>
            varying vec2 vUv;
            uniform sampler2D colorTexture;
            uniform vec2 texSize;
            uniform vec2 direction;
            uniform float kernelRadius;
            float gaussianPdf(in float x, in float sigma) {
                return 0.39894 * exp(-0.5 * x * x / (sigma * sigma)) / sigma;
            }
            void main() {
                vec2 invSize = 1.0 / texSize;
                float sigma = kernelRadius / 2.0;
                float weightSum = gaussianPdf(0.0, sigma);
                vec4 diffuseSum = texture2D(colorTexture, vUv) * weightSum;
                vec2 delta = direction * invSize * kernelRadius / float(\(maxRadius));
                vec2 uvOffset = delta;
                for (int i = 1; i <= \(maxRadius); i++) {
                    float x = kernelRadius * float(i) / float(\(maxRadius));
                    float w = gaussianPdf(x, sigma);
                    vec4 sample1 = texture2D(colorTexture, vUv + uvOffset);
                    vec4 sample2 = texture2D(colorTexture, vUv - uvOffset);
                    diffuseSum += ((sample1 + sample2) * w);
                    weightSum += (2.0 * w);
                    uvOffset += delta;
                }
                gl_FragColor = diffuseSum / weightSum;
            }
            """
        return ShaderMaterial(
            parameters: .init(
                name: "OutlineSeparableBlur",
                defines: ["MAX_RADIUS": "\(maxRadius)"],
                uniforms: [
                    "colorTexture": Uniform(Texture()),
                    "texSize": Uniform(Vector2(0.5, 0.5)),
                    "direction": Uniform(Vector2(0.5, 0.5)),
                    "kernelRadius": Uniform(CGFloat(1)),
                ],
                vertexShader: vertex,
                fragmentShader: fragment,
            )
        )
    }

    private static func makeOverlayMaterial() -> ShaderMaterial {
        let vertex = """
            varying vec2 vUv;
            void main() {
                vUv = uv;
                gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
            }
            """
        let fragment = """
            varying vec2 vUv;
            uniform sampler2D maskTexture;
            uniform sampler2D edgeTexture1;
            uniform sampler2D edgeTexture2;
            uniform sampler2D patternTexture;
            uniform float edgeStrength;
            uniform float edgeGlow;
            uniform bool usePatternTexture;
            void main() {
                vec4 edgeValue1 = texture2D(edgeTexture1, vUv);
                vec4 edgeValue2 = texture2D(edgeTexture2, vUv);
                vec4 maskColor = texture2D(maskTexture, vUv);
                vec4 patternColor = texture2D(patternTexture, 6.0 * vUv);
                float visibilityFactor = 1.0 - maskColor.g > 0.0 ? 1.0 : 0.5;
                vec4 edgeValue = edgeValue1 + edgeValue2 * edgeGlow;
                vec4 finalColor = edgeStrength * maskColor.r * edgeValue;
                if (usePatternTexture)
                    finalColor += visibilityFactor * (1.0 - maskColor.r) * (1.0 - patternColor.r);
                gl_FragColor = finalColor;
            }
            """
        let material = ShaderMaterial(
            parameters: .init(
                name: "OutlineOverlay",
                uniforms: [
                    "maskTexture": Uniform(Texture()),
                    "edgeTexture1": Uniform(Texture()),
                    "edgeTexture2": Uniform(Texture()),
                    "patternTexture": Uniform(Texture()),
                    "edgeStrength": Uniform(CGFloat(1)),
                    "edgeGlow": Uniform(CGFloat(1)),
                    "usePatternTexture": Uniform(CGFloat(0)),
                ],
                vertexShader: vertex,
                fragmentShader: fragment,
            )
        )
        material.blending = AdditiveBlending
        material.depthTest = false
        material.depthWrite = false
        material.transparent = true
        return material
    }
}
