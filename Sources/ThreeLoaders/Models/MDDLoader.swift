import CoreGraphics
import Foundation
import ThreeAnimation
import ThreeCore
import ThreeMacros

@ThreeMemberwiseInit

/// Result of parsing an MDD animation file.
@MainActor
public struct MDDLoaderResult {
    /// Morph target position attributes, one per frame.
    public var morphTargets: [BufferAttribute]
    /// The morph target influence animation clip.
    public var clip: AnimationClip
}

/// A loader for the MDD animation format.
///
/// ```js
/// const loader = new MDDLoader();
/// const result = await loader.loadAsync( 'models/mdd/cube.mdd' );
/// ```
///
/// ```swift
/// let loader = MDDLoader()
/// let result = try await loader.loadAsync("models/mdd/cube.mdd") as! MDDLoaderResult
/// ```
@MainActor
open class MDDLoader: Loader {
    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Loads an MDD file from a URL.
    public func load(
        _ url: String,
        _ onLoad: ((MDDLoaderResult) -> Void)? = nil,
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
            onLoad: onLoad.map { callback in { result in callback(result) } },
            onProgress: onProgress,
            onError: onError,
        )
    }

    /// Loads an MDD file asynchronously.
    open override func loadAsync(
        _ url: String,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> Any {
        var result: MDDLoaderResult?
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            startLoad(
                url,
                onLoad: { value in
                    result = value
                    continuation.resume()
                },
                onProgress: onProgress,
                onError: { error in continuation.resume(throwing: error) },
            )
        }
        guard let result else {
            throw LoaderError("MDDLoader: No animation was loaded for \"\(url)\".")
        }
        return result
    }

    /// Parses big-endian MDD data into morph targets and an animation clip.
    public func parse(_ data: Data) throws -> MDDLoaderResult {
        let bytes = [UInt8](data)
        func readUInt32(_ offset: Int) -> UInt32? {
            guard offset >= 0, offset + 4 <= bytes.count else { return nil }
            return (UInt32(bytes[offset]) << 24)
                | (UInt32(bytes[offset + 1]) << 16)
                | (UInt32(bytes[offset + 2]) << 8)
                | UInt32(bytes[offset + 3])
        }
        func readFloat32(_ offset: Int) -> CGFloat? {
            guard let raw = readUInt32(offset) else { return nil }
            return CGFloat(floatBits: raw)
        }
        guard let totalFramesValue = readUInt32(0),
            let totalPointsValue = readUInt32(4)
        else {
            throw LoaderError("MDDLoader: Missing MDD header.")
        }
        let totalFrames = Int(totalFramesValue)
        let totalPoints = Int(totalPointsValue)
        var offset = 8
        var times = [CGFloat](repeating: 0, count: totalFrames)
        var values = [CGFloat](repeating: 0, count: totalFrames * totalFrames)
        for frame in 0..<totalFrames {
            guard let time = readFloat32(offset) else {
                throw LoaderError("MDDLoader: Invalid frame time data.")
            }
            offset += 4
            times[frame] = time
            values[totalFrames * frame + frame] = 1
        }
        let track = NumberKeyframeTrack(".morphTargetInfluences", times, values)
        let clip = AnimationClip("default", times.last ?? 0, [track])
        var morphTargets: [BufferAttribute] = []
        morphTargets.reserveCapacity(totalFrames)
        for frame in 0..<totalFrames {
            var morphTarget = [CGFloat](repeating: 0, count: totalPoints * 3)
            for point in 0..<totalPoints {
                let stride = point * 3
                guard let x = readFloat32(offset),
                    let y = readFloat32(offset + 4),
                    let z = readFloat32(offset + 8)
                else {
                    throw LoaderError("MDDLoader: Invalid morph target data.")
                }
                offset += 12
                morphTarget[stride] = x
                morphTarget[stride + 1] = y
                morphTarget[stride + 2] = z
            }
            let attribute = BufferAttribute(TypedArray.float32(morphTarget), 3)
            attribute.name = "morph_\(frame)"
            morphTargets.append(attribute)
        }
        return MDDLoaderResult(morphTargets: morphTargets, clip: clip)
    }

    private func startLoad(
        _ url: String,
        onLoad: ((MDDLoaderResult) -> Void)?,
        onProgress: ((Loader.Progress) -> Void)?,
        onError: ((Error) -> Void)?,
    ) {
        let fileLoader = FileLoader(manager)
        fileLoader.setPriority(priority)
        fileLoader.setCache(cache)
        fileLoader.setPath(path)
        fileLoader.setResponseType("arraybuffer")
        fileLoader.setRequestHeader(requestHeader)
        fileLoader.setWithCredentials(withCredentials)
        fileLoader.load(
            url,
            { payload in
                guard let data = payload as? Data else {
                    let error = LoaderError("MDDLoader: Expected binary data for \"\(url)\".")
                    onError?(error)
                    self.manager.itemError(url)
                    return
                }
                do {
                    onLoad?(try self.parse(data))
                } catch {
                    onError?(error)
                    self.manager.itemError(url)
                }
            },
            onProgress,
            onError,
        )
    }
}
