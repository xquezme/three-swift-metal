import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMath

/// Errors thrown while decoding Draco-compressed geometry.
public enum DRACOLoaderError: Error, LocalizedError, Sendable, Equatable {
    /// The Draco decoder is not available in this build.
    case decoderUnavailable
    /// The input data is not a readable Draco buffer.
    case invalidData(String)

    /// A human-readable description of the error.
    public var message: String {
        switch self {
        case .decoderUnavailable:
            return "DRACOLoader: Draco decoding is unavailable in this build."
        case .invalidData(let detail):
            return "DRACOLoader: \(detail)"
        }
    }

    /// The localized description of the error.
    public var errorDescription: String? {
        message
    }
}

/// A loader for Draco-compressed geometry.
///
/// The configuration surface matches the Three.js loader. Geometry is decoded
/// natively in Swift without JavaScript or WebAssembly payloads.
///
/// ```js
/// const loader = new DRACOLoader();
/// loader.setDecoderPath( '/examples/jsm/libs/draco/' );
/// const geometry = await loader.loadAsync( 'models/draco/bunny.drc' );
/// ```
///
/// ```swift
/// let loader = DRACOLoader()
/// loader.setDecoderPath("/examples/jsm/libs/draco/")
/// let geometry = try await loader.loadAsync("models/draco/bunny.drc")
/// ```
@MainActor
/// Default asset configuration for glTF Draco decoding.
///
/// Native Swift builds decode Draco geometry without JavaScript or WebAssembly payloads; the
/// configuration preserves the Three.js relative asset paths for API compatibility.
public let DRACO_GLTF_CONFIG: [String: String] = [
    "js": "../libs/draco/gltf/draco_wasm_wrapper.js",
    "wasm": "../libs/draco/gltf/draco_decoder.wasm",
]
open class DRACOLoader: Loader {
    /// The base path used for decoder resources.
    public var decoderPath: String = ""

    /// Decoder configuration options.
    public var decoderConfig: [String: Any] = [:]

    /// The maximum number of decoding workers.
    public var workerLimit: Int = 4

    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Sets the base path used for decoder resources.
    ///
    /// ```js
    /// loader.setDecoderPath( '/examples/jsm/libs/draco/' );
    /// ```
    ///
    /// ```swift
    /// loader.setDecoderPath("/examples/jsm/libs/draco/")
    /// ```
    @discardableResult
    public func setDecoderPath(_ path: String) -> Self {
        decoderPath = path
        return self
    }

    /// Sets decoder configuration options.
    ///
    /// ```js
    /// loader.setDecoderConfig( { type: 'js' } );
    /// ```
    ///
    /// ```swift
    /// loader.setDecoderConfig(["type": "js"])
    /// ```
    @discardableResult
    public func setDecoderConfig(_ config: [String: Any]) -> Self {
        decoderConfig = config
        return self
    }

    /// Sets the maximum number of decoding workers.
    ///
    /// ```js
    /// loader.setWorkerLimit( 2 );
    /// ```
    ///
    /// ```swift
    /// loader.setWorkerLimit(2)
    /// ```
    @discardableResult
    public func setWorkerLimit(_ limit: Int) -> Self {
        workerLimit = max(1, limit)
        return self
    }

    /// Preloads decoder resources.
    ///
    /// ```js
    /// loader.preload();
    /// ```
    ///
    /// ```swift
    /// loader.preload()
    /// ```
    public func preload() {}

    /// Starts loading a Draco file from the given URL.
    ///
    /// ```js
    /// loader.load( 'model.drc', ( geometry ) => scene.add( new THREE.Mesh( geometry ) ) );
    /// ```
    ///
    /// ```swift
    /// loader.load("model.drc") { geometry in
    ///     scene.add(Mesh(geometry))
    /// }
    /// ```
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

    /// Loads a Draco file asynchronously through the untyped loader interface.
    open override func loadAsync(
        _ url: String,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> Any {
        try await loadGeometryAsync(url, onProgress: onProgress)
    }

    /// Loads a Draco file asynchronously.
    ///
    /// ```js
    /// const geometry = await loader.loadAsync( 'model.drc' );
    /// ```
    ///
    /// ```swift
    /// let geometry = try await loader.loadAsync("model.drc")
    /// ```
    public func loadAsync(_ url: String) async throws -> BufferGeometry {
        try await loadGeometryAsync(url, onProgress: nil)
    }

    /// Loads a Draco file asynchronously while reporting progress.
    public func loadAsync(
        _ url: String,
        onProgress: ((Loader.Progress) -> Void)?,
    ) async throws -> BufferGeometry {
        try await loadGeometryAsync(url, onProgress: onProgress)
    }

    /// Parses Draco bytes and returns the decoded geometry.
    ///
    /// ```js
    /// const geometry = loader.parse( buffer );
    /// ```
    ///
    /// ```swift
    /// let geometry = try loader.parse(data)
    /// ```
    public func parse(_ buffer: Data) throws -> BufferGeometry {
        let decoded = try DRACODecoder.decode(buffer)
        return try makeGeometry(decoded, vertexColorSpace: SRGBColorSpace)
    }

    /// Parses Draco bytes and reports the result through callbacks.
    ///
    /// ```js
    /// loader.parse( buffer, ( geometry ) => scene.add( new THREE.Mesh( geometry ) ), onError );
    /// ```
    ///
    /// ```swift
    /// loader.parse(data, onLoad: { geometry in
    ///     scene.add(Mesh(geometry))
    /// }, onError: { error in
    ///     print(error.localizedDescription)
    /// })
    /// ```
    public func parse(
        _ buffer: Data,
        onLoad: ((BufferGeometry) -> Void)?,
        onError: ((Error) -> Void)?,
    ) {
        do {
            onLoad?(try parse(buffer))
        } catch {
            onError?(error)
        }
    }

    /// Decodes a Draco buffer into a geometry.
    public func decodeDracoFile(_ buffer: Data) throws -> BufferGeometry {
        let decoded = try DRACODecoder.decode(buffer)
        return try makeGeometry(decoded, vertexColorSpace: LinearSRGBColorSpace)
    }

    /// Parses Draco data through the untyped `Loader` entry point.
    open override func parse(_ data: Any) -> Any? {
        guard let buffer = data as? Data else {
            return nil
        }
        return try? parse(buffer)
    }

    private func makeGeometry(
        _ decoded: DRACODecodedGeometry,
        vertexColorSpace: ColorSpace,
    ) throws -> BufferGeometry {
        let geometry = BufferGeometry()
        if decoded.isMesh, let indices = decoded.indices {
            geometry.setIndex(indices)
        }
        var usedNames: Set<String> = []
        for attribute in decoded.attributes {
            let values: [CGFloat]
            do {
                let encoded = DRACODecodedAttribute(
                    type: attribute.type,
                    uniqueID: attribute.uniqueID,
                    dataType: attribute.dataType,
                    components: attribute.components,
                    normalized: attribute.normalized,
                    values: attribute.values,
                    pointToValue: attribute.pointToValue,
                    mappingIsIdentity: attribute.mappingIsIdentity,
                )
                values = try encoded.valueArray(pointCount: decoded.pointCount)
            } catch let failure as DracoDecodeFailure {
                throw DRACOLoaderError.invalidData(failure.message)
            } catch {
                throw DRACOLoaderError.invalidData("Malformed Draco attribute data.")
            }
            var name: String
            switch attribute.type {
            case DracoAttributeKind.position:
                name = "position"
            case DracoAttributeKind.normal:
                name = "normal"
            case DracoAttributeKind.color:
                name = "color"
            case DracoAttributeKind.texCoord:
                name = "uv"
            default:
                name = "generic_\(attribute.uniqueID)"
            }
            if usedNames.contains(name) {
                if attribute.type != DracoAttributeKind.generic {
                    continue
                }
                name = "generic_\(attribute.uniqueID)_\(usedNames.count)"
            }
            usedNames.insert(name)
            var convertedValues = values
            if attribute.type == DracoAttributeKind.color,
                vertexColorSpace == SRGBColorSpace,
                attribute.components >= 3
            {
                convertedValues = Self.convertColorSpace(
                    values,
                    components: attribute.components,
                )
            }
            geometry.setAttribute(
                name,
                Float32BufferAttribute(convertedValues, attribute.components, false),
            )
        }
        return geometry
    }

    private static func convertColorSpace(
        _ values: [CGFloat],
        components: Int,
    ) -> [CGFloat] {
        var converted = values
        var color = Color()
        let count = components > 0 ? values.count / components : 0
        for index in 0..<count {
            let offset = index * components
            color.r = values[offset]
            color.g = values[offset + 1]
            color.b = values[offset + 2]
            ColorManagement.colorSpaceToWorking(&color, SRGBColorSpace)
            converted[offset] = color.r
            converted[offset + 1] = color.g
            converted[offset + 2] = color.b
        }
        return converted
    }

    /// Releases decoder resources.
    ///
    /// ```js
    /// loader.dispose();
    /// ```
    ///
    /// ```swift
    /// loader.dispose()
    /// ```
    public func dispose() {
        decoderConfig = [:]
    }

    private func loadGeometryAsync(
        _ url: String,
        onProgress: ((Loader.Progress) -> Void)?,
    ) async throws -> BufferGeometry {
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
            throw DRACOLoaderError.invalidData("Failed to decode Draco data.")
        }
        return result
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
                    let error = DRACOLoaderError.invalidData("Expected binary Draco data for \"\(url)\".")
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
