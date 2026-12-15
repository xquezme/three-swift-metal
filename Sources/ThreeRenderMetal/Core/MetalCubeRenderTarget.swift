import CoreGraphics
import Metal
import ThreeCore
import ThreeMath
import ThreeTextures

/// A cube texture target produced by `PMREMGenerator`.
///
/// The target owns a six-face `rgba16Float` Metal cube texture with prefiltered mip levels.
/// `texture` is a linear half-float `CubeTexture` with `isPMREMTexture` and
/// `isRenderTargetTexture` set, ready to assign to `Scene.environment` or `Material.envMap`.
///
/// ```js
/// const pmremGenerator = new THREE.PMREMGenerator( renderer );
/// const envMap = pmremGenerator.fromEquirectangular( equirectTexture ).texture;
/// scene.environment = envMap;
/// ```
///
/// ```swift
/// let pmremGenerator = PMREMGenerator(renderer: renderer)
/// let envMap = try pmremGenerator.fromEquirectangular(equirectTexture).texture
/// scene.environment = envMap
/// ```
@MainActor
public final class MetalCubeRenderTarget {
    /// The cube face size in pixels.
    public let width: Int

    /// The cube face size in pixels.
    public var height: Int { width }

    /// The pixel format of every cube face and mip level.
    public let pixelFormat: MTLPixelFormat

    /// The cube texture wrapper that samples the rendered faces.
    public let texture: CubeTexture

    /// The number of mip levels owned by the cube texture.
    public let mipLevelCount: Int

    let device: any MTLDevice
    private var cubeTextureStorage: (any MTLTexture)?

    init(
        device: any MTLDevice,
        width: Int,
        mipLevelCount: Int,
        pixelFormat: MTLPixelFormat = .rgba16Float,
    ) throws(MetalRenderError) {
        guard width > 0, mipLevelCount > 0 else {
            throw MetalRenderError.invalidRenderTarget("cube target dimensions must be positive")
        }
        let descriptor = MTLTextureDescriptor.textureCubeDescriptor(
            pixelFormat: pixelFormat,
            size: width,
            mipmapped: mipLevelCount > 1,
        )
        descriptor.mipmapLevelCount = mipLevelCount
        descriptor.usage = [.renderTarget, .shaderRead]
        descriptor.storageMode = .private
        guard let storage = device.makeTexture(descriptor: descriptor) else {
            throw MetalRenderError.textureCreation
        }

        let images = (0..<6).map { _ in
            ImageSource.dimensions(ImageDimensions(width: width, height: width, depth: 0))
        }
        let cubeTexture = CubeTexture(
            images,
            CubeReflectionMapping,
            .clampToEdge,
            .clampToEdge,
            .linear,
            .linearMipmapLinear,
            .rgba,
            HalfFloatType,
            1,
            LinearSRGBColorSpace,
        )
        cubeTexture.name = "PMREM"
        cubeTexture.generateMipmaps = false
        cubeTexture.mipmapsAutoUpdate = false
        cubeTexture.isRenderTargetTexture = true
        cubeTexture.isPMREMTexture = true
        cubeTexture.mipmaps = (0..<mipLevelCount).map { level in
            TextureMipmap(data: nil, width: width >> level, height: width >> level, depth: 0)
        }

        self.device = device
        self.width = width
        self.pixelFormat = pixelFormat
        self.mipLevelCount = mipLevelCount
        self.texture = cubeTexture
        self.cubeTextureStorage = storage
    }

    var cubeTexture: (any MTLTexture)? {
        cubeTextureStorage
    }

    /// Whether the target's Metal texture has been released.
    public var isDisposed: Bool {
        cubeTextureStorage == nil
    }

    /// Reads one cube face at mip level zero as linear RGBA floats.
    public func readFaceRGBA(face: Int) throws -> [CGFloat] {
        guard (0..<6).contains(face), let storage = cubeTextureStorage else {
            throw MetalRenderError.invalidRenderTarget("cube face is unavailable")
        }
        guard let queue = device.makeCommandQueue(),
            let buffer = device.makeBuffer(
                length: width * width * 4 * MemoryLayout<UInt16>.size,
                options: .storageModeShared,
            ),
            let commandBuffer = queue.makeCommandBuffer(),
            let blit = commandBuffer.makeBlitCommandEncoder()
        else {
            throw MetalRenderError.commandBuffer
        }
        blit.copy(
            from: storage,
            sourceSlice: face,
            sourceLevel: 0,
            sourceOrigin: MTLOrigin(x: 0, y: 0, z: 0),
            sourceSize: MTLSize(width: width, height: width, depth: 1),
            to: buffer,
            destinationOffset: 0,
            destinationBytesPerRow: width * 8,
            destinationBytesPerImage: width * width * 8,
        )
        blit.endEncoding()
        commandBuffer.commit()
        commandBuffer.waitUntilCompleted()
        let count = width * width * 4
        let pointer = buffer.contents().bindMemory(to: UInt16.self, capacity: count)
        var result = [CGFloat](repeating: 0, count: count)
        for index in 0..<count {
            result[index] = CGFloat(Float16(bitPattern: pointer[index]))
        }
        return result
    }

    /// Releases the cube texture owned by this target.
    ///
    /// The returned PMREM targets belong to the caller and are not disposed by
    /// `PMREMGenerator.dispose()`. Disposing a target makes subsequent renders skip it.
    ///
    /// ```js
    /// cubeRenderTarget.dispose();
    /// ```
    ///
    /// ```swift
    /// cubeRenderTarget.dispose()
    /// ```
    public func dispose() {
        cubeTextureStorage = nil
    }
}
