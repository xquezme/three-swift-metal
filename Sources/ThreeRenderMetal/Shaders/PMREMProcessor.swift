import CoreGraphics
import Foundation
import Metal
import ThreeMath
import ThreeTextures
import simd

/// Shared prefilter and convolution work behind `PMREMGenerator` and automatic scene environments.
@MainActor
final class PMREMProcessor {
    private struct SourceCube {
        let texture: any MTLTexture
        let width: Int
        let mipLevelCount: Int
    }

    private static let minimumSize = 256
    private static let lodMinimum = 3
    private static let integrationSize = 16
    private static let integrationLevels = 3
    private static let ggxSamples: CGFloat = 256
    private static let assembledSource: String = {
        (try? ShaderAssembler().assemble(source: PMREMShaders.source)) ?? PMREMShaders.source
    }()

    private let context: MetalContext
    private let pipelineCache: PipelineCache
    private let textureUploader: TextureUploader
    private var sourceCube: SourceCube?
    private var sourceSampler: (any MTLSamplerState)?

    init(context: MetalContext, pipelineCache: PipelineCache, textureUploader: TextureUploader) {
        self.context = context
        self.pipelineCache = pipelineCache
        self.textureUploader = textureUploader
    }

    static func lodToRoughness(lod: CGFloat, maxLod: CGFloat) -> CGFloat {
        guard maxLod > 0 else { return 0 }
        return 1 - sqrt(1 - lod / maxLod)
    }

    static func roundedSize(_ requested: Int) -> Int {
        let power = max(1, Int(MathUtils.floorPowerOfTwo(CGFloat(max(1, requested)))))
        return max(minimumSize, power)
    }

    func compileEquirectangularShader() {
        _ = try? pipeline(fragment: PMREMShaders.equirectFragmentFunction)
    }

    func compileCubemapShader() {
        _ = try? pipeline(fragment: PMREMShaders.cubemapFragmentFunction)
    }

    func dispose() {
        sourceCube = nil
        sourceSampler = nil
    }

    func fromEquirectangular(
        _ texture: Texture,
        renderTarget: MetalCubeRenderTarget?,
    ) throws -> MetalCubeRenderTarget {
        let derived = Self.roundedSize(texture.width / 4)
        let target: MetalCubeRenderTarget
        if let renderTarget {
            target = renderTarget
            textureUploader.register(cubeTarget: target)
        } else {
            target = try makeTarget(size: derived)
        }
        let source = try ensureSourceCube(size: target.width)
        guard let resource = textureUploader.environment2DResource(for: texture) else {
            throw MetalRenderError.textureCreation
        }
        try fillSourceFromEquirect(source: source, resource: resource)
        try generateSourceMipmaps(size: source.width)
        try applyPMREM(to: target, sigma: 0)
        return target
    }

    func fromCubemap(
        _ texture: Texture,
        renderTarget: MetalCubeRenderTarget?,
    ) throws -> MetalCubeRenderTarget {
        let derived = Self.roundedSize(texture.width)
        let target: MetalCubeRenderTarget
        if let renderTarget {
            target = renderTarget
            textureUploader.register(cubeTarget: target)
        } else {
            target = try makeTarget(size: derived)
        }
        let source = try ensureSourceCube(size: target.width)
        guard let resource = textureUploader.cubeResource(for: texture) else {
            throw MetalRenderError.textureCreation
        }
        try fillSourceFromCubemap(source: source, resource: resource)
        try generateSourceMipmaps(size: source.width)
        try applyPMREM(to: target, sigma: 0)
        return target
    }

    func makeTarget(size: Int) throws -> MetalCubeRenderTarget {
        let rounded = Self.roundedSize(size)
        let maxLod = Int(log2(CGFloat(rounded))) - Self.lodMinimum
        let target = try MetalCubeRenderTarget(
            device: context.device,
            width: rounded,
            mipLevelCount: maxLod + 1,
        )
        textureUploader.register(cubeTarget: target)
        return target
    }

    func prepareSourceCube(size: Int) throws -> (any MTLTexture, Int) {
        let source = try ensureSourceCube(size: size)
        return (source.texture, source.width)
    }

    func copyFace(
        from texture: any MTLTexture,
        toCube cube: any MTLTexture,
        face: Int,
        size: Int,
    ) throws {
        let commandBuffer = try context.makeCommandBuffer()
        guard let blit = commandBuffer.makeBlitCommandEncoder() else {
            throw MetalRenderError.commandBuffer
        }
        blit.copy(
            from: texture,
            sourceSlice: 0,
            sourceLevel: 0,
            sourceOrigin: MTLOrigin(x: 0, y: 0, z: 0),
            sourceSize: MTLSize(width: size, height: size, depth: 1),
            to: cube,
            destinationSlice: face,
            destinationLevel: 0,
            destinationOrigin: MTLOrigin(x: 0, y: 0, z: 0),
        )
        blit.endEncoding()
        try commitAndWait(commandBuffer)
    }

    func generateSourceMipmaps(size: Int) throws {
        let source = try ensureSourceCube(size: size)
        let commandBuffer = try context.makeCommandBuffer()
        guard let blit = commandBuffer.makeBlitCommandEncoder() else {
            throw MetalRenderError.commandBuffer
        }
        blit.generateMipmaps(for: source.texture)
        blit.endEncoding()
        try commitAndWait(commandBuffer)
    }

    func applyPMREM(to target: MetalCubeRenderTarget, sigma: CGFloat) throws {
        let size = target.width
        let source = try ensureSourceCube(size: size)
        guard let targetCube = target.cubeTexture else {
            throw MetalRenderError.textureCreation
        }
        guard let sampler = sourceSamplerState() else {
            throw MetalRenderError.textureCreation
        }
        if sigma > 0 {
            try blur(source: source, target: target, targetCube: targetCube, sampler: sampler, sigma: sigma)
            try generateSourceMipmaps(size: source.width)
        }
        let maxLod = target.mipLevelCount - 1
        let commandBuffer = try context.makeCommandBuffer()
        let sourceLod = log2(CGFloat(size) / CGFloat(Self.integrationSize))
        for lod in 0...maxLod {
            let levelSize = max(1, size >> lod)
            let invSize = 1 / CGFloat(levelSize)
            let roughness = Self.lodToRoughness(lod: CGFloat(lod), maxLod: CGFloat(maxLod))
            let fragment: String
            let tail: CGFloat
            if lod > maxLod - Self.integrationLevels {
                fragment = PMREMShaders.integrationFragmentFunction
                tail = sourceLod
            } else {
                fragment = PMREMShaders.ggxFragmentFunction
                if roughness > 0 {
                    tail =
                        log2(CGFloat(size))
                        + 0.5 * log2(6 / (Self.ggxSamples * pow(roughness, 4)))
                        + 0.5
                } else {
                    tail = 0
                }
            }
            let base = SIMD4<Double>(invSize, 0, roughness, tail)
            for face in 0..<6 {
                try encodeFace(
                    commandBuffer: commandBuffer,
                    destination: targetCube,
                    level: lod,
                    faceSize: levelSize,
                    face: face,
                    fragmentFunction: fragment,
                    parameters: base,
                    sourceTexture: source.texture,
                    sourceSampler: sampler,
                )
            }
        }
        try commitAndWait(commandBuffer)
    }

    private func blur(
        source: SourceCube,
        target: MetalCubeRenderTarget,
        targetCube: any MTLTexture,
        sampler: any MTLSamplerState,
        sigma: CGFloat,
    ) throws {
        let sigmaValue = min(sigma, CGFloat.pi) / sqrt(2)
        let invSize = 1 / CGFloat(source.width)
        let commandBuffer = try context.makeCommandBuffer()
        for face in 0..<6 {
            try encodeFace(
                commandBuffer: commandBuffer,
                destination: targetCube,
                level: 0,
                faceSize: source.width,
                face: face,
                fragmentFunction: PMREMShaders.blurFragmentFunction,
                parameters: SIMD4<Double>(invSize, 0, sigmaValue, 0),
                sourceTexture: source.texture,
                sourceSampler: sampler,
            )
        }
        for face in 0..<6 {
            try encodeFace(
                commandBuffer: commandBuffer,
                destination: source.texture,
                level: 0,
                faceSize: source.width,
                face: face,
                fragmentFunction: PMREMShaders.blurFragmentFunction,
                parameters: SIMD4<Double>(invSize, 0, sigmaValue, 0),
                sourceTexture: targetCube,
                sourceSampler: sampler,
            )
        }
        try commitAndWait(commandBuffer)
    }

    private func fillSourceFromEquirect(
        source: SourceCube,
        resource: EnvironmentGPUResource,
    ) throws {
        let commandBuffer = try context.makeCommandBuffer()
        let invSize = 1 / CGFloat(source.width)
        for face in 0..<6 {
            try encodeFace(
                commandBuffer: commandBuffer,
                destination: source.texture,
                level: 0,
                faceSize: source.width,
                face: face,
                fragmentFunction: PMREMShaders.equirectFragmentFunction,
                parameters: SIMD4<Double>(invSize, 0, 0, 0),
                sourceTexture: resource.texture,
                sourceSampler: resource.samplerState,
            )
        }
        try commitAndWait(commandBuffer)
    }

    private func fillSourceFromCubemap(
        source: SourceCube,
        resource: EnvironmentGPUResource,
    ) throws {
        let commandBuffer = try context.makeCommandBuffer()
        let invSize = 1 / CGFloat(source.width)
        for face in 0..<6 {
            try encodeFace(
                commandBuffer: commandBuffer,
                destination: source.texture,
                level: 0,
                faceSize: source.width,
                face: face,
                fragmentFunction: PMREMShaders.cubemapFragmentFunction,
                parameters: SIMD4<Double>(invSize, 0, 0, 0),
                sourceTexture: resource.texture,
                sourceSampler: resource.samplerState,
            )
        }
        try commitAndWait(commandBuffer)
    }

    private func ensureSourceCube(size: Int) throws -> SourceCube {
        if let sourceCube, sourceCube.width == size {
            return sourceCube
        }
        let descriptor = MTLTextureDescriptor.textureCubeDescriptor(
            pixelFormat: .rgba16Float,
            size: size,
            mipmapped: true,
        )
        descriptor.usage = [.renderTarget, .shaderRead]
        descriptor.storageMode = .private
        guard let texture = context.device.makeTexture(descriptor: descriptor) else {
            throw MetalRenderError.textureCreation
        }
        let source = SourceCube(
            texture: texture,
            width: size,
            mipLevelCount: texture.mipmapLevelCount,
        )
        sourceCube = source
        return source
    }

    private func sourceSamplerState() -> (any MTLSamplerState)? {
        if let sourceSampler {
            return sourceSampler
        }
        let descriptor = MTLSamplerDescriptor()
        descriptor.minFilter = .linear
        descriptor.magFilter = .linear
        descriptor.mipFilter = .linear
        descriptor.sAddressMode = .clampToEdge
        descriptor.tAddressMode = .clampToEdge
        descriptor.normalizedCoordinates = true
        guard let sampler = context.device.makeSamplerState(descriptor: descriptor) else {
            return nil
        }
        sourceSampler = sampler
        return sampler
    }

    private func pipeline(fragment: String) throws -> any MTLRenderPipelineState {
        let key = PipelineKey(
            source: Self.assembledSource,
            vertexFunction: PMREMShaders.vertexFunction,
            fragmentFunction: fragment,
            colorPixelFormat: .rgba16Float,
            depthPixelFormat: .invalid,
            sampleCount: 1,
            blendingEnabled: false,
            premultipliedAlpha: false,
        )
        return try pipelineCache.pipelineState(
            for: key,
            source: Self.assembledSource,
            material: "PMREMGenerator",
            vertexDescriptor: nil,
        )
    }

    private func encodeFace(
        commandBuffer: any MTLCommandBuffer,
        destination: any MTLTexture,
        level: Int,
        faceSize: Int,
        face: Int,
        fragmentFunction: String,
        parameters: SIMD4<Double>,
        sourceTexture: any MTLTexture,
        sourceSampler: any MTLSamplerState,
    ) throws {
        let descriptor = MTLRenderPassDescriptor()
        descriptor.colorAttachments[0].texture = destination
        descriptor.colorAttachments[0].slice = face
        descriptor.colorAttachments[0].level = level
        descriptor.colorAttachments[0].loadAction = .dontCare
        descriptor.colorAttachments[0].storeAction = .store
        guard let encoder = commandBuffer.makeRenderCommandEncoder(descriptor: descriptor) else {
            throw MetalRenderError.commandBuffer
        }
        let pipelineState = try pipeline(fragment: fragmentFunction)
        encoder.setRenderPipelineState(pipelineState)
        encoder.setViewport(
            MTLViewport(
                originX: 0,
                originY: 0,
                width: Double(faceSize),
                height: Double(faceSize),
                znear: 0,
                zfar: 1,
            )
        )
        var values = parameters
        values.y = CGFloat(face)
        let bytes = GPUUniformPacker.bytes(of: values)
        bytes.withUnsafeBytes { raw in
            guard let baseAddress = raw.baseAddress else { return }
            encoder.setFragmentBytes(
                baseAddress,
                length: bytes.count,
                index: 0,
            )
        }
        encoder.setFragmentTexture(sourceTexture, index: 0)
        encoder.setFragmentSamplerState(sourceSampler, index: 0)
        encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
        encoder.endEncoding()
    }

    private func commitAndWait(_ commandBuffer: any MTLCommandBuffer) throws {
        commandBuffer.commit()
        commandBuffer.waitUntilCompleted()
        guard commandBuffer.status == .completed else {
            throw MetalRenderError.commandBuffer
        }
    }
}
