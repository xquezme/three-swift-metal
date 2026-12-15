import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries

/// Loads fixed-width `.splat` Gaussian splat files into geometry.
///
/// ```js
/// const loader = new SPLATLoader();
/// const geometry = await loader.loadAsync( 'models/example.splat' );
/// scene.add( new THREE.GaussianSplat( geometry ) );
/// ```
///
/// ```swift
/// let loader = SPLATLoader()
/// let geometry = try await loader.loadAsync("models/example.splat") as? BufferGeometry
/// ```
@MainActor
open class SPLATLoader: Loader {
    private static let rowSizeBytes = 32

    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Starts loading a `.splat` file from the given URL.
    public func load(
        _ url: String,
        _ onLoad: ((BufferGeometry) -> Void)? = nil,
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
            onLoad: onLoad.map { callback in { geometry in callback(geometry) } },
            onProgress: onProgress,
            onError: onError,
        )
    }

    open override func loadAsync(
        _ url: String,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> Any {
        var result: BufferGeometry?
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            startLoad(
                url,
                onLoad: { geometry in
                    result = geometry
                    continuation.resume()
                },
                onProgress: onProgress,
                onError: { error in continuation.resume(throwing: error) },
            )
        }
        guard let result else {
            throw LoaderError("SPLATLoader: Loading produced no geometry for \"\(url)\".")
        }
        return result
    }

    /// Parses fixed-width `.splat` data into Gaussian splat geometry.
    public func parse(_ data: Data) throws -> BufferGeometry {
        guard data.count % Self.rowSizeBytes == 0 else {
            throw LoaderError("SPLATLoader: Invalid .splat byte length.")
        }
        let bytes = [UInt8](data)
        let count = bytes.count / Self.rowSizeBytes
        var centers = [CGFloat](repeating: 0, count: count * 3)
        var covariances = [CGFloat](repeating: 0, count: count * 6)
        var colors = [CGFloat](repeating: 0, count: count * 4)
        for index in 0..<count {
            let row = index * Self.rowSizeBytes
            let i3 = index * 3
            let i4 = index * 4
            centers[i3] = readFloat32(bytes, row)
            centers[i3 + 1] = readFloat32(bytes, row + 4)
            centers[i3 + 2] = readFloat32(bytes, row + 8)
            let sx = readFloat32(bytes, row + 12)
            let sy = readFloat32(bytes, row + 16)
            let sz = readFloat32(bytes, row + 20)
            colors[i4] = CGFloat(bytes[row + 24])
            colors[i4 + 1] = CGFloat(bytes[row + 25])
            colors[i4 + 2] = CGFloat(bytes[row + 26])
            colors[i4 + 3] = CGFloat(bytes[row + 27])
            let qw = (CGFloat(bytes[row + 28]) - 128) / 128
            let qx = (CGFloat(bytes[row + 29]) - 128) / 128
            let qy = (CGFloat(bytes[row + 30]) - 128) / 128
            let qz = (CGFloat(bytes[row + 31]) - 128) / 128
            GaussianSplatUtils.writeCovariance(
                &covariances,
                index * 6,
                sx,
                sy,
                sz,
                qx,
                qy,
                qz,
                qw,
            )
        }
        return try GaussianSplatUtils.createGaussianSplatGeometry(centers, covariances, colors)
    }

    /// Parses splat data through the untyped `Loader` entry point.
    open override func parse(_ data: Any) -> Any? {
        if let data = data as? Data {
            return try? parse(data)
        }
        return nil
    }

    private func readFloat32(_ bytes: [UInt8], _ offset: Int) -> CGFloat {
        let bits =
            UInt32(bytes[offset])
            | (UInt32(bytes[offset + 1]) << 8)
            | (UInt32(bytes[offset + 2]) << 16)
            | (UInt32(bytes[offset + 3]) << 24)
        return CGFloat(floatBits: bits)
    }

    private func startLoad(
        _ url: String,
        onLoad: ((BufferGeometry) -> Void)?,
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
                    let error = LoaderError("SPLATLoader: Expected binary .splat data for \"\(url)\".")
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
