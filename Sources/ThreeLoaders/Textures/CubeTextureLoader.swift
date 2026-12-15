import Foundation
import ThreeCore
import ThreeMath
import ThreeTextures

/// Loads a cube texture from six face images.
///
/// Faces are specified in the order positive-x, negative-x, positive-y,
/// negative-y, positive-z, negative-z. Images are loaded through `ImageLoader`,
/// and the cube texture uses `SRGBColorSpace` by default.
///
/// ```js
/// const loader = new THREE.CubeTextureLoader().setPath( 'textures/cubeMaps/' );
/// const cubeTexture = await loader.loadAsync( [ 'px.png', 'nx.png', 'py.png', 'ny.png', 'pz.png', 'nz.png' ] );
/// scene.background = cubeTexture;
/// ```
///
/// ```swift
/// let loader = CubeTextureLoader().setPath("textures/cubeMaps/")
/// let cubeTexture = try await loader.loadAsync(["px.png", "nx.png", "py.png", "ny.png", "pz.png", "nz.png"])
/// scene.background = cubeTexture
/// ```
@MainActor
open class CubeTextureLoader: Loader {
    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Starts loading the six cube texture faces and returns the cube texture object.
    ///
    /// ```js
    /// const cubeTexture = loader.load( [ 'px.png', 'nx.png', 'py.png', 'ny.png', 'pz.png', 'nz.png' ] );
    /// ```
    ///
    /// ```swift
    /// let cubeTexture = loader.load(["px.png", "nx.png", "py.png", "ny.png", "pz.png", "nz.png"])
    /// ```
    @discardableResult
    public func load(
        _ urls: [String],
        _ onLoad: ((CubeTexture) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
    ) -> CubeTexture {
        let texture = CubeTexture()
        texture.colorSpace = SRGBColorSpace

        guard !urls.isEmpty else {
            let error = LoaderError("CubeTextureLoader: No face URLs were provided.")
            onError?(error)
            manager.itemError("cube-texture")
            return texture
        }

        let loader = ImageLoader(manager)
        loader.setPriority(priority)
        loader.setCache(cache)
        loader.setCrossOrigin(crossOrigin)
        loader.setPath(path)

        var faces = [ImageSource?](repeating: nil, count: urls.count)
        var loaded = 0
        var failed = false

        for (index, url) in urls.enumerated() {
            loader.load(
                url,
                { image in
                    guard !failed else { return }
                    faces[index] = image
                    loaded += 1
                    if loaded == urls.count {
                        texture.images = faces.compactMap { $0 }
                        texture.needsUpdate = true
                        onLoad?(texture)
                    }
                },
                nil,
                { error in
                    guard !failed else { return }
                    failed = true
                    onError?(error)
                },
            )
        }

        return texture
    }

    /// Loads the six cube texture faces asynchronously.
    ///
    /// ```js
    /// const cubeTexture = await loader.loadAsync( [ 'px.png', 'nx.png', 'py.png', 'ny.png', 'pz.png', 'nz.png' ] );
    /// ```
    ///
    /// ```swift
    /// let cubeTexture = try await loader.loadAsync(["px.png", "nx.png", "py.png", "ny.png", "pz.png", "nz.png"])
    /// ```
    public func loadAsync(
        _ urls: [String],
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> CubeTexture {
        var result: CubeTexture?
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            load(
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
            throw LoaderError("CubeTextureLoader: No cube texture was loaded.")
        }
        return result
    }

    /// Loads a single URL asynchronously; cube textures require six face URLs.
    open override func loadAsync(
        _ url: String,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> Any {
        throw LoaderError("CubeTextureLoader: loadAsync requires an array of six face URLs.")
    }
}
