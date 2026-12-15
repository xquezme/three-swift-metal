import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMath

/// Loads Gaussian Splats3D `.ksplat` files into Gaussian splat geometry.
///
/// ```js
/// const loader = new KSPLATLoader();
/// const geometry = await loader.loadAsync( 'models/example.ksplat' );
/// ```
///
/// ```swift
/// let loader = KSPLATLoader()
/// let geometry = try await loader.loadAsync("models/example.ksplat") as? BufferGeometry
/// ```
@MainActor
open class KSPLATLoader: Loader {
    private struct Compression {
        let bytesPerCenter: Int
        let bytesPerScale: Int
        let bytesPerRotation: Int
        let bytesPerColor: Int
        let bytesPerSphericalHarmonicsComponent: Int
        let scaleOffsetBytes: Int
        let rotationOffsetBytes: Int
        let colorOffsetBytes: Int
        let scaleRange: Int
    }

    private struct Header {
        let versionMajor: Int
        let versionMinor: Int
        let maxSectionCount: Int
        let sectionCount: Int
        let maxSplatCount: Int
        let splatCount: Int
        let compressionLevel: Int
        let minSH: CGFloat
        let maxSH: CGFloat
    }

    private struct SectionHeader {
        let splatCount: Int
        let maxSplatCount: Int
        let bucketSize: Int
        let bucketCount: Int
        let bucketBlockSize: CGFloat
        let bucketStorageSizeBytes: Int
        let compressionScaleRange: Int
        let fullBucketCount: Int
        let partiallyFilledBucketCount: Int
        let sphericalHarmonicsDegree: Int
    }

    private static let headerSize = 4096
    private static let sectionHeaderSize = 1024
    private static let maxSplats = 10_000_000
    private static let shDegreeComponents = [0, 9, 24, 45]
    private static let shBandIndex: [[Int]] = [
        [],
        [0, 3, 6, 1, 4, 7, 2, 5, 8],
        [9, 14, 19, 10, 15, 20, 11, 16, 21, 12, 17, 22, 13, 18, 23],
        [24, 31, 38, 25, 32, 39, 26, 33, 40, 27, 34, 41, 28, 35, 42, 29, 36, 43, 30, 37, 44],
    ]
    private static let compressionLevels: [Compression] = [
        Compression(
            bytesPerCenter: 12,
            bytesPerScale: 12,
            bytesPerRotation: 16,
            bytesPerColor: 4,
            bytesPerSphericalHarmonicsComponent: 4,
            scaleOffsetBytes: 12,
            rotationOffsetBytes: 24,
            colorOffsetBytes: 40,
            scaleRange: 1,
        ),
        Compression(
            bytesPerCenter: 6,
            bytesPerScale: 6,
            bytesPerRotation: 8,
            bytesPerColor: 4,
            bytesPerSphericalHarmonicsComponent: 2,
            scaleOffsetBytes: 6,
            rotationOffsetBytes: 12,
            colorOffsetBytes: 20,
            scaleRange: 32767,
        ),
        Compression(
            bytesPerCenter: 6,
            bytesPerScale: 6,
            bytesPerRotation: 8,
            bytesPerColor: 4,
            bytesPerSphericalHarmonicsComponent: 1,
            scaleOffsetBytes: 6,
            rotationOffsetBytes: 12,
            colorOffsetBytes: 20,
            scaleRange: 32767,
        ),
    ]

    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    public func load(
        _ url: String,
        _ onLoad: ((BufferGeometry) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
    ) {
        let fileLoader = FileLoader(manager)
        fileLoader.setPriority(priority)
        fileLoader.setCache(cache)
        fileLoader.setPath(path)
        fileLoader.setResponseType("arraybuffer")
        fileLoader.setRequestHeader(requestHeader)
        fileLoader.setCrossOrigin(crossOrigin)
        fileLoader.setWithCredentials(withCredentials)
        fileLoader.load(
            url,
            { payload in
                guard let data = payload as? Data else {
                    let error = LoaderError("KSPLATLoader: Expected binary data for \"\(url)\".")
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

    open override func load(
        _ url: String,
        _ onLoad: ((Any) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
    ) {
        let onGeometry: ((BufferGeometry) -> Void)? = onLoad.map { handler in { geometry in handler(geometry) } }
        load(url, onGeometry, onProgress, onError)
    }

    open override func loadAsync(
        _ url: String,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> Any {
        var result: BufferGeometry?
        var thrown: Error?
        let fileLoader = FileLoader(manager)
        fileLoader.setPriority(priority)
        fileLoader.setCache(cache)
        fileLoader.setPath(path)
        fileLoader.setResponseType("arraybuffer")
        fileLoader.setRequestHeader(requestHeader)
        fileLoader.setCrossOrigin(crossOrigin)
        fileLoader.setWithCredentials(withCredentials)
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            fileLoader.load(
                url,
                { payload in
                    guard let data = payload as? Data else {
                        thrown = LoaderError("KSPLATLoader: Expected binary data for \"\(url)\".")
                        continuation.resume()
                        return
                    }
                    do {
                        result = try self.parse(data)
                    } catch {
                        thrown = error
                    }
                    continuation.resume()
                },
                onProgress,
                { error in
                    thrown = error
                    continuation.resume()
                },
            )
        }
        if let thrown { throw thrown }
        guard let result else {
            throw LoaderError("KSPLATLoader: No geometry was loaded for \"\(url)\".")
        }
        return result
    }

    private func readUInt16(_ bytes: [UInt8], _ offset: Int) -> Int {
        guard offset >= 0, offset + 1 < bytes.count else { return 0 }
        return Int(bytes[offset]) | (Int(bytes[offset + 1]) << 8)
    }

    private func readUInt32(_ bytes: [UInt8], _ offset: Int) -> Int {
        guard offset >= 0, offset + 3 < bytes.count else { return 0 }
        return Int(bytes[offset])
            | (Int(bytes[offset + 1]) << 8)
            | (Int(bytes[offset + 2]) << 16)
            | (Int(bytes[offset + 3]) << 24)
    }

    private func readFloat32(_ bytes: [UInt8], _ offset: Int) -> CGFloat {
        CGFloat(floatBits: UInt32(readUInt32(bytes, offset)))
    }

    private func parseHeader(_ bytes: [UInt8]) -> Header {
        let rawMin = readFloat32(bytes, 36)
        let rawMax = readFloat32(bytes, 40)
        return Header(
            versionMajor: Int(bytes[0]),
            versionMinor: Int(bytes[1]),
            maxSectionCount: readUInt32(bytes, 4),
            sectionCount: readUInt32(bytes, 8),
            maxSplatCount: readUInt32(bytes, 12),
            splatCount: readUInt32(bytes, 16),
            compressionLevel: readUInt16(bytes, 20),
            minSH: rawMin == 0 ? -1.5 : rawMin,
            maxSH: rawMax == 0 ? 1.5 : rawMax,
        )
    }

    private func parseSectionHeader(_ bytes: [UInt8], _ offset: Int, _ compression: Compression) -> SectionHeader {
        let scaleRange = readUInt32(bytes, offset + 24)
        return SectionHeader(
            splatCount: readUInt32(bytes, offset),
            maxSplatCount: readUInt32(bytes, offset + 4),
            bucketSize: readUInt32(bytes, offset + 8),
            bucketCount: readUInt32(bytes, offset + 12),
            bucketBlockSize: readFloat32(bytes, offset + 16),
            bucketStorageSizeBytes: readUInt16(bytes, offset + 20),
            compressionScaleRange: scaleRange == 0 ? compression.scaleRange : scaleRange,
            fullBucketCount: readUInt32(bytes, offset + 32),
            partiallyFilledBucketCount: readUInt32(bytes, offset + 36),
            sphericalHarmonicsDegree: readUInt16(bytes, offset + 40),
        )
    }

    private func compressedFloat(_ bytes: [UInt8], _ offset: Int, _ bytesPerVector: Int) -> CGFloat {
        if bytesPerVector == 12 || bytesPerVector == 16 {
            return readFloat32(bytes, offset)
        }
        return DataUtils.fromHalfFloat(UInt16(readUInt16(bytes, offset)))
    }

    private func compressedSH(_ bytes: [UInt8], _ offset: Int, _ bytesPerComponent: Int, _ header: Header) -> CGFloat {
        if bytesPerComponent == 4 {
            return readFloat32(bytes, offset)
        }
        if bytesPerComponent == 2 {
            return DataUtils.fromHalfFloat(UInt16(readUInt16(bytes, offset)))
        }
        let t = CGFloat(bytes[offset]) / 255
        return header.minSH + t * (header.maxSH - header.minSH)
    }

    private func bucketIndex(
        _ bytes: [UInt8],
        _ section: SectionHeader,
        _ sectionBase: Int,
        _ splatIndex: Int,
        _ fullBucketSplats: Int,
        _ partialBucketIndex: inout Int,
        _ partialBucketBase: inout Int,
    ) throws -> Int {
        if section.bucketCount == 0 { return 0 }
        if splatIndex < fullBucketSplats {
            return splatIndex / max(1, section.bucketSize)
        }
        while partialBucketIndex < section.bucketCount {
            let partialIndex = partialBucketIndex - section.fullBucketCount
            let bucketLength = readUInt32(bytes, sectionBase + partialIndex * 4)
            if splatIndex < partialBucketBase + bucketLength {
                return partialBucketIndex
            }
            partialBucketIndex += 1
            partialBucketBase += bucketLength
        }
        throw LoaderError("THREE.KSPLATLoader: Invalid KSPLAT bucket data.")
    }

    /// Parses `.ksplat` binary data into Gaussian splat geometry.
    public func parse(_ data: Data) throws -> BufferGeometry {
        let bytes = [UInt8](data)
        guard bytes.count >= Self.headerSize else {
            throw LoaderError("THREE.KSPLATLoader: Invalid KSPLAT header.")
        }
        let header = parseHeader(bytes)
        guard header.versionMajor == 0 && header.versionMinor >= 1 else {
            throw LoaderError(
                "THREE.KSPLATLoader: Unsupported KSPLAT version \(header.versionMajor).\(header.versionMinor)."
            )
        }
        guard header.compressionLevel >= 0 && header.compressionLevel <= 2 else {
            throw LoaderError("THREE.KSPLATLoader: Unsupported KSPLAT compression level \(header.compressionLevel).")
        }
        guard header.splatCount <= Self.maxSplats else {
            throw LoaderError("THREE.KSPLATLoader: KSPLAT file contains too many splats (\(header.splatCount)).")
        }
        let sectionHeadersOffset = Self.headerSize
        let sectionDataOffset = Self.headerSize + header.maxSectionCount * Self.sectionHeaderSize
        guard bytes.count >= sectionDataOffset else {
            throw LoaderError("THREE.KSPLATLoader: Invalid KSPLAT section headers.")
        }
        let compression = Self.compressionLevels[header.compressionLevel]
        var centers = [CGFloat](repeating: 0, count: header.splatCount * 3)
        var covariances = [CGFloat](repeating: 0, count: header.splatCount * 6)
        var colors = [CGFloat](repeating: 0, count: header.splatCount * 4)
        var shBytes: [Int: [UInt8]] = [:]
        var splatOffset = 0
        var sectionBase = sectionDataOffset

        for sectionIndex in 1...max(1, header.maxSectionCount) {
            let sectionHeaderOffset = sectionHeadersOffset + (sectionIndex - 1) * Self.sectionHeaderSize
            let section = parseSectionHeader(bytes, sectionHeaderOffset, compression)
            guard section.sphericalHarmonicsDegree >= 0,
                section.sphericalHarmonicsDegree < Self.shDegreeComponents.count
            else {
                throw LoaderError(
                    "THREE.KSPLATLoader: Unsupported KSPLAT spherical harmonics degree \(section.sphericalHarmonicsDegree)."
                )
            }
            let shComponents = Self.shDegreeComponents[section.sphericalHarmonicsDegree]
            let bytesPerSplat =
                compression.bytesPerCenter + compression.bytesPerScale + compression.bytesPerRotation
                + compression.bytesPerColor + shComponents * compression.bytesPerSphericalHarmonicsComponent
            let bucketsMetaDataSizeBytes = section.partiallyFilledBucketCount * 4
            let bucketsStorageSizeBytes =
                section.bucketStorageSizeBytes * section.bucketCount + bucketsMetaDataSizeBytes
            let splatDataStorageSizeBytes = bytesPerSplat * section.maxSplatCount
            let storageSizeBytes = bucketsStorageSizeBytes + splatDataStorageSizeBytes
            guard sectionBase + storageSizeBytes <= bytes.count else {
                throw LoaderError("THREE.KSPLATLoader: Invalid KSPLAT byte length.")
            }
            if section.splatCount > 0 {
                for degree in 1...max(1, section.sphericalHarmonicsDegree)
                where degree <= 3 && section.sphericalHarmonicsDegree >= degree {
                    if shBytes[degree] == nil {
                        let band = GaussianSplatUtils.createPackedSphericalHarmonicsBand(header.splatCount, degree)
                        shBytes[degree] = band.bytes
                    }
                }
                let bucketsBase = sectionBase + bucketsMetaDataSizeBytes
                let dataBase = sectionBase + bucketsStorageSizeBytes
                let fullBucketSplats = section.fullBucketCount * section.bucketSize
                let scaleFactor = section.bucketBlockSize / 2 / CGFloat(section.compressionScaleRange)
                let shOffset = compression.colorOffsetBytes + compression.bytesPerColor
                var partialBucketIndex = section.fullBucketCount
                var partialBucketBase = fullBucketSplats
                for i in 0..<section.splatCount {
                    let bucket = try bucketIndex(
                        bytes,
                        section,
                        sectionBase,
                        i,
                        fullBucketSplats,
                        &partialBucketIndex,
                        &partialBucketBase,
                    )
                    let rowOffset = dataBase + i * bytesPerSplat
                    let outIndex = splatOffset + i
                    let i3 = outIndex * 3
                    if compression.bytesPerCenter == 12 {
                        centers[i3] = readFloat32(bytes, rowOffset)
                        centers[i3 + 1] = readFloat32(bytes, rowOffset + 4)
                        centers[i3 + 2] = readFloat32(bytes, rowOffset + 8)
                    } else {
                        let bucketBase = bucketsBase + bucket * section.bucketStorageSizeBytes
                        let range = CGFloat(section.compressionScaleRange)
                        centers[i3] =
                            (CGFloat(readUInt16(bytes, rowOffset)) - range) * scaleFactor
                            + readFloat32(bytes, bucketBase)
                        centers[i3 + 1] =
                            (CGFloat(readUInt16(bytes, rowOffset + 2)) - range) * scaleFactor
                            + readFloat32(bytes, bucketBase + 4)
                        centers[i3 + 2] =
                            (CGFloat(readUInt16(bytes, rowOffset + 4)) - range) * scaleFactor
                            + readFloat32(bytes, bucketBase + 8)
                    }
                    let scaleStride = compression.bytesPerScale / 3
                    let sx = compressedFloat(
                        bytes,
                        rowOffset + compression.scaleOffsetBytes,
                        compression.bytesPerScale,
                    )
                    let sy = compressedFloat(
                        bytes,
                        rowOffset + compression.scaleOffsetBytes + scaleStride,
                        compression.bytesPerScale,
                    )
                    let sz = compressedFloat(
                        bytes,
                        rowOffset + compression.scaleOffsetBytes + scaleStride * 2,
                        compression.bytesPerScale,
                    )
                    let rotationStride = compression.bytesPerRotation / 4
                    let qw = compressedFloat(
                        bytes,
                        rowOffset + compression.rotationOffsetBytes,
                        compression.bytesPerRotation,
                    )
                    let qx = compressedFloat(
                        bytes,
                        rowOffset + compression.rotationOffsetBytes + rotationStride,
                        compression.bytesPerRotation,
                    )
                    let qy = compressedFloat(
                        bytes,
                        rowOffset + compression.rotationOffsetBytes + rotationStride * 2,
                        compression.bytesPerRotation,
                    )
                    let qz = compressedFloat(
                        bytes,
                        rowOffset + compression.rotationOffsetBytes + rotationStride * 3,
                        compression.bytesPerRotation,
                    )
                    GaussianSplatUtils.writeCovariance(&covariances, outIndex * 6, sx, sy, sz, qx, qy, qz, qw)
                    GaussianSplatUtils.writeColorBytes(
                        &colors,
                        outIndex * 4,
                        CGFloat(bytes[rowOffset + compression.colorOffsetBytes]),
                        CGFloat(bytes[rowOffset + compression.colorOffsetBytes + 1]),
                        CGFloat(bytes[rowOffset + compression.colorOffsetBytes + 2]),
                        CGFloat(bytes[rowOffset + compression.colorOffsetBytes + 3]),
                    )
                    for degree in 1...max(1, section.sphericalHarmonicsDegree)
                    where degree <= 3 && section.sphericalHarmonicsDegree >= degree {
                        let components = GaussianSplatUtils.SH_BAND_COMPONENTS[degree]
                        let words = GaussianSplatUtils.SH_BAND_WORDS[degree] * 4
                        let indexes = Self.shBandIndex[degree]
                        let targetOffset = outIndex * words
                        for component in 0..<components {
                            let value = compressedSH(
                                bytes,
                                rowOffset + shOffset + indexes[component]
                                    * compression.bytesPerSphericalHarmonicsComponent,
                                compression.bytesPerSphericalHarmonicsComponent,
                                header,
                            )
                            let byte = UInt8(max(0, min(255, Int((value * 128 + 128).rounded()))))
                            shBytes[degree]![targetOffset + component] = byte
                        }
                    }
                }
                splatOffset += section.splatCount
            }
            sectionBase += storageSizeBytes
        }
        guard splatOffset == header.splatCount else {
            throw LoaderError("THREE.KSPLATLoader: KSPLAT splat count mismatch.")
        }
        var sphericalHarmonics: [String: [UInt32]] = [:]
        for (degree, bandBytes) in shBytes {
            let words = GaussianSplatUtils.SH_BAND_WORDS[degree]
            var packed = [UInt32](repeating: 0, count: header.splatCount * words)
            for index in 0..<packed.count {
                packed[index] =
                    UInt32(bandBytes[index * 4])
                    | (UInt32(bandBytes[index * 4 + 1]) << 8)
                    | (UInt32(bandBytes[index * 4 + 2]) << 16)
                    | (UInt32(bandBytes[index * 4 + 3]) << 24)
            }
            sphericalHarmonics["sh\(degree)"] = packed
        }
        return try GaussianSplatUtils.createGaussianSplatGeometry(centers, covariances, colors, sphericalHarmonics)
    }

    open override func parse(_ data: Any) -> Any? {
        if let data = data as? Data {
            return try? parse(data)
        }
        return nil
    }
}
