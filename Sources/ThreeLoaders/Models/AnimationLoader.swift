import Foundation
import ThreeAnimation
import ThreeCore

/// Loads animation clips from JSON files.
///
/// The files are loaded through `FileLoader` and parsed with
/// `AnimationClip.parse(_:)`.
///
/// ```js
/// const loader = new THREE.AnimationLoader();
/// const animations = await loader.loadAsync( 'animations/animation.json' );
/// ```
///
/// ```swift
/// let loader = AnimationLoader()
/// let animations = try await loader.loadAsync("animations/animation.json") as? [AnimationClip]
/// ```
@MainActor
open class AnimationLoader: Loader {
    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Starts loading animation clips from the given URL.
    ///
    /// ```js
    /// loader.load( 'animations/animation.json', ( animations ) => console.log( animations ) );
    /// ```
    ///
    /// ```swift
    /// loader.load("animations/animation.json") { animations in
    ///     print(animations.count)
    /// }
    /// ```
    public func load(
        _ url: String,
        _ onLoad: (([AnimationClip]) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
    ) {
        startLoad(url, onLoad: onLoad, onProgress: onProgress, onError: onError)
    }

    open override func load(
        _ url: String,
        _ onLoad: ((Any) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
    ) {
        startLoad(
            url,
            onLoad: onLoad.map { callback in { clips in callback(clips) } },
            onProgress: onProgress,
            onError: onError,
        )
    }

    /// Loads animation clips asynchronously.
    ///
    /// ```js
    /// const animations = await loader.loadAsync( 'animations/animation.json' );
    /// ```
    ///
    /// ```swift
    /// let animations = try await loader.loadAsync("animations/animation.json") as? [AnimationClip]
    /// ```
    open override func loadAsync(
        _ url: String,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> Any {
        var result: [AnimationClip]?
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            startLoad(
                url,
                onLoad: { clips in
                    result = clips
                    continuation.resume()
                },
                onProgress: onProgress,
                onError: { error in continuation.resume(throwing: error) },
            )
        }
        guard let result else {
            throw LoaderError("AnimationLoader: No animations were loaded for \"\(url)\".")
        }
        return result
    }

    /// Parses an array of serialized animation clips.
    ///
    /// ```js
    /// const animations = loader.parse( json );
    /// ```
    ///
    /// ```swift
    /// let animations = try loader.parse(jsonArray)
    /// ```
    public func parse(_ json: [[String: Any]]) throws -> [AnimationClip] {
        var animations: [AnimationClip] = []
        animations.reserveCapacity(json.count)
        for entry in json {
            animations.append(try AnimationClip.parse(entry))
        }
        return animations
    }

    /// Parses serialized animation clips through the untyped `Loader` entry point.
    open override func parse(_ data: Any) -> Any? {
        if let array = data as? [[String: Any]] {
            return try? parse(array)
        }
        if let array = data as? [Any] {
            let dictionaries = array.compactMap { $0 as? [String: Any] }
            if dictionaries.count == array.count {
                return try? parse(dictionaries)
            }
        }
        return nil
    }

    private func startLoad(
        _ url: String,
        onLoad: (([AnimationClip]) -> Void)?,
        onProgress: ((Loader.Progress) -> Void)?,
        onError: ((Error) -> Void)?,
    ) {
        let fileLoader = FileLoader(manager)
        fileLoader.setPriority(priority)
        fileLoader.setCache(cache)
        fileLoader.setPath(path)
        fileLoader.setRequestHeader(requestHeader)
        fileLoader.setWithCredentials(withCredentials)
        fileLoader.load(
            url,
            { payload in
                guard let text = payload as? String else {
                    onError?(LoaderError("AnimationLoader: Expected JSON text for \"\(url)\"."))
                    self.manager.itemError(url)
                    return
                }
                do {
                    let object = try JSONSerialization.jsonObject(with: Data(text.utf8), options: [.fragmentsAllowed])
                    guard let array = object as? [[String: Any]] else {
                        throw LoaderError("AnimationLoader: Expected an array of animation clips in \"\(url)\".")
                    }
                    let clips = try self.parse(array)
                    onLoad?(clips)
                } catch let error as LoaderError {
                    onError?(error)
                    self.manager.itemError(url)
                } catch {
                    onError?(
                        LoaderError(
                            "AnimationLoader: Unable to parse JSON in \"\(url)\": \(error.localizedDescription)"
                        )
                    )
                    self.manager.itemError(url)
                }
            },
            onProgress,
            onError,
        )
    }
}
