import Foundation
import ThreeCore
import ThreeMath
import ThreeTextures

/// Loads a cube texture from six Radiance HDR faces.
///
/// ```js
/// const loader = new HDRCubeTextureLoader().setPath( 'textures/cube/pisaHDR/' );
/// const cubeTexture = await loader.loadAsync( [ 'px.hdr', 'nx.hdr', 'py.hdr', 'ny.hdr', 'pz.hdr', 'nz.hdr' ] );
/// ```
///
/// ```swift
/// let loader = HDRCubeTextureLoader().setPath("textures/cube/pisaHDR/")
/// let cubeTexture = try await loader.loadAsync(["px.hdr", "nx.hdr", "py.hdr", "ny.hdr", "pz.hdr", "nz.hdr"])
/// ```
@MainActor
open class HDRCubeTextureLoader: Loader {
    public var type: TextureDataType = HalfFloatType
    public var hdrLoader: HDRLoader

    public override init(_ manager: LoadingManager? = nil) {
        self.hdrLoader = HDRLoader(manager)
        super.init(manager)
    }

    @discardableResult
    public func setDataType(_ value: TextureDataType) -> Self {
        type = value
        hdrLoader.setDataType(value)
        return self
    }

    @discardableResult
    public func load(
        _ urls: [String],
        _ onLoad: ((CubeTexture) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
    ) -> CubeTexture {
        let texture = CubeTexture()
        texture.type = type
        texture.colorSpace = LinearSRGBColorSpace
        texture.minFilter = LinearFilter
        texture.magFilter = LinearFilter
        texture.generateMipmaps = false
        guard !urls.isEmpty else {
            onError?(LoaderError("HDRCubeTextureLoader: No face URLs were provided."))
            return texture
        }
        var faces = [ImageSource?](repeating: nil, count: urls.count)
        var loaded = 0
        var failed = false
        for (index, url) in urls.enumerated() {
            let faceLoader = HDRLoader(manager)
            faceLoader.setDataType(type)
            faceLoader.setPriority(priority)
            faceLoader.setCache(cache)
            faceLoader.setPath(path)
            faceLoader.load(
                url,
                { dataTexture, _ in
                    guard !failed else { return }
                    if let image = dataTexture.image {
                        faces[index] = image
                    }
                    loaded += 1
                    if loaded == urls.count {
                        texture.images = faces.compactMap { $0 }
                        texture.needsUpdate = true
                        onLoad?(texture)
                    }
                },
                onProgress,
                { error in
                    guard !failed else { return }
                    failed = true
                    onError?(error)
                },
            )
        }
        return texture
    }

    public func loadAsync(
        _ urls: [String],
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> CubeTexture {
        var result: CubeTexture?
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            _ = load(
                urls,
                { texture in
                    result = texture
                    continuation.resume()
                },
                onProgress,
                { error in continuation.resume(throwing: error) },
            )
        }
        guard let result else {
            throw LoaderError("HDRCubeTextureLoader: No cube texture was loaded.")
        }
        return result
    }

    open override func loadAsync(
        _ url: String,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> Any {
        throw LoaderError("HDRCubeTextureLoader: loadAsync requires an array of six face URLs.")
    }
}
