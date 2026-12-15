import CoreGraphics
import Dispatch
import Foundation
import Metal
import ThreeCore
import ThreeMath
import ThreeTextures

@MainActor
struct TextureGPUResource {
    let texture: any MTLTexture
    let samplerState: any MTLSamplerState
}

/// A sampled environment texture resource, optionally a cube map with prefiltered mips.
@MainActor
struct EnvironmentGPUResource {
    let texture: any MTLTexture
    let samplerState: any MTLSamplerState
    let isCube: Bool
    let mipLevelCount: Int

    var maxLod: CGFloat {
        CGFloat(max(0, mipLevelCount - 1))
    }
}

/// Identifies the texture state that a cached Metal texture and sampler were built from.
struct TextureSignature: Equatable {
    let version: Int
    let sourceVersion: Int
    let width: Int
    let height: Int
    let type: TextureDataType
    let colorSpace: ColorSpace
    let flipY: Bool
    let premultiplyAlpha: Bool
    let generateMipmaps: Bool
    let wrapS: TextureWrapping
    let wrapT: TextureWrapping
    let magFilter: TextureFilter
    let minFilter: TextureFilter
    let anisotropy: Int
}

/// Uploads image-backed textures to RGBA8 Metal textures and builds matching sampler states.
@MainActor
final class TextureUploader {
    private let device: any MTLDevice
    private let commandQueue: any MTLCommandQueue
    private var cache: [Int: Entry] = [:]
    private var framebufferEntries: [Int: FramebufferEntry] = [:]
    private var renderTargetEntries: [Int: RenderTargetEntry] = [:]
    private var depthTargetEntries: [Int: RenderTargetEntry] = [:]
    private var cubeTargetEntries: [Int: CubeTargetEntry] = [:]
    private var environment2DCache: [Int: EnvironmentEntry] = [:]
    private var cubeImageCache: [Int: CubeImageEntry] = [:]
    private var whiteFallbackResource: TextureGPUResource?

    private struct Entry {
        let signature: TextureSignature
        let resource: TextureGPUResource
    }

    @MainActor
    private final class FramebufferEntry {
        var texture: (any MTLTexture)?
        var signature: TextureSignature?
        var samplerState: (any MTLSamplerState)?
    }

    private struct EnvironmentEntry {
        let signature: TextureSignature
        let resource: EnvironmentGPUResource
    }

    private struct CubeImageEntry {
        let signature: TextureSignature
        let resource: EnvironmentGPUResource
    }

    @MainActor
    private final class RenderTargetEntry {
        weak var target: MetalRenderTarget?
        var signature: TextureSignature?
        var samplerState: (any MTLSamplerState)?

        init(target: MetalRenderTarget) {
            self.target = target
        }
    }

    @MainActor
    private final class CubeTargetEntry {
        weak var target: MetalCubeRenderTarget?
        var signature: TextureSignature?
        var samplerState: (any MTLSamplerState)?

        init(target: MetalCubeRenderTarget) {
            self.target = target
        }
    }

    init(context: MetalContext) {
        device = context.device
        commandQueue = context.commandQueue
    }

    var cachedCount: Int { cache.count }

    func register(renderTarget: MetalRenderTarget) {
        let id = renderTarget.texture.id
        if let entry = renderTargetEntries[id], entry.target === renderTarget {
            return
        }
        renderTargetEntries[id] = RenderTargetEntry(target: renderTarget)
        if let depthTexture = renderTarget.depthTextureView {
            depthTargetEntries[depthTexture.id] = RenderTargetEntry(target: renderTarget)
        }
    }

    func register(cubeTarget: MetalCubeRenderTarget) {
        let id = cubeTarget.texture.id
        if let entry = cubeTargetEntries[id], entry.target === cubeTarget {
            return
        }
        cubeTargetEntries[id] = CubeTargetEntry(target: cubeTarget)
    }

    /// Returns the sampled cube resource for a registered PMREM target or image cube texture.
    func cubeResource(for texture: Texture) -> EnvironmentGPUResource? {
        if let entry = cubeTargetEntries[texture.id] {
            if let target = entry.target {
                if let cubeTexture = target.cubeTexture {
                    let signature = Self.signature(
                        for: texture,
                        width: target.width,
                        height: target.width,
                    )
                    if entry.signature != signature || entry.samplerState == nil {
                        guard
                            let sampler = makeSamplerState(
                                texture: texture,
                                hasMipmaps: target.mipLevelCount > 1,
                            )
                        else {
                            return nil
                        }
                        entry.signature = signature
                        entry.samplerState = sampler
                    }
                    guard let samplerState = entry.samplerState else { return nil }
                    return EnvironmentGPUResource(
                        texture: cubeTexture,
                        samplerState: samplerState,
                        isCube: true,
                        mipLevelCount: target.mipLevelCount,
                    )
                }
            }
            cubeTargetEntries.removeValue(forKey: texture.id)
        }
        guard let cubeTexture = texture as? CubeTexture else { return nil }
        return uploadCubeTexture(cubeTexture)
    }

    /// Returns a sampled environment resource for an equirectangular or 2D texture.
    func environment2DResource(for texture: Texture) -> EnvironmentGPUResource? {
        switch texture.type {
        case .float, .halfFloat:
            let width = texture.width
            let height = texture.height
            guard width > 0, height > 0 else { return nil }
            let signature = Self.signature(for: texture, width: width, height: height)
            if let entry = environment2DCache[texture.id], entry.signature == signature {
                return entry.resource
            }
            guard
                let halves = Self.floatHalves(
                    from: texture,
                    width: width,
                    height: height,
                    flipY: texture.flipY,
                    premultiplyAlpha: texture.premultiplyAlpha,
                )
            else {
                return nil
            }
            let descriptor = MTLTextureDescriptor.texture2DDescriptor(
                pixelFormat: .rgba16Float,
                width: width,
                height: height,
                mipmapped: false,
            )
            descriptor.usage = .shaderRead
            descriptor.storageMode = .shared
            guard let metalTexture = device.makeTexture(descriptor: descriptor) else {
                return nil
            }
            halves.withUnsafeBytes { raw in
                guard let baseAddress = raw.baseAddress else { return }
                metalTexture.replace(
                    region: MTLRegionMake2D(0, 0, width, height),
                    mipmapLevel: 0,
                    withBytes: baseAddress,
                    bytesPerRow: width * 8,
                )
            }
            guard let sampler = makeSamplerState(texture: texture, hasMipmaps: false) else {
                return nil
            }
            let resource = EnvironmentGPUResource(
                texture: metalTexture,
                samplerState: sampler,
                isCube: false,
                mipLevelCount: 1,
            )
            environment2DCache[texture.id] = EnvironmentEntry(signature: signature, resource: resource)
            return resource
        default:
            guard let uploaded = upload(texture) else { return nil }
            return EnvironmentGPUResource(
                texture: uploaded.texture,
                samplerState: uploaded.samplerState,
                isCube: false,
                mipLevelCount: uploaded.texture.mipmapLevelCount,
            )
        }
    }

    /// Copies the active framebuffer into a texture backed by a Metal texture resource.
    ///
    /// The destination texture is cached by texture identity and rebuilt when its dimensions
    /// or pixel format change. The copy and mipmap generation run on the renderer command queue.
    @discardableResult
    func copyFramebuffer(
        to texture: Texture,
        source: any MTLTexture,
        position: Vector2?,
        level: Int,
    ) -> Bool {
        let width = texture.width
        let height = texture.height
        guard width > 0, height > 0 else { return false }
        let wantsMipmaps = level == 0 && texture.generateMipmaps && texture.minFilter.isMipmapped
        let mipLevelCount = wantsMipmaps ? 1 + Int(log2(CGFloat(max(width, height)))) : 1
        let pixelFormat = source.pixelFormat
        let entry = framebufferEntries[texture.id] ?? FramebufferEntry()
        let needsTexture =
            entry.texture == nil
            || entry.texture?.width != width
            || entry.texture?.height != height
            || entry.texture?.pixelFormat != pixelFormat
            || entry.texture?.mipmapLevelCount != mipLevelCount
            || entry.texture?.storageMode != .private
        if needsTexture {
            let descriptor = MTLTextureDescriptor.texture2DDescriptor(
                pixelFormat: pixelFormat,
                width: width,
                height: height,
                mipmapped: mipLevelCount > 1,
            )
            descriptor.mipmapLevelCount = mipLevelCount
            descriptor.usage = .shaderRead
            descriptor.storageMode = .private
            guard let created = device.makeTexture(descriptor: descriptor) else { return false }
            entry.texture = created
            entry.signature = nil
            entry.samplerState = nil
            framebufferEntries[texture.id] = entry
        }
        guard let destination = entry.texture,
            let commandBuffer = commandQueue.makeCommandBuffer(),
            let blit = commandBuffer.makeBlitCommandEncoder()
        else {
            return false
        }
        let levelScale = max(1, 1 << min(level, 30))
        let copyWidth = max(1, min(width / levelScale, source.width))
        let copyHeight = max(1, min(height / levelScale, source.height))
        let originX = min(max(0, Int(position?.x ?? 0)), max(0, source.width - copyWidth))
        let originY = min(max(0, Int(position?.y ?? 0)), max(0, source.height - copyHeight))
        let destinationLevel = min(max(0, level), destination.mipmapLevelCount - 1)
        blit.copy(
            from: source,
            sourceSlice: 0,
            sourceLevel: 0,
            sourceOrigin: MTLOrigin(x: originX, y: originY, z: 0),
            sourceSize: MTLSize(width: copyWidth, height: copyHeight, depth: 1),
            to: destination,
            destinationSlice: 0,
            destinationLevel: destinationLevel,
            destinationOrigin: MTLOrigin(x: 0, y: 0, z: 0),
        )
        if wantsMipmaps, level == 0 {
            blit.generateMipmaps(for: destination)
        }
        blit.endEncoding()
        commandBuffer.commit()
        return true
    }

    func upload(_ texture: Texture) -> TextureGPUResource? {
        if let entry = framebufferEntries[texture.id] {
            let width = texture.width
            let height = texture.height
            if let framebuffer = entry.texture,
                framebuffer.width == width,
                framebuffer.height == height
            {
                let signature = Self.signature(for: texture, width: width, height: height)
                if entry.signature != signature || entry.samplerState == nil {
                    guard
                        let sampler = makeSamplerState(
                            texture: texture,
                            hasMipmaps: framebuffer.mipmapLevelCount > 1,
                        )
                    else {
                        return nil
                    }
                    entry.signature = signature
                    entry.samplerState = sampler
                }
                guard let samplerState = entry.samplerState else { return nil }
                return TextureGPUResource(texture: framebuffer, samplerState: samplerState)
            }
            framebufferEntries.removeValue(forKey: texture.id)
        }
        if let entry = depthTargetEntries[texture.id] {
            if let target = entry.target, let depth = target.depthTexture {
                let signature = Self.signature(
                    for: texture,
                    width: texture.width,
                    height: texture.height,
                )
                if entry.signature != signature || entry.samplerState == nil {
                    guard let sampler = makeSamplerState(texture: texture, hasMipmaps: false) else { return nil }
                    entry.signature = signature
                    entry.samplerState = sampler
                }
                guard let samplerState = entry.samplerState else { return nil }
                return TextureGPUResource(texture: depth, samplerState: samplerState)
            }
            depthTargetEntries.removeValue(forKey: texture.id)
        }
        if let entry = renderTargetEntries[texture.id] {
            if let target = entry.target, let colorTexture = target.colorTexture {
                let signature = Self.signature(
                    for: texture,
                    width: texture.width,
                    height: texture.height,
                )
                if entry.signature != signature || entry.samplerState == nil {
                    let hasMipmaps = target.generateMipmaps && texture.minFilter.isMipmapped
                    guard
                        let sampler = makeSamplerState(
                            texture: texture,
                            hasMipmaps: hasMipmaps,
                        )
                    else {
                        return nil
                    }
                    entry.signature = signature
                    entry.samplerState = sampler
                }
                guard let samplerState = entry.samplerState else { return nil }
                return TextureGPUResource(texture: colorTexture, samplerState: samplerState)
            }
            renderTargetEntries.removeValue(forKey: texture.id)
        }

        let width = texture.width
        let height = texture.height
        guard width > 0, height > 0 else { return nil }
        let signature = Self.signature(for: texture, width: width, height: height)
        if let entry = cache[texture.id], entry.signature == signature {
            return entry.resource
        }

        guard
            let pixels = Self.rgba8Pixels(
                from: texture,
                width: width,
                height: height,
                flipY: texture.flipY,
                premultiplyAlpha: texture.premultiplyAlpha,
            )
        else {
            return nil
        }

        let wantsMipmaps = texture.generateMipmaps && texture.minFilter.isMipmapped
        let mipLevelCount =
            wantsMipmaps
            ? 1 + Int(log2(CGFloat(max(width, height))))
            : 1
        let pixelFormat: MTLPixelFormat =
            texture.colorSpace == SRGBColorSpace
            ? .rgba8Unorm_srgb
            : .rgba8Unorm

        let descriptor = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: pixelFormat,
            width: width,
            height: height,
            mipmapped: mipLevelCount > 1,
        )
        descriptor.mipmapLevelCount = mipLevelCount
        descriptor.usage = .shaderRead
        descriptor.storageMode = .shared
        guard let metalTexture = device.makeTexture(descriptor: descriptor) else {
            return nil
        }
        pixels.withUnsafeBytes { raw in
            guard let baseAddress = raw.baseAddress else { return }
            metalTexture.replace(
                region: MTLRegionMake2D(0, 0, width, height),
                mipmapLevel: 0,
                withBytes: baseAddress,
                bytesPerRow: width * 4,
            )
        }

        var generatedMipmaps = false
        if mipLevelCount > 1 {
            if let commandBuffer = commandQueue.makeCommandBuffer(),
                let blit = commandBuffer.makeBlitCommandEncoder()
            {
                blit.generateMipmaps(for: metalTexture)
                blit.endEncoding()
                commandBuffer.commit()
                commandBuffer.waitUntilCompleted()
                generatedMipmaps = commandBuffer.status == .completed
            }
        }

        guard
            let sampler = makeSamplerState(
                texture: texture,
                hasMipmaps: generatedMipmaps,
            )
        else {
            return nil
        }
        let resource = TextureGPUResource(texture: metalTexture, samplerState: sampler)
        cache[texture.id] = Entry(signature: signature, resource: resource)
        return resource
    }

    func whiteFallback() -> TextureGPUResource? {
        if let whiteFallbackResource {
            return whiteFallbackResource
        }
        let descriptor = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .rgba8Unorm,
            width: 1,
            height: 1,
            mipmapped: false,
        )
        descriptor.usage = .shaderRead
        descriptor.storageMode = .shared
        guard let texture = device.makeTexture(descriptor: descriptor) else {
            return nil
        }
        let pixel: [UInt8] = [255, 255, 255, 255]
        pixel.withUnsafeBytes { raw in
            guard let baseAddress = raw.baseAddress else { return }
            texture.replace(
                region: MTLRegionMake2D(0, 0, 1, 1),
                mipmapLevel: 0,
                withBytes: baseAddress,
                bytesPerRow: 4,
            )
        }
        let samplerDescriptor = MTLSamplerDescriptor()
        samplerDescriptor.minFilter = .linear
        samplerDescriptor.magFilter = .linear
        samplerDescriptor.mipFilter = .notMipmapped
        samplerDescriptor.sAddressMode = .clampToEdge
        samplerDescriptor.tAddressMode = .clampToEdge
        samplerDescriptor.normalizedCoordinates = true
        guard let sampler = device.makeSamplerState(descriptor: samplerDescriptor) else {
            return nil
        }
        let resource = TextureGPUResource(texture: texture, samplerState: sampler)
        whiteFallbackResource = resource
        return resource
    }

    func invalidateAll() {
        cache.removeAll()
        framebufferEntries.removeAll()
        renderTargetEntries.removeAll()
        cubeTargetEntries.removeAll()
        environment2DCache.removeAll()
        cubeImageCache.removeAll()
    }

    private static func signature(for texture: Texture, width: Int, height: Int) -> TextureSignature {
        TextureSignature(
            version: texture.version,
            sourceVersion: texture.source.version,
            width: width,
            height: height,
            type: texture.type,
            colorSpace: texture.colorSpace,
            flipY: texture.flipY,
            premultiplyAlpha: texture.premultiplyAlpha,
            generateMipmaps: texture.generateMipmaps,
            wrapS: texture.wrapS,
            wrapT: texture.wrapT,
            magFilter: texture.magFilter,
            minFilter: texture.minFilter,
            anisotropy: texture.anisotropy,
        )
    }

    private func makeSamplerState(
        texture: Texture,
        hasMipmaps: Bool,
    ) -> (any MTLSamplerState)? {
        let descriptor = MTLSamplerDescriptor()
        descriptor.minFilter = Self.minMagFilter(texture.minFilter)
        descriptor.magFilter = Self.minMagFilter(texture.magFilter)
        descriptor.mipFilter = hasMipmaps ? Self.mipFilter(texture.minFilter) : .notMipmapped
        descriptor.sAddressMode = Self.addressMode(texture.wrapS)
        descriptor.tAddressMode = Self.addressMode(texture.wrapT)
        descriptor.normalizedCoordinates = true
        let anisotropy = min(max(1, texture.anisotropy), 16)
        if anisotropy > 1 {
            descriptor.maxAnisotropy = anisotropy
        }
        return device.makeSamplerState(descriptor: descriptor)
    }

    private static func minMagFilter(_ filter: TextureFilter) -> MTLSamplerMinMagFilter {
        switch filter {
        case .nearest, .nearestMipmapNearest, .nearestMipmapLinear:
            return .nearest
        case .linear, .linearMipmapNearest, .linearMipmapLinear:
            return .linear
        }
    }

    private static func mipFilter(_ filter: TextureFilter) -> MTLSamplerMipFilter {
        switch filter {
        case .nearest, .linear:
            return .notMipmapped
        case .nearestMipmapNearest, .linearMipmapNearest:
            return .nearest
        case .nearestMipmapLinear, .linearMipmapLinear:
            return .linear
        }
    }

    private static func addressMode(_ wrapping: TextureWrapping) -> MTLSamplerAddressMode {
        switch wrapping {
        case .repeatMode:
            return .repeat
        case .clampToEdge:
            return .clampToEdge
        case .mirroredRepeat:
            return .mirrorRepeat
        }
    }

    @MainActor
    private static func rgba8Pixels(
        from texture: Texture,
        width: Int,
        height: Int,
        flipY: Bool,
        premultiplyAlpha: Bool,
    ) -> [UInt8]? {
        guard let image = texture.image,
            let straight = Self.straightPixels(from: image)
        else { return nil }
        guard straight.count == width * height * 4 else { return nil }
        var result = straight
        if premultiplyAlpha {
            Self.premultiply(&result, pixelCount: width * height)
        }
        if flipY {
            Self.flipRows(&result, width: width, height: height)
        }
        return result
    }

    @MainActor
    private static func straightPixels(from image: ImageSource) -> [UInt8]? {
        switch image {
        case .cgImage(let image):
            return Self.straightPixels(from: image)
        case .canvas(let canvas):
            guard let image = canvas.cgImage else { return nil }
            return Self.straightPixels(from: image)
        case .data(let data, let dataWidth, let dataHeight, let depth):
            return Self.straightPixels(from: data, width: dataWidth, height: dataHeight, depth: depth)
        case .typedArray(let array, let arrayWidth, let arrayHeight, let depth):
            return Self.straightPixels(from: array, width: arrayWidth, height: arrayHeight, depth: depth)
        case .pixelBuffer, .dimensions, .video, .images, .compressedCube:
            return nil
        }
    }

    private func uploadCubeTexture(_ texture: CubeTexture) -> EnvironmentGPUResource? {
        let width = texture.width
        let height = texture.height
        guard width > 0, height > 0 else { return nil }
        let signature = Self.signature(for: texture, width: width, height: height)
        if let entry = cubeImageCache[texture.id], entry.signature == signature {
            return entry.resource
        }
        let images = texture.images
        guard images.count == 6 else { return nil }
        var faces: [[UInt8]] = []
        faces.reserveCapacity(6)
        for image in images {
            guard let straight = Self.straightPixels(from: image),
                straight.count == width * height * 4
            else { return nil }
            var pixels = straight
            if texture.premultiplyAlpha {
                Self.premultiply(&pixels, pixelCount: width * height)
            }
            if texture.flipY {
                Self.flipRows(&pixels, width: width, height: height)
            }
            faces.append(pixels)
        }
        let wantsMipmaps = texture.generateMipmaps && texture.minFilter.isMipmapped
        let mipLevelCount = wantsMipmaps ? 1 + Int(log2(CGFloat(max(width, height)))) : 1
        let pixelFormat: MTLPixelFormat =
            texture.colorSpace == SRGBColorSpace
            ? .rgba8Unorm_srgb
            : .rgba8Unorm
        let descriptor = MTLTextureDescriptor.textureCubeDescriptor(
            pixelFormat: pixelFormat,
            size: width,
            mipmapped: mipLevelCount > 1,
        )
        descriptor.mipmapLevelCount = mipLevelCount
        descriptor.usage = .shaderRead
        descriptor.storageMode = .shared
        guard let metalTexture = device.makeTexture(descriptor: descriptor) else {
            return nil
        }
        for (face, pixels) in faces.enumerated() {
            pixels.withUnsafeBytes { raw in
                guard let baseAddress = raw.baseAddress else { return }
                metalTexture.replace(
                    region: MTLRegionMake2D(0, 0, width, height),
                    mipmapLevel: 0,
                    slice: face,
                    withBytes: baseAddress,
                    bytesPerRow: width * 4,
                    bytesPerImage: width * height * 4,
                )
            }
        }
        var generatedMipmaps = false
        if mipLevelCount > 1 {
            if let commandBuffer = commandQueue.makeCommandBuffer(),
                let blit = commandBuffer.makeBlitCommandEncoder()
            {
                blit.generateMipmaps(for: metalTexture)
                blit.endEncoding()
                commandBuffer.commit()
                commandBuffer.waitUntilCompleted()
                generatedMipmaps = commandBuffer.status == .completed
            }
        }
        guard
            let sampler = makeSamplerState(
                texture: texture,
                hasMipmaps: generatedMipmaps,
            )
        else {
            return nil
        }
        let resource = EnvironmentGPUResource(
            texture: metalTexture,
            samplerState: sampler,
            isCube: true,
            mipLevelCount: generatedMipmaps ? mipLevelCount : 1,
        )
        cubeImageCache[texture.id] = CubeImageEntry(signature: signature, resource: resource)
        return resource
    }

    private static func halfBits(_ value: CGFloat) -> UInt16 {
        let clamped = min(max(value, -65504), 65504)
        return Float16(clamped).bitPattern
    }

    @MainActor
    private static func floatHalves(
        from texture: Texture,
        width: Int,
        height: Int,
        flipY: Bool,
        premultiplyAlpha: Bool,
    ) -> [UInt16]? {
        guard let image = texture.image else { return nil }
        let pixelCount = width * height
        guard pixelCount > 0 else { return nil }
        var sourceFloats: [CGFloat]?
        var components = 0

        switch image {
        case .typedArray(let array, let imageWidth, let imageHeight, let depth):
            guard let array, imageWidth == width, imageHeight == height, depth <= 1 else {
                return nil
            }
            guard array.length % pixelCount == 0 else { return nil }
            components = array.length / pixelCount
            guard components == 3 || components == 4 else { return nil }
            if texture.type == .halfFloat && array.kind == .uint16 {
                var floats = [CGFloat](repeating: 0, count: array.length)
                for index in 0..<array.length {
                    let bits = UInt16(clamping: Int(array[index]))
                    floats[index] = CGFloat(Float16(bitPattern: bits))
                }
                sourceFloats = floats
            } else {
                sourceFloats = array.toArray().map { CGFloat($0) }
            }
        case .data(let data, let imageWidth, let imageHeight, let depth):
            guard imageWidth == width, imageHeight == height, depth <= 1 else { return nil }
            let bytes = [UInt8](data)
            if texture.type == .halfFloat {
                guard bytes.count % 2 == 0 else { return nil }
                let elementCount = bytes.count / 2
                guard elementCount % pixelCount == 0 else { return nil }
                components = elementCount / pixelCount
                guard components == 3 || components == 4 else { return nil }
                var floats = [CGFloat](repeating: 0, count: elementCount)
                for index in 0..<elementCount {
                    let low = UInt16(bytes[index * 2])
                    let high = UInt16(bytes[index * 2 + 1]) << 8
                    floats[index] = CGFloat(Float16(bitPattern: low | high))
                }
                sourceFloats = floats
            } else {
                guard bytes.count % 4 == 0 else { return nil }
                let elementCount = bytes.count / 4
                guard elementCount % pixelCount == 0 else { return nil }
                components = elementCount / pixelCount
                guard components == 3 || components == 4 else { return nil }
                var floats = [CGFloat](repeating: 0, count: elementCount)
                for index in 0..<elementCount {
                    let offset = index * 4
                    let raw =
                        UInt32(bytes[offset])
                        | (UInt32(bytes[offset + 1]) << 8)
                        | (UInt32(bytes[offset + 2]) << 16)
                        | (UInt32(bytes[offset + 3]) << 24)
                    floats[index] = CGFloat(floatBits: raw)
                }
                sourceFloats = floats
            }
        default:
            return nil
        }

        guard let source = sourceFloats else { return nil }
        var halves = [UInt16](repeating: 0, count: pixelCount * 4)
        for y in 0..<height {
            let sourceRow = y * width
            let destinationRow = (flipY ? height - 1 - y : y) * width
            for x in 0..<width {
                let sourceIndex = (sourceRow + x) * components
                var r = source[sourceIndex]
                var g = source[sourceIndex + 1]
                var b = source[sourceIndex + 2]
                let a = components == 4 ? source[sourceIndex + 3] : 1
                if premultiplyAlpha {
                    r *= a
                    g *= a
                    b *= a
                }
                let destination = (destinationRow + x) * 4
                halves[destination] = halfBits(r)
                halves[destination + 1] = halfBits(g)
                halves[destination + 2] = halfBits(b)
                halves[destination + 3] = halfBits(a)
            }
        }
        return halves
    }

    private static func straightPixels(from image: CGImage) -> [UInt8]? {
        let width = image.width
        let height = image.height
        guard width > 0, height > 0 else { return nil }
        var pixels = [UInt8](repeating: 0, count: width * height * 4)
        guard let colorSpace = CGColorSpace(name: CGColorSpace.sRGB) else {
            return nil
        }
        let ok: Bool = pixels.withUnsafeMutableBytes { buffer in
            guard
                let context = CGContext(
                    data: buffer.baseAddress,
                    width: width,
                    height: height,
                    bitsPerComponent: 8,
                    bytesPerRow: width * 4,
                    space: colorSpace,
                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue,
                )
            else {
                return false
            }
            context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        guard ok else { return nil }
        unpremultiply(&pixels, pixelCount: width * height)
        return pixels
    }

    private static func straightPixels(from data: Data, width: Int, height: Int, depth: Int) -> [UInt8]? {
        guard width > 0, height > 0, depth <= 1 else { return nil }
        let pixelCount = width * height
        if data.count == pixelCount * 4 {
            return [UInt8](data)
        }
        if data.count == pixelCount * 3 {
            let bytes = [UInt8](data)
            var pixels = [UInt8](repeating: 255, count: pixelCount * 4)
            for index in 0..<pixelCount {
                pixels[index * 4] = bytes[index * 3]
                pixels[index * 4 + 1] = bytes[index * 3 + 1]
                pixels[index * 4 + 2] = bytes[index * 3 + 2]
            }
            return pixels
        }
        return nil
    }

    private static func straightPixels(from array: TypedArray?, width: Int, height: Int, depth: Int) -> [UInt8]? {
        guard let array, width > 0, height > 0, depth <= 1 else { return nil }
        let pixelCount = width * height
        let values = array.toArray()
        switch array.kind {
        case .uint8, .uint8Clamped:
            if values.count == pixelCount * 4 {
                return values.map { UInt8(clamping: Int($0)) }
            }
            if values.count == pixelCount * 3 {
                var pixels = [UInt8](repeating: 255, count: pixelCount * 4)
                for index in 0..<pixelCount {
                    pixels[index * 4] = UInt8(clamping: Int(values[index * 3]))
                    pixels[index * 4 + 1] = UInt8(clamping: Int(values[index * 3 + 1]))
                    pixels[index * 4 + 2] = UInt8(clamping: Int(values[index * 3 + 2]))
                }
                return pixels
            }
        case .float32:
            if values.count == pixelCount * 4 {
                return values.map { UInt8(clamping: Int((min(max($0, 0), 1) * 255).rounded())) }
            }
        default:
            break
        }
        return nil
    }

    private nonisolated static func unpremultiply(_ pixels: inout [UInt8], pixelCount: Int) {
        let workers = min(max(1, ProcessInfo.processInfo.activeProcessorCount), 8)
        if pixelCount >= 131_072, workers > 1 {
            pixels.withUnsafeMutableBufferPointer { buffer in
                guard let base = buffer.baseAddress else { return }
                nonisolated(unsafe) let pointer = base
                let chunk = (pixelCount + workers - 1) / workers
                DispatchQueue.concurrentPerform(iterations: workers) { worker in
                    let start = worker * chunk
                    let end = min(pixelCount, start + chunk)
                    if start < end {
                        unpremultiplyRange(pointer, start, end)
                    }
                }
            }
            return
        }
        pixels.withUnsafeMutableBufferPointer { buffer in
            guard let base = buffer.baseAddress else { return }
            unpremultiplyRange(base, 0, pixelCount)
        }
    }

    private nonisolated static func unpremultiplyRange(
        _ pixels: UnsafeMutablePointer<UInt8>,
        _ start: Int,
        _ end: Int,
    ) {
        for index in start..<end {
            let base = index * 4
            let alpha = Int(pixels[base + 3])
            guard alpha > 0, alpha < 255 else {
                if alpha == 0 {
                    pixels[base] = 0
                    pixels[base + 1] = 0
                    pixels[base + 2] = 0
                }
                continue
            }
            pixels[base] = UInt8(min(255, (Int(pixels[base]) * 255 + alpha / 2) / alpha))
            pixels[base + 1] = UInt8(min(255, (Int(pixels[base + 1]) * 255 + alpha / 2) / alpha))
            pixels[base + 2] = UInt8(min(255, (Int(pixels[base + 2]) * 255 + alpha / 2) / alpha))
        }
    }

    private nonisolated static func premultiply(_ pixels: inout [UInt8], pixelCount: Int) {
        let workers = min(max(1, ProcessInfo.processInfo.activeProcessorCount), 8)
        if pixelCount >= 131_072, workers > 1 {
            pixels.withUnsafeMutableBufferPointer { buffer in
                guard let base = buffer.baseAddress else { return }
                nonisolated(unsafe) let pointer = base
                let chunk = (pixelCount + workers - 1) / workers
                DispatchQueue.concurrentPerform(iterations: workers) { worker in
                    let start = worker * chunk
                    let end = min(pixelCount, start + chunk)
                    if start < end {
                        premultiplyRange(pointer, start, end)
                    }
                }
            }
            return
        }
        pixels.withUnsafeMutableBufferPointer { buffer in
            guard let base = buffer.baseAddress else { return }
            premultiplyRange(base, 0, pixelCount)
        }
    }

    private nonisolated static func premultiplyRange(
        _ pixels: UnsafeMutablePointer<UInt8>,
        _ start: Int,
        _ end: Int,
    ) {
        for index in start..<end {
            let base = index * 4
            let alpha = Int(pixels[base + 3])
            pixels[base] = UInt8((Int(pixels[base]) * alpha + 127) / 255)
            pixels[base + 1] = UInt8((Int(pixels[base + 1]) * alpha + 127) / 255)
            pixels[base + 2] = UInt8((Int(pixels[base + 2]) * alpha + 127) / 255)
        }
    }

    private nonisolated static func flipRows(_ pixels: inout [UInt8], width: Int, height: Int) {
        guard height > 1 else { return }
        let rowBytes = width * 4
        pixels.withUnsafeMutableBufferPointer { buffer in
            guard let base = buffer.baseAddress else { return }
            for y in 0..<(height / 2) {
                let top = y * rowBytes
                let bottom = (height - 1 - y) * rowBytes
                for offset in 0..<rowBytes {
                    let value = base[top + offset]
                    base[top + offset] = base[bottom + offset]
                    base[bottom + offset] = value
                }
            }
        }
    }
}

extension TextureFilter {
    fileprivate var isMipmapped: Bool {
        switch self {
        case .nearest, .linear:
            return false
        case .nearestMipmapNearest, .nearestMipmapLinear, .linearMipmapNearest, .linearMipmapLinear:
            return true
        }
    }
}
