import CoreGraphics
import Foundation
import Metal
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeNodes
import ThreeObjects
import ThreeShaderTranspiler
import ThreeTextures
import os
import simd

/// Whether a Metal pixel format applies the sRGB transfer function when storing fragments.
func isSRGBPixelFormat(_ format: MTLPixelFormat) -> Bool {
    switch format {
    case .bgra8Unorm_srgb, .rgba8Unorm_srgb:
        return true
    default:
        return false
    }
}

/// Converts a linear working-space clear color into values the canvas pixel format expects.
func displayClearColor(_ color: Color, alpha: CGFloat, pixelFormat: MTLPixelFormat) -> MTLClearColor {
    var display = color
    if !isSRGBPixelFormat(pixelFormat) {
        ColorManagement.workingToColorSpace(&display, SRGBColorSpace)
    }
    return MTLClearColor(
        red: Double(display.r),
        green: Double(display.g),
        blue: Double(display.b),
        alpha: Double(alpha),
    )
}

/// Converts a WebGL-clip-space projection matrix to Metal clip space when needed.
func metalClipProjection(from projection: Matrix4, coordinateSystem: CoordinateSystem) -> Matrix4 {
    guard coordinateSystem == .webGL else { return projection }
    let remap = Matrix4(
        1,
        0,
        0,
        0,
        0,
        1,
        0,
        0,
        0,
        0,
        0.5,
        0.5,
        0,
        0,
        0,
        1,
    )
    var result = Matrix4()
    result.multiplyMatrices(remap, projection)
    return result
}

/// Output encoding settings shared by the scene render passes.
struct SceneRenderOutput: Sendable {
    let toneMapping: ToneMapping
    let toneMappingExposure: CGFloat
    let linearOutput: Bool
}

struct RendererStencilState: Hashable {
    var enabled = false
    var compare: StencilFunc = .always
    var reference = 0
    var readMask = 0xff
    var writeMask = 0xff
    var fail: StencilOp = .keep
    var zFail: StencilOp = .keep
    var zPass: StencilOp = .keep
    var clearValue: UInt32 = 0
    var locked = false
}

/// Encodes a scene of `Mesh`, `InstancedMesh`, `BatchedMesh`, `Line`, `Points`, and `Sprite`
/// objects using built-in materials into the canvas render target.
@MainActor
final class SceneRenderer {
    private let context: MetalContext
    private let pipelineCache: PipelineCache
    private let bufferUploader: BufferUploader
    let geometryUploader: GeometryUploader
    let textureUploader: TextureUploader
    private let shadowMapRenderer: ShadowMapRenderer
    private let environmentProcessor: PMREMProcessor
    private var autoEnvironmentCache: [Int: AutoEnvironmentEntry] = [:]
    private let instanceBufferCache: InstanceBufferCache
    private var depthTexture: (any MTLTexture)?
    private var depthTextureWidth = 0
    private var depthTextureHeight = 0
    private var depthTextureSampleCount = 1
    private var depthStates: [DepthStateKey: any MTLDepthStencilState] = [:]
    var colorWriteMask = true
    var depthWriteMask = true
    var stencilState = RendererStencilState()
    private static let logger = Logger(subsystem: "ThreeSwift", category: "ThreeRenderMetal")

    private(set) var lastShaderMaterialError: MetalRenderError?
    private var lineIndexCache: [LineCacheKey: LineIndexEntry] = [:]
    private var lineDistanceCache: [LineCacheKey: LineDistanceEntry] = [:]

    private struct DepthStateKey: Hashable {
        let test: Bool
        let write: Bool
        let function: Int
        let stencilActive: Bool
        let stencilCompare: Int
        let stencilReadMask: Int
        let stencilWriteMask: Int
        let stencilFail: Int
        let stencilZFail: Int
        let stencilZPass: Int
    }

    private struct LineCacheKey: Hashable {
        let geometryID: Int
        let kind: LineKind
    }

    private struct LineIndexEntry {
        let start: Int
        let count: Int
        let signature: GeometrySignature
        let buffer: MetalBufferHandle?
        let indexCount: Int
    }

    private struct LineDistanceEntry {
        let signature: GeometrySignature
        let buffer: MetalBufferHandle
        let count: Int
    }

    private struct FogState {
        let color: SIMD3<Double>
        let near: CGFloat
        let far: CGFloat
        let density: CGFloat
        let isExp2: Bool
    }

    private enum LitKind: Equatable {
        case lambert
        case phong
        case standard
    }

    @MainActor
    private struct LitMaterialValues {
        var color = SIMD3<Double>.zero
        var emissive = SIMD3<Double>.zero
        var specular = SIMD3<Double>.zero
        var shininess: CGFloat = 0
        var roughness: CGFloat = 0
        var metalness: CGFloat = 0
        var map: Texture?
        var lightMap: Texture?
        var aoMap: Texture?
        var emissiveMap: Texture?
        var bumpMap: Texture?
        var normalMap: Texture?
        var displacementMap: Texture?
        var roughnessMap: Texture?
        var metalnessMap: Texture?
        var alphaMap: Texture?
        var specularMap: Texture?
        var gradientMap: Texture?
        var normalMapType: NormalMapType = TangentSpaceNormalMap
        var normalScale = SIMD2<Double>(1, 1)
        var bumpScale: CGFloat = 1
        var displacementScale: CGFloat = 1
        var displacementBias: CGFloat = 0
        var aoMapIntensity: CGFloat = 1
        var lightMapIntensity: CGFloat = 1
        var flatShading = false
        var fog = true
        var opacity: CGFloat = 1
        var alphaTest: CGFloat = 0
        var isPhysical = false
        var clearcoat: CGFloat = 0
        var clearcoatRoughness: CGFloat = 0
        var clearcoatMap: Texture?
        var clearcoatRoughnessMap: Texture?
        var clearcoatNormalMap: Texture?
        var clearcoatNormalScale = SIMD2<Double>(1, 1)
        var transmission: CGFloat = 0
        var transmissionMap: Texture?
        var thickness: CGFloat = 0
        var thicknessMap: Texture?
        var attenuationDistance: CGFloat = .infinity
        var attenuationColor = SIMD3<Double>(1, 1, 1)
        var ior: CGFloat = 1.5
        var specularIntensity: CGFloat = 1
        var specularColor = SIMD3<Double>(1, 1, 1)

        private init() {}

        init(lambert: MeshLambertMaterial) {
            self.init()
            color = SIMD3<Double>(lambert.color.r, lambert.color.g, lambert.color.b)
            emissive =
                SIMD3<Double>(lambert.emissive.r, lambert.emissive.g, lambert.emissive.b)
                * lambert.emissiveIntensity
            map = lambert.map
            lightMap = lambert.lightMap
            aoMap = lambert.aoMap
            emissiveMap = lambert.emissiveMap
            bumpMap = lambert.bumpMap
            normalMap = lambert.normalMap
            displacementMap = lambert.displacementMap
            alphaMap = lambert.alphaMap
            specularMap = lambert.specularMap
            normalMapType = lambert.normalMapType
            normalScale = SIMD2<Double>(lambert.normalScale.x, lambert.normalScale.y)
            bumpScale = lambert.bumpScale
            displacementScale = lambert.displacementScale
            displacementBias = lambert.displacementBias
            aoMapIntensity = lambert.aoMapIntensity
            lightMapIntensity = lambert.lightMapIntensity
            flatShading = lambert.flatShading
            fog = lambert.fog
            opacity = lambert.opacity
            alphaTest = lambert.alphaTest
        }

        init(phong: MeshPhongMaterial) {
            self.init()
            color = SIMD3<Double>(phong.color.r, phong.color.g, phong.color.b)
            emissive =
                SIMD3<Double>(phong.emissive.r, phong.emissive.g, phong.emissive.b)
                * phong.emissiveIntensity
            specular = SIMD3<Double>(phong.specular.r, phong.specular.g, phong.specular.b)
            shininess = phong.shininess
            map = phong.map
            lightMap = phong.lightMap
            aoMap = phong.aoMap
            emissiveMap = phong.emissiveMap
            bumpMap = phong.bumpMap
            normalMap = phong.normalMap
            displacementMap = phong.displacementMap
            alphaMap = phong.alphaMap
            specularMap = phong.specularMap
            normalMapType = phong.normalMapType
            normalScale = SIMD2<Double>(phong.normalScale.x, phong.normalScale.y)
            bumpScale = phong.bumpScale
            displacementScale = phong.displacementScale
            displacementBias = phong.displacementBias
            aoMapIntensity = phong.aoMapIntensity
            lightMapIntensity = phong.lightMapIntensity
            flatShading = phong.flatShading
            fog = phong.fog
            opacity = phong.opacity
            alphaTest = phong.alphaTest
        }

        init(standard: MeshStandardMaterial) {
            self.init()
            color = SIMD3<Double>(standard.color.r, standard.color.g, standard.color.b)
            emissive =
                SIMD3<Double>(standard.emissive.r, standard.emissive.g, standard.emissive.b)
                * standard.emissiveIntensity
            roughness = standard.roughness
            metalness = standard.metalness
            map = standard.map
            lightMap = standard.lightMap
            aoMap = standard.aoMap
            emissiveMap = standard.emissiveMap
            bumpMap = standard.bumpMap
            normalMap = standard.normalMap
            displacementMap = standard.displacementMap
            roughnessMap = standard.roughnessMap
            metalnessMap = standard.metalnessMap
            alphaMap = standard.alphaMap
            normalMapType = standard.normalMapType
            normalScale = SIMD2<Double>(standard.normalScale.x, standard.normalScale.y)
            bumpScale = standard.bumpScale
            displacementScale = standard.displacementScale
            displacementBias = standard.displacementBias
            aoMapIntensity = standard.aoMapIntensity
            lightMapIntensity = standard.lightMapIntensity
            flatShading = standard.flatShading
            fog = standard.fog
            opacity = standard.opacity
            alphaTest = standard.alphaTest
        }

        init(physical: MeshPhysicalMaterial) {
            self.init(standard: physical)
            isPhysical = true
            clearcoat = physical.clearcoat
            clearcoatRoughness = physical.clearcoatRoughness
            clearcoatMap = physical.clearcoatMap
            clearcoatRoughnessMap = physical.clearcoatRoughnessMap
            clearcoatNormalMap = physical.clearcoatNormalMap
            clearcoatNormalScale = SIMD2<Double>(
                physical.clearcoatNormalScale.x,
                physical.clearcoatNormalScale.y,
            )
            transmission = physical.transmission
            transmissionMap = physical.transmissionMap
            thickness = physical.thickness
            thicknessMap = physical.thicknessMap
            attenuationDistance = physical.attenuationDistance
            attenuationColor = SIMD3<Double>(
                physical.attenuationColor.r,
                physical.attenuationColor.g,
                physical.attenuationColor.b,
            )
            ior = physical.ior
            specularIntensity = physical.specularIntensity
            specularColor = SIMD3<Double>(
                physical.specularColor.r,
                physical.specularColor.g,
                physical.specularColor.b,
            )
        }

        init(toon: MeshToonMaterial) {
            self.init()
            color = SIMD3<Double>(toon.color.r, toon.color.g, toon.color.b)
            emissive =
                SIMD3<Double>(toon.emissive.r, toon.emissive.g, toon.emissive.b)
                * toon.emissiveIntensity
            map = toon.map
            lightMap = toon.lightMap
            aoMap = toon.aoMap
            emissiveMap = toon.emissiveMap
            bumpMap = toon.bumpMap
            normalMap = toon.normalMap
            displacementMap = toon.displacementMap
            alphaMap = toon.alphaMap
            gradientMap = toon.gradientMap
            normalMapType = toon.normalMapType
            normalScale = SIMD2<Double>(toon.normalScale.x, toon.normalScale.y)
            bumpScale = toon.bumpScale
            displacementScale = toon.displacementScale
            displacementBias = toon.displacementBias
            aoMapIntensity = toon.aoMapIntensity
            lightMapIntensity = toon.lightMapIntensity
            fog = toon.fog
            opacity = toon.opacity
            alphaTest = toon.alphaTest
        }
    }

    private struct Instancing {
        let matrixBuffer: MetalBufferHandle
        let colorBuffer: MetalBufferHandle?
        let count: Int
    }

    private struct BatchedDrawRange {
        let start: Int
        let count: Int
        let instanceId: Int
    }

    private struct Batching {
        let matrixBuffer: MetalBufferHandle
        let colorBuffer: MetalBufferHandle?
        let draws: [BatchedDrawRange]
    }

    private struct PreparedDraw {
        let mesh: Mesh
        let geometry: BufferGeometry
        let gpu: GeometryGPUData
        let material: Material
        let modelView: Matrix4
        let normalMatrix: Matrix3
        let colorAttribute: (any GeometryAttribute)?
        let useColor: Bool
        let useColorAlpha: Bool
        let cameraPosition: Vector3
        let viewToWorld: simd_double3x3
        let instancing: Instancing?
        let batching: Batching?
    }

    private struct ResolvedEnvironment {
        let texture: any MTLTexture
        let samplerState: any MTLSamplerState
        let maxLod: CGFloat
        let rotation: simd_double3x3
        let intensity: CGFloat
    }

    private struct AutoEnvironmentEntry {
        let version: Int
        let sourceVersion: Int
        let pmremVersion: Int
        let target: MetalCubeRenderTarget
    }

    init(context: MetalContext, pipelineCache: PipelineCache, bufferUploader: BufferUploader) {
        self.context = context
        self.pipelineCache = pipelineCache
        self.bufferUploader = bufferUploader
        self.geometryUploader = GeometryUploader(bufferUploader: bufferUploader)
        self.textureUploader = TextureUploader(context: context)
        self.environmentProcessor = PMREMProcessor(
            context: context,
            pipelineCache: pipelineCache,
            textureUploader: textureUploader,
        )
        let instanceBufferCache = InstanceBufferCache(bufferUploader: bufferUploader)
        self.instanceBufferCache = instanceBufferCache
        self.shadowMapRenderer = ShadowMapRenderer(
            context: context,
            pipelineCache: pipelineCache,
            geometryUploader: geometryUploader,
            instanceBufferCache: instanceBufferCache,
        )
    }

    var geometryCacheCount: Int { geometryUploader.cachedCount }
    var textureCacheCount: Int { textureUploader.cachedCount }
    var shadowMapCacheCount: Int { shadowMapRenderer.cachedShadowMapCount }
    var instanceCacheCount: Int { instanceBufferCache.cachedCount }

    func shadowMapResolution(for light: Light) -> (width: Int, height: Int)? {
        shadowMapRenderer.shadowMapResolution(for: light)
    }

    func registerRenderTarget(_ target: MetalRenderTarget) {
        textureUploader.register(renderTarget: target)
    }

    func copyFramebuffer(
        to texture: Texture,
        source: (any MTLTexture)? = nil,
        depthSource: (any MTLTexture)? = nil,
        position: Vector2?,
        level: Int,
    ) {
        let resolved: (any MTLTexture)?
        if texture is DepthTexture {
            resolved = depthSource
        } else {
            resolved = source
        }
        guard let resolved else { return }
        textureUploader.copyFramebuffer(to: texture, source: resolved, position: position, level: level)
    }

    var activeDepthTexture: (any MTLTexture)? { depthTexture }

    func render(
        scene: Scene,
        camera: Camera,
        canvas: MetalCanvas,
        target: MetalRenderTarget?,
        parameters: MetalRenderer.Parameters,
        clearColor: Color,
        clearAlpha: CGFloat,
        shadowMap: ShadowMapConfig,
        toneMapping: ToneMapping = .noToneMapping,
        toneMappingExposure: CGFloat = 1,
        linearOutput: Bool = false,
        clearColorAttachment: Bool = true,
        clearDepthAttachment: Bool = true,
        clearStencilAttachment: Bool = true,
    ) throws {
        if let target, (target.device as AnyObject) !== (context.device as AnyObject) {
            throw MetalRenderError.invalidRenderTarget(
                "render target was created with a different Metal device"
            )
        }
        lastShaderMaterialError = nil
        let output = SceneRenderOutput(
            toneMapping: toneMapping,
            toneMappingExposure: toneMappingExposure,
            linearOutput: linearOutput,
        )
        let pixelFormat = target?.pixelFormat ?? canvas.pixelFormat
        let sampleCount = target?.sampleCount ?? canvas.sampleCount
        scene.updateMatrixWorld()
        if camera.parent == nil {
            camera.updateMatrixWorld()
        } else {
            camera.updateWorldMatrix(true, false)
        }
        if let perspective = camera as? PerspectiveCamera {
            perspective.updateProjectionMatrix()
        } else if let orthographic = camera as? OrthographicCamera {
            orthographic.updateProjectionMatrix()
        }

        var viewProjection = Matrix4()
        viewProjection.multiplyMatrices(camera.projectionMatrix, camera.matrixWorldInverse)
        var frustum = Frustum()
        frustum.setFromProjectionMatrix(viewProjection, camera.coordinateSystem, camera.reversedDepth)

        var list = buildRenderList(scene: scene, camera: camera, viewProjection: viewProjection, frustum: frustum)
        list.sort()
        let lightSources = LightCollector.collectSources(scene: scene, camera: camera)
        let lights = lightSources.lights
        let fog = Self.fogState(for: scene, pixelFormat: pixelFormat, linearOutput: output.linearOutput)

        let background = scene.background as? Color
        let clear = background ?? clearColor
        let alpha = background != nil ? 1 : clearAlpha
        let clearTargetColor = Self.clearColor(
            clear,
            alpha: alpha,
            pixelFormat: pixelFormat,
            linearOutput: output.linearOutput,
        )
        let descriptor: MTLRenderPassDescriptor?
        if let target {
            descriptor = target.makeRenderPassDescriptor(clearColor: clearTargetColor)
        } else {
            descriptor = canvas.makeRenderPassDescriptor(clearColor: clearTargetColor)
        }
        guard let descriptor else {
            throw MetalRenderError.renderPass
        }
        if !clearColorAttachment {
            descriptor.colorAttachments[0].loadAction = .load
        }

        let useDepth: Bool
        let depthFormat: MTLPixelFormat
        if let target {
            useDepth = target.depthFormat != .invalid
            depthFormat = target.depthFormat
        } else {
            useDepth = parameters.depth
            depthFormat = useDepth ? .depth32Float : .invalid
        }
        if useDepth {
            let depth: (any MTLTexture)?
            if let target {
                depth = target.depthTexture
            } else {
                depth = try ensureDepthTexture(for: canvas, sampleCount: sampleCount)
            }
            if let depth {
                descriptor.depthAttachment.texture = depth
                descriptor.depthAttachment.loadAction = clearDepthAttachment ? .clear : .load
                descriptor.depthAttachment.storeAction = clearDepthAttachment ? .dontCare : .store
                descriptor.depthAttachment.clearDepth = 1.0
                if depthFormat == .depth32Float_stencil8 {
                    descriptor.stencilAttachment.texture = depth
                    descriptor.stencilAttachment.loadAction = clearStencilAttachment ? .clear : .load
                    descriptor.stencilAttachment.storeAction = .store
                    descriptor.stencilAttachment.clearStencil = stencilState.clearValue
                }
            }
        }

        let commandBuffer = try context.makeCommandBuffer()
        let shadows = try shadowMapRenderer.renderShadowMaps(
            scene: scene,
            camera: camera,
            sources: lightSources,
            config: shadowMap,
            commandBuffer: commandBuffer,
        )
        guard let encoder = commandBuffer.makeRenderCommandEncoder(descriptor: descriptor) else {
            throw MetalRenderError.commandBuffer
        }
        encoder.setFrontFacing(.counterClockwise)
        if scene.background is Texture {
            try encodeBackgroundTexture(
                scene: scene,
                camera: camera,
                viewProjection: viewProjection,
                pixelFormat: pixelFormat,
                sampleCount: sampleCount,
                useDepth: useDepth,
                depthFormat: depthFormat,
                output: output,
                encoder: encoder,
            )
        }

        let projection = metalClipProjection(
            from: camera.projectionMatrix,
            coordinateSystem: camera.coordinateSystem,
        )
        let viewportHeight = CGFloat(
            target?.height ?? max(1, Int(canvas.drawableSize.height.rounded()))
        )
        do {
            for item in list.opaque {
                try encode(
                    item,
                    scene: scene,
                    opaque: true,
                    camera: camera,
                    projection: projection,
                    pixelFormat: pixelFormat,
                    sampleCount: sampleCount,
                    useDepth: useDepth,
                    depthFormat: depthFormat,
                    lights: lights,
                    shadows: shadows,
                    fog: fog,
                    output: output,
                    viewportHeight: viewportHeight,
                    encoder: encoder,
                )
            }
            for item in list.transparent {
                try encode(
                    item,
                    scene: scene,
                    opaque: false,
                    camera: camera,
                    projection: projection,
                    pixelFormat: pixelFormat,
                    sampleCount: sampleCount,
                    useDepth: useDepth,
                    depthFormat: depthFormat,
                    lights: lights,
                    shadows: shadows,
                    fog: fog,
                    output: output,
                    viewportHeight: viewportHeight,
                    encoder: encoder,
                )
            }
        } catch {
            encoder.endEncoding()
            throw error
        }

        encoder.endEncoding()
        if let target, target.generateMipmaps {
            guard let colorTexture = target.colorTexture,
                let blit = commandBuffer.makeBlitCommandEncoder()
            else {
                throw MetalRenderError.commandBuffer
            }
            blit.generateMipmaps(for: colorTexture)
            blit.endEncoding()
        }
        if target == nil {
            canvas.present(commandBuffer: commandBuffer)
        }
        commandBuffer.commit()
    }

    func dispose() {
        geometryUploader.invalidateAll()
        textureUploader.invalidateAll()
        shadowMapRenderer.dispose()
        environmentProcessor.dispose()
        for entry in autoEnvironmentCache.values {
            entry.target.dispose()
        }
        autoEnvironmentCache.removeAll()
        instanceBufferCache.invalidateAll()
        depthTexture = nil
        depthTextureWidth = 0
        depthTextureHeight = 0
        depthStates.removeAll()
        lineIndexCache.removeAll()
        lineDistanceCache.removeAll()
    }

    static func isSupportedMeshMaterial(_ material: Material) -> Bool {
        material is MeshBasicMaterial
            || material is MeshLambertMaterial
            || material is MeshPhongMaterial
            || material is MeshStandardMaterial
            || material is MeshPhysicalMaterial
            || material is MeshNormalMaterial
            || material is MeshDepthMaterial
            || material is MeshDistanceMaterial
            || material is MeshToonMaterial
            || material is MeshMatcapMaterial
            || material is ShadowMaterial
            || material is ShaderMaterial
            || material is NodeMaterial
    }

    private static func isSupportedLineMaterial(_ material: Material) -> Bool {
        material is LineBasicMaterial
    }

    private static func isSupportedPointsMaterial(_ material: Material) -> Bool {
        material is PointsMaterial
    }

    private static func isSupportedSpriteMaterial(_ material: Material) -> Bool {
        material is SpriteMaterial
    }

    static func materialIsWireframe(_ material: Material) -> Bool {
        if let basic = material as? MeshBasicMaterial { return basic.wireframe }
        if let lambert = material as? MeshLambertMaterial { return lambert.wireframe }
        if let phong = material as? MeshPhongMaterial { return phong.wireframe }
        if let standard = material as? MeshStandardMaterial { return standard.wireframe }
        return false
    }

    private static func materialUsesFog(_ material: Material) -> Bool {
        if let basic = material as? MeshBasicMaterial { return basic.fog }
        if let lambert = material as? MeshLambertMaterial { return lambert.fog }
        if let phong = material as? MeshPhongMaterial { return phong.fog }
        if let standard = material as? MeshStandardMaterial { return standard.fog }
        if let line = material as? LineBasicMaterial { return line.fog }
        if let points = material as? PointsMaterial { return points.fog }
        if let sprite = material as? SpriteMaterial { return sprite.fog }
        return false
    }

    private static func fogState(for scene: Scene, pixelFormat: MTLPixelFormat, linearOutput: Bool) -> FogState? {
        guard let fog = scene.fog else { return nil }
        if let exp2 = fog as? FogExp2 {
            return FogState(
                color: fogDisplayColor(exp2.color, pixelFormat: pixelFormat, linearOutput: linearOutput),
                near: 0,
                far: 0,
                density: exp2.density,
                isExp2: true,
            )
        }
        if let linear = fog as? Fog {
            return FogState(
                color: fogDisplayColor(linear.color, pixelFormat: pixelFormat, linearOutput: linearOutput),
                near: linear.near,
                far: linear.far,
                density: 0,
                isExp2: false,
            )
        }
        return nil
    }

    private static func clearColor(
        _ color: Color,
        alpha: CGFloat,
        pixelFormat: MTLPixelFormat,
        linearOutput: Bool,
    ) -> MTLClearColor {
        if linearOutput {
            return MTLClearColor(
                red: Double(color.r),
                green: Double(color.g),
                blue: Double(color.b),
                alpha: Double(alpha),
            )
        }
        return displayClearColor(color, alpha: alpha, pixelFormat: pixelFormat)
    }

    private static func fogDisplayColor(
        _ color: Color,
        pixelFormat: MTLPixelFormat,
        linearOutput: Bool,
    ) -> SIMD3<Double> {
        var display = color
        if !linearOutput && !isSRGBPixelFormat(pixelFormat) {
            ColorManagement.workingToColorSpace(&display, SRGBColorSpace)
        }
        return SIMD3<Double>(display.r, display.g, display.b)
    }

    private static func toneMappingDefines(for mode: ToneMapping) -> [String: String] {
        switch mode {
        case .noToneMapping:
            return [:]
        case .linear:
            return ["TONE_MAPPING": "", "TONE_MAPPING_LINEAR": ""]
        case .reinhard:
            return ["TONE_MAPPING": "", "TONE_MAPPING_REINHARD": ""]
        case .cineon:
            return ["TONE_MAPPING": "", "TONE_MAPPING_CINEON": ""]
        case .acesFilmic:
            return ["TONE_MAPPING": "", "TONE_MAPPING_ACES": ""]
        case .custom:
            return ["TONE_MAPPING": "", "TONE_MAPPING_CUSTOM": ""]
        case .agx:
            return ["TONE_MAPPING": "", "TONE_MAPPING_AGX": ""]
        case .neutral:
            return ["TONE_MAPPING": "", "TONE_MAPPING_NEUTRAL": ""]
        }
    }

    private static func commonDefines(
        draw: PreparedDraw,
        material: Material,
        pixelFormat: MTLPixelFormat,
        fog: FogState?,
        materialFog: Bool,
        output: SceneRenderOutput,
    ) -> [String: String] {
        commonDefines(
            useColor: draw.useColor,
            useColorAlpha: draw.useColorAlpha,
            material: material,
            pixelFormat: pixelFormat,
            fog: fog,
            materialFog: materialFog,
            output: output,
        )
    }

    private static func commonDefines(
        useColor: Bool,
        useColorAlpha: Bool,
        material: Material,
        pixelFormat: MTLPixelFormat,
        fog: FogState?,
        materialFog: Bool,
        output: SceneRenderOutput,
    ) -> [String: String] {
        var defines: [String: String] = [:]
        if useColor {
            defines[useColorAlpha ? "USE_COLOR_ALPHA" : "USE_COLOR"] = ""
        }
        if material.alphaTest > 0 {
            defines["USE_ALPHATEST"] = ""
        }
        if !isSRGBPixelFormat(pixelFormat) && !output.linearOutput {
            defines["SRGB_TRANSFER"] = ""
        }
        if material.toneMapped && !output.linearOutput {
            defines.merge(toneMappingDefines(for: output.toneMapping)) { _, new in new }
        }
        if let fog, materialFog {
            defines["USE_FOG"] = ""
            if fog.isExp2 {
                defines["FOG_EXP2"] = ""
            }
        }
        return defines
    }

    private static func isConvertibleEnvironment(_ texture: Texture) -> Bool {
        switch texture.mapping {
        case .equirectangularReflection, .equirectangularRefraction,
            .cubeReflection, .cubeRefraction:
            return true
        default:
            return false
        }
    }

    private static func environmentRotationMatrix(_ euler: Euler) -> simd_double3x3 {
        var matrix4 = Matrix4()
        matrix4.makeRotationFromEuler(euler)
        var matrix3 = Matrix3()
        matrix3.setFromMatrix4(matrix4)
        matrix3.transpose()
        return simdMatrix3(matrix3)
    }

    private func autoPMREMTarget(for texture: Texture) -> MetalCubeRenderTarget? {
        if let entry = autoEnvironmentCache[texture.id],
            entry.version == texture.version,
            entry.sourceVersion == texture.source.version,
            entry.pmremVersion == texture.pmremVersion
        {
            return entry.target
        }
        do {
            let target: MetalCubeRenderTarget
            switch texture.mapping {
            case .equirectangularReflection, .equirectangularRefraction:
                target = try environmentProcessor.fromEquirectangular(texture, renderTarget: nil)
            case .cubeReflection, .cubeRefraction:
                target = try environmentProcessor.fromCubemap(texture, renderTarget: nil)
            default:
                return nil
            }
            if let old = autoEnvironmentCache[texture.id] {
                old.target.dispose()
            }
            autoEnvironmentCache[texture.id] = AutoEnvironmentEntry(
                version: texture.version,
                sourceVersion: texture.source.version,
                pmremVersion: texture.pmremVersion,
                target: target,
            )
            return target
        } catch {
            Self.logger.error(
                "PMREM generation failed: \(String(describing: error), privacy: .public)"
            )
            return nil
        }
    }

    private func resolveEnvironment(
        for material: MeshStandardMaterial,
        scene: Scene?,
    ) -> ResolvedEnvironment? {
        let environmentTexture: Texture
        let rotation: Euler
        let intensity: CGFloat
        if let envMap = material.envMap {
            environmentTexture = envMap
            rotation = material.envMapRotation
            intensity = material.envMapIntensity
        } else if let scene, let environment = scene.environment {
            environmentTexture = environment
            rotation = scene.environmentRotation
            intensity = scene.environmentIntensity
        } else {
            return nil
        }

        let pmremTexture: Texture
        if environmentTexture.isPMREMTexture {
            pmremTexture = environmentTexture
        } else if Self.isConvertibleEnvironment(environmentTexture) {
            guard let target = autoPMREMTarget(for: environmentTexture) else { return nil }
            pmremTexture = target.texture
        } else {
            return nil
        }
        guard let resource = textureUploader.cubeResource(for: pmremTexture),
            resource.isCube
        else {
            return nil
        }
        return ResolvedEnvironment(
            texture: resource.texture,
            samplerState: resource.samplerState,
            maxLod: resource.maxLod,
            rotation: Self.environmentRotationMatrix(rotation),
            intensity: intensity,
        )
    }

    private enum BackgroundVariant {
        case plane
        case equirect
        case cube
    }

    private func encodeBackgroundTexture(
        scene: Scene,
        camera: Camera,
        viewProjection: Matrix4,
        pixelFormat: MTLPixelFormat,
        sampleCount: Int,
        useDepth: Bool,
        depthFormat: MTLPixelFormat,
        output: SceneRenderOutput,
        encoder: any MTLRenderCommandEncoder,
    ) throws {
        guard let texture = scene.background as? Texture else { return }
        var variant = BackgroundVariant.plane
        var environmentResource: EnvironmentGPUResource?
        var planeResource: TextureGPUResource?
        var maxLod: CGFloat = 0
        var isPMREM = false

        if texture.isPMREMTexture {
            guard let resource = textureUploader.cubeResource(for: texture), resource.isCube else {
                return
            }
            variant = .cube
            environmentResource = resource
            maxLod = resource.maxLod
            isPMREM = true
        } else if texture.mapping == .equirectangularReflection
            || texture.mapping == .equirectangularRefraction
        {
            if scene.backgroundBlurriness > 0,
                let target = autoPMREMTarget(for: texture),
                let resource = textureUploader.cubeResource(for: target.texture),
                resource.isCube
            {
                variant = .cube
                environmentResource = resource
                maxLod = resource.maxLod
                isPMREM = true
            } else if let resource = textureUploader.environment2DResource(for: texture) {
                variant = .equirect
                environmentResource = resource
            } else {
                return
            }
        } else if texture.mapping == .cubeReflection
            || texture.mapping == .cubeRefraction
            || texture is CubeTexture
        {
            if scene.backgroundBlurriness > 0,
                let target = autoPMREMTarget(for: texture),
                let resource = textureUploader.cubeResource(for: target.texture),
                resource.isCube
            {
                variant = .cube
                environmentResource = resource
                maxLod = resource.maxLod
                isPMREM = true
            } else if let resource = textureUploader.cubeResource(for: texture), resource.isCube {
                variant = .cube
                environmentResource = resource
                maxLod = 0
                isPMREM = false
            } else {
                return
            }
        } else {
            guard let resource = textureUploader.upload(texture) else { return }
            variant = .plane
            planeResource = resource
        }

        var defines: [String: String] = [:]
        switch variant {
        case .plane:
            defines["BACKGROUND_PLANE"] = ""
        case .equirect:
            defines["BACKGROUND_EQUIRECT"] = ""
        case .cube:
            defines["BACKGROUND_CUBE"] = ""
            if isPMREM {
                defines["BACKGROUND_PMREM"] = ""
            }
        }
        if !isSRGBPixelFormat(pixelFormat) && !output.linearOutput {
            defines["SRGB_TRANSFER"] = ""
        }
        let backgroundToneMapped = ColorManagement.getTransfer(texture.colorSpace) != SRGBTransfer
        if backgroundToneMapped && !output.linearOutput {
            defines.merge(Self.toneMappingDefines(for: output.toneMapping)) { _, new in new }
        }

        let source = try BackgroundShader.make(defines: defines)
        let key = PipelineKey(
            source: source,
            vertexFunction: BackgroundShader.vertexFunction,
            fragmentFunction: BackgroundShader.fragmentFunction,
            colorPixelFormat: pixelFormat,
            depthPixelFormat: useDepth ? depthFormat : .invalid,
            colorWrite: colorWriteMask,
            sampleCount: sampleCount,
            blendingEnabled: false,
            premultipliedAlpha: false,
        )
        let pipeline = try pipelineCache.pipelineState(
            for: key,
            source: source,
            material: "Background",
            defines: defines,
            vertexDescriptor: nil,
        )
        encoder.setRenderPipelineState(pipeline)
        if useDepth {
            encoder.setDepthStencilState(try backgroundDepthState())
            encoder.setStencilReferenceValue(UInt32(stencilState.enabled ? stencilState.reference : 0))
        }

        var inverseViewProjection = viewProjection
        inverseViewProjection.invert()
        var uvTransform = matrix_identity_double3x3
        var rotation = matrix_identity_double3x3
        if variant == .plane {
            if texture.matrixAutoUpdate {
                texture.updateMatrix()
            }
            uvTransform = Self.simdMatrix3(texture.matrix)
        } else {
            rotation = Self.environmentRotationMatrix(scene.backgroundRotation)
        }
        var uniforms = ThreeBackgroundUniforms(
            inverseViewProjection: Self.simdMatrix(inverseViewProjection),
            rotation: rotation,
            uvTransform: uvTransform,
            backgroundIntensity: scene.backgroundIntensity,
            backgroundBlurriness: scene.backgroundBlurriness,
            envMapMaxLod: maxLod,
            reversedDepth: camera.reversedDepth ? 1 : 0,
            toneMappingExposure: output.toneMappingExposure,
        )
        let bytes = Self.uniformBytes(&uniforms)
        bytes.withUnsafeBytes { raw in
            guard let baseAddress = raw.baseAddress else { return }
            encoder.setFragmentBytes(
                baseAddress,
                length: bytes.count,
                index: 0,
            )
        }
        let resolvedTexture = environmentResource?.texture ?? planeResource?.texture
        let resolvedSampler = environmentResource?.samplerState ?? planeResource?.samplerState
        if let resolvedTexture {
            encoder.setFragmentTexture(resolvedTexture, index: 0)
        }
        if let resolvedSampler {
            encoder.setFragmentSamplerState(resolvedSampler, index: 0)
        }
        encoder.setCullMode(.none)
        encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
    }

    private func backgroundDepthState() throws -> any MTLDepthStencilState {
        let key = DepthStateKey(
            test: false,
            write: false,
            function: Int(MTLCompareFunction.always.rawValue),
            stencilActive: false,
            stencilCompare: 0,
            stencilReadMask: 0,
            stencilWriteMask: 0,
            stencilFail: 0,
            stencilZFail: 0,
            stencilZPass: 0,
        )
        if let cached = depthStates[key] {
            return cached
        }
        let descriptor = MTLDepthStencilDescriptor()
        descriptor.depthCompareFunction = .always
        descriptor.isDepthWriteEnabled = false
        guard let state = context.device.makeDepthStencilState(descriptor: descriptor) else {
            throw MetalRenderError.pipelineCreation(
                "material: Background\nmessage: depth stencil state creation failed"
            )
        }
        depthStates[key] = state
        return state
    }

    private func buildRenderList(
        scene: Scene,
        camera: Camera,
        viewProjection: Matrix4,
        frustum: Frustum,
    ) -> SceneRenderList {
        var list = SceneRenderList()

        func project(_ object: Object3D, groupOrder: Int) {
            guard object.visible else { return }
            var groupOrder = groupOrder
            let visible = object.layers.test(camera.layers)
            if visible {
                if object is Group {
                    groupOrder = object.renderOrder
                }
                if let mesh = object as? Mesh {
                    projectMesh(
                        mesh,
                        groupOrder: groupOrder,
                        camera: camera,
                        viewProjection: viewProjection,
                        frustum: frustum,
                        list: &list,
                    )
                } else if let line = object as? Line {
                    projectLine(
                        line,
                        groupOrder: groupOrder,
                        camera: camera,
                        viewProjection: viewProjection,
                        frustum: frustum,
                        list: &list,
                    )
                } else if let points = object as? Points {
                    projectPoints(
                        points,
                        groupOrder: groupOrder,
                        camera: camera,
                        viewProjection: viewProjection,
                        frustum: frustum,
                        list: &list,
                    )
                } else if let sprite = object as? Sprite {
                    projectSprite(
                        sprite,
                        groupOrder: groupOrder,
                        camera: camera,
                        viewProjection: viewProjection,
                        frustum: frustum,
                        list: &list,
                    )
                }
            }
            for child in object.children {
                project(child, groupOrder: groupOrder)
            }
        }

        project(scene, groupOrder: 0)
        return list
    }

    private func projectMesh(
        _ mesh: Mesh,
        groupOrder: Int,
        camera: Camera,
        viewProjection: Matrix4,
        frustum: Frustum,
        list: inout SceneRenderList,
    ) {
        guard mesh.materialArray == nil else { return }
        guard !(mesh is SkinnedMesh) else { return }
        let material = mesh.material
        guard Self.isSupportedMeshMaterial(material), material.visible else { return }
        if mesh is InstancedMesh || mesh is BatchedMesh {
            guard !(material is ShaderMaterial) else { return }
        }
        if mesh is BatchedMesh, Self.materialIsWireframe(material) {
            return
        }
        let geometry = mesh.geometry
        guard geometry.attributes["position"] != nil else { return }
        if mesh.frustumCulled && !mesh.intersectsFrustum(frustum) {
            return
        }

        var center: Vector3
        if let boundingSphere = mesh.boundsBoundingSphere {
            center = boundingSphere.center
        } else {
            if geometry.boundingSphere == nil {
                geometry.computeBoundingSphere()
            }
            center = geometry.boundingSphere?.center ?? Vector3()
        }
        center.applyMatrix4(mesh.matrixWorld)
        center.applyMatrix4(viewProjection)

        let item = SceneRenderItem(
            object: mesh,
            kind: .mesh,
            geometry: geometry,
            material: material,
            groupOrder: groupOrder,
            renderOrder: mesh.renderOrder,
            z: center.z,
            id: mesh.id,
        )
        list.append(item)
    }

    private func projectLine(
        _ line: Line,
        groupOrder: Int,
        camera: Camera,
        viewProjection: Matrix4,
        frustum: Frustum,
        list: inout SceneRenderList,
    ) {
        guard line.materialArray == nil else { return }
        let material = line.material
        guard Self.isSupportedLineMaterial(material), material.visible else { return }
        let geometry = line.geometry
        guard geometry.attributes["position"] != nil else { return }
        if line.frustumCulled && !line.intersectsFrustum(frustum) {
            return
        }

        let kind: SceneRenderItem.Kind
        if line is LineSegments {
            kind = .lineSegments
        } else if line is LineLoop {
            kind = .lineLoop
        } else {
            kind = .line
        }

        if geometry.boundingSphere == nil {
            geometry.computeBoundingSphere()
        }
        var center = geometry.boundingSphere?.center ?? Vector3()
        center.applyMatrix4(line.matrixWorld)
        center.applyMatrix4(viewProjection)

        list.append(
            SceneRenderItem(
                object: line,
                kind: kind,
                geometry: geometry,
                material: material,
                groupOrder: groupOrder,
                renderOrder: line.renderOrder,
                z: center.z,
                id: line.id,
            )
        )
    }

    private func projectPoints(
        _ points: Points,
        groupOrder: Int,
        camera: Camera,
        viewProjection: Matrix4,
        frustum: Frustum,
        list: inout SceneRenderList,
    ) {
        guard points.materialArray == nil else { return }
        let material = points.material
        guard Self.isSupportedPointsMaterial(material), material.visible else { return }
        let geometry = points.geometry
        guard geometry.attributes["position"] != nil else { return }
        if points.frustumCulled && !points.intersectsFrustum(frustum) {
            return
        }

        if geometry.boundingSphere == nil {
            geometry.computeBoundingSphere()
        }
        var center = geometry.boundingSphere?.center ?? Vector3()
        center.applyMatrix4(points.matrixWorld)
        center.applyMatrix4(viewProjection)

        list.append(
            SceneRenderItem(
                object: points,
                kind: .points,
                geometry: geometry,
                material: material,
                groupOrder: groupOrder,
                renderOrder: points.renderOrder,
                z: center.z,
                id: points.id,
            )
        )
    }

    private func projectSprite(
        _ sprite: Sprite,
        groupOrder: Int,
        camera: Camera,
        viewProjection: Matrix4,
        frustum: Frustum,
        list: inout SceneRenderList,
    ) {
        let material = sprite.material
        guard Self.isSupportedSpriteMaterial(material), material.visible else { return }
        if sprite.frustumCulled && !sprite.intersectsFrustum(frustum) {
            return
        }

        var position = Vector4()
        position.setFromMatrixPosition(sprite.matrixWorld)
        position.applyMatrix4(viewProjection)

        list.append(
            SceneRenderItem(
                object: sprite,
                kind: .sprite,
                geometry: nil,
                material: material,
                groupOrder: groupOrder,
                renderOrder: sprite.renderOrder,
                z: position.z,
                id: sprite.id,
            )
        )
    }

    private func encode(
        _ item: SceneRenderItem,
        scene: Scene,
        opaque: Bool,
        camera: Camera,
        projection: Matrix4,
        pixelFormat: MTLPixelFormat,
        sampleCount: Int,
        useDepth: Bool,
        depthFormat: MTLPixelFormat,
        lights: CollectedLights,
        shadows: ShadowFrame,
        fog: FogState?,
        output: SceneRenderOutput,
        viewportHeight: CGFloat,
        encoder: any MTLRenderCommandEncoder,
    ) throws {
        switch item.kind {
        case .line, .lineSegments, .lineLoop:
            guard let line = item.object as? Line, let geometry = item.geometry else { return }
            try encodeLine(
                item,
                line: line,
                geometry: geometry,
                camera: camera,
                projection: projection,
                pixelFormat: pixelFormat,
                sampleCount: sampleCount,
                useDepth: useDepth,
                depthFormat: depthFormat,
                fog: fog,
                output: output,
                encoder: encoder,
            )
            return
        case .points:
            guard let points = item.object as? Points, let geometry = item.geometry else { return }
            try encodePoints(
                item,
                points: points,
                geometry: geometry,
                camera: camera,
                projection: projection,
                pixelFormat: pixelFormat,
                sampleCount: sampleCount,
                useDepth: useDepth,
                depthFormat: depthFormat,
                fog: fog,
                output: output,
                viewportHeight: viewportHeight,
                encoder: encoder,
            )
            return
        case .sprite:
            guard let sprite = item.object as? Sprite else { return }
            try encodeSprite(
                item,
                sprite: sprite,
                camera: camera,
                projection: projection,
                pixelFormat: pixelFormat,
                sampleCount: sampleCount,
                useDepth: useDepth,
                depthFormat: depthFormat,
                fog: fog,
                output: output,
                encoder: encoder,
            )
            return
        case .mesh:
            break
        }
        guard let mesh = item.object as? Mesh, let geometry = item.geometry else { return }
        guard let gpu = try geometryUploader.upload(geometry) else { return }
        var instancing: Instancing?
        var batching: Batching?
        if let instanced = mesh as? InstancedMesh {
            guard let data = try instanceBufferCache.instancedMeshData(instanced) else { return }
            instancing = Instancing(
                matrixBuffer: data.matrixBuffer,
                colorBuffer: data.colorBuffer,
                count: data.count,
            )
        } else if let batched = mesh as? BatchedMesh {
            guard !Self.materialIsWireframe(item.material) else { return }
            guard let data = try instanceBufferCache.batchedMeshData(batched) else { return }
            batched.updateDrawParameters(camera, geometry, item.material, .multiDraw)
            let starts = batched.multiDrawStarts
            let counts = batched.multiDrawCounts
            let instanceIds = batched.indirectInstanceIds
            let drawCount = min(starts.count, counts.count, instanceIds.count)
            var draws: [BatchedDrawRange] = []
            draws.reserveCapacity(drawCount)
            for index in 0..<drawCount where counts[index] > 0 {
                draws.append(
                    BatchedDrawRange(
                        start: starts[index],
                        count: counts[index],
                        instanceId: instanceIds[index],
                    )
                )
            }
            guard !draws.isEmpty else { return }
            batching = Batching(
                matrixBuffer: data.matrixBuffer,
                colorBuffer: data.colorBuffer,
                draws: draws,
            )
        }
        var modelView = Matrix4()
        modelView.multiplyMatrices(camera.matrixWorldInverse, mesh.matrixWorld)
        mesh.modelViewMatrix.copy(modelView)
        var normalMatrix = Matrix3()
        normalMatrix.getNormalMatrix(modelView)
        mesh.normalMatrix.copy(normalMatrix)
        let colorAttribute = item.material.vertexColors ? geometry.attributes["color"] : nil
        let useColor = colorAttribute != nil
        let useColorAlpha = useColor && colorAttribute?.itemSize == 4
        var cameraPosition = Vector3()
        cameraPosition.setFromMatrixPosition(camera.matrixWorld)
        var viewToWorld = Matrix3()
        viewToWorld.setFromMatrix4(camera.matrixWorld)
        let draw = PreparedDraw(
            mesh: mesh,
            geometry: geometry,
            gpu: gpu,
            material: item.material,
            modelView: modelView,
            normalMatrix: normalMatrix,
            colorAttribute: colorAttribute,
            useColor: useColor,
            useColorAlpha: useColorAlpha,
            cameraPosition: cameraPosition,
            viewToWorld: Self.simdMatrix3(viewToWorld),
            instancing: instancing,
            batching: batching,
        )

        if let nodeMaterial = item.material as? NodeMaterial {
            do {
                try encodeNodeMaterial(
                    draw,
                    material: nodeMaterial,
                    camera: camera,
                    opaque: opaque,
                    projection: projection,
                    pixelFormat: pixelFormat,
                    sampleCount: sampleCount,
                    useDepth: useDepth,
                    depthFormat: depthFormat,
                    shadows: shadows,
                    encoder: encoder,
                )
            } catch {
                let diagnosticLabel =
                    nodeMaterial.name.isEmpty
                    ? nodeMaterial.type
                    : "\(nodeMaterial.name) (\(nodeMaterial.type))"
                recordShaderMaterialError(
                    ShaderMaterialDiagnostics.error(
                        label: diagnosticLabel,
                        message: "\(error)",
                    )
                )
            }
            return
        }

        if let shaderMaterial = item.material as? ShaderMaterial {
            do {
                try encodeShaderMaterial(
                    draw,
                    material: shaderMaterial,
                    camera: camera,
                    opaque: opaque,
                    projection: projection,
                    pixelFormat: pixelFormat,
                    sampleCount: sampleCount,
                    useDepth: useDepth,
                    depthFormat: depthFormat,
                    output: output,
                    encoder: encoder,
                )
            } catch let error as MetalRenderError {
                recordShaderMaterialError(error)
            } catch {
                recordShaderMaterialError(
                    ShaderMaterialDiagnostics.error(
                        label: ShaderMaterialDiagnostics.label(for: shaderMaterial),
                        message: "\(error)",
                    )
                )
            }
            return
        }

        if let basic = item.material as? MeshBasicMaterial {
            try encodeBasic(
                draw,
                material: basic,
                opaque: opaque,
                projection: projection,
                pixelFormat: pixelFormat,
                sampleCount: sampleCount,
                useDepth: useDepth,
                depthFormat: depthFormat,
                fog: fog,
                output: output,
                encoder: encoder,
            )
        } else if let normal = item.material as? MeshNormalMaterial {
            try encodeNormal(
                draw,
                material: normal,
                opaque: opaque,
                projection: projection,
                pixelFormat: pixelFormat,
                sampleCount: sampleCount,
                useDepth: useDepth,
                depthFormat: depthFormat,
                fog: fog,
                output: output,
                encoder: encoder,
            )
        } else if let depth = item.material as? MeshDepthMaterial {
            try encodeDepth(
                draw,
                material: depth,
                projection: projection,
                pixelFormat: pixelFormat,
                sampleCount: sampleCount,
                useDepth: useDepth,
                depthFormat: depthFormat,
                output: output,
                encoder: encoder,
            )
        } else if let distance = item.material as? MeshDistanceMaterial {
            try encodeDistance(
                draw,
                material: distance,
                camera: camera,
                projection: projection,
                pixelFormat: pixelFormat,
                sampleCount: sampleCount,
                useDepth: useDepth,
                depthFormat: depthFormat,
                fog: fog,
                output: output,
                encoder: encoder,
            )
        } else if let toon = item.material as? MeshToonMaterial {
            try encodeToon(
                draw,
                material: toon,
                opaque: opaque,
                projection: projection,
                pixelFormat: pixelFormat,
                sampleCount: sampleCount,
                useDepth: useDepth,
                depthFormat: depthFormat,
                lights: lights,
                shadows: shadows,
                fog: fog,
                output: output,
                encoder: encoder,
            )
        } else if let matcap = item.material as? MeshMatcapMaterial {
            try encodeMatcap(
                draw,
                material: matcap,
                opaque: opaque,
                projection: projection,
                pixelFormat: pixelFormat,
                sampleCount: sampleCount,
                useDepth: useDepth,
                depthFormat: depthFormat,
                fog: fog,
                output: output,
                encoder: encoder,
            )
        } else if let shadow = item.material as? ShadowMaterial {
            try encodeShadowMaterial(
                draw,
                material: shadow,
                projection: projection,
                pixelFormat: pixelFormat,
                sampleCount: sampleCount,
                useDepth: useDepth,
                depthFormat: depthFormat,
                shadows: shadows,
                fog: fog,
                output: output,
                encoder: encoder,
            )
        } else if let physical = item.material as? MeshPhysicalMaterial {
            try encodeLit(
                draw,
                kind: .standard,
                values: LitMaterialValues(physical: physical),
                opaque: opaque,
                projection: projection,
                pixelFormat: pixelFormat,
                sampleCount: sampleCount,
                useDepth: useDepth,
                depthFormat: depthFormat,
                lights: lights,
                shadows: shadows,
                fog: fog,
                output: output,
                scene: scene,
                encoder: encoder,
            )
        } else if let lambert = item.material as? MeshLambertMaterial {
            try encodeLit(
                draw,
                kind: .lambert,
                values: LitMaterialValues(lambert: lambert),
                opaque: opaque,
                projection: projection,
                pixelFormat: pixelFormat,
                sampleCount: sampleCount,
                useDepth: useDepth,
                depthFormat: depthFormat,
                lights: lights,
                shadows: shadows,
                fog: fog,
                output: output,
                scene: scene,
                encoder: encoder,
            )
        } else if let phong = item.material as? MeshPhongMaterial {
            try encodeLit(
                draw,
                kind: .phong,
                values: LitMaterialValues(phong: phong),
                opaque: opaque,
                projection: projection,
                pixelFormat: pixelFormat,
                sampleCount: sampleCount,
                useDepth: useDepth,
                depthFormat: depthFormat,
                lights: lights,
                shadows: shadows,
                fog: fog,
                output: output,
                scene: scene,
                encoder: encoder,
            )
        } else if let standard = item.material as? MeshStandardMaterial {
            try encodeLit(
                draw,
                kind: .standard,
                values: LitMaterialValues(standard: standard),
                opaque: opaque,
                projection: projection,
                pixelFormat: pixelFormat,
                sampleCount: sampleCount,
                useDepth: useDepth,
                depthFormat: depthFormat,
                lights: lights,
                shadows: shadows,
                fog: fog,
                output: output,
                scene: scene,
                encoder: encoder,
            )
        }
    }

    private func encodeLine(
        _ item: SceneRenderItem,
        line: Line,
        geometry: BufferGeometry,
        camera: Camera,
        projection: Matrix4,
        pixelFormat: MTLPixelFormat,
        sampleCount: Int,
        useDepth: Bool,
        depthFormat: MTLPixelFormat,
        fog: FogState?,
        output: SceneRenderOutput,
        encoder: any MTLRenderCommandEncoder,
    ) throws {
        guard let material = item.material as? LineBasicMaterial else { return }
        if let dashed = material as? LineDashedMaterial {
            try encodeDashedLine(
                item,
                line: line,
                geometry: geometry,
                material: dashed,
                camera: camera,
                projection: projection,
                pixelFormat: pixelFormat,
                sampleCount: sampleCount,
                useDepth: useDepth,
                depthFormat: depthFormat,
                fog: fog,
                output: output,
                encoder: encoder,
            )
            return
        }
        guard let gpu = try geometryUploader.upload(geometry) else { return }

        var modelView = Matrix4()
        modelView.multiplyMatrices(camera.matrixWorldInverse, line.matrixWorld)
        line.modelViewMatrix.copy(modelView)
        var normalMatrix = Matrix3()
        normalMatrix.getNormalMatrix(modelView)
        line.normalMatrix.copy(normalMatrix)

        let colorAttribute = material.vertexColors ? geometry.attributes["color"] : nil
        let useColor = colorAttribute != nil
        let useColorAlpha = useColor && colorAttribute?.itemSize == 4
        var defines = Self.commonDefines(
            useColor: useColor,
            useColorAlpha: useColorAlpha,
            material: material,
            pixelFormat: pixelFormat,
            fog: fog,
            materialFog: material.fog,
            output: output,
        )
        let map = uploadMap(material.map, define: "USE_MAP", defines: &defines)

        let lineKind: LineKind
        switch item.kind {
        case .lineSegments:
            lineKind = .lineSegments
        case .lineLoop:
            lineKind = .lineLoop
        default:
            lineKind = .line
        }
        let drawStart = max(0, geometry.drawRange.start)
        let drawCount = drawRangeCount(for: geometry)
        guard
            let lineIndex = try lineIndices(
                for: geometry,
                kind: lineKind,
                start: drawStart,
                count: drawCount,
            )
        else { return }

        let source = try LineBasicShader.make(defines: defines)
        let shader = LineBasicShader.shader
        let vertexDescriptor = Self.vertexDescriptor(useColor: useColor, useColorAlpha: useColorAlpha)
        let blendingEnabled = material.transparent && material.blending != NoBlending
        let key = PipelineKey(
            source: source,
            vertexFunction: shader.vertexFunction,
            fragmentFunction: shader.fragmentFunction,
            colorPixelFormat: pixelFormat,
            depthPixelFormat: useDepth ? depthFormat : .invalid,
            colorWrite: colorWriteMask,
            sampleCount: sampleCount,
            blendingEnabled: blendingEnabled,
            premultipliedAlpha: material.premultipliedAlpha,
            featureFlags: ShaderFeatureFlags.flags(for: defines),
        )
        let pipeline = try pipelineCache.pipelineState(
            for: key,
            source: source,
            material: material.type,
            defines: defines,
            vertexDescriptor: vertexDescriptor,
        )
        encoder.setRenderPipelineState(pipeline)
        if useDepth {
            encoder.setDepthStencilState(try depthStencilState(for: material))
            encoder.setStencilReferenceValue(
                UInt32(stencilState.enabled ? stencilState.reference : material.stencilRef)
            )
        }

        let fogEnabled = fog != nil && material.fog
        var cameraPosition = Vector3()
        cameraPosition.setFromMatrixPosition(camera.matrixWorld)
        var uniforms = ThreeBasicUniforms(
            modelMatrix: Self.simdMatrix(line.matrixWorld),
            modelViewMatrix: Self.simdMatrix(modelView),
            projectionMatrix: Self.simdMatrix(projection),
            normalMatrix: Self.simdMatrix3(normalMatrix),
            mapTransform: map.transform,
            color: SIMD4<Double>(material.color.r, material.color.g, material.color.b, 1),
            fogColor: fogEnabled ? (fog?.color ?? .zero) : .zero,
            cameraPosition: SIMD3<Double>(
                cameraPosition.x,
                cameraPosition.y,
                cameraPosition.z,
            ),
            opacity: material.opacity,
            alphaTest: material.alphaTest,
            fogNear: fogEnabled ? (fog?.near ?? 0) : 0,
            fogFar: fogEnabled ? (fog?.far ?? 0) : 0,
            fogDensity: fogEnabled ? (fog?.density ?? 0) : 0,
            toneMappingExposure: output.toneMappingExposure,
        )
        Self.setUniforms(&uniforms, on: encoder)

        if let mapResource = map.resource {
            encoder.setFragmentTexture(mapResource.texture, index: 0)
            encoder.setFragmentSamplerState(mapResource.samplerState, index: 0)
        }
        encoder.setVertexBuffer(gpu.vertexBuffer.buffer, offset: 0, index: 1)
        encoder.setCullMode(.none)
        encoder.drawIndexedPrimitives(
            type: .line,
            indexCount: lineIndex.count,
            indexType: .uint32,
            indexBuffer: lineIndex.buffer.buffer,
            indexBufferOffset: 0,
            instanceCount: 1,
        )
    }

    private func encodeDashedLine(
        _ item: SceneRenderItem,
        line: Line,
        geometry: BufferGeometry,
        material: LineDashedMaterial,
        camera: Camera,
        projection: Matrix4,
        pixelFormat: MTLPixelFormat,
        sampleCount: Int,
        useDepth: Bool,
        depthFormat: MTLPixelFormat,
        fog: FogState?,
        output: SceneRenderOutput,
        encoder: any MTLRenderCommandEncoder,
    ) throws {
        guard let gpu = try geometryUploader.upload(geometry) else { return }

        var modelView = Matrix4()
        modelView.multiplyMatrices(camera.matrixWorldInverse, line.matrixWorld)
        line.modelViewMatrix.copy(modelView)
        var normalMatrix = Matrix3()
        normalMatrix.getNormalMatrix(modelView)
        line.normalMatrix.copy(normalMatrix)

        let colorAttribute = material.vertexColors ? geometry.attributes["color"] : nil
        let useColor = colorAttribute != nil
        let useColorAlpha = useColor && colorAttribute?.itemSize == 4
        var defines = Self.commonDefines(
            useColor: useColor,
            useColorAlpha: useColorAlpha,
            material: material,
            pixelFormat: pixelFormat,
            fog: fog,
            materialFog: material.fog,
            output: output,
        )
        let map = uploadMap(material.map, define: "USE_MAP", defines: &defines)

        let lineKind: LineKind
        switch item.kind {
        case .lineSegments:
            lineKind = .lineSegments
        case .lineLoop:
            lineKind = .lineLoop
        default:
            lineKind = .line
        }
        let drawStart = max(0, geometry.drawRange.start)
        let drawCount = drawRangeCount(for: geometry)
        guard
            let lineIndex = try lineIndices(
                for: geometry,
                kind: lineKind,
                start: drawStart,
                count: drawCount,
            ), let distances = try lineDistances(for: geometry, kind: lineKind)
        else { return }

        let source = try LineDashedShader.make(defines: defines)
        let descriptor = Self.vertexDescriptor(
            useColor: useColor,
            useColorAlpha: useColorAlpha,
            includeLineDistance: true,
        )
        try makePipeline(
            source: source,
            shader: LineDashedShader.shader,
            material: material,
            defines: defines,
            vertexDescriptor: descriptor,
            pixelFormat: pixelFormat,
            sampleCount: sampleCount,
            useDepth: useDepth,
            depthFormat: depthFormat,
            opaque: false,
            encoder: encoder,
        )

        let fogEnabled = fog != nil && material.fog
        var cameraPosition = Vector3()
        cameraPosition.setFromMatrixPosition(camera.matrixWorld)
        var uniforms = ThreeBasicUniforms(
            modelMatrix: Self.simdMatrix(line.matrixWorld),
            modelViewMatrix: Self.simdMatrix(modelView),
            projectionMatrix: Self.simdMatrix(projection),
            normalMatrix: Self.simdMatrix3(normalMatrix),
            mapTransform: map.transform,
            color: SIMD4<Double>(material.color.r, material.color.g, material.color.b, 1),
            fogColor: fogEnabled ? (fog?.color ?? .zero) : .zero,
            cameraPosition: SIMD3<Double>(
                cameraPosition.x,
                cameraPosition.y,
                cameraPosition.z,
            ),
            opacity: material.opacity,
            alphaTest: material.alphaTest,
            fogNear: fogEnabled ? (fog?.near ?? 0) : 0,
            fogFar: fogEnabled ? (fog?.far ?? 0) : 0,
            fogDensity: fogEnabled ? (fog?.density ?? 0) : 0,
            toneMappingExposure: output.toneMappingExposure,
        )
        Self.setUniforms(&uniforms, on: encoder)
        var dashed = ThreeDashedParams(
            scale: material.scale,
            dashSize: material.dashSize,
            gapSize: material.gapSize,
        )
        Self.setVertexUniformBytes(&dashed, on: encoder, index: 2)
        Self.setFragmentUniformBytes(&dashed, on: encoder, index: 1)

        if let mapResource = map.resource {
            encoder.setFragmentTexture(mapResource.texture, index: 0)
            encoder.setFragmentSamplerState(mapResource.samplerState, index: 0)
        }
        encoder.setVertexBuffer(gpu.vertexBuffer.buffer, offset: 0, index: 1)
        encoder.setVertexBuffer(distances.buffer.buffer, offset: 0, index: 3)
        encoder.setCullMode(.none)
        encoder.drawIndexedPrimitives(
            type: .line,
            indexCount: lineIndex.count,
            indexType: .uint32,
            indexBuffer: lineIndex.buffer.buffer,
            indexBufferOffset: 0,
            instanceCount: 1,
        )
    }

    private func lineDistances(
        for geometry: BufferGeometry,
        kind: LineKind,
    ) throws -> (buffer: MetalBufferHandle, count: Int)? {
        guard let signature = GeometrySignature(geometry: geometry),
            let position = geometry.attributes["position"],
            position.count > 0
        else {
            return nil
        }
        let key = LineCacheKey(geometryID: geometry.id, kind: kind)
        if let entry = lineDistanceCache[key], entry.signature == signature {
            return (entry.buffer, entry.count)
        }
        let vertexCount = position.count
        var values = [CGFloat](repeating: 0, count: vertexCount)
        if let distanceAttribute = geometry.attributes["lineDistance"],
            distanceAttribute.count >= vertexCount,
            distanceAttribute.itemSize >= 1
        {
            for index in 0..<vertexCount {
                values[index] = distanceAttribute.getX(index)
            }
        } else {
            func segmentLength(_ a: Int, _ b: Int) -> CGFloat {
                let dx = position.getX(a) - position.getX(b)
                let dy = position.getY(a) - position.getY(b)
                let dz = position.getZ(a) - position.getZ(b)
                return (dx * dx + dy * dy + dz * dz).squareRoot()
            }
            switch kind {
            case .line, .lineLoop:
                if vertexCount > 1 {
                    for index in 1..<vertexCount {
                        values[index] = values[index - 1] + segmentLength(index - 1, index)
                    }
                }
            case .lineSegments:
                if vertexCount > 1 {
                    var index = 0
                    while index + 1 < vertexCount {
                        let start = index == 0 ? 0 : values[index - 1]
                        values[index] = start
                        values[index + 1] = start + segmentLength(index, index + 1)
                        index += 2
                    }
                }
            }
        }
        let buffer = try bufferUploader.upload(values.map { Float($0) })
        lineDistanceCache[key] = LineDistanceEntry(
            signature: signature,
            buffer: buffer,
            count: vertexCount,
        )
        return (buffer, vertexCount)
    }

    private func encodePoints(
        _ item: SceneRenderItem,
        points: Points,
        geometry: BufferGeometry,
        camera: Camera,
        projection: Matrix4,
        pixelFormat: MTLPixelFormat,
        sampleCount: Int,
        useDepth: Bool,
        depthFormat: MTLPixelFormat,
        fog: FogState?,
        output: SceneRenderOutput,
        viewportHeight: CGFloat,
        encoder: any MTLRenderCommandEncoder,
    ) throws {
        guard let material = item.material as? PointsMaterial else { return }
        guard let gpu = try geometryUploader.upload(geometry) else { return }

        var modelView = Matrix4()
        modelView.multiplyMatrices(camera.matrixWorldInverse, points.matrixWorld)
        points.modelViewMatrix.copy(modelView)
        var normalMatrix = Matrix3()
        normalMatrix.getNormalMatrix(modelView)
        points.normalMatrix.copy(normalMatrix)

        let colorAttribute = material.vertexColors ? geometry.attributes["color"] : nil
        let useColor = colorAttribute != nil
        let useColorAlpha = useColor && colorAttribute?.itemSize == 4
        var defines = Self.commonDefines(
            useColor: useColor,
            useColorAlpha: useColorAlpha,
            material: material,
            pixelFormat: pixelFormat,
            fog: fog,
            materialFog: material.fog,
            output: output,
        )
        if material.sizeAttenuation {
            defines["USE_SIZEATTENUATION"] = ""
        }
        let map = uploadMap(material.map, define: "USE_MAP", defines: &defines)

        let source = try PointsShader.make(defines: defines)
        let shader = PointsShader.shader
        let vertexDescriptor = Self.vertexDescriptor(useColor: useColor, useColorAlpha: useColorAlpha)
        let blendingEnabled = material.transparent && material.blending != NoBlending
        let key = PipelineKey(
            source: source,
            vertexFunction: shader.vertexFunction,
            fragmentFunction: shader.fragmentFunction,
            colorPixelFormat: pixelFormat,
            depthPixelFormat: useDepth ? depthFormat : .invalid,
            colorWrite: colorWriteMask,
            sampleCount: sampleCount,
            blendingEnabled: blendingEnabled,
            premultipliedAlpha: material.premultipliedAlpha,
            featureFlags: ShaderFeatureFlags.flags(for: defines),
        )
        let pipeline = try pipelineCache.pipelineState(
            for: key,
            source: source,
            material: material.type,
            defines: defines,
            vertexDescriptor: vertexDescriptor,
        )
        encoder.setRenderPipelineState(pipeline)
        if useDepth {
            encoder.setDepthStencilState(try depthStencilState(for: material))
            encoder.setStencilReferenceValue(
                UInt32(stencilState.enabled ? stencilState.reference : material.stencilRef)
            )
        }

        let fogEnabled = fog != nil && material.fog
        var uniforms = ThreePointsUniforms(
            modelViewMatrix: Self.simdMatrix(modelView),
            projectionMatrix: Self.simdMatrix(projection),
            mapTransform: map.transform,
            color: SIMD4<Double>(material.color.r, material.color.g, material.color.b, 1),
            fogColor: fogEnabled ? (fog?.color ?? .zero) : .zero,
            opacity: material.opacity,
            alphaTest: material.alphaTest,
            size: material.size,
            scale: viewportHeight * 0.5,
            fogNear: fogEnabled ? (fog?.near ?? 0) : 0,
            fogFar: fogEnabled ? (fog?.far ?? 0) : 0,
            fogDensity: fogEnabled ? (fog?.density ?? 0) : 0,
            toneMappingExposure: output.toneMappingExposure,
        )
        Self.setUniforms(&uniforms, on: encoder)

        if let mapResource = map.resource {
            encoder.setFragmentTexture(mapResource.texture, index: 0)
            encoder.setFragmentSamplerState(mapResource.samplerState, index: 0)
        }
        encoder.setVertexBuffer(gpu.vertexBuffer.buffer, offset: 0, index: 1)
        encoder.setCullMode(.none)
        drawPointPrimitives(gpu, geometry: geometry, encoder: encoder)
    }

    private func encodeSprite(
        _ item: SceneRenderItem,
        sprite: Sprite,
        camera: Camera,
        projection: Matrix4,
        pixelFormat: MTLPixelFormat,
        sampleCount: Int,
        useDepth: Bool,
        depthFormat: MTLPixelFormat,
        fog: FogState?,
        output: SceneRenderOutput,
        encoder: any MTLRenderCommandEncoder,
    ) throws {
        guard let material = item.material as? SpriteMaterial else { return }

        var modelView = Matrix4()
        modelView.multiplyMatrices(camera.matrixWorldInverse, sprite.matrixWorld)
        sprite.modelViewMatrix.copy(modelView)
        var normalMatrix = Matrix3()
        normalMatrix.getNormalMatrix(modelView)
        sprite.normalMatrix.copy(normalMatrix)

        var defines = Self.commonDefines(
            useColor: false,
            useColorAlpha: false,
            material: material,
            pixelFormat: pixelFormat,
            fog: fog,
            materialFog: material.fog,
            output: output,
        )
        if material.sizeAttenuation {
            defines["USE_SIZEATTENUATION"] = ""
        }
        let map = uploadMap(material.map, define: "USE_MAP", defines: &defines)

        let source = try SpriteShader.make(defines: defines)
        let shader = SpriteShader.shader
        let blendingEnabled = material.transparent && material.blending != NoBlending
        let key = PipelineKey(
            source: source,
            vertexFunction: shader.vertexFunction,
            fragmentFunction: shader.fragmentFunction,
            colorPixelFormat: pixelFormat,
            depthPixelFormat: useDepth ? depthFormat : .invalid,
            colorWrite: colorWriteMask,
            sampleCount: sampleCount,
            blendingEnabled: blendingEnabled,
            premultipliedAlpha: material.premultipliedAlpha,
            featureFlags: ShaderFeatureFlags.flags(for: defines),
        )
        let pipeline = try pipelineCache.pipelineState(
            for: key,
            source: source,
            material: material.type,
            defines: defines,
            vertexDescriptor: nil,
        )
        encoder.setRenderPipelineState(pipeline)
        if useDepth {
            encoder.setDepthStencilState(try depthStencilState(for: material))
            encoder.setStencilReferenceValue(
                UInt32(stencilState.enabled ? stencilState.reference : material.stencilRef)
            )
        }

        let fogEnabled = fog != nil && material.fog
        var uniforms = ThreeSpriteUniforms(
            modelViewMatrix: Self.simdMatrix(modelView),
            modelMatrix: Self.simdMatrix(sprite.matrixWorld),
            projectionMatrix: Self.simdMatrix(projection),
            mapTransform: map.transform,
            color: SIMD4<Double>(material.color.r, material.color.g, material.color.b, 1),
            fogColor: fogEnabled ? (fog?.color ?? .zero) : .zero,
            center: SIMD2<Double>(sprite.center.x, sprite.center.y),
            rotation: material.rotation,
            opacity: material.opacity,
            alphaTest: material.alphaTest,
            fogNear: fogEnabled ? (fog?.near ?? 0) : 0,
            fogFar: fogEnabled ? (fog?.far ?? 0) : 0,
            fogDensity: fogEnabled ? (fog?.density ?? 0) : 0,
            toneMappingExposure: output.toneMappingExposure,
        )
        Self.setUniforms(&uniforms, on: encoder)

        if let mapResource = map.resource {
            encoder.setFragmentTexture(mapResource.texture, index: 0)
            encoder.setFragmentSamplerState(mapResource.samplerState, index: 0)
        }
        encoder.setCullMode(.none)
        encoder.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)
    }

    private func uploadMap(
        _ map: Texture?,
        define: String,
        defines: inout [String: String],
    ) -> (resource: TextureGPUResource?, transform: simd_double3x3) {
        guard let map, let resource = textureUploader.upload(map) else {
            return (nil, matrix_identity_double3x3)
        }
        if map.matrixAutoUpdate {
            map.updateMatrix()
        }
        defines[define] = ""
        return (resource, Self.simdMatrix3(map.matrix))
    }

    private func drawRangeCount(for geometry: BufferGeometry) -> Int {
        let count = geometry.drawRange.count
        guard count.isFinite else { return Int.max }
        guard count > 0 else { return 0 }
        return count >= CGFloat(Int.max) ? Int.max : Int(count)
    }

    private func lineIndices(
        for geometry: BufferGeometry,
        kind: LineKind,
        start: Int,
        count: Int,
    ) throws -> (buffer: MetalBufferHandle, count: Int)? {
        guard let signature = GeometrySignature(geometry: geometry) else { return nil }
        let key = LineCacheKey(geometryID: geometry.id, kind: kind)
        if let entry = lineIndexCache[key],
            entry.start == start,
            entry.count == count,
            entry.signature == signature
        {
            guard entry.indexCount > 0, let buffer = entry.buffer else { return nil }
            return (buffer, entry.indexCount)
        }
        let pairs = LineIndexBuilder.segments(
            geometry: geometry,
            kind: kind,
            start: start,
            count: count,
        )
        guard !pairs.isEmpty else {
            lineIndexCache[key] = LineIndexEntry(
                start: start,
                count: count,
                signature: signature,
                buffer: nil,
                indexCount: 0,
            )
            return nil
        }
        let buffer = try bufferUploader.upload(pairs)
        lineIndexCache[key] = LineIndexEntry(
            start: start,
            count: count,
            signature: signature,
            buffer: buffer,
            indexCount: pairs.count,
        )
        return (buffer, pairs.count)
    }

    private func drawPointPrimitives(
        _ gpu: GeometryGPUData,
        geometry: BufferGeometry,
        encoder: any MTLRenderCommandEncoder,
    ) {
        let drawStart = max(0, geometry.drawRange.start)
        let drawCount = drawRangeCount(for: geometry)
        if let indexBuffer = gpu.indexBuffer,
            let indexFormat = gpu.indexFormat,
            let indexCount = gpu.indexCount
        {
            let available = max(0, indexCount - drawStart)
            let count = min(available, drawCount)
            guard count > 0 else { return }
            let elementSize = indexFormat == .uint16 ? 2 : 4
            encoder.drawIndexedPrimitives(
                type: .point,
                indexCount: count,
                indexType: indexFormat,
                indexBuffer: indexBuffer.buffer,
                indexBufferOffset: drawStart * elementSize,
                instanceCount: 1,
            )
        } else {
            let available = max(0, gpu.vertexCount - drawStart)
            let count = min(available, drawCount)
            guard count > 0 else { return }
            encoder.drawPrimitives(type: .point, vertexStart: drawStart, vertexCount: count)
        }
    }

    private func encodeShaderMaterial(
        _ draw: PreparedDraw,
        material: ShaderMaterial,
        camera: Camera,
        opaque: Bool,
        projection: Matrix4,
        pixelFormat: MTLPixelFormat,
        sampleCount: Int,
        useDepth: Bool,
        depthFormat: MTLPixelFormat,
        output: SceneRenderOutput,
        encoder: any MTLRenderCommandEncoder,
    ) throws {
        let label = ShaderMaterialDiagnostics.label(for: material)
        if material.glslVersion == .glsl3 {
            throw ShaderMaterialDiagnostics.error(
                label: label,
                message:
                    "glslVersion '300 es' is not supported; write GLSL ES 1.00-style shaders using attribute, varying, texture2D, gl_FragColor, and gl_Position",
            )
        }
        let isRaw = material is RawShaderMaterial
        var defines: [String: String] = [:]
        if !isSRGBPixelFormat(pixelFormat) && !output.linearOutput {
            defines["SRGB_TRANSFER"] = ""
        }
        if material.toneMapped && !output.linearOutput {
            defines.merge(Self.toneMappingDefines(for: output.toneMapping)) { _, new in new }
        }
        for (key, value) in material.defines {
            defines[key] = value
        }
        let vertexPrepared = GLSLSourcePrep.prepare(
            source: material.vertexShader,
            stage: .vertex,
            isRaw: isRaw,
            defines: defines,
        )
        let fragmentPrepared = GLSLSourcePrep.prepare(
            source: material.fragmentShader,
            stage: .fragment,
            isRaw: isRaw,
            defines: defines,
        )
        let transpiler = ShaderTranspiler(defines: defines)
        let vertexShader: TranspiledShader
        do {
            vertexShader = try transpiler.transpileVertex(vertexPrepared.source)
        } catch let error as ShaderTranspilerError {
            throw ShaderMaterialDiagnostics.transpilerError(
                error,
                stage: .vertex,
                removedLineCount: vertexPrepared.removedLineCount,
                label: label,
            )
        }
        let fragmentShader: TranspiledShader
        do {
            fragmentShader = try transpiler.transpileFragment(fragmentPrepared.source)
        } catch let error as ShaderTranspilerError {
            throw ShaderMaterialDiagnostics.transpilerError(
                error,
                stage: .fragment,
                removedLineCount: fragmentPrepared.removedLineCount,
                label: label,
            )
        }
        let descriptor = try ShaderVertexDescriptorBuilder.make(
            attributes: vertexShader.attributes,
            label: label,
        )
        let builtins = ShaderBuiltinUniformValues(
            modelMatrix: draw.mesh.matrixWorld,
            modelViewMatrix: draw.modelView,
            projectionMatrix: projection,
            viewMatrix: camera.matrixWorldInverse,
            normalMatrix: draw.normalMatrix,
            cameraPosition: draw.cameraPosition,
            isOrthographic: camera is OrthographicCamera,
            toneMappingExposure: output.toneMappingExposure,
        )
        let vertexUniformBytes = try ShaderUniformPacker.pack(
            shader: vertexShader,
            material: material,
            builtins: builtins,
            stage: .vertex,
            label: label,
        )
        let fragmentUniformBytes = try ShaderUniformPacker.pack(
            shader: fragmentShader,
            material: material,
            builtins: builtins,
            stage: .fragment,
            label: label,
        )
        let source = ShaderMaterialMSL.combinedSource(vertex: vertexShader, fragment: fragmentShader)
        let blendingEnabled = material.transparent && material.blending != NoBlending
        let key = PipelineKey(
            source: source,
            vertexFunction: vertexShader.functionName,
            fragmentFunction: fragmentShader.functionName,
            colorPixelFormat: pixelFormat,
            depthPixelFormat: useDepth ? depthFormat : .invalid,
            colorWrite: colorWriteMask,
            sampleCount: sampleCount,
            blendingEnabled: blendingEnabled,
            premultipliedAlpha: material.premultipliedAlpha,
            blending: material.blending,
            featureFlags: ShaderFeatureFlags.flags(for: material.defines),
        )
        let pipeline = try pipelineCache.pipelineState(
            for: key,
            source: source,
            material: label,
            defines: material.defines,
            vertexDescriptor: descriptor,
        )
        encoder.setRenderPipelineState(pipeline)
        if useDepth {
            encoder.setDepthStencilState(try depthStencilState(for: material))
            encoder.setStencilReferenceValue(
                UInt32(stencilState.enabled ? stencilState.reference : material.stencilRef)
            )
        }
        if let vertexUniformBytes {
            try bindShaderUniformBytes(vertexUniformBytes, stage: .vertex, encoder: encoder)
        }
        if let fragmentUniformBytes {
            try bindShaderUniformBytes(fragmentUniformBytes, stage: .fragment, encoder: encoder)
        }
        bindShaderSamplers(
            shader: vertexShader,
            material: material,
            stage: .vertex,
            label: label,
            encoder: encoder,
        )
        bindShaderSamplers(
            shader: fragmentShader,
            material: material,
            stage: .fragment,
            label: label,
            encoder: encoder,
        )
        encoder.setVertexBuffer(draw.gpu.vertexBuffer.buffer, offset: 0, index: 1)
        drawPrimitives(draw, material: material, opaque: opaque, encoder: encoder)
    }

    private func encodeNodeMaterial(
        _ draw: PreparedDraw,
        material: NodeMaterial,
        camera: Camera,
        opaque: Bool,
        projection: Matrix4,
        pixelFormat: MTLPixelFormat,
        sampleCount: Int,
        useDepth: Bool,
        depthFormat: MTLPixelFormat,
        shadows: ShadowFrame,
        encoder: any MTLRenderCommandEncoder,
    ) throws {
        let program = try material.buildShaderProgram(geometry: draw.geometry)
        let vertexDescriptor = Self.vertexDescriptor(
            useColor: program.usesColorAttribute,
            useColorAlpha: true,
        )
        let blendingEnabled = material.transparent && material.blending != NoBlending
        let key = PipelineKey(
            source: program.source,
            vertexFunction: program.vertexFunction,
            fragmentFunction: program.fragmentFunction,
            colorPixelFormat: pixelFormat,
            depthPixelFormat: useDepth ? depthFormat : .invalid,
            colorWrite: colorWriteMask,
            sampleCount: sampleCount,
            blendingEnabled: blendingEnabled,
            premultipliedAlpha: material.premultipliedAlpha,
        )
        let label = material.name.isEmpty ? material.type : material.name
        let pipeline = try pipelineCache.pipelineState(
            for: key,
            source: program.source,
            material: label,
            defines: material.defines,
            vertexDescriptor: vertexDescriptor,
        )
        encoder.setRenderPipelineState(pipeline)
        if useDepth {
            encoder.setDepthStencilState(try depthStencilState(for: material))
            encoder.setStencilReferenceValue(
                UInt32(stencilState.enabled ? stencilState.reference : material.stencilRef)
            )
        }
        let builtins = NodeBuiltinUniforms(
            modelMatrix: draw.mesh.matrixWorld,
            modelViewMatrix: draw.modelView,
            projectionMatrix: projection,
            viewMatrix: camera.matrixWorldInverse,
            normalMatrix: draw.normalMatrix,
            cameraPosition: draw.cameraPosition,
        )
        if let sun = shadows.sunUniforms {
            for binding in program.uniforms {
                guard let node = binding.node else { continue }
                switch binding.name {
                case "sunShadowMatrix0":
                    node.setValue(Self.matrix4(sun.matrix0))
                case "sunShadowMatrix1":
                    node.setValue(Self.matrix4(sun.matrix1))
                case "sunCascade0":
                    let c = sun.cascade0
                    node.setValue(Vector4(c.x, c.y, c.z, c.w))
                case "sunCascade1":
                    let c = sun.cascade1
                    node.setValue(Vector4(c.x, c.y, c.z, c.w))
                case "sunShadowIntensity":
                    node.setValue(sun.params.x)
                case "sunShadowNormalBias":
                    node.setValue(sun.params.y)
                case "sunShadowBias":
                    node.setValue(sun.params.z)
                case "sunShadowRadius":
                    node.setValue(sun.params.w)
                default:
                    break
                }
            }
        }
        let bytes = program.packUniformBytes(builtins)
        if !bytes.isEmpty {
            try bindShaderUniformBytes(bytes, stage: .vertex, encoder: encoder)
            try bindShaderUniformBytes(bytes, stage: .fragment, encoder: encoder)
        }
        for binding in program.textures {
            if binding.node.name == "sunShadowMap",
                let sunTexture = shadows.sunAtlasTexture,
                let sunSampler = shadows.samplerState
            {
                if binding.stages.contains(.vertex) {
                    encoder.setVertexTexture(sunTexture, index: binding.index)
                    encoder.setVertexSamplerState(sunSampler, index: binding.index)
                }
                if binding.stages.contains(.fragment) {
                    encoder.setFragmentTexture(sunTexture, index: binding.index)
                    encoder.setFragmentSamplerState(sunSampler, index: binding.index)
                }
                continue
            }
            var resource: TextureGPUResource?
            if let texture = binding.node.texture {
                resource = textureUploader.upload(texture)
                if resource == nil {
                    recordShaderMaterialError(
                        ShaderMaterialDiagnostics.error(
                            label: label,
                            message:
                                "texture for node texture node '\(binding.name)' could not be uploaded; binding a 1x1 white fallback texture",
                        )
                    )
                }
            } else {
                recordShaderMaterialError(
                    ShaderMaterialDiagnostics.error(
                        label: label,
                        message: "texture node '\(binding.name)' has no texture; binding a 1x1 white fallback texture",
                    )
                )
            }
            guard let resolved = resource ?? textureUploader.whiteFallback() else {
                recordShaderMaterialError(
                    ShaderMaterialDiagnostics.error(
                        label: label,
                        message:
                            "could not create the 1x1 white fallback texture for node texture node '\(binding.name)'",
                    )
                )
                continue
            }
            if binding.stages.contains(.vertex) {
                encoder.setVertexTexture(resolved.texture, index: binding.index)
                encoder.setVertexSamplerState(resolved.samplerState, index: binding.index)
            }
            if binding.stages.contains(.fragment) {
                encoder.setFragmentTexture(resolved.texture, index: binding.index)
                encoder.setFragmentSamplerState(resolved.samplerState, index: binding.index)
            }
        }
        encoder.setVertexBuffer(draw.gpu.vertexBuffer.buffer, offset: 0, index: 1)
        drawPrimitives(draw, material: material, opaque: opaque, encoder: encoder)
    }

    private func bindShaderUniformBytes(
        _ bytes: [UInt8],
        stage: ShaderStage,
        encoder: any MTLRenderCommandEncoder,
    ) throws {
        if bytes.count <= 4096 {
            try bytes.withUnsafeBytes { raw in
                guard let baseAddress = raw.baseAddress else {
                    throw MetalRenderError.bufferCreation
                }
                switch stage {
                case .vertex:
                    encoder.setVertexBytes(baseAddress, length: bytes.count, index: 0)
                case .fragment:
                    encoder.setFragmentBytes(baseAddress, length: bytes.count, index: 0)
                }
            }
            return
        }
        let buffer = try bytes.withUnsafeBytes { raw -> any MTLBuffer in
            guard let baseAddress = raw.baseAddress else {
                throw MetalRenderError.bufferCreation
            }
            return try context.makeBuffer(bytes: baseAddress, length: bytes.count)
        }
        switch stage {
        case .vertex:
            encoder.setVertexBuffer(buffer, offset: 0, index: 0)
        case .fragment:
            encoder.setFragmentBuffer(buffer, offset: 0, index: 0)
        }
    }

    private func bindShaderSamplers(
        shader: TranspiledShader,
        material: ShaderMaterial,
        stage: ShaderStage,
        label: String,
        encoder: any MTLRenderCommandEncoder,
    ) {
        for (index, sampler) in shader.samplers.enumerated() {
            var resource: TextureGPUResource?
            if let uniform = material.uniforms[sampler.name] {
                if let texture = uniform.value as? Texture {
                    resource = textureUploader.upload(texture)
                    if resource == nil {
                        recordShaderMaterialError(
                            ShaderMaterialDiagnostics.error(
                                label: label,
                                stage: stage,
                                message:
                                    "texture for sampler2D uniform '\(sampler.name)' could not be uploaded; binding a 1x1 white fallback texture",
                            )
                        )
                    }
                } else {
                    recordShaderMaterialError(
                        ShaderMaterialDiagnostics.error(
                            label: label,
                            stage: stage,
                            message:
                                "sampler2D uniform '\(sampler.name)' expects a Texture value, found \(Swift.type(of: uniform.value)); binding a 1x1 white fallback texture",
                        )
                    )
                }
            } else {
                recordShaderMaterialError(
                    ShaderMaterialDiagnostics.error(
                        label: label,
                        stage: stage,
                        message:
                            "sampler2D uniform '\(sampler.name)' is missing from material.uniforms; binding a 1x1 white fallback texture",
                    )
                )
            }
            guard let resolved = resource ?? textureUploader.whiteFallback() else {
                recordShaderMaterialError(
                    ShaderMaterialDiagnostics.error(
                        label: label,
                        stage: stage,
                        message:
                            "could not create the 1x1 white fallback texture for sampler2D uniform '\(sampler.name)'",
                    )
                )
                continue
            }
            switch stage {
            case .vertex:
                encoder.setVertexTexture(resolved.texture, index: index)
                encoder.setVertexSamplerState(resolved.samplerState, index: index)
            case .fragment:
                encoder.setFragmentTexture(resolved.texture, index: index)
                encoder.setFragmentSamplerState(resolved.samplerState, index: index)
            }
        }
    }

    private func recordShaderMaterialError(_ error: MetalRenderError) {
        lastShaderMaterialError = error
        Self.logger.error("\(error.description, privacy: .public)")
    }

    private func encodeBasic(
        _ draw: PreparedDraw,
        material: MeshBasicMaterial,
        opaque: Bool,
        projection: Matrix4,
        pixelFormat: MTLPixelFormat,
        sampleCount: Int,
        useDepth: Bool,
        depthFormat: MTLPixelFormat,
        fog: FogState?,
        output: SceneRenderOutput,
        encoder: any MTLRenderCommandEncoder,
    ) throws {
        var defines = Self.commonDefines(
            draw: draw,
            material: material,
            pixelFormat: pixelFormat,
            fog: fog,
            materialFog: material.fog,
            output: output,
        )
        Self.applyInstanceDefines(draw, to: &defines)
        var mapResource: TextureGPUResource?
        var mapTransform = matrix_identity_double3x3
        if let map = material.map {
            mapResource = textureUploader.upload(map)
            if mapResource != nil {
                if map.matrixAutoUpdate {
                    map.updateMatrix()
                }
                mapTransform = Self.simdMatrix3(map.matrix)
                defines["USE_MAP"] = ""
            }
        }

        let source = try MeshBasicShader.make(defines: defines)
        let vertexDescriptor = Self.vertexDescriptor(for: draw)
        let blendingEnabled = material.transparent && material.blending != NoBlending
        let key = PipelineKey(
            source: source,
            vertexFunction: MeshBasicShader.shader.vertexFunction,
            fragmentFunction: MeshBasicShader.shader.fragmentFunction,
            colorPixelFormat: pixelFormat,
            depthPixelFormat: useDepth ? depthFormat : .invalid,
            colorWrite: colorWriteMask,
            sampleCount: sampleCount,
            blendingEnabled: blendingEnabled,
            premultipliedAlpha: material.premultipliedAlpha,
            featureFlags: ShaderFeatureFlags.flags(
                for: defines,
                wireframe: material.wireframe,
            ),
        )
        let pipeline = try pipelineCache.pipelineState(
            for: key,
            source: source,
            material: "MeshBasicMaterial",
            defines: defines,
            vertexDescriptor: vertexDescriptor,
        )
        encoder.setRenderPipelineState(pipeline)
        if useDepth {
            encoder.setDepthStencilState(try depthStencilState(for: material))
            encoder.setStencilReferenceValue(
                UInt32(stencilState.enabled ? stencilState.reference : material.stencilRef)
            )
        }

        let fogEnabled = fog != nil && material.fog
        let fogColor = fogEnabled ? (fog?.color ?? .zero) : .zero
        var uniforms = ThreeBasicUniforms(
            modelMatrix: Self.simdMatrix(draw.mesh.matrixWorld),
            modelViewMatrix: Self.simdMatrix(draw.modelView),
            projectionMatrix: Self.simdMatrix(projection),
            normalMatrix: Self.simdMatrix3(draw.normalMatrix),
            mapTransform: mapTransform,
            color: SIMD4<Double>(material.color.r, material.color.g, material.color.b, 1),
            fogColor: fogColor,
            cameraPosition: SIMD3<Double>(
                draw.cameraPosition.x,
                draw.cameraPosition.y,
                draw.cameraPosition.z,
            ),
            opacity: material.opacity,
            alphaTest: material.alphaTest,
            fogNear: fogEnabled ? (fog?.near ?? 0) : 0,
            fogFar: fogEnabled ? (fog?.far ?? 0) : 0,
            fogDensity: fogEnabled ? (fog?.density ?? 0) : 0,
            toneMappingExposure: output.toneMappingExposure,
        )
        Self.setUniforms(&uniforms, on: encoder)

        if let mapResource {
            encoder.setFragmentTexture(mapResource.texture, index: 0)
            encoder.setFragmentSamplerState(mapResource.samplerState, index: 0)
        }
        drawMesh(draw, material: material, opaque: opaque, encoder: encoder)
    }

    private func encodeLit(
        _ draw: PreparedDraw,
        kind: LitKind,
        values: LitMaterialValues,
        opaque: Bool,
        projection: Matrix4,
        pixelFormat: MTLPixelFormat,
        sampleCount: Int,
        useDepth: Bool,
        depthFormat: MTLPixelFormat,
        lights: CollectedLights,
        shadows: ShadowFrame,
        fog: FogState?,
        output: SceneRenderOutput,
        scene: Scene?,
        encoder: any MTLRenderCommandEncoder,
    ) throws {
        var defines = Self.commonDefines(
            draw: draw,
            material: draw.material,
            pixelFormat: pixelFormat,
            fog: fog,
            materialFog: values.fog,
            output: output,
        )
        Self.applyInstanceDefines(draw, to: &defines)
        defines.merge(lights.defines) { _, new in new }
        defines.merge(shadows.defines) { _, new in new }
        Self.addSideDefines(for: draw.material, to: &defines)
        if values.isPhysical {
            defines["PHYSICAL"] = ""
        }
        if values.flatShading && !Self.materialWireframe(draw.material) {
            defines["FLAT_SHADED"] = ""
        }

        var extended = ThreeMaterialExtendedUniforms()
        extended.mapParams = SIMD4<Double>(
            values.normalScale.x,
            values.normalScale.y,
            values.bumpScale,
            values.displacementScale,
        )
        extended.mapParams2 = SIMD4<Double>(
            values.displacementBias,
            values.aoMapIntensity,
            values.lightMapIntensity,
            0,
        )
        extended.clearcoatParams = SIMD4<Double>(
            values.clearcoat,
            values.clearcoatRoughness,
            values.clearcoatNormalScale.x,
            values.clearcoatNormalScale.y,
        )
        extended.transmissionParams = SIMD4<Double>(
            values.transmission,
            values.ior,
            values.thickness,
            values.attenuationDistance,
        )
        extended.attenuationColor = SIMD4<Double>(values.attenuationColor, 0)
        extended.specularParams = SIMD4<Double>(values.specularIntensity, 0, 0, 0)
        extended.specularColor = SIMD4<Double>(values.specularColor, 0)

        let mapResource = uploadExtendedMap(
            values.map,
            define: "USE_MAP",
            uvDefine: "MAP_UV",
            extended: &extended,
            transform: \.mapTransform,
            defines: &defines,
        )
        let emissiveMapResource = uploadExtendedMap(
            values.emissiveMap,
            define: "USE_EMISSIVEMAP",
            uvDefine: "EMISSIVEMAP_UV",
            extended: &extended,
            transform: \.emissiveMapTransform,
            defines: &defines,
        )
        var roughnessMapResource: TextureGPUResource?
        var metalnessMapResource: TextureGPUResource?
        if kind == .standard {
            roughnessMapResource = uploadExtendedMap(
                values.roughnessMap,
                define: "USE_ROUGHNESSMAP",
                uvDefine: "ROUGHNESSMAP_UV",
                extended: &extended,
                transform: \.roughnessMapTransform,
                defines: &defines,
            )
            metalnessMapResource = uploadExtendedMap(
                values.metalnessMap,
                define: "USE_METALNESSMAP",
                uvDefine: "METALNESSMAP_UV",
                extended: &extended,
                transform: \.metalnessMapTransform,
                defines: &defines,
            )
        }
        let normalMapResource = uploadExtendedMap(
            values.normalMap,
            define: "USE_NORMALMAP",
            uvDefine: "NORMALMAP_UV",
            extended: &extended,
            transform: \.normalMapTransform,
            defines: &defines,
        )
        if normalMapResource != nil {
            defines[
                values.normalMapType == .objectSpace
                    ? "USE_NORMALMAP_OBJECTSPACE"
                    : "USE_NORMALMAP_TANGENTSPACE"
            ] = ""
        }
        let bumpMapResource = uploadExtendedMap(
            values.bumpMap,
            define: "USE_BUMPMAP",
            uvDefine: "BUMPMAP_UV",
            extended: &extended,
            transform: \.bumpMapTransform,
            defines: &defines,
        )
        let alphaMapResource = uploadExtendedMap(
            values.alphaMap,
            define: "USE_ALPHAMAP",
            uvDefine: "ALPHAMAP_UV",
            extended: &extended,
            transform: \.alphaMapTransform,
            defines: &defines,
        )
        let aoMapResource = uploadExtendedMap(
            values.aoMap,
            define: "USE_AOMAP",
            uvDefine: "AOMAP_UV",
            extended: &extended,
            transform: \.aoMapTransform,
            defines: &defines,
        )
        let lightMapResource = uploadExtendedMap(
            values.lightMap,
            define: "USE_LIGHTMAP",
            uvDefine: "LIGHTMAP_UV",
            extended: &extended,
            transform: \.lightMapTransform,
            defines: &defines,
        )
        let specularMapResource = uploadExtendedMap(
            values.specularMap,
            define: "USE_SPECULARMAP",
            uvDefine: "SPECULARMAP_UV",
            extended: &extended,
            transform: \.specularMapTransform,
            defines: &defines,
        )
        let displacementMapResource = uploadExtendedMap(
            values.displacementMap,
            define: "USE_DISPLACEMENTMAP",
            uvDefine: "DISPLACEMENTMAP_UV",
            extended: &extended,
            transform: \.displacementMapTransform,
            defines: &defines,
        )

        var clearcoatMapResource: TextureGPUResource?
        var clearcoatRoughnessMapResource: TextureGPUResource?
        var clearcoatNormalMapResource: TextureGPUResource?
        if values.isPhysical && values.clearcoat > 0 {
            defines["USE_CLEARCOAT"] = ""
            clearcoatMapResource = uploadExtendedMap(
                values.clearcoatMap,
                define: "USE_CLEARCOATMAP",
                uvDefine: "CLEARCOATMAP_UV",
                extended: &extended,
                transform: \.clearcoatMapTransform,
                defines: &defines,
            )
            clearcoatRoughnessMapResource = uploadExtendedMap(
                values.clearcoatRoughnessMap,
                define: "USE_CLEARCOAT_ROUGHNESSMAP",
                uvDefine: "CLEARCOAT_ROUGHNESSMAP_UV",
                extended: &extended,
                transform: \.clearcoatRoughnessMapTransform,
                defines: &defines,
            )
            clearcoatNormalMapResource = uploadExtendedMap(
                values.clearcoatNormalMap,
                define: "USE_CLEARCOAT_NORMALMAP",
                uvDefine: "CLEARCOAT_NORMALMAP_UV",
                extended: &extended,
                transform: \.clearcoatNormalMapTransform,
                defines: &defines,
            )
        }

        var transmissionMapResource: TextureGPUResource?
        var thicknessMapResource: TextureGPUResource?
        if values.isPhysical && values.transmission > 0 {
            defines["USE_TRANSMISSION"] = ""
            transmissionMapResource = uploadExtendedMap(
                values.transmissionMap,
                define: "USE_TRANSMISSIONMAP",
                uvDefine: "TRANSMISSIONMAP_UV",
                extended: &extended,
                transform: \.transmissionMapTransform,
                defines: &defines,
            )
            thicknessMapResource = uploadExtendedMap(
                values.thicknessMap,
                define: "USE_THICKNESSMAP",
                uvDefine: "THICKNESSMAP_UV",
                extended: &extended,
                transform: \.thicknessMapTransform,
                defines: &defines,
            )
        }

        var environment: ResolvedEnvironment?
        if kind == .standard, let standard = draw.material as? MeshStandardMaterial {
            environment = resolveEnvironment(for: standard, scene: scene)
            if environment != nil {
                defines["USE_ENVMAP"] = ""
            }
        }

        let shader: BuiltinShader
        let source: String
        switch kind {
        case .lambert:
            shader = MeshLambertShader.shader
            source = try MeshLambertShader.make(defines: defines)
        case .phong:
            shader = MeshPhongShader.shader
            source = try MeshPhongShader.make(defines: defines)
        case .standard:
            shader = MeshStandardShader.shader
            source = try MeshStandardShader.make(defines: defines)
        }

        let vertexDescriptor = Self.vertexDescriptor(for: draw)
        try makePipeline(
            source: source,
            shader: shader,
            material: draw.material,
            defines: defines,
            vertexDescriptor: vertexDescriptor,
            pixelFormat: pixelFormat,
            sampleCount: sampleCount,
            useDepth: useDepth,
            depthFormat: depthFormat,
            opaque: opaque,
            encoder: encoder,
        )

        let fogEnabled = fog != nil && values.fog
        var uniforms = ThreeLitUniforms(
            modelViewMatrix: Self.simdMatrix(draw.modelView),
            projectionMatrix: Self.simdMatrix(projection),
            normalMatrix: Self.simdMatrix3(draw.normalMatrix),
            mapTransform: extended.mapTransform,
            emissiveMapTransform: extended.emissiveMapTransform,
            roughnessMapTransform: extended.roughnessMapTransform,
            metalnessMapTransform: extended.metalnessMapTransform,
            color: SIMD4<Double>(values.color, 1),
            emissive: SIMD4<Double>(values.emissive, 1),
            specular: SIMD4<Double>(values.specular, values.shininess),
            material: SIMD4<Double>(values.roughness, values.metalness, draw.mesh.receiveShadow ? 1 : 0, 0),
            fogColor: fogEnabled ? (fog?.color ?? .zero) : .zero,
            cameraPosition: SIMD3<Double>(
                draw.cameraPosition.x,
                draw.cameraPosition.y,
                draw.cameraPosition.z,
            ),
            opacity: values.opacity,
            alphaTest: values.alphaTest,
            fogNear: fogEnabled ? (fog?.near ?? 0) : 0,
            fogFar: fogEnabled ? (fog?.far ?? 0) : 0,
            fogDensity: fogEnabled ? (fog?.density ?? 0) : 0,
            toneMappingExposure: output.toneMappingExposure,
            modelMatrix: Self.simdMatrix(draw.mesh.matrixWorld),
        )
        Self.setUniforms(&uniforms, on: encoder)
        Self.setFragmentUniformBytes(&extended, on: encoder, index: 3)
        Self.setVertexUniformBytes(&extended, on: encoder, index: 3)
        var lightUniforms = lights.uniforms
        Self.setFragmentUniforms(&lightUniforms, on: encoder, index: 1)
        var shadowUniforms = shadows.uniforms
        Self.setFragmentUniforms(&shadowUniforms, on: encoder, index: 2)
        if kind == .standard {
            var environmentUniforms = ThreeEnvironmentUniforms(
                viewToWorld: draw.viewToWorld,
                envMapRotation: environment?.rotation ?? matrix_identity_double3x3,
                envMapIntensity: environment?.intensity ?? 0,
                envMapMaxLod: environment?.maxLod ?? 0,
            )
            Self.setFragmentUniforms(&environmentUniforms, on: encoder, index: 4)
        }
        var pointShadowUniforms = shadows.pointUniforms
        Self.setFragmentUniforms(&pointShadowUniforms, on: encoder, index: 5)
        bindShadowResources(shadows, on: encoder)

        bindTextureResources(
            [
                (mapResource, 0),
                (emissiveMapResource, 1),
                (roughnessMapResource, 2),
                (metalnessMapResource, 3),
                (normalMapResource, 4),
                (bumpMapResource, 5),
                (alphaMapResource, 6),
                (aoMapResource, 7),
                (lightMapResource, 16),
                (specularMapResource, 17),
                (clearcoatMapResource, 19),
                (clearcoatRoughnessMapResource, 20),
                (clearcoatNormalMapResource, 21),
                (transmissionMapResource, 22),
                (thicknessMapResource, 23),
            ],
            on: encoder,
        )
        if let displacementMapResource {
            encoder.setVertexTexture(displacementMapResource.texture, index: 0)
            encoder.setVertexSamplerState(displacementMapResource.samplerState, index: 0)
        }
        if let environment {
            encoder.setFragmentTexture(environment.texture, index: 24)
            encoder.setFragmentSamplerState(environment.samplerState, index: 9)
        }
        drawMesh(draw, material: draw.material, opaque: opaque, encoder: encoder)
    }

    private func drawMesh(
        _ draw: PreparedDraw,
        material: Material,
        opaque: Bool,
        encoder: any MTLRenderCommandEncoder,
    ) {
        encoder.setVertexBuffer(draw.gpu.vertexBuffer.buffer, offset: 0, index: 1)
        if let instancing = draw.instancing {
            encoder.setVertexBuffer(instancing.matrixBuffer.buffer, offset: 0, index: 2)
            if let color = instancing.colorBuffer {
                encoder.setVertexBuffer(color.buffer, offset: 0, index: 3)
            }
            drawPrimitives(
                draw,
                material: material,
                opaque: opaque,
                instanceCount: instancing.count,
                encoder: encoder,
            )
        } else if let batching = draw.batching {
            drawBatched(draw, batching: batching, material: material, opaque: opaque, encoder: encoder)
        } else {
            drawPrimitives(draw, material: material, opaque: opaque, encoder: encoder)
        }
    }

    private func drawBatched(
        _ draw: PreparedDraw,
        batching: Batching,
        material: Material,
        opaque: Bool,
        encoder: any MTLRenderCommandEncoder,
    ) {
        let cullModes = Self.cullModes(for: material, opaque: opaque)
        let gpu = draw.gpu
        for range in batching.draws {
            encoder.setVertexBuffer(
                batching.matrixBuffer.buffer,
                offset: range.instanceId * 64,
                index: 2,
            )
            if let color = batching.colorBuffer {
                encoder.setVertexBuffer(color.buffer, offset: range.instanceId * 16, index: 3)
            }
            if let indexBuffer = gpu.indexBuffer,
                let indexFormat = gpu.indexFormat,
                let indexCount = gpu.indexCount
            {
                let elementSize = indexFormat == .uint16 ? 2 : 4
                let available = max(0, indexCount * elementSize - range.start) / elementSize
                let count = min(range.count, available)
                guard count > 0 else { continue }
                for cullMode in cullModes {
                    encoder.setCullMode(cullMode)
                    encoder.drawIndexedPrimitives(
                        type: .triangle,
                        indexCount: count,
                        indexType: indexFormat,
                        indexBuffer: indexBuffer.buffer,
                        indexBufferOffset: range.start,
                        instanceCount: 1,
                    )
                }
            } else {
                let available = max(0, gpu.vertexCount - range.start)
                let count = min(range.count, available)
                guard count > 0 else { continue }
                for cullMode in cullModes {
                    encoder.setCullMode(cullMode)
                    encoder.drawPrimitives(
                        type: .triangle,
                        vertexStart: range.start,
                        vertexCount: count,
                    )
                }
            }
        }
    }

    private func encodeNormal(
        _ draw: PreparedDraw,
        material: MeshNormalMaterial,
        opaque: Bool,
        projection: Matrix4,
        pixelFormat: MTLPixelFormat,
        sampleCount: Int,
        useDepth: Bool,
        depthFormat: MTLPixelFormat,
        fog: FogState?,
        output: SceneRenderOutput,
        encoder: any MTLRenderCommandEncoder,
    ) throws {
        var defines = Self.commonDefines(
            draw: draw,
            material: material,
            pixelFormat: pixelFormat,
            fog: fog,
            materialFog: false,
            output: output,
        )
        Self.addSideDefines(for: material, to: &defines)
        if material.flatShading && !material.wireframe {
            defines["FLAT_SHADED"] = ""
        }
        if isSRGBPixelFormat(pixelFormat) {
            defines["RAW_SRGB_OUTPUT"] = ""
        }
        var extended = ThreeMaterialExtendedUniforms()
        extended.mapParams = SIMD4<Double>(
            material.normalScale.x,
            material.normalScale.y,
            material.bumpScale,
            material.displacementScale,
        )
        extended.mapParams2 = SIMD4<Double>(material.displacementBias, 1, 1, 0)
        let normalMapResource = uploadExtendedMap(
            material.normalMap,
            define: "USE_NORMALMAP",
            uvDefine: "NORMALMAP_UV",
            extended: &extended,
            transform: \.normalMapTransform,
            defines: &defines,
        )
        if normalMapResource != nil {
            defines[
                material.normalMapType == .objectSpace
                    ? "USE_NORMALMAP_OBJECTSPACE"
                    : "USE_NORMALMAP_TANGENTSPACE"
            ] = ""
        }
        let bumpMapResource = uploadExtendedMap(
            material.bumpMap,
            define: "USE_BUMPMAP",
            uvDefine: "BUMPMAP_UV",
            extended: &extended,
            transform: \.bumpMapTransform,
            defines: &defines,
        )
        let displacementMapResource = uploadExtendedMap(
            material.displacementMap,
            define: "USE_DISPLACEMENTMAP",
            uvDefine: "DISPLACEMENTMAP_UV",
            extended: &extended,
            transform: \.displacementMapTransform,
            defines: &defines,
        )
        let source = try MeshNormalShader.make(defines: defines)
        let descriptor = Self.vertexDescriptor(useColor: false, useColorAlpha: false)
        try makePipeline(
            source: source,
            shader: MeshNormalShader.shader,
            material: material,
            defines: defines,
            vertexDescriptor: descriptor,
            pixelFormat: pixelFormat,
            sampleCount: sampleCount,
            useDepth: useDepth,
            depthFormat: depthFormat,
            opaque: opaque,
            encoder: encoder,
        )
        var uniforms = Self.makeSurfaceUniforms(
            draw: draw,
            projection: projection,
            color: SIMD3<Double>(1, 1, 1),
            opacity: material.opacity,
            alphaTest: material.alphaTest,
            fog: nil,
            materialFog: false,
        )
        uniforms.toneMappingExposure = output.toneMappingExposure
        Self.setSurfaceUniforms(&uniforms, extended: &extended, on: encoder)
        bindTextureResources([(normalMapResource, 4), (bumpMapResource, 5)], on: encoder)
        if let displacementMapResource {
            encoder.setVertexTexture(displacementMapResource.texture, index: 0)
            encoder.setVertexSamplerState(displacementMapResource.samplerState, index: 0)
        }
        encoder.setVertexBuffer(draw.gpu.vertexBuffer.buffer, offset: 0, index: 1)
        drawPrimitives(draw, material: material, opaque: opaque, encoder: encoder)
    }

    private func encodeDepth(
        _ draw: PreparedDraw,
        material: MeshDepthMaterial,
        projection: Matrix4,
        pixelFormat: MTLPixelFormat,
        sampleCount: Int,
        useDepth: Bool,
        depthFormat: MTLPixelFormat,
        output: SceneRenderOutput,
        encoder: any MTLRenderCommandEncoder,
    ) throws {
        var defines = Self.commonDefines(
            draw: draw,
            material: material,
            pixelFormat: pixelFormat,
            fog: nil,
            materialFog: false,
            output: output,
        )
        defines["DEPTH_PACKING"] = String(material.depthPacking.rawValue)
        if isSRGBPixelFormat(pixelFormat) {
            defines["RAW_SRGB_OUTPUT"] = ""
        }
        var extended = ThreeMaterialExtendedUniforms()
        extended.mapParams.w = material.displacementScale
        extended.mapParams2.x = material.displacementBias
        let mapResource = uploadExtendedMap(
            material.map,
            define: "USE_MAP",
            uvDefine: "MAP_UV",
            extended: &extended,
            transform: \.mapTransform,
            defines: &defines,
        )
        let alphaMapResource = uploadExtendedMap(
            material.alphaMap,
            define: "USE_ALPHAMAP",
            uvDefine: "ALPHAMAP_UV",
            extended: &extended,
            transform: \.alphaMapTransform,
            defines: &defines,
        )
        let displacementMapResource = uploadExtendedMap(
            material.displacementMap,
            define: "USE_DISPLACEMENTMAP",
            uvDefine: "DISPLACEMENTMAP_UV",
            extended: &extended,
            transform: \.displacementMapTransform,
            defines: &defines,
        )
        let source = try MeshDepthShader.make(defines: defines)
        let descriptor = Self.vertexDescriptor(useColor: false, useColorAlpha: false)
        try makePipeline(
            source: source,
            shader: MeshDepthShader.shader,
            material: material,
            defines: defines,
            vertexDescriptor: descriptor,
            pixelFormat: pixelFormat,
            sampleCount: sampleCount,
            useDepth: useDepth,
            depthFormat: depthFormat,
            opaque: true,
            encoder: encoder,
        )
        var uniforms = Self.makeSurfaceUniforms(
            draw: draw,
            projection: projection,
            color: SIMD3<Double>(1, 1, 1),
            opacity: material.opacity,
            alphaTest: material.alphaTest,
            fog: nil,
            materialFog: false,
        )
        uniforms.toneMappingExposure = output.toneMappingExposure
        Self.setSurfaceUniforms(&uniforms, extended: &extended, on: encoder)
        bindTextureResources([(mapResource, 0), (alphaMapResource, 6)], on: encoder)
        if let displacementMapResource {
            encoder.setVertexTexture(displacementMapResource.texture, index: 0)
            encoder.setVertexSamplerState(displacementMapResource.samplerState, index: 0)
        }
        encoder.setVertexBuffer(draw.gpu.vertexBuffer.buffer, offset: 0, index: 1)
        drawPrimitives(draw, material: material, opaque: true, encoder: encoder)
    }

    private func encodeDistance(
        _ draw: PreparedDraw,
        material: MeshDistanceMaterial,
        camera: Camera,
        projection: Matrix4,
        pixelFormat: MTLPixelFormat,
        sampleCount: Int,
        useDepth: Bool,
        depthFormat: MTLPixelFormat,
        fog: FogState?,
        output: SceneRenderOutput,
        encoder: any MTLRenderCommandEncoder,
    ) throws {
        var defines = Self.commonDefines(
            draw: draw,
            material: material,
            pixelFormat: pixelFormat,
            fog: fog,
            materialFog: false,
            output: output,
        )
        if isSRGBPixelFormat(pixelFormat) {
            defines["RAW_SRGB_OUTPUT"] = ""
        }
        var extended = ThreeMaterialExtendedUniforms()
        extended.mapParams.w = material.displacementScale
        extended.mapParams2.x = material.displacementBias
        let mapResource = uploadExtendedMap(
            material.map,
            define: "USE_MAP",
            uvDefine: "MAP_UV",
            extended: &extended,
            transform: \.mapTransform,
            defines: &defines,
        )
        let alphaMapResource = uploadExtendedMap(
            material.alphaMap,
            define: "USE_ALPHAMAP",
            uvDefine: "ALPHAMAP_UV",
            extended: &extended,
            transform: \.alphaMapTransform,
            defines: &defines,
        )
        let displacementMapResource = uploadExtendedMap(
            material.displacementMap,
            define: "USE_DISPLACEMENTMAP",
            uvDefine: "DISPLACEMENTMAP_UV",
            extended: &extended,
            transform: \.displacementMapTransform,
            defines: &defines,
        )
        let source = try MeshDistanceShader.make(defines: defines)
        let descriptor = Self.vertexDescriptor(useColor: false, useColorAlpha: false)
        try makePipeline(
            source: source,
            shader: MeshDistanceShader.shader,
            material: material,
            defines: defines,
            vertexDescriptor: descriptor,
            pixelFormat: pixelFormat,
            sampleCount: sampleCount,
            useDepth: useDepth,
            depthFormat: depthFormat,
            opaque: true,
            encoder: encoder,
        )
        let nearDistance: CGFloat
        let farDistance: CGFloat
        if let perspective = camera as? PerspectiveCamera {
            nearDistance = perspective.near
            farDistance = perspective.far
        } else if let orthographic = camera as? OrthographicCamera {
            nearDistance = orthographic.near
            farDistance = orthographic.far
        } else {
            nearDistance = 0.1
            farDistance = 100
        }
        var uniforms = Self.makeSurfaceUniforms(
            draw: draw,
            projection: projection,
            color: SIMD3<Double>(1, 1, 1),
            opacity: material.opacity,
            alphaTest: material.alphaTest,
            fog: nil,
            materialFog: false,
            reference: SIMD3<Double>(
                draw.cameraPosition.x,
                draw.cameraPosition.y,
                draw.cameraPosition.z,
            ),
            nearDistance: nearDistance,
            farDistance: farDistance,
        )
        uniforms.toneMappingExposure = output.toneMappingExposure
        Self.setSurfaceUniforms(&uniforms, extended: &extended, on: encoder)
        bindTextureResources([(mapResource, 0), (alphaMapResource, 6)], on: encoder)
        if let displacementMapResource {
            encoder.setVertexTexture(displacementMapResource.texture, index: 0)
            encoder.setVertexSamplerState(displacementMapResource.samplerState, index: 0)
        }
        encoder.setVertexBuffer(draw.gpu.vertexBuffer.buffer, offset: 0, index: 1)
        drawPrimitives(draw, material: material, opaque: true, encoder: encoder)
    }

    private func encodeMatcap(
        _ draw: PreparedDraw,
        material: MeshMatcapMaterial,
        opaque: Bool,
        projection: Matrix4,
        pixelFormat: MTLPixelFormat,
        sampleCount: Int,
        useDepth: Bool,
        depthFormat: MTLPixelFormat,
        fog: FogState?,
        output: SceneRenderOutput,
        encoder: any MTLRenderCommandEncoder,
    ) throws {
        var defines = Self.commonDefines(
            draw: draw,
            material: material,
            pixelFormat: pixelFormat,
            fog: fog,
            materialFog: material.fog,
            output: output,
        )
        Self.addSideDefines(for: material, to: &defines)
        if material.flatShading && !material.wireframe {
            defines["FLAT_SHADED"] = ""
        }
        var extended = ThreeMaterialExtendedUniforms()
        extended.mapParams = SIMD4<Double>(
            material.normalScale.x,
            material.normalScale.y,
            material.bumpScale,
            material.displacementScale,
        )
        extended.mapParams2 = SIMD4<Double>(material.displacementBias, 1, 1, 0)
        let matcapResource = uploadElement(
            material.matcap,
            define: "USE_MATCAP",
            defines: &defines,
        )
        let mapResource = uploadExtendedMap(
            material.map,
            define: "USE_MAP",
            uvDefine: "MAP_UV",
            extended: &extended,
            transform: \.mapTransform,
            defines: &defines,
        )
        let normalMapResource = uploadExtendedMap(
            material.normalMap,
            define: "USE_NORMALMAP",
            uvDefine: "NORMALMAP_UV",
            extended: &extended,
            transform: \.normalMapTransform,
            defines: &defines,
        )
        if normalMapResource != nil {
            defines[
                material.normalMapType == .objectSpace
                    ? "USE_NORMALMAP_OBJECTSPACE"
                    : "USE_NORMALMAP_TANGENTSPACE"
            ] = ""
        }
        let bumpMapResource = uploadExtendedMap(
            material.bumpMap,
            define: "USE_BUMPMAP",
            uvDefine: "BUMPMAP_UV",
            extended: &extended,
            transform: \.bumpMapTransform,
            defines: &defines,
        )
        let alphaMapResource = uploadExtendedMap(
            material.alphaMap,
            define: "USE_ALPHAMAP",
            uvDefine: "ALPHAMAP_UV",
            extended: &extended,
            transform: \.alphaMapTransform,
            defines: &defines,
        )
        let displacementMapResource = uploadExtendedMap(
            material.displacementMap,
            define: "USE_DISPLACEMENTMAP",
            uvDefine: "DISPLACEMENTMAP_UV",
            extended: &extended,
            transform: \.displacementMapTransform,
            defines: &defines,
        )
        let source = try MeshMatcapShader.make(defines: defines)
        let descriptor = Self.vertexDescriptor(useColor: draw.useColor, useColorAlpha: draw.useColorAlpha)
        try makePipeline(
            source: source,
            shader: MeshMatcapShader.shader,
            material: material,
            defines: defines,
            vertexDescriptor: descriptor,
            pixelFormat: pixelFormat,
            sampleCount: sampleCount,
            useDepth: useDepth,
            depthFormat: depthFormat,
            opaque: opaque,
            encoder: encoder,
        )
        var uniforms = Self.makeSurfaceUniforms(
            draw: draw,
            projection: projection,
            color: SIMD3<Double>(material.color.r, material.color.g, material.color.b),
            opacity: material.opacity,
            alphaTest: material.alphaTest,
            fog: fog,
            materialFog: material.fog,
        )
        uniforms.toneMappingExposure = output.toneMappingExposure
        Self.setSurfaceUniforms(&uniforms, extended: &extended, on: encoder, extendedIndex: 1)
        bindTextureResources(
            [
                (mapResource, 0),
                (normalMapResource, 4),
                (bumpMapResource, 5),
                (alphaMapResource, 6),
                (matcapResource, 18),
            ],
            on: encoder,
        )
        if let displacementMapResource {
            encoder.setVertexTexture(displacementMapResource.texture, index: 0)
            encoder.setVertexSamplerState(displacementMapResource.samplerState, index: 0)
        }
        encoder.setVertexBuffer(draw.gpu.vertexBuffer.buffer, offset: 0, index: 1)
        drawPrimitives(draw, material: material, opaque: opaque, encoder: encoder)
    }

    private func encodeToon(
        _ draw: PreparedDraw,
        material: MeshToonMaterial,
        opaque: Bool,
        projection: Matrix4,
        pixelFormat: MTLPixelFormat,
        sampleCount: Int,
        useDepth: Bool,
        depthFormat: MTLPixelFormat,
        lights: CollectedLights,
        shadows: ShadowFrame,
        fog: FogState?,
        output: SceneRenderOutput,
        encoder: any MTLRenderCommandEncoder,
    ) throws {
        let values = LitMaterialValues(toon: material)
        var defines = Self.commonDefines(
            draw: draw,
            material: material,
            pixelFormat: pixelFormat,
            fog: fog,
            materialFog: material.fog,
            output: output,
        )
        defines.merge(lights.defines) { _, new in new }
        defines.merge(shadows.defines) { _, new in new }
        Self.addSideDefines(for: material, to: &defines)
        var extended = ThreeMaterialExtendedUniforms()
        extended.mapParams = SIMD4<Double>(
            material.normalScale.x,
            material.normalScale.y,
            material.bumpScale,
            material.displacementScale,
        )
        extended.mapParams2 = SIMD4<Double>(
            material.displacementBias,
            material.aoMapIntensity,
            material.lightMapIntensity,
            0,
        )
        let gradientMapResource = uploadElement(
            material.gradientMap,
            define: "USE_GRADIENTMAP",
            defines: &defines,
        )
        let mapResource = uploadExtendedMap(
            values.map,
            define: "USE_MAP",
            uvDefine: "MAP_UV",
            extended: &extended,
            transform: \.mapTransform,
            defines: &defines,
        )
        let emissiveMapResource = uploadExtendedMap(
            values.emissiveMap,
            define: "USE_EMISSIVEMAP",
            uvDefine: "EMISSIVEMAP_UV",
            extended: &extended,
            transform: \.emissiveMapTransform,
            defines: &defines,
        )
        let normalMapResource = uploadExtendedMap(
            values.normalMap,
            define: "USE_NORMALMAP",
            uvDefine: "NORMALMAP_UV",
            extended: &extended,
            transform: \.normalMapTransform,
            defines: &defines,
        )
        if normalMapResource != nil {
            defines[
                values.normalMapType == .objectSpace
                    ? "USE_NORMALMAP_OBJECTSPACE"
                    : "USE_NORMALMAP_TANGENTSPACE"
            ] = ""
        }
        let bumpMapResource = uploadExtendedMap(
            values.bumpMap,
            define: "USE_BUMPMAP",
            uvDefine: "BUMPMAP_UV",
            extended: &extended,
            transform: \.bumpMapTransform,
            defines: &defines,
        )
        let alphaMapResource = uploadExtendedMap(
            values.alphaMap,
            define: "USE_ALPHAMAP",
            uvDefine: "ALPHAMAP_UV",
            extended: &extended,
            transform: \.alphaMapTransform,
            defines: &defines,
        )
        let aoMapResource = uploadExtendedMap(
            values.aoMap,
            define: "USE_AOMAP",
            uvDefine: "AOMAP_UV",
            extended: &extended,
            transform: \.aoMapTransform,
            defines: &defines,
        )
        let lightMapResource = uploadExtendedMap(
            values.lightMap,
            define: "USE_LIGHTMAP",
            uvDefine: "LIGHTMAP_UV",
            extended: &extended,
            transform: \.lightMapTransform,
            defines: &defines,
        )
        let displacementMapResource = uploadExtendedMap(
            values.displacementMap,
            define: "USE_DISPLACEMENTMAP",
            uvDefine: "DISPLACEMENTMAP_UV",
            extended: &extended,
            transform: \.displacementMapTransform,
            defines: &defines,
        )
        let source = try MeshToonShader.make(defines: defines)
        let descriptor = Self.vertexDescriptor(useColor: draw.useColor, useColorAlpha: draw.useColorAlpha)
        try makePipeline(
            source: source,
            shader: MeshToonShader.shader,
            material: material,
            defines: defines,
            vertexDescriptor: descriptor,
            pixelFormat: pixelFormat,
            sampleCount: sampleCount,
            useDepth: useDepth,
            depthFormat: depthFormat,
            opaque: opaque,
            encoder: encoder,
        )
        let fogEnabled = fog != nil && material.fog
        var uniforms = ThreeLitUniforms(
            modelViewMatrix: Self.simdMatrix(draw.modelView),
            projectionMatrix: Self.simdMatrix(projection),
            normalMatrix: Self.simdMatrix3(draw.normalMatrix),
            mapTransform: extended.mapTransform,
            emissiveMapTransform: extended.emissiveMapTransform,
            roughnessMapTransform: matrix_identity_double3x3,
            metalnessMapTransform: matrix_identity_double3x3,
            color: SIMD4<Double>(values.color, 1),
            emissive: SIMD4<Double>(values.emissive, 1),
            specular: SIMD4<Double>(0, 0, 0, 0),
            material: SIMD4<Double>(0, 0, draw.mesh.receiveShadow ? 1 : 0, 0),
            fogColor: fogEnabled ? (fog?.color ?? .zero) : .zero,
            cameraPosition: SIMD3<Double>(
                draw.cameraPosition.x,
                draw.cameraPosition.y,
                draw.cameraPosition.z,
            ),
            opacity: values.opacity,
            alphaTest: values.alphaTest,
            fogNear: fogEnabled ? (fog?.near ?? 0) : 0,
            fogFar: fogEnabled ? (fog?.far ?? 0) : 0,
            fogDensity: fogEnabled ? (fog?.density ?? 0) : 0,
            toneMappingExposure: output.toneMappingExposure,
            modelMatrix: Self.simdMatrix(draw.mesh.matrixWorld),
        )
        Self.setUniforms(&uniforms, on: encoder)
        Self.setFragmentUniformBytes(&extended, on: encoder, index: 3)
        Self.setVertexUniformBytes(&extended, on: encoder, index: 3)
        var lightUniforms = lights.uniforms
        Self.setFragmentUniforms(&lightUniforms, on: encoder, index: 1)
        var shadowUniforms = shadows.uniforms
        Self.setFragmentUniforms(&shadowUniforms, on: encoder, index: 2)
        bindShadowResources(shadows, on: encoder)
        bindTextureResources(
            [
                (mapResource, 0),
                (emissiveMapResource, 1),
                (normalMapResource, 4),
                (bumpMapResource, 5),
                (alphaMapResource, 6),
                (aoMapResource, 7),
                (lightMapResource, 16),
                (gradientMapResource, 24),
            ],
            on: encoder,
        )
        if let displacementMapResource {
            encoder.setVertexTexture(displacementMapResource.texture, index: 0)
            encoder.setVertexSamplerState(displacementMapResource.samplerState, index: 0)
        }
        encoder.setVertexBuffer(draw.gpu.vertexBuffer.buffer, offset: 0, index: 1)
        drawPrimitives(draw, material: material, opaque: opaque, encoder: encoder)
    }

    private func encodeShadowMaterial(
        _ draw: PreparedDraw,
        material: ShadowMaterial,
        projection: Matrix4,
        pixelFormat: MTLPixelFormat,
        sampleCount: Int,
        useDepth: Bool,
        depthFormat: MTLPixelFormat,
        shadows: ShadowFrame,
        fog: FogState?,
        output: SceneRenderOutput,
        encoder: any MTLRenderCommandEncoder,
    ) throws {
        var defines = Self.commonDefines(
            draw: draw,
            material: material,
            pixelFormat: pixelFormat,
            fog: fog,
            materialFog: material.fog,
            output: output,
        )
        defines.merge(shadows.defines) { _, new in new }
        if draw.mesh.receiveShadow {
            defines["RECEIVE_SHADOW"] = ""
        }
        let source = try ShadowShader.make(defines: defines)
        let descriptor = Self.vertexDescriptor(useColor: false, useColorAlpha: false)
        try makePipeline(
            source: source,
            shader: ShadowShader.shader,
            material: material,
            defines: defines,
            vertexDescriptor: descriptor,
            pixelFormat: pixelFormat,
            sampleCount: sampleCount,
            useDepth: useDepth,
            depthFormat: depthFormat,
            opaque: false,
            encoder: encoder,
        )
        let fogEnabled = fog != nil && material.fog
        var uniforms = ThreeBasicUniforms(
            modelMatrix: Self.simdMatrix(draw.mesh.matrixWorld),
            modelViewMatrix: Self.simdMatrix(draw.modelView),
            projectionMatrix: Self.simdMatrix(projection),
            normalMatrix: Self.simdMatrix3(draw.normalMatrix),
            mapTransform: matrix_identity_double3x3,
            color: SIMD4<Double>(material.color.r, material.color.g, material.color.b, 1),
            fogColor: fogEnabled ? (fog?.color ?? .zero) : .zero,
            cameraPosition: SIMD3<Double>(
                draw.cameraPosition.x,
                draw.cameraPosition.y,
                draw.cameraPosition.z,
            ),
            opacity: material.opacity,
            alphaTest: material.alphaTest,
            fogNear: fogEnabled ? (fog?.near ?? 0) : 0,
            fogFar: fogEnabled ? (fog?.far ?? 0) : 0,
            fogDensity: fogEnabled ? (fog?.density ?? 0) : 0,
            toneMappingExposure: output.toneMappingExposure,
        )
        Self.setUniforms(&uniforms, on: encoder)
        var shadowUniforms = shadows.uniforms
        Self.setFragmentUniforms(&shadowUniforms, on: encoder, index: 2)
        bindShadowResources(shadows, on: encoder)
        encoder.setVertexBuffer(draw.gpu.vertexBuffer.buffer, offset: 0, index: 1)
        drawPrimitives(draw, material: material, opaque: false, encoder: encoder)
    }

    private func makePipeline(
        source: String,
        shader: BuiltinShader,
        material: Material,
        defines: [String: String],
        vertexDescriptor: MTLVertexDescriptor,
        pixelFormat: MTLPixelFormat,
        sampleCount: Int = 1,
        useDepth: Bool,
        depthFormat: MTLPixelFormat,
        opaque: Bool,
        encoder: any MTLRenderCommandEncoder,
    ) throws {
        let transmission = (material as? MeshPhysicalMaterial)?.transmission ?? 0
        let wantsBlending = !opaque || transmission > 0
        let blendingEnabled = wantsBlending && material.blending != NoBlending
        let key = PipelineKey(
            source: source,
            vertexFunction: shader.vertexFunction,
            fragmentFunction: shader.fragmentFunction,
            colorPixelFormat: pixelFormat,
            depthPixelFormat: useDepth ? depthFormat : .invalid,
            colorWrite: colorWriteMask,
            sampleCount: sampleCount,
            blendingEnabled: blendingEnabled,
            premultipliedAlpha: material.premultipliedAlpha,
            featureFlags: ShaderFeatureFlags.flags(
                for: defines,
                wireframe: Self.materialWireframe(material),
            ),
        )
        let pipeline = try pipelineCache.pipelineState(
            for: key,
            source: source,
            material: material.type,
            defines: defines,
            vertexDescriptor: vertexDescriptor,
        )
        encoder.setRenderPipelineState(pipeline)
        if useDepth {
            encoder.setDepthStencilState(try depthStencilState(for: material))
            encoder.setStencilReferenceValue(
                UInt32(stencilState.enabled ? stencilState.reference : material.stencilRef)
            )
        }
    }

    private func uploadExtendedMap(
        _ texture: Texture?,
        define: String,
        uvDefine: String? = nil,
        extended: inout ThreeMaterialExtendedUniforms,
        transform: WritableKeyPath<ThreeMaterialExtendedUniforms, simd_double3x3>,
        defines: inout [String: String],
    ) -> TextureGPUResource? {
        guard let texture, let resource = textureUploader.upload(texture) else { return nil }
        if texture.matrixAutoUpdate {
            texture.updateMatrix()
        }
        extended[keyPath: transform] = Self.simdMatrix3(texture.matrix)
        defines[define] = ""
        if let uvDefine {
            defines[uvDefine] = Self.uvChannelMacro(texture.channel)
        }
        return resource
    }

    private func uploadElement(
        _ texture: Texture?,
        define: String,
        defines: inout [String: String],
    ) -> TextureGPUResource? {
        guard let texture, let resource = textureUploader.upload(texture) else { return nil }
        defines[define] = ""
        return resource
    }

    private func bindTextureResources(
        _ textures: [(TextureGPUResource?, Int)],
        on encoder: any MTLRenderCommandEncoder,
    ) {
        for (resource, index) in textures {
            guard let resource else { continue }
            encoder.setFragmentTexture(resource.texture, index: index)
            encoder.setFragmentSamplerState(
                resource.samplerState,
                index: Self.samplerSlot(forTextureSlot: index),
            )
        }
    }

    private static func matrix4(_ m: simd_double4x4) -> Matrix4 {
        var result = Matrix4()
        let columns = [m.columns.0, m.columns.1, m.columns.2, m.columns.3]
        for column in 0..<4 {
            result.elements[column * 4] = columns[column].x
            result.elements[column * 4 + 1] = columns[column].y
            result.elements[column * 4 + 2] = columns[column].z
            result.elements[column * 4 + 3] = columns[column].w
        }
        return result
    }

    private func bindShadowResources(_ shadows: ShadowFrame, on encoder: any MTLRenderCommandEncoder) {
        guard shadows.isActive, let samplerState = shadows.samplerState else { return }
        for slot in 0..<4 {
            encoder.setFragmentTexture(shadows.directionalTextures[slot], index: 8 + slot)
        }
        for slot in 0..<4 {
            encoder.setFragmentTexture(shadows.spotTextures[slot], index: 12 + slot)
        }
        encoder.setFragmentSamplerState(samplerState, index: 15)
        if shadows.hasPointShadows {
            for slot in 0..<4 {
                encoder.setFragmentTexture(shadows.pointTextures[slot], index: 25 + slot)
            }
        }
    }

    private static func samplerSlot(forTextureSlot slot: Int) -> Int {
        switch slot {
        case 0: return 0
        case 1: return 1
        case 2: return 2
        case 3: return 3
        case 4: return 4
        case 5: return 5
        case 6: return 6
        case 7: return 7
        case 16: return 8
        case 17: return 9
        case 18: return 7
        case 19: return 10
        case 20: return 11
        case 21: return 12
        case 22: return 13
        case 23: return 14
        case 24: return 9
        default: return 0
        }
    }

    private static func uvChannelMacro(_ channel: Int) -> String {
        switch channel {
        case 0: return "uv"
        case 1: return "uv1"
        default: return "uv2"
        }
    }

    private static func addSideDefines(for material: Material, to defines: inout [String: String]) {
        if material.side == .double {
            defines["DOUBLE_SIDED"] = ""
        } else if material.side == .back {
            defines["FLIP_SIDED"] = ""
        }
    }

    private static func materialWireframe(_ material: Material) -> Bool {
        if let basic = material as? MeshBasicMaterial { return basic.wireframe }
        if let lambert = material as? MeshLambertMaterial { return lambert.wireframe }
        if let phong = material as? MeshPhongMaterial { return phong.wireframe }
        if let standard = material as? MeshStandardMaterial { return standard.wireframe }
        if let normal = material as? MeshNormalMaterial { return normal.wireframe }
        if let depth = material as? MeshDepthMaterial { return depth.wireframe }
        if let toon = material as? MeshToonMaterial { return toon.wireframe }
        if let matcap = material as? MeshMatcapMaterial { return matcap.wireframe }
        return false
    }

    private static func makeSurfaceUniforms(
        draw: PreparedDraw,
        projection: Matrix4,
        color: SIMD3<Double>,
        emissive: SIMD3<Double> = .zero,
        opacity: CGFloat,
        alphaTest: CGFloat,
        fog: FogState?,
        materialFog: Bool,
        reference: SIMD3<Double> = .zero,
        nearDistance: CGFloat = 0,
        farDistance: CGFloat = 1,
    ) -> ThreeSurfaceUniforms {
        let fogEnabled = fog != nil && materialFog
        var uniforms = ThreeSurfaceUniforms()
        uniforms.modelMatrix = Self.simdMatrix(draw.mesh.matrixWorld)
        uniforms.modelViewMatrix = Self.simdMatrix(draw.modelView)
        uniforms.projectionMatrix = Self.simdMatrix(projection)
        uniforms.normalMatrix = Self.simdMatrix3(draw.normalMatrix)
        uniforms.color = SIMD4<Double>(color, 1)
        uniforms.emissive = SIMD4<Double>(emissive, 1)
        uniforms.fogColor = fogEnabled ? (fog?.color ?? .zero) : .zero
        uniforms.cameraPosition = SIMD3<Double>(
            draw.cameraPosition.x,
            draw.cameraPosition.y,
            draw.cameraPosition.z,
        )
        uniforms.opacity = opacity
        uniforms.alphaTest = alphaTest
        uniforms.fogNear = fogEnabled ? (fog?.near ?? 0) : 0
        uniforms.fogFar = fogEnabled ? (fog?.far ?? 0) : 0
        uniforms.fogDensity = fogEnabled ? (fog?.density ?? 0) : 0
        uniforms.toneMappingExposure = 1
        uniforms.reference = SIMD4<Double>(reference, 0)
        uniforms.params = SIMD4<Double>(nearDistance, farDistance, 0, 0)
        return uniforms
    }

    private static func setSurfaceUniforms(
        _ uniforms: inout ThreeSurfaceUniforms,
        extended: inout ThreeMaterialExtendedUniforms,
        on encoder: any MTLRenderCommandEncoder,
        extendedIndex: Int = 1,
    ) {
        setVertexUniformBytes(&uniforms, on: encoder, index: 0)
        setFragmentUniformBytes(&uniforms, on: encoder, index: 0)
        setVertexUniformBytes(&extended, on: encoder, index: extendedIndex)
        setFragmentUniformBytes(&extended, on: encoder, index: extendedIndex)
    }

    private static func setVertexUniformBytes<T>(
        _ uniforms: inout T,
        on encoder: any MTLRenderCommandEncoder,
        index: Int,
    ) {
        let padded = uniformBytes(&uniforms)
        padded.withUnsafeBytes { raw in
            guard let baseAddress = raw.baseAddress else { return }
            encoder.setVertexBytes(baseAddress, length: padded.count, index: index)
        }
    }

    private static func setFragmentUniformBytes<T>(
        _ uniforms: inout T,
        on encoder: any MTLRenderCommandEncoder,
        index: Int,
    ) {
        let padded = uniformBytes(&uniforms)
        padded.withUnsafeBytes { raw in
            guard let baseAddress = raw.baseAddress else { return }
            encoder.setFragmentBytes(baseAddress, length: padded.count, index: index)
        }
    }

    private func drawPrimitives(
        _ draw: PreparedDraw,
        material: Material,
        opaque: Bool,
        instanceCount: Int = 1,
        encoder: any MTLRenderCommandEncoder,
    ) {
        let drawRangeStart = max(0, draw.geometry.drawRange.start)
        encoder.setTriangleFillMode(Self.materialWireframe(material) ? .lines : .fill)
        let cullModes = Self.cullModes(for: material, opaque: opaque)
        if let indexBuffer = draw.gpu.indexBuffer,
            let indexFormat = draw.gpu.indexFormat,
            let indexCount = draw.gpu.indexCount
        {
            let available = max(0, indexCount - drawRangeStart)
            let count =
                draw.geometry.drawRange.count.isFinite
                ? min(available, max(0, Int(draw.geometry.drawRange.count)))
                : available
            guard count > 0 else { return }
            let elementSize = indexFormat == .uint16 ? 2 : 4
            for cullMode in cullModes {
                encoder.setCullMode(cullMode)
                encoder.drawIndexedPrimitives(
                    type: .triangle,
                    indexCount: count,
                    indexType: indexFormat,
                    indexBuffer: indexBuffer.buffer,
                    indexBufferOffset: drawRangeStart * elementSize,
                    instanceCount: instanceCount,
                )
            }
        } else {
            let available = max(0, draw.gpu.vertexCount - drawRangeStart)
            let count =
                draw.geometry.drawRange.count.isFinite
                ? min(available, max(0, Int(draw.geometry.drawRange.count)))
                : available
            guard count > 0 else { return }
            for cullMode in cullModes {
                encoder.setCullMode(cullMode)
                encoder.drawPrimitives(
                    type: .triangle,
                    vertexStart: drawRangeStart,
                    vertexCount: count,
                    instanceCount: instanceCount,
                )
            }
        }
    }

    private func depthStencilState(for material: Material) throws -> any MTLDepthStencilState {
        let compareFunction = material.depthTest ? Self.compareFunction(material.depthFunc) : .always
        let depthWrite = material.depthTest && material.depthWrite && depthWriteMask
        let stencilActive = stencilState.enabled || material.stencilWrite
        let stencilCompare = stencilState.enabled ? stencilState.compare : material.stencilFunc
        let stencilReadMask = stencilState.enabled ? stencilState.readMask : material.stencilFuncMask
        let stencilWriteMask = stencilState.enabled ? stencilState.writeMask : material.stencilWriteMask
        let stencilFail = stencilState.enabled ? stencilState.fail : material.stencilFail
        let stencilZFail = stencilState.enabled ? stencilState.zFail : material.stencilZFail
        let stencilZPass = stencilState.enabled ? stencilState.zPass : material.stencilZPass
        let key = DepthStateKey(
            test: material.depthTest,
            write: depthWrite,
            function: Int(compareFunction.rawValue),
            stencilActive: stencilActive,
            stencilCompare: stencilCompare.rawValue,
            stencilReadMask: stencilReadMask,
            stencilWriteMask: stencilWriteMask,
            stencilFail: stencilFail.rawValue,
            stencilZFail: stencilZFail.rawValue,
            stencilZPass: stencilZPass.rawValue,
        )
        if let cached = depthStates[key] {
            return cached
        }
        let descriptor = MTLDepthStencilDescriptor()
        descriptor.depthCompareFunction = compareFunction
        descriptor.isDepthWriteEnabled = depthWrite
        if stencilActive {
            let stencil = MTLStencilDescriptor()
            stencil.stencilCompareFunction = Self.compareFunction(stencilCompare)
            stencil.stencilFailureOperation = Self.stencilOperation(stencilFail)
            stencil.depthFailureOperation = Self.stencilOperation(stencilZFail)
            stencil.depthStencilPassOperation = Self.stencilOperation(stencilZPass)
            stencil.readMask = UInt32(stencilReadMask)
            stencil.writeMask = UInt32(stencilWriteMask)
            descriptor.frontFaceStencil = stencil
            descriptor.backFaceStencil = stencil
        }
        guard let state = context.device.makeDepthStencilState(descriptor: descriptor) else {
            throw MetalRenderError.pipelineCreation(
                "material: \(material.type)\nmessage: depth stencil state creation failed"
            )
        }
        depthStates[key] = state
        return state
    }

    /// Allocates or returns the canvas depth texture matching the current size and sample count.
    private func ensureDepthTexture(for canvas: MetalCanvas, sampleCount: Int) throws -> any MTLTexture {
        let size = canvas.drawableSize
        let width = max(1, Int(size.width.rounded()))
        let height = max(1, Int(size.height.rounded()))
        if let depthTexture, depthTextureWidth == width, depthTextureHeight == height,
            depthTextureSampleCount == sampleCount
        {
            return depthTexture
        }
        let descriptor = MTLTextureDescriptor()
        descriptor.textureType = sampleCount > 1 ? .type2DMultisample : .type2D
        descriptor.pixelFormat = .depth32Float
        descriptor.width = width
        descriptor.height = height
        descriptor.sampleCount = sampleCount
        descriptor.mipmapLevelCount = 1
        descriptor.usage = .renderTarget
        descriptor.storageMode = .private
        guard let texture = context.device.makeTexture(descriptor: descriptor) else {
            throw MetalRenderError.textureCreation
        }
        depthTexture = texture
        depthTextureWidth = width
        depthTextureHeight = height
        depthTextureSampleCount = sampleCount
        return texture
    }

    private static func compareFunction(_ function: DepthFunc) -> MTLCompareFunction {
        switch function {
        case .never: return .never
        case .always: return .always
        case .less: return .less
        case .lessEqual: return .lessEqual
        case .equal: return .equal
        case .greaterEqual: return .greaterEqual
        case .greater: return .greater
        case .notEqual: return .notEqual
        }
    }
    private static func compareFunction(_ function: StencilFunc) -> MTLCompareFunction {
        switch function {
        case .never: return .never
        case .less: return .less
        case .equal: return .equal
        case .lessEqual: return .lessEqual
        case .greater: return .greater
        case .notEqual: return .notEqual
        case .greaterEqual: return .greaterEqual
        case .always: return .always
        }
    }

    private static func stencilOperation(_ operation: StencilOp) -> MTLStencilOperation {
        switch operation {
        case .zero: return .zero
        case .keep: return .keep
        case .replace: return .replace
        case .increment: return .incrementClamp
        case .decrement: return .decrementClamp
        case .incrementWrap: return .incrementWrap
        case .decrementWrap: return .decrementWrap
        case .invert: return .invert
        }
    }

    private static func cullModes(for material: Material, opaque: Bool) -> [MTLCullMode] {
        if !opaque && material.side == .double && !material.forceSinglePass {
            return [cullMode(.back), cullMode(.front)]
        }
        return [cullMode(material.side)]
    }

    static func cullMode(_ side: Side) -> MTLCullMode {
        switch side {
        case .front:
            return .back
        case .back:
            return .front
        case .double:
            return .none
        }
    }

    private static func applyInstanceDefines(
        _ draw: PreparedDraw,
        to defines: inout [String: String],
    ) {
        if let instancing = draw.instancing {
            defines["USE_INSTANCING"] = ""
            if instancing.colorBuffer != nil {
                defines["USE_INSTANCING_COLOR"] = ""
            }
        }
        if let batching = draw.batching {
            defines["USE_BATCHING"] = ""
            if batching.colorBuffer != nil {
                defines["USE_BATCHING_COLOR"] = ""
            }
        }
    }

    private static func vertexDescriptor(for draw: PreparedDraw) -> MTLVertexDescriptor {
        vertexDescriptor(
            useColor: draw.useColor,
            useColorAlpha: draw.useColorAlpha,
            instanceMatrix: draw.instancing != nil || draw.batching != nil,
            instanceColor: draw.instancing?.colorBuffer != nil || draw.batching?.colorBuffer != nil,
            instanceColorAlpha: draw.batching?.colorBuffer != nil,
        )
    }

    static func vertexDescriptor(
        useColor: Bool,
        useColorAlpha: Bool,
        includeLineDistance: Bool = false,
        instanceMatrix: Bool = false,
        instanceColor: Bool = false,
        instanceColorAlpha: Bool = false,
    ) -> MTLVertexDescriptor {
        let descriptor = MTLVertexDescriptor()
        descriptor.attributes[0].format = .float3
        descriptor.attributes[0].offset = 0
        descriptor.attributes[0].bufferIndex = 1
        descriptor.attributes[1].format = .float2
        descriptor.attributes[1].offset = 12
        descriptor.attributes[1].bufferIndex = 1
        descriptor.attributes[3].format = .float3
        descriptor.attributes[3].offset = 20
        descriptor.attributes[3].bufferIndex = 1
        if useColor {
            descriptor.attributes[2].format = useColorAlpha ? .float4 : .float3
            descriptor.attributes[2].offset = 32
            descriptor.attributes[2].bufferIndex = 1
        }
        descriptor.attributes[4].format = .float2
        descriptor.attributes[4].offset = 48
        descriptor.attributes[4].bufferIndex = 1
        descriptor.attributes[5].format = .float2
        descriptor.attributes[5].offset = 56
        descriptor.attributes[5].bufferIndex = 1
        if includeLineDistance {
            descriptor.attributes[6].format = .float
            descriptor.attributes[6].offset = 0
            descriptor.attributes[6].bufferIndex = 3
            descriptor.layouts[3].stride = MemoryLayout<Float>.stride
            descriptor.layouts[3].stepFunction = .perVertex
            descriptor.layouts[3].stepRate = 1
        }
        descriptor.layouts[1].stride = GeometryUploader.vertexStride
        descriptor.layouts[1].stepFunction = .perVertex
        descriptor.layouts[1].stepRate = 1
        if instanceMatrix {
            for column in 0..<4 {
                let index = 6 + column
                descriptor.attributes[index].format = .float4
                descriptor.attributes[index].offset = column * 16
                descriptor.attributes[index].bufferIndex = 2
            }
            descriptor.layouts[2].stride = 64
            descriptor.layouts[2].stepFunction = .perInstance
            descriptor.layouts[2].stepRate = 1
        }
        if instanceColor {
            descriptor.attributes[10].format = instanceColorAlpha ? .float4 : .float3
            descriptor.attributes[10].offset = 0
            descriptor.attributes[10].bufferIndex = 3
            descriptor.layouts[3].stride = 16
            descriptor.layouts[3].stepFunction = .perInstance
            descriptor.layouts[3].stepRate = 1
        }
        return descriptor
    }

    private static func uniformBytes<T>(_ uniforms: inout T) -> [UInt8] {
        GPUUniformPacker.bytes(of: uniforms)
    }

    private static func setUniforms(
        _ uniforms: inout ThreeBasicUniforms,
        on encoder: any MTLRenderCommandEncoder,
    ) {
        let padded = uniformBytes(&uniforms)
        padded.withUnsafeBytes { raw in
            guard let baseAddress = raw.baseAddress else { return }
            encoder.setVertexBytes(baseAddress, length: padded.count, index: 0)
            encoder.setFragmentBytes(baseAddress, length: padded.count, index: 0)
        }
    }

    private static func setUniforms(
        _ uniforms: inout ThreeLitUniforms,
        on encoder: any MTLRenderCommandEncoder,
    ) {
        let padded = uniformBytes(&uniforms)
        padded.withUnsafeBytes { raw in
            guard let baseAddress = raw.baseAddress else { return }
            encoder.setVertexBytes(baseAddress, length: padded.count, index: 0)
            encoder.setFragmentBytes(baseAddress, length: padded.count, index: 0)
        }
    }

    private static func setUniforms(
        _ uniforms: inout ThreePointsUniforms,
        on encoder: any MTLRenderCommandEncoder,
    ) {
        let padded = uniformBytes(&uniforms)
        padded.withUnsafeBytes { raw in
            guard let baseAddress = raw.baseAddress else { return }
            encoder.setVertexBytes(baseAddress, length: padded.count, index: 0)
            encoder.setFragmentBytes(baseAddress, length: padded.count, index: 0)
        }
    }

    private static func setUniforms(
        _ uniforms: inout ThreeSpriteUniforms,
        on encoder: any MTLRenderCommandEncoder,
    ) {
        let padded = uniformBytes(&uniforms)
        padded.withUnsafeBytes { raw in
            guard let baseAddress = raw.baseAddress else { return }
            encoder.setVertexBytes(baseAddress, length: padded.count, index: 0)
            encoder.setFragmentBytes(baseAddress, length: padded.count, index: 0)
        }
    }

    private static func setFragmentUniforms(
        _ uniforms: inout ThreeLightingUniforms,
        on encoder: any MTLRenderCommandEncoder,
        index: Int,
    ) {
        let padded = uniformBytes(&uniforms)
        padded.withUnsafeBytes { raw in
            guard let baseAddress = raw.baseAddress else { return }
            encoder.setFragmentBytes(baseAddress, length: padded.count, index: index)
        }
    }

    private static func setFragmentUniforms(
        _ uniforms: inout ThreeShadowUniforms,
        on encoder: any MTLRenderCommandEncoder,
        index: Int,
    ) {
        let padded = uniformBytes(&uniforms)
        padded.withUnsafeBytes { raw in
            guard let baseAddress = raw.baseAddress else { return }
            encoder.setFragmentBytes(baseAddress, length: padded.count, index: index)
        }
    }

    private static func setFragmentUniforms(
        _ uniforms: inout ThreeEnvironmentUniforms,
        on encoder: any MTLRenderCommandEncoder,
        index: Int,
    ) {
        let padded = uniformBytes(&uniforms)
        padded.withUnsafeBytes { raw in
            guard let baseAddress = raw.baseAddress else { return }
            encoder.setFragmentBytes(baseAddress, length: padded.count, index: index)
        }
    }

    private static func setFragmentUniforms(
        _ uniforms: inout ThreePointShadowUniforms,
        on encoder: any MTLRenderCommandEncoder,
        index: Int,
    ) {
        let padded = uniformBytes(&uniforms)
        padded.withUnsafeBytes { raw in
            guard let baseAddress = raw.baseAddress else { return }
            encoder.setFragmentBytes(baseAddress, length: padded.count, index: index)
        }
    }

    static func simdMatrix(_ matrix: Matrix4) -> simd_double4x4 {
        let elements = matrix.elements
        return simd_double4x4(
            columns: (
                SIMD4<Double>(elements[0], elements[1], elements[2], elements[3]),
                SIMD4<Double>(elements[4], elements[5], elements[6], elements[7]),
                SIMD4<Double>(elements[8], elements[9], elements[10], elements[11]),
                SIMD4<Double>(elements[12], elements[13], elements[14], elements[15]),
            )
        )
    }

    private static func simdMatrix3(_ matrix: Matrix3) -> simd_double3x3 {
        let elements = matrix.elements
        return simd_double3x3(
            columns: (
                SIMD3<Double>(elements[0], elements[1], elements[2]),
                SIMD3<Double>(elements[3], elements[4], elements[5]),
                SIMD3<Double>(elements[6], elements[7], elements[8]),
            )
        )
    }
}
