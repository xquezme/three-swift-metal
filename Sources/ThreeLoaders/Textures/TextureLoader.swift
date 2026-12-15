import Foundation
import ThreeCore
import ThreeTextures

/// Loads textures from image URLs or local files.
///
/// Images are loaded through `ImageLoader`. The returned `Texture` is created
/// immediately and is populated once the image finishes loading.
///
/// ```js
/// const loader = new THREE.TextureLoader();
/// const texture = await loader.loadAsync( 'textures/land_ocean_ice_cloud_2048.jpg' );
/// const material = new THREE.MeshBasicMaterial( { map: texture } );
/// ```
///
/// ```swift
/// let loader = TextureLoader()
/// let texture = try await loader.loadAsync("textures/land_ocean_ice_cloud_2048.jpg") as? Texture
/// let material = MeshBasicMaterial(parameters: .init(map: texture))
/// ```
@MainActor
open class TextureLoader: Loader {
    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Starts loading the texture at the given URL.
    ///
    /// ```js
    /// const texture = loader.load( 'textures/land_ocean_ice_cloud_2048.jpg' );
    /// ```
    ///
    /// ```swift
    /// let texture = loader.load("textures/land_ocean_ice_cloud_2048.jpg")
    /// ```
    open override func load(
        _ url: String,
        _ onLoad: ((Any) -> Void)?,
        _ onProgress: ((Loader.Progress) -> Void)?,
        _ onError: ((Error) -> Void)?,
    ) {
        _ = loadTexture(
            url,
            onLoad: onLoad.map { callback in { texture in callback(texture) } },
            onProgress: onProgress,
            onError: onError,
        )
    }

    /// Starts loading the texture at the given URL and returns the texture object.
    ///
    /// ```js
    /// const texture = loader.load( 'texture.png', ( loaded ) => console.log( loaded.image ) );
    /// ```
    ///
    /// ```swift
    /// let texture = loader.load("texture.png") { loaded in
    ///     print(loaded.width, loaded.height)
    /// }
    /// ```
    @discardableResult
    public func load(
        _ url: String,
        _ onLoad: ((Texture) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
    ) -> Texture {
        loadTexture(url, onLoad: onLoad, onProgress: onProgress, onError: onError)
    }

    /// Loads the texture at the given URL asynchronously.
    ///
    /// ```js
    /// const texture = await loader.loadAsync( 'texture.png' );
    /// ```
    ///
    /// ```swift
    /// let texture = try await loader.loadAsync("texture.png") as? Texture
    /// ```
    open override func loadAsync(
        _ url: String,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> Any {
        var result: Texture?
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            _ = loadTexture(
                url,
                onLoad: { texture in
                    result = texture
                    continuation.resume()
                },
                onProgress: onProgress,
                onError: { error in continuation.resume(throwing: error) },
            )
        }
        guard let result else {
            throw LoaderError("TextureLoader: No texture was loaded for \"\(url)\".")
        }
        return result
    }

    private func loadTexture(
        _ url: String,
        onLoad: ((Texture) -> Void)?,
        onProgress: ((Loader.Progress) -> Void)?,
        onError: ((Error) -> Void)?,
    ) -> Texture {
        let texture = Texture()
        let loader = ImageLoader(manager)
        loader.setPriority(priority)
        loader.setCache(cache)
        loader.setCrossOrigin(crossOrigin)
        loader.setPath(path)
        loader.load(
            url,
            { image in
                texture.image = image
                texture.needsUpdate = true
                onLoad?(texture)
            },
            onProgress,
            onError,
        )
        return texture
    }
}
