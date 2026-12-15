import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries

/// A loader for Gaussian splat PLY files, such as those exported by the
/// GraphDECO/INRIA 3D Gaussian Splatting implementation.
///
/// ```js
/// const loader = new GaussianSplatPLYLoader();
/// const geometry = await loader.loadAsync( './models/gsplat/point_cloud.ply' );
/// ```
///
/// ```swift
/// let loader = GaussianSplatPLYLoader()
/// let geometry = try await loader.loadAsync("models/gsplat/point_cloud.ply") as! BufferGeometry
/// ```
@MainActor
open class GaussianSplatPLYLoader: Loader {
    private static let shDegreeToComponents = [0, 9, 24, 45]
    private static let requiredProperties = [
        "x", "y", "z",
        "scale_0", "scale_1", "scale_2",
        "rot_0", "rot_1", "rot_2", "rot_3",
        "f_dc_0", "f_dc_1", "f_dc_2",
        "opacity",
    ]

    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Loads Gaussian splat PLY data from a URL.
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

    /// Loads Gaussian splat PLY data asynchronously.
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
            throw LoaderError("GaussianSplatPLYLoader: Loading produced no geometry for \"\(url)\".")
        }
        return result
    }

    /// Parses PLY text into Gaussian splat geometry.
    public func parse(_ text: String) throws -> BufferGeometry {
        let degree = try detectSphericalHarmonicsDegree(text)
        let plyLoader = PLYLoader(manager)
        plyLoader.setCustomPropertyNameMapping(propertyMapping(degree))
        return try convertPLYGeometry(plyLoader.parse(text))
    }

    /// Parses binary PLY data into Gaussian splat geometry.
    public func parse(_ data: Data) throws -> BufferGeometry {
        let degree = try detectSphericalHarmonicsDegree(decodeHeaderText([UInt8](data)))
        let plyLoader = PLYLoader(manager)
        plyLoader.setCustomPropertyNameMapping(propertyMapping(degree))
        return try convertPLYGeometry(plyLoader.parse(data))
    }

    open override func parse(_ data: Any) -> Any? {
        if let data = data as? Data {
            return try? parse(data)
        }
        if let text = data as? String {
            return try? parse(text)
        }
        return nil
    }

    private func detectSphericalHarmonicsDegree(_ headerText: String) throws -> Int {
        guard let start = headerText.range(of: "ply"),
            let end = headerText.range(of: "end_header")
        else {
            throw LoaderError("GaussianSplatPLYLoader: Missing PLY header.")
        }
        let header = String(headerText[start.upperBound..<end.lowerBound])
        var propertyNames = Set<String>()
        var restComponentCount = 0
        for line in header.split(whereSeparator: { $0 == "\n" || $0 == "\r" }) {
            let tokens = line.trimmingCharacters(in: .whitespaces).split(whereSeparator: { $0 == " " || $0 == "\t" })
            guard tokens.count == 3, tokens[0] == "property" else { continue }
            let name = String(tokens[2])
            propertyNames.insert(name)
            if name.hasPrefix("f_rest_"), name.dropFirst("f_rest_".count).allSatisfy({ $0.isNumber }) {
                restComponentCount += 1
            }
        }
        for required in Self.requiredProperties where !propertyNames.contains(required) {
            throw LoaderError(
                "GaussianSplatPLYLoader: PLY file requires position, scale, rotation, f_dc and opacity properties."
            )
        }
        guard let degree = Self.shDegreeToComponents.firstIndex(of: restComponentCount) else {
            throw LoaderError(
                "GaussianSplatPLYLoader: Unsupported number of f_rest spherical harmonics coefficients (\(restComponentCount))."
            )
        }
        return degree
    }

    private func decodeHeaderText(_ bytes: [UInt8]) -> String {
        let marker = Array("end_header".utf8)
        let scanLength = min(bytes.count, 1024 * 1024)
        var headerEnd: Int?
        if scanLength >= marker.count {
            for index in 0...(scanLength - marker.count) {
                var matches = true
                for offset in 0..<marker.count where bytes[index + offset] != marker[offset] {
                    matches = false
                    break
                }
                if matches {
                    headerEnd = index + marker.count
                    break
                }
            }
        }
        let end = headerEnd ?? bytes.count
        return String(decoding: bytes[0..<end], as: UTF8.self)
    }

    private func propertyMapping(_ degree: Int) -> [String: [String]] {
        var mapping: [String: [String]] = [
            "scale": ["scale_0", "scale_1", "scale_2"],
            "rotation": ["rot_0", "rot_1", "rot_2", "rot_3"],
            "f_dc": ["f_dc_0", "f_dc_1", "f_dc_2"],
            "opacity": ["opacity"],
        ]
        let count = Self.shDegreeToComponents[degree]
        if count > 0 {
            mapping["f_rest"] = (0..<count).map { "f_rest_\($0)" }
        }
        return mapping
    }

    private func convertPLYGeometry(_ geometry: BufferGeometry) throws -> BufferGeometry {
        guard let position = geometry.getAttribute("position") as? BufferAttribute,
            let scale = geometry.getAttribute("scale") as? BufferAttribute,
            let rotation = geometry.getAttribute("rotation") as? BufferAttribute,
            let sh0 = geometry.getAttribute("f_dc") as? BufferAttribute,
            let opacity = geometry.getAttribute("opacity") as? BufferAttribute
        else {
            throw LoaderError(
                "GaussianSplatPLYLoader: PLY file requires position, scale, rotation, f_dc and opacity properties."
            )
        }
        let shRest = geometry.getAttribute("f_rest") as? BufferAttribute
        guard position.itemSize == 3,
            scale.itemSize == 3,
            rotation.itemSize == 4,
            sh0.itemSize == 3,
            opacity.itemSize == 1
        else {
            throw LoaderError("GaussianSplatPLYLoader: Invalid Gaussian splat PLY property itemSize.")
        }
        let count = position.count
        guard scale.count == count,
            rotation.count == count,
            sh0.count == count,
            opacity.count == count
        else {
            throw LoaderError("GaussianSplatPLYLoader: Gaussian splat PLY property counts must match position.")
        }
        let degree: Int
        if let shRest {
            guard let found = Self.shDegreeToComponents.firstIndex(of: shRest.itemSize) else {
                throw LoaderError(
                    "GaussianSplatPLYLoader: Unsupported number of f_rest spherical harmonics coefficients."
                )
            }
            degree = found
        } else {
            degree = 0
        }
        var centers = [CGFloat](repeating: 0, count: count * 3)
        var covariances = [CGFloat](repeating: 0, count: count * 6)
        var colors = [CGFloat](repeating: 0, count: count * 4)
        let positionValues = position.toArray()
        let scaleValues = scale.toArray()
        let rotationValues = rotation.toArray()
        let sh0Values = sh0.toArray()
        let opacityValues = opacity.toArray()
        let restValues = shRest?.toArray() ?? []
        let restItemSize = shRest?.itemSize ?? 0
        var shBytes: [Int: [UInt8]] = [:]
        for band in 1...3 where band <= degree {
            shBytes[band] = GaussianSplatUtils.createPackedSphericalHarmonicsBand(count, band).bytes
        }
        for index in 0..<count {
            let i3 = index * 3
            centers[i3] = positionValues[i3]
            centers[i3 + 1] = positionValues[i3 + 1]
            centers[i3 + 2] = positionValues[i3 + 2]
            let sx = exp(scaleValues[i3])
            let sy = exp(scaleValues[i3 + 1])
            let sz = exp(scaleValues[i3 + 2])
            let i4 = index * 4
            let qw = rotationValues[i4]
            let qx = rotationValues[i4 + 1]
            let qy = rotationValues[i4 + 2]
            let qz = rotationValues[i4 + 3]
            GaussianSplatUtils.writeCovariance(&covariances, index * 6, sx, sy, sz, qx, qy, qz, qw)
            GaussianSplatUtils.writeColorBytesFromSH0(
                &colors,
                index * 4,
                sh0Values[i3],
                sh0Values[i3 + 1],
                sh0Values[i3 + 2],
                GaussianSplatUtils.sigmoid(opacityValues[index]),
            )
            if degree > 0, restItemSize > 0 {
                let stride = restItemSize / 3
                let sourceOffset = index * restItemSize
                for band in 1...3 where band <= degree {
                    guard var target = shBytes[band] else { break }
                    let bandOffset = band == 1 ? 0 : band == 2 ? 3 : 8
                    let byteStride = GaussianSplatUtils.SH_BAND_WORDS[band] * 4
                    let targetOffset = index * byteStride
                    for j in 0..<GaussianSplatUtils.SH_BAND_COMPONENTS[band] {
                        let coefficient = j / 3
                        let channel = j % 3
                        let value = restValues[sourceOffset + bandOffset + coefficient + channel * stride] * 128 + 128
                        let offset = targetOffset + j
                        if offset < target.count {
                            target[offset] = UInt8(Int(value) & 0xff)
                        }
                    }
                    shBytes[band] = target
                }
            }
        }
        var shPacked: [String: [UInt32]] = [:]
        for (band, bytes) in shBytes {
            var words: [UInt32] = []
            let wordCount = bytes.count / 4
            words.reserveCapacity(wordCount)
            for wordIndex in 0..<wordCount {
                let base = wordIndex * 4
                let word =
                    UInt32(bytes[base])
                    | (UInt32(bytes[base + 1]) << 8)
                    | (UInt32(bytes[base + 2]) << 16)
                    | (UInt32(bytes[base + 3]) << 24)
                words.append(word)
            }
            shPacked["sh\(band)"] = words
        }
        return try GaussianSplatUtils.createGaussianSplatGeometry(centers, covariances, colors, shPacked)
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
                do {
                    let geometry: BufferGeometry
                    if let data = payload as? Data {
                        geometry = try self.parse(data)
                    } else if let text = payload as? String {
                        geometry = try self.parse(text)
                    } else {
                        throw LoaderError("GaussianSplatPLYLoader: Unsupported payload for \"\(url)\".")
                    }
                    onLoad?(geometry)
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
