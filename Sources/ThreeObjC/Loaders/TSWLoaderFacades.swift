// Objective-C facades for ThreeLoaders classes, callbacks, and errors.
import AVFoundation
import CoreGraphics
import Foundation
import ThreeSwift

private func tswLoaderNSError(_ error: Error) -> NSError {
    NSError(domain: "ThreeSwift", code: 1, userInfo: [NSLocalizedDescriptionKey: String(describing: error)])
}

private func tswLoaderError(_ code: Int, _ message: String) -> NSError {
    NSError(domain: "ThreeSwift.Loaders", code: code, userInfo: [NSLocalizedDescriptionKey: message])
}

// MARK: - Loader errors

@objc(TSWDRACOExporterError)
@MainActor
public final class TSWDRACOExporterError: NSObject {
    @objc public static let unsupportedObjectCode = 0
    @objc public static let encodingFailedCode = 1
    @objc public static let deprecatedParseCode = 2
    @objc public let code: Int
    @objc public let message: String
    @objc public var errorDescription: String? { message }
    @objc public var nsError: NSError { tswLoaderError(code, message) }
    @objc(initWithCode:message:) public init(code: Int, message: String) {
        self.code = code
        self.message = message
        super.init()
    }
    init(error: DRACOExporterError) {
        switch error {
        case .unsupportedObject:
            code = 0
            message = "THREE.DRACOExporter: Unsupported object type."
        case .encodingFailed:
            code = 1
            message = "THREE.DRACOExporter: Draco encoding failed."
        case .deprecatedParse:
            code = 2
            message = "THREE.DRACOExporter: parse() has been replaced by parseAsync()."
        }
        super.init()
    }
}

@objc(TSWDRACOLoaderError)
@MainActor
public final class TSWDRACOLoaderError: NSObject {
    @objc public static let decoderUnavailableCode = 0
    @objc public static let invalidDataCode = 1
    @objc public let code: Int
    @objc public let message: String
    @objc public var errorDescription: String? { message }
    @objc public var nsError: NSError { tswLoaderError(code, message) }
    @objc(initWithCode:message:) public init(code: Int, message: String) {
        self.code = code
        self.message = message
        super.init()
    }
    init(error: DRACOLoaderError) {
        switch error {
        case .decoderUnavailable:
            code = 0
            message = "DRACOLoader: Draco decoding is unavailable in this build."
        case .invalidData(let detail):
            code = 1
            message = "DRACOLoader: \(detail)"
        }
        super.init()
    }
}

@objc(TSWGLTFError)
@MainActor
public final class TSWGLTFError: NSObject {
    @objc public static let invalidContainerCode = 0
    @objc public static let unsupportedVersionCode = 1
    @objc public static let malformedJSONCode = 2
    @objc public static let missingResourceCode = 3
    @objc public static let invalidDataCode = 4
    @objc public static let unsupportedExtensionCode = 5
    @objc public static let unsupportedFeatureCode = 6
    @objc public static let imageDecodingFailedCode = 7
    @objc public let code: Int
    @objc public let message: String
    @objc public var errorDescription: String? { message }
    @objc public var nsError: NSError { tswLoaderError(code, message) }
    @objc(initWithCode:message:) public init(code: Int, message: String) {
        self.code = code
        self.message = message
        super.init()
    }
    init(error: GLTFError) {
        switch error {
        case .invalidContainer(let detail):
            code = 0
            message = "GLTFLoader: \(detail)"
        case .unsupportedVersion(let detail):
            code = 1
            message = "GLTFLoader: \(detail)"
        case .malformedJSON(let detail):
            code = 2
            message = "GLTFLoader: \(detail)"
        case .missingResource(let detail):
            code = 3
            message = "GLTFLoader: \(detail)"
        case .invalidData(let detail):
            code = 4
            message = "GLTFLoader: \(detail)"
        case .unsupportedExtension(let name):
            code = 5
            message = "GLTFLoader: Unsupported extension \"\(name)\"."
        case .unsupportedFeature(let detail):
            code = 6
            message = "GLTFLoader: \(detail)"
        case .imageDecodingFailed(let detail):
            code = 7
            message = "GLTFLoader: \(detail)"
        }
        super.init()
    }
}

@objc(TSWJXLLoaderError)
@MainActor
public final class TSWJXLLoaderError: NSObject {
    @objc public static let invalidImageDataCode = 0
    @objc public static let unsupportedImageCode = 1
    @objc public let code: Int
    @objc public let message: String
    @objc public var errorDescription: String? { message }
    @objc public var nsError: NSError { tswLoaderError(code, message) }
    @objc(initWithCode:message:) public init(code: Int, message: String) {
        self.code = code
        self.message = message
        super.init()
    }
    init(error: JXLLoaderError) {
        switch error {
        case .invalidImageData:
            code = 0
            message = "JXLLoader: Unable to decode image data."
        case .unsupportedImage:
            code = 1
            message = "JXLLoader: Image decoder is unavailable."
        }
        super.init()
    }
}

@objc(TSWKTX2LoaderError)
@MainActor
public final class TSWKTX2LoaderError: NSObject {
    @objc public static let invalidContainerCode = 0
    @objc public static let unsupportedSupercompressionCode = 1
    @objc public static let basisTranscodingUnavailableCode = 2
    @objc public static let unsupportedFormatCode = 3
    @objc public static let unsupportedLayoutCode = 4
    @objc public static let noTextureLoadedCode = 5
    @objc public let code: Int
    @objc public let message: String
    @objc public var errorDescription: String? { message }
    @objc public var nsError: NSError { tswLoaderError(code, message) }
    @objc(initWithCode:message:) public init(code: Int, message: String) {
        self.code = code
        self.message = message
        super.init()
    }
    init(error: KTX2LoaderError) {
        switch error {
        case .invalidContainer(let detail):
            code = 0
            message = "KTX2Loader: \(detail)"
        case .unsupportedSupercompression(let scheme):
            code = 1
            message = "KTX2Loader: Unsupported KTX2 supercompression scheme \(scheme)."
        case .basisTranscodingUnavailable:
            code = 2
            message = "KTX2Loader: Basis Universal transcoding is unavailable in this build."
        case .unsupportedFormat(let format):
            code = 3
            message = "KTX2Loader: Unsupported KTX2 vkFormat \(format)."
        case .unsupportedLayout(let detail):
            code = 4
            message = "KTX2Loader: \(detail)"
        case .noTextureLoaded:
            code = 5
            message = "KTX2Loader: No texture was loaded."
        }
        super.init()
    }
}

@objc(TSWLoaderError)
@MainActor
public final class TSWLoaderError: NSObject {
    @objc public let code: Int
    @objc public let message: String
    @objc public var errorDescription: String? { message }
    @objc public var nsError: NSError { tswLoaderError(code, message) }
    @objc(initWithMessage:) public init(message: String) {
        code = 1
        self.message = message
        super.init()
    }
    @objc(initWithCode:message:) public init(code: Int, message: String) {
        self.code = code
        self.message = message
        super.init()
    }
    init(error: LoaderError) {
        code = 1
        message = error.message
        super.init()
    }
}

@objc(TSWMeshoptDecoderError)
@MainActor
public final class TSWMeshoptDecoderError: NSObject {
    @objc public static let decoderUnavailableCode = 0
    @objc public static let unsupportedModeCode = 1
    @objc public static let malformedDataCode = 2
    @objc public let code: Int
    @objc public let message: String
    @objc public var errorDescription: String? { message }
    @objc public var nsError: NSError { tswLoaderError(code, message) }
    @objc(initWithCode:message:) public init(code: Int, message: String) {
        self.code = code
        self.message = message
        super.init()
    }
    init(error: MeshoptDecoderError) {
        switch error {
        case .decoderUnavailable:
            code = 0
            message = "MeshoptDecoder: Meshoptimizer decoding is unavailable in this build."
        case .unsupportedMode(let mode):
            code = 1
            message = "MeshoptDecoder: Unsupported decode mode \"\(mode)\"."
        case .malformedData(let detail):
            code = 2
            message = "MeshoptDecoder: Malformed buffer data: \(detail)"
        }
        super.init()
    }
}

@objc(TSWSPZLoaderError)
@MainActor
public final class TSWSPZLoaderError: NSObject {
    @objc public static let invalidHeaderCode = 0
    @objc public static let invalidMagicCode = 1
    @objc public static let unsupportedVersionCode = 2
    @objc public static let unsupportedSHDegreeCode = 3
    @objc public static let invalidByteLengthCode = 4
    @objc public static let unsupportedCompressionCode = 5
    @objc public let code: Int
    @objc public let message: String
    @objc public var errorDescription: String? { message }
    @objc public var nsError: NSError { tswLoaderError(code, message) }
    @objc(initWithCode:message:) public init(code: Int, message: String) {
        self.code = code
        self.message = message
        super.init()
    }
    init(error: SPZLoaderError) {
        switch error {
        case .invalidHeader:
            code = 0
            message = "SPZLoader: Invalid SPZ header."
        case .invalidMagic:
            code = 1
            message = "SPZLoader: Invalid SPZ magic."
        case .unsupportedVersion(let version):
            code = 2
            message = "SPZLoader: SPZ version \(version) is not supported."
        case .unsupportedSHDegree(let degree):
            code = 3
            message = "SPZLoader: Unsupported spherical harmonics degree \(degree)."
        case .invalidByteLength:
            code = 4
            message = "SPZLoader: Invalid SPZ byte length."
        case .unsupportedCompression:
            code = 5
            message = "SPZLoader: Unsupported SPZ compression."
        }
        super.init()
    }
}

@objc(TSWUltraHDRLoaderError)
@MainActor
public final class TSWUltraHDRLoaderError: NSObject {
    @objc public static let invalidImageCode = 0
    @objc public static let unsupportedTypeCode = 1
    @objc public let code: Int
    @objc public let message: String
    @objc public var errorDescription: String? { message }
    @objc public var nsError: NSError { tswLoaderError(code, message) }
    @objc(initWithCode:message:) public init(code: Int, message: String) {
        self.code = code
        self.message = message
        super.init()
    }
    init(error: UltraHDRLoaderError) {
        switch error {
        case .invalidImage:
            code = 0
            message = "UltraHDRLoader: Invalid image data."
        case .unsupportedType:
            code = 1
            message = "UltraHDRLoader: Unsupported texture data type."
        }
        super.init()
    }
}

@objc(TSWVRMLLoaderError)
@MainActor
public final class TSWVRMLLoaderError: NSObject {
    @objc public static let invalidHeaderCode = 0
    @objc public static let invalidDataCode = 1
    @objc public static let unsupportedFeatureCode = 2
    @objc public let code: Int
    @objc public let message: String
    @objc public var errorDescription: String? { message }
    @objc public var nsError: NSError { tswLoaderError(code, message) }
    @objc(initWithCode:message:) public init(code: Int, message: String) {
        self.code = code
        self.message = message
        super.init()
    }
    init(error: VRMLLoaderError) {
        switch error {
        case .invalidHeader:
            code = 0
            message = "VRMLLoader: Invalid VRML header."
        case .invalidData:
            code = 1
            message = "VRMLLoader: Invalid VRML data."
        case .unsupportedFeature(let feature):
            code = 2
            message = "VRMLLoader: Unsupported VRML feature \(feature)."
        }
        super.init()
    }
}

@objc(TSWVTKLoaderError)
@MainActor
public final class TSWVTKLoaderError: NSObject {
    @objc public static let invalidHeaderCode = 0
    @objc public static let missingFieldCode = 1
    @objc public static let invalidDataCode = 2
    @objc public static let unsupportedFormatCode = 3
    @objc public let code: Int
    @objc public let message: String
    @objc public var errorDescription: String? { message }
    @objc public var nsError: NSError { tswLoaderError(code, message) }
    @objc(initWithCode:message:) public init(code: Int, message: String) {
        self.code = code
        self.message = message
        super.init()
    }
    init(error: VTKLoaderError) {
        switch error {
        case .invalidHeader:
            code = 0
            message = "VTKLoader: Invalid VTK header."
        case .missingField(let field):
            code = 1
            message = "VTKLoader: Missing VTK section \(field)."
        case .invalidData:
            code = 2
            message = "VTKLoader: Invalid VTK data."
        case .unsupportedFormat:
            code = 3
            message = "VTKLoader: Unsupported VTK encoding."
        }
        super.init()
    }
}

@objc(TSWXRControllerModelFactoryError)
@MainActor
public final class TSWXRControllerModelFactoryError: NSObject {
    @objc public static let missingLoaderCode = 0
    @objc public let code: Int
    @objc public let message: String
    @objc public var errorDescription: String? { message }
    @objc public var nsError: NSError { tswLoaderError(code, message) }
    @objc(initWithCode:message:) public init(code: Int, message: String) {
        self.code = code
        self.message = message
        super.init()
    }
    init(error: XRControllerModelFactoryError) {
        code = 0
        message = "XRControllerModelFactory: No model loader is available."
        super.init()
    }
}

// MARK: - Loader result value types

@objc(TSWCompressedTextureTexData)
@MainActor
public final class TSWCompressedTextureTexData: NSObject {
    @objc public var width: Int
    @objc public var height: Int
    @objc public var isCubemap: Bool
    @objc public var mipmapCount: Int
    @objc public var mipmaps: [TSWTextureMipmap]
    @objc public var format: TSWTextureFormat

    public override init() {
        width = 0
        height = 0
        isCubemap = false
        mipmapCount = 1
        mipmaps = []
        format = TSWTextureFormat(value: RGBAFormat)
        super.init()
    }

    init(value: CompressedTextureLoader.TexData) {
        width = value.width
        height = value.height
        isCubemap = value.isCubemap
        mipmapCount = value.mipmapCount
        mipmaps = value.mipmaps.map(TSWTextureMipmap.init(value:))
        format = TSWTextureFormat(value: value.format)
        super.init()
    }
}

@objc(TSWDataTextureTexData)
@MainActor
public final class TSWDataTextureTexData: NSObject {
    @objc public var image: TSWImageSource?
    @objc public var width: NSNumber?
    @objc public var height: NSNumber?
    @objc public var data: TSWTypedArray?
    @objc public var format: TSWTextureFormat?
    @objc public var type: TSWTextureDataType?
    @objc public var flipY: NSNumber?
    @objc public var wrapS: TSWTextureWrapping?
    @objc public var wrapT: TSWTextureWrapping?
    @objc public var anisotropy: NSNumber?
    @objc public var generateMipmaps: NSNumber?
    @objc public var colorSpace: TSWColorSpace?
    @objc public var magFilter: TSWTextureFilter?
    @objc public var minFilter: TSWTextureFilter?
    @objc public var mipmaps: [TSWTextureMipmap]?
    @objc public var mipmapCount: NSNumber?
    @objc public var header: String?
    @objc public var gamma: NSNumber?
    @objc public var exposure: NSNumber?
    @objc public var exrHeader: TSWEXRHeader?

    public override init() {
        image = nil
        width = nil
        height = nil
        data = nil
        format = nil
        type = nil
        flipY = nil
        wrapS = nil
        wrapT = nil
        anisotropy = nil
        generateMipmaps = nil
        colorSpace = nil
        magFilter = nil
        minFilter = nil
        mipmaps = nil
        mipmapCount = nil
        header = nil
        gamma = nil
        exposure = nil
        exrHeader = nil
        super.init()
    }

    init(value: DataTextureLoader.TexData) {
        image = value.image.map(TSWImageSource.init(value:))
        width = value.width.map { NSNumber(value: $0) }
        height = value.height.map { NSNumber(value: $0) }
        data = value.data.map(TSWTypedArray.init(value:))
        format = value.format.map(TSWTextureFormat.init(value:))
        type = value.type.map(TSWTextureDataType.init(value:))
        flipY = value.flipY.map { NSNumber(value: $0) }
        wrapS = value.wrapS.map(TSWTextureWrapping.init(value:))
        wrapT = value.wrapT.map(TSWTextureWrapping.init(value:))
        anisotropy = value.anisotropy.map { NSNumber(value: $0) }
        generateMipmaps = value.generateMipmaps.map { NSNumber(value: $0) }
        colorSpace = value.colorSpace.map(TSWColorSpace.init(value:))
        magFilter = value.magFilter.map(TSWTextureFilter.init(value:))
        minFilter = value.minFilter.map(TSWTextureFilter.init(value:))
        mipmaps = value.mipmaps.map { $0.map(TSWTextureMipmap.init(value:)) }
        mipmapCount = value.mipmapCount.map { NSNumber(value: $0) }
        header = value.header
        gamma = value.gamma.map { NSNumber(value: $0) }
        exposure = value.exposure.map { NSNumber(value: $0) }
        exrHeader = value.exrHeader.map(TSWEXRHeader.init(value:))
        super.init()
    }
}

@objc(TSWDRACOExporterOptions)
@MainActor
public final class TSWDRACOExporterOptions: NSObject {
    @objc public var decodeSpeed: Int
    @objc public var encodeSpeed: Int
    @objc public var encoderMethod: Int
    @objc public var quantization: [Int]
    @objc public var exportUvs: Bool
    @objc public var exportNormals: Bool
    @objc public var exportColor: Bool

    public override init() {
        decodeSpeed = 5
        encodeSpeed = 5
        encoderMethod = DRACOExporter.MESH_EDGEBREAKER_ENCODING
        quantization = [16, 8, 8, 8, 8]
        exportUvs = true
        exportNormals = true
        exportColor = false
        super.init()
    }

    @objc(initWithDecodeSpeed:encodeSpeed:encoderMethod:quantization:exportUvs:exportNormals:exportColor:)
    public init(
        decodeSpeed: Int,
        encodeSpeed: Int,
        encoderMethod: Int,
        quantization: [Int],
        exportUvs: Bool,
        exportNormals: Bool,
        exportColor: Bool,
    ) {
        self.decodeSpeed = decodeSpeed
        self.encodeSpeed = encodeSpeed
        self.encoderMethod = encoderMethod
        self.quantization = quantization
        self.exportUvs = exportUvs
        self.exportNormals = exportNormals
        self.exportColor = exportColor
        super.init()
    }

    var value: DRACOExporter.Options {
        DRACOExporter.Options(
            decodeSpeed: decodeSpeed,
            encodeSpeed: encodeSpeed,
            encoderMethod: encoderMethod,
            quantization: quantization,
            exportUvs: exportUvs,
            exportNormals: exportNormals,
            exportColor: exportColor,
        )
    }
}

@objc(TSWCountingSortOptions)
@MainActor
public final class TSWCountingSortOptions: NSObject {
    @objc public var binCount: Int
    @objc public var workgroupSize: Int
    public override init() {
        binCount = 4096
        workgroupSize = 256
        super.init()
    }
    @objc(initWithBinCount:workgroupSize:)
    public init(binCount: Int, workgroupSize: Int) {
        self.binCount = binCount
        self.workgroupSize = workgroupSize
        super.init()
    }
    var value: CountingSort.Options { CountingSort.Options(binCount: binCount, workgroupSize: workgroupSize) }
}

@objc(TSWBitonicSortOptions)
@MainActor
public final class TSWBitonicSortOptions: NSObject {
    @objc public var workgroupSize: Int
    public override init() {
        workgroupSize = 64
        super.init()
    }
    @objc(initWithWorkgroupSize:)
    public init(workgroupSize: Int) {
        self.workgroupSize = workgroupSize
        super.init()
    }
    var value: BitonicSort.Options { BitonicSort.Options(workgroupSize: workgroupSize) }
}

@objc(TSWSVGStrokeStyle)
@MainActor
public final class TSWSVGStrokeStyle: NSObject {
    var value: SVGLoader.StrokeStyle
    public override init() {
        value = SVGLoader.StrokeStyle()
        super.init()
    }
    @objc(initWithStrokeColor:strokeWidth:strokeLineJoin:strokeLineCap:strokeMiterLimit:)
    public init(
        strokeColor: String,
        strokeWidth: CGFloat,
        strokeLineJoin: String,
        strokeLineCap: String,
        strokeMiterLimit: CGFloat,
    ) {
        value = SVGLoader.StrokeStyle(
            strokeColor: strokeColor,
            strokeWidth: strokeWidth,
            strokeLineJoin: strokeLineJoin,
            strokeLineCap: strokeLineCap,
            strokeMiterLimit: strokeMiterLimit,
        )
        super.init()
    }
    init(value: SVGLoader.StrokeStyle) {
        self.value = value
        super.init()
    }
    @objc public var strokeColor: String {
        get { value.strokeColor }
        set { value.strokeColor = newValue }
    }
    @objc public var strokeWidth: CGFloat {
        get { value.strokeWidth }
        set { value.strokeWidth = newValue }
    }
    @objc public var strokeLineJoin: String {
        get { value.strokeLineJoin }
        set { value.strokeLineJoin = newValue }
    }
    @objc public var strokeLineCap: String {
        get { value.strokeLineCap }
        set { value.strokeLineCap = newValue }
    }
    @objc public var strokeMiterLimit: CGFloat {
        get { value.strokeMiterLimit }
        set { value.strokeMiterLimit = newValue }
    }
}

@objc(TSWTextGeometryOptions)
@MainActor
public final class TSWTextGeometryOptions: NSObject {
    @objc public var font: TSWFont?
    @objc public var size: CGFloat
    @objc public var depth: CGFloat
    @objc public var curveSegments: CGFloat
    @objc public var steps: CGFloat
    @objc public var bevelEnabled: Bool
    @objc public var bevelThickness: CGFloat
    @objc public var bevelSize: CGFloat
    @objc public var bevelOffset: CGFloat
    @objc public var bevelSegments: CGFloat
    @objc public var direction: String

    public override init() {
        font = nil
        size = 100
        depth = 50
        curveSegments = 12
        steps = 1
        bevelEnabled = false
        bevelThickness = 10
        bevelSize = 8
        bevelOffset = 0
        bevelSegments = 3
        direction = "ltr"
        super.init()
    }

    var value: TextGeometry.Options {
        TextGeometry.Options(
            font: font?.font,
            size: size,
            depth: depth,
            curveSegments: curveSegments,
            steps: steps,
            bevelEnabled: bevelEnabled,
            bevelThickness: bevelThickness,
            bevelSize: bevelSize,
            bevelOffset: bevelOffset,
            bevelSegments: bevelSegments,
            direction: direction,
        )
    }
}

extension TSWTextureMipmap {
    convenience init(value: TextureMipmap) {
        self.init()
        self.value = value
    }
}

// MARK: - Simple loaders

@objc(TSWAMFLoader)
@MainActor
public final class TSWAMFLoader: NSObject {
    private let loader = AMFLoader()
    @objc public override init() { super.init() }
    @objc(loadURL:onLoad:onError:)
    public func loadURL(_ url: String, onLoad: @escaping (TSWGroup) -> Void, onError: @escaping (NSError) -> Void) {
        Task { @MainActor in
            do {
                guard let group = try await loader.loadAsync(url) as? Group else {
                    onError(tswLoaderError(1, "AMFLoader: No object was loaded."))
                    return
                }
                onLoad(TSWGroup(group: group))
            } catch { onError(tswLoaderNSError(error)) }
        }
    }
    @objc(parseData:error:) public func parseData(_ data: Data) throws -> TSWGroup {
        TSWGroup(group: try loader.parse(data))
    }
}

@objc(TSWAnimationLoader)
@MainActor
public final class TSWAnimationLoader: NSObject {
    private let loader = AnimationLoader()
    @objc public override init() { super.init() }
    @objc(loadURL:onLoad:onError:)
    public func loadURL(
        _ url: String,
        onLoad: @escaping ([TSWAnimationClip]) -> Void,
        onError: @escaping (NSError) -> Void,
    ) {
        Task { @MainActor in
            do {
                guard let clips = try await loader.loadAsync(url) as? [AnimationClip] else {
                    onError(tswLoaderError(1, "AnimationLoader: No animations were loaded."))
                    return
                }
                onLoad(clips.map(TSWAnimationClip.init(clip:)))
            } catch { onError(tswLoaderNSError(error)) }
        }
    }
    @objc(parseJSON:error:) public func parseJSON(_ json: [Any]) throws -> [TSWAnimationClip] {
        let values = json.compactMap { $0 as? [String: Any] }
        return try loader.parse(values).map(TSWAnimationClip.init(clip:))
    }
}

@objc(TSWAudioLoader)
@MainActor
public final class TSWAudioLoader: NSObject {
    private let loader = AudioLoader()
    @objc public override init() { super.init() }
    @objc(loadURL:onLoad:onError:)
    public func loadURL(
        _ url: String,
        onLoad: @escaping (AVAudioPCMBuffer) -> Void,
        onError: @escaping (NSError) -> Void,
    ) {
        Task { @MainActor in
            do {
                guard let buffer = try await loader.loadAsync(url) as? AVAudioPCMBuffer else {
                    onError(tswLoaderError(1, "AudioLoader: No audio buffer was decoded."))
                    return
                }
                onLoad(buffer)
            } catch { onError(tswLoaderNSError(error)) }
        }
    }
}

@objc(TSWBufferGeometryLoader)
@MainActor
public final class TSWBufferGeometryLoader: NSObject {
    private let loader = BufferGeometryLoader()
    @objc public override init() { super.init() }
    @objc(loadURL:onLoad:onError:)
    public func loadURL(
        _ url: String,
        onLoad: @escaping (TSWBufferGeometry) -> Void,
        onError: @escaping (NSError) -> Void,
    ) {
        Task { @MainActor in
            do {
                guard let geometry = try await loader.loadAsync(url) as? BufferGeometry else {
                    onError(tswLoaderError(1, "BufferGeometryLoader: No geometry was loaded."))
                    return
                }
                onLoad(TSWBufferGeometry(bufferGeometry: geometry))
            } catch { onError(tswLoaderNSError(error)) }
        }
    }
    @objc(parseJSON:) public func parseJSON(_ json: [String: Any]) -> TSWBufferGeometry {
        TSWBufferGeometry(bufferGeometry: loader.parse(json))
    }
}

@objc(TSWCompressedTextureLoader)
@MainActor
public class TSWCompressedTextureLoader: NSObject {
    let loader: CompressedTextureLoader
    public override init() {
        loader = CompressedTextureLoader()
        super.init()
    }
    init(loader: CompressedTextureLoader) {
        self.loader = loader
        super.init()
    }
    @objc(parseData:loadMipmaps:error:)
    public func parseData(_ data: Data, loadMipmaps: Bool) throws -> TSWCompressedTextureTexData {
        TSWCompressedTextureTexData(value: try loader.parse(data, loadMipmaps))
    }
    @objc(loadURL:onLoad:onError:)
    public func loadURL(_ url: String, onLoad: @escaping (TSWTexture) -> Void, onError: @escaping (NSError) -> Void) {
        _ = loader.load(
            url,
            { texture in onLoad(TSWTexture(texture: texture)) },
            nil,
            { error in onError(tswLoaderNSError(error)) },
        )
    }
}

@objc(TSWDDSLoader)
@MainActor
public final class TSWDDSLoader: TSWCompressedTextureLoader {
    public override convenience init() { self.init(loader: DDSLoader()) }
    init(loader: DDSLoader) { super.init(loader: loader) }
}

@objc(TSWKTXLoader)
@MainActor
public final class TSWKTXLoader: TSWCompressedTextureLoader {
    public override convenience init() { self.init(loader: KTXLoader()) }
    init(loader: KTXLoader) { super.init(loader: loader) }
}

@objc(TSWPVRLoader)
@MainActor
public final class TSWPVRLoader: TSWCompressedTextureLoader {
    public override convenience init() { self.init(loader: PVRLoader()) }
    init(loader: PVRLoader) { super.init(loader: loader) }
}

@objc(TSWCubeTextureLoader)
@MainActor
public final class TSWCubeTextureLoader: NSObject {
    private let loader = CubeTextureLoader()
    @objc public override init() { super.init() }
    @objc(loadURLs:onLoad:onError:)
    public func loadURLs(
        _ urls: [String],
        onLoad: @escaping (TSWTexture) -> Void,
        onError: @escaping (NSError) -> Void,
    ) {
        _ = loader.load(
            urls,
            { texture in onLoad(TSWTexture(texture: texture)) },
            nil,
            { error in onError(tswLoaderNSError(error)) },
        )
    }
    @objc(loadURL:onLoad:onError:)
    public func loadURL(_ url: String, onLoad: @escaping (TSWTexture) -> Void, onError: @escaping (NSError) -> Void) {
        Task { @MainActor in
            do {
                guard let texture = try await loader.loadAsync(url) as? CubeTexture else {
                    onError(tswLoaderError(1, "CubeTextureLoader: No cube texture was loaded."))
                    return
                }
                onLoad(TSWTexture(texture: texture))
            } catch { onError(tswLoaderNSError(error)) }
        }
    }
}

@objc(TSWDataTextureLoader)
@MainActor
public class TSWDataTextureLoader: NSObject {
    let loader: DataTextureLoader
    public override init() {
        loader = DataTextureLoader()
        super.init()
    }
    init(loader: DataTextureLoader) {
        self.loader = loader
        super.init()
    }
    var specificLoader: DataTextureLoader { loader }
    @objc(parseData:error:) public func parseData(_ data: Data) throws -> TSWDataTextureTexData {
        TSWDataTextureTexData(value: try loader.parse(data))
    }
    @objc(createDataTextureFromData:error:) public func createDataTexture(_ buffer: Data) throws -> TSWDataTexture {
        TSWDataTexture(texture: try loader.createDataTexture(buffer))
    }
    @objc(loadURL:onLoad:onError:)
    public func loadURL(
        _ url: String,
        onLoad: @escaping (TSWDataTexture) -> Void,
        onError: @escaping (NSError) -> Void,
    ) {
        _ = loader.load(
            url,
            { texture, _ in onLoad(TSWDataTexture(texture: texture)) },
            nil,
            { error in onError(tswLoaderNSError(error)) },
        )
    }
}

@objc(TSWTGALoader)
@MainActor
public final class TSWTGALoader: TSWDataTextureLoader {
    public override convenience init() { self.init(loader: TGALoader()) }
    init(loader: TGALoader) { super.init(loader: loader) }
    override var specificLoader: TGALoader { loader as! TGALoader }
}

@objc(TSWTIFFLoader)
@MainActor
public final class TSWTIFFLoader: TSWDataTextureLoader {
    public override convenience init() { self.init(loader: TIFFLoader()) }
    init(loader: TIFFLoader) { super.init(loader: loader) }
}

@objc(TSWHDRLoader)
@MainActor
public class TSWHDRLoader: NSObject {
    let loader: HDRLoader
    public override init() {
        loader = HDRLoader()
        super.init()
    }
    init(loader: HDRLoader) {
        self.loader = loader
        super.init()
    }
    @objc public var type: Int {
        get { loader.type.rawValue }
        set { loader.type = TextureDataType(rawValue: newValue) ?? HalfFloatType }
    }
    @objc(setDataType:) @discardableResult public func setDataType(_ value: Int) -> TSWHDRLoader {
        loader.type = TextureDataType(rawValue: value) ?? HalfFloatType
        return self
    }
    @objc(parseData:error:) public func parseData(_ data: Data) throws -> TSWDataTextureTexData {
        TSWDataTextureTexData(value: try loader.parse(data))
    }
    @objc(loadURL:onLoad:onError:)
    public func loadURL(
        _ url: String,
        onLoad: @escaping (TSWDataTexture) -> Void,
        onError: @escaping (NSError) -> Void,
    ) {
        _ = loader.load(
            url,
            { texture, _ in onLoad(TSWDataTexture(texture: texture)) },
            nil,
            { error in onError(tswLoaderNSError(error)) },
        )
    }
}

@objc(TSWRGBELoader)
@MainActor
public final class TSWRGBELoader: TSWHDRLoader {
    public override init() { super.init(loader: RGBELoader()) }
}

@objc(TSWEXRLoader)
@MainActor
public final class TSWEXRLoader: NSObject {
    private let loader = EXRLoader()
    @objc public override init() { super.init() }
    @objc public var type: Int {
        get { loader.type.rawValue }
        set { loader.type = TextureDataType(rawValue: newValue) ?? HalfFloatType }
    }
    @objc public var outputFormat: Int {
        get { loader.outputFormat.rawValue }
        set { loader.outputFormat = TextureFormat(rawValue: newValue) ?? RGBAFormat }
    }
    @objc public var part: Int {
        get { loader.part }
        set { loader.part = newValue }
    }
    @objc(setDataType:) @discardableResult public func setDataType(_ value: Int) -> TSWEXRLoader {
        loader.type = TextureDataType(rawValue: value) ?? HalfFloatType
        return self
    }
    @objc(setOutputFormatWithValue:) @discardableResult public func setOutputFormat(_ value: Int) -> TSWEXRLoader {
        loader.outputFormat = TextureFormat(rawValue: value) ?? RGBAFormat
        return self
    }
    @objc(setPartWithValue:) @discardableResult public func setPart(_ value: Int) -> TSWEXRLoader {
        loader.part = value
        return self
    }
    @objc(parseData:error:) public func parseData(_ data: Data) throws -> TSWDataTextureTexData {
        TSWDataTextureTexData(value: try loader.parse(data))
    }
    @objc(loadURL:onLoad:onError:)
    public func loadURL(
        _ url: String,
        onLoad: @escaping (TSWDataTexture) -> Void,
        onError: @escaping (NSError) -> Void,
    ) {
        _ = loader.load(
            url,
            { texture, _ in onLoad(TSWDataTexture(texture: texture)) },
            nil,
            { error in onError(tswLoaderNSError(error)) },
        )
    }
}

@objc(TSWHDRCubeTextureLoader)
@MainActor
public final class TSWHDRCubeTextureLoader: NSObject {
    private let loader = HDRCubeTextureLoader()
    @objc public override init() { super.init() }
    @objc public var type: Int {
        get { loader.type.rawValue }
        set { loader.type = TextureDataType(rawValue: newValue) ?? HalfFloatType }
    }
    @objc public var hdrLoader: TSWHDRLoader { TSWHDRLoader(loader: loader.hdrLoader) }
    @objc(setDataType:) @discardableResult public func setDataType(_ value: Int) -> TSWHDRCubeTextureLoader {
        loader.type = TextureDataType(rawValue: value) ?? HalfFloatType
        return self
    }
    @objc(loadURLs:onLoad:onError:)
    public func loadURLs(
        _ urls: [String],
        onLoad: @escaping (TSWTexture) -> Void,
        onError: @escaping (NSError) -> Void,
    ) {
        _ = loader.load(
            urls,
            { texture in onLoad(TSWTexture(texture: texture)) },
            nil,
            { error in onError(tswLoaderNSError(error)) },
        )
    }
    @objc(loadURL:onLoad:onError:)
    public func loadURL(_ url: String, onLoad: @escaping (TSWTexture) -> Void, onError: @escaping (NSError) -> Void) {
        Task { @MainActor in
            do {
                guard let texture = try await loader.loadAsync(url) as? CubeTexture else {
                    onError(tswLoaderError(1, "HDRCubeTextureLoader: No cube texture was loaded."))
                    return
                }
                onLoad(TSWTexture(texture: texture))
            } catch { onError(tswLoaderNSError(error)) }
        }
    }
}

@objc(TSWFileLoader)
@MainActor
public final class TSWFileLoader: NSObject {
    let loader: FileLoader
    public override convenience init() { self.init(loader: FileLoader()) }
    init(loader: FileLoader) {
        self.loader = loader
        super.init()
    }
    @objc public var mimeType: String {
        get { loader.mimeType }
        set { loader.mimeType = newValue }
    }
    @objc public var responseType: String {
        get { loader.responseType }
        set { loader.responseType = newValue }
    }
    @objc(setResponseTypeWithValue:) @discardableResult public func setResponseType(_ value: String) -> TSWFileLoader {
        loader.responseType = value
        return self
    }
    @objc(setMimeTypeWithValue:) @discardableResult public func setMimeType(_ value: String) -> TSWFileLoader {
        loader.mimeType = value
        return self
    }
    @objc(loadURL:onLoad:onError:)
    public func loadURL(_ url: String, onLoad: @escaping (AnyObject?) -> Void, onError: @escaping (NSError) -> Void) {
        loader.load(url, { value in onLoad(value as AnyObject) }, nil, { error in onError(tswLoaderNSError(error)) })
    }
    @objc public func abort() -> TSWFileLoader {
        _ = loader.abort()
        return self
    }
}

@objc(TSWFont)
@MainActor
public final class TSWFont: NSObject {
    let font: Font
    public override convenience init() { self.init(dictionary: [:]) }
    @objc(initWithData:) public init(data: [String: Any]) {
        font = Font(data)
        super.init()
    }
    @objc(initWithDictionary:) public init(dictionary: [String: Any]) {
        font = Font(dictionary)
        super.init()
    }
    init(font: Font) {
        self.font = font
        super.init()
    }
    @objc public var isFont: Bool { font.isFont }
    @objc public var type: String { font.type }
    @objc public var data: [String: Any] {
        get { font.data }
        set { font.data = newValue }
    }
    @objc(generateShapes:size:direction:)
    public func generateShapes(_ text: String, size: CGFloat, direction: String) -> [TSWShape] {
        font.generateShapes(text, size: size, direction: direction).map { TSWShape(shape: $0) }
    }
}

@objc(TSWFontLoader)
@MainActor
public final class TSWFontLoader: NSObject {
    private let loader = FontLoader()
    @objc public override init() { super.init() }
    @objc(loadURL:onLoad:onError:)
    public func loadURL(_ url: String, onLoad: @escaping (TSWFont) -> Void, onError: @escaping (NSError) -> Void) {
        Task { @MainActor in
            do {
                guard let font = try await loader.loadAsync(url) as? Font else {
                    onError(tswLoaderError(1, "FontLoader: No font was loaded."))
                    return
                }
                onLoad(TSWFont(font: font))
            } catch { onError(tswLoaderNSError(error)) }
        }
    }
    @objc(parseText:error:) public func parseText(_ text: String) throws -> TSWFont {
        TSWFont(font: try loader.parseFont(text))
    }
    @objc(parseDictionary:error:) public func parseDictionary(_ data: [String: Any]) throws -> TSWFont {
        TSWFont(font: try loader.parseFont(data))
    }
}

@objc(TSWGCodeLoader)
@MainActor
public final class TSWGCodeLoader: NSObject {
    private let loader = GCodeLoader()
    @objc public override init() { super.init() }
    @objc public var splitLayer: Bool {
        get { loader.splitLayer }
        set { loader.splitLayer = newValue }
    }
    @objc(loadURL:onLoad:onError:)
    public func loadURL(_ url: String, onLoad: @escaping (TSWGroup) -> Void, onError: @escaping (NSError) -> Void) {
        Task { @MainActor in
            do {
                guard let group = try await loader.loadAsync(url) as? Group else {
                    onError(tswLoaderError(1, "GCodeLoader: No group was loaded."))
                    return
                }
                onLoad(TSWGroup(group: group))
            } catch { onError(tswLoaderNSError(error)) }
        }
    }
    @objc(parseText:error:) public func parseText(_ text: String) throws -> TSWGroup {
        TSWGroup(group: try loader.parse(text))
    }
    @objc(parseData:error:) public func parseData(_ data: Data) throws -> TSWGroup {
        TSWGroup(group: try loader.parse(data))
    }
}

@objc(TSWGaussianSplatPLYLoader)
@MainActor
public final class TSWGaussianSplatPLYLoader: NSObject {
    private let loader = GaussianSplatPLYLoader()
    @objc public override init() { super.init() }
    @objc(loadURL:onLoad:onError:)
    public func loadURL(
        _ url: String,
        onLoad: @escaping (TSWBufferGeometry) -> Void,
        onError: @escaping (NSError) -> Void,
    ) {
        Task { @MainActor in
            do {
                guard let geometry = try await loader.loadAsync(url) as? BufferGeometry else {
                    onError(tswLoaderError(1, "GaussianSplatPLYLoader: No geometry was loaded."))
                    return
                }
                onLoad(TSWBufferGeometry(bufferGeometry: geometry))
            } catch { onError(tswLoaderNSError(error)) }
        }
    }
    @objc(parseText:error:) public func parseText(_ text: String) throws -> TSWBufferGeometry {
        TSWBufferGeometry(bufferGeometry: try loader.parse(text))
    }
    @objc(parseData:error:) public func parseData(_ data: Data) throws -> TSWBufferGeometry {
        TSWBufferGeometry(bufferGeometry: try loader.parse(data))
    }
}

@objc(TSWImageBitmapLoader)
@MainActor
public final class TSWImageBitmapLoader: NSObject {
    let loader: ImageBitmapLoader
    public override convenience init() { self.init(loader: ImageBitmapLoader()) }
    init(loader: ImageBitmapLoader) {
        self.loader = loader
        super.init()
    }
    var optionsValue: ImageBitmapOptions {
        get { loader.options }
        set { loader.options = newValue }
    }
    @objc public var options: TSWImageBitmapOptions {
        get {
            let wrapper = TSWImageBitmapOptions()
            wrapper.value = loader.options
            return wrapper
        }
        set { loader.options = newValue.value }
    }
    @objc(setOptionsWithValue:) @discardableResult public func setOptions(
        _ options: TSWImageBitmapOptions
    ) -> TSWImageBitmapLoader {
        loader.options = options.value
        return self
    }
    @objc(loadURL:onLoad:onError:)
    public func loadURL(
        _ url: String,
        onLoad: @escaping (TSWImageSource) -> Void,
        onError: @escaping (NSError) -> Void,
    ) {
        loader.load(
            url,
            { image in onLoad(TSWImageSource(value: image)) },
            nil,
            { error in onError(tswLoaderNSError(error)) },
        )
    }
    @objc public func abort() -> TSWImageBitmapLoader {
        _ = loader.abort()
        return self
    }
}

@objc(TSWImageLoader)
@MainActor
public final class TSWImageLoader: NSObject {
    let loader: ImageLoader
    public override convenience init() { self.init(loader: ImageLoader()) }
    init(loader: ImageLoader) {
        self.loader = loader
        super.init()
    }
    @objc(loadURL:onLoad:onError:)
    public func loadURL(
        _ url: String,
        onLoad: @escaping (TSWImageSource) -> Void,
        onError: @escaping (NSError) -> Void,
    ) {
        loader.load(
            url,
            { image in onLoad(TSWImageSource(value: image)) },
            nil,
            { error in onError(tswLoaderNSError(error)) },
        )
    }
}

// MARK: - Model and data loaders

@objc(TSWKMZLoader)
@MainActor
public final class TSWKMZLoader: NSObject {
    private let loader = KMZLoader()
    @objc public override init() { super.init() }
    @objc(loadURL:onLoad:onError:)
    public func loadURL(_ url: String, onLoad: @escaping (TSWKMZResult) -> Void, onError: @escaping (NSError) -> Void) {
        Task { @MainActor in
            do {
                let result: KMZResult = try await loader.loadAsync(url)
                onLoad(TSWKMZResult(value: result))
            } catch { onError(tswLoaderNSError(error)) }
        }
    }
    @objc(parseData:error:) public func parseData(_ data: Data) throws -> TSWKMZResult {
        TSWKMZResult(value: try loader.parse(data))
    }
}

@objc(TSWLDrawLoader)
@MainActor
public final class TSWLDrawLoader: NSObject {
    private let loader = LDrawLoader()
    @objc public override init() { super.init() }
    @objc public var materials: [TSWMaterial] {
        get { loader.materials.map(TSWMaterial.init(material:)) }
        set { loader.materials = newValue.map(\.material) }
    }
    @objc public var materialLibrary: [String: TSWMaterial] {
        get { loader.materialLibrary.mapValues(TSWMaterial.init(material:)) }
        set { loader.materialLibrary = newValue.mapValues(\.material) }
    }
    @objc public var smoothNormals: Bool {
        get { loader.smoothNormals }
        set { loader.smoothNormals = newValue }
    }
    @objc public var partsLibraryPath: String {
        get { loader.partsLibraryPath }
        set { loader.partsLibraryPath = newValue }
    }
    @objc public var fileMap: [String: String] {
        get { loader.fileMap }
        set { loader.fileMap = newValue }
    }
    @objc public var missingColorMaterial: TSWMaterial { TSWMaterial(material: loader.missingColorMaterial) }
    @objc public var missingEdgeColorMaterial: TSWMaterial { TSWMaterial(material: loader.missingEdgeColorMaterial) }
    @objc(setPartsLibraryPathWithValue:) @discardableResult public func setPartsLibraryPath(
        _ path: String
    ) -> TSWLDrawLoader {
        _ = loader.setPartsLibraryPath(path)
        return self
    }
    @objc(setFileMapWithValue:) @discardableResult public func setFileMap(_ map: [String: String]) -> TSWLDrawLoader {
        _ = loader.setFileMap(map)
        return self
    }
    @objc(setMaterialsWithValue:) @discardableResult public func setMaterials(
        _ materials: [TSWMaterial]
    ) -> TSWLDrawLoader {
        _ = loader.setMaterials(materials.map(\.material))
        return self
    }
    @objc(addMaterials:) @discardableResult public func addMaterials(_ materials: [TSWMaterial]) -> TSWLDrawLoader {
        _ = loader.addMaterials(materials.map(\.material))
        return self
    }
    @objc @discardableResult public func clearMaterials() -> TSWLDrawLoader {
        _ = loader.clearMaterials()
        return self
    }
    @objc(addMaterial:name:code:) @discardableResult
    public func addMaterial(_ material: TSWMaterial, name: String?, code: String?) -> TSWLDrawLoader {
        _ = loader.addMaterial(material.material, name, code)
        return self
    }
    @objc @discardableResult public func addDefaultMaterials() -> TSWLDrawLoader {
        _ = loader.addDefaultMaterials()
        return self
    }
    @objc(getMaterial:) public func getMaterial(_ colorCode: String) -> TSWMaterial? {
        loader.getMaterial(colorCode).map(TSWMaterial.init(material:))
    }
    @objc(loadURL:onLoad:onError:)
    public func loadURL(_ url: String, onLoad: @escaping (TSWGroup) -> Void, onError: @escaping (NSError) -> Void) {
        Task { @MainActor in
            do {
                guard let group = try await loader.loadAsync(url) as? Group else {
                    onError(tswLoaderError(1, "LDrawLoader: No group was loaded."))
                    return
                }
                onLoad(TSWGroup(group: group))
            } catch { onError(tswLoaderNSError(error)) }
        }
    }
    @objc(parseText:error:) public func parseText(_ text: String) throws -> TSWGroup {
        TSWGroup(group: try loader.parse(text))
    }
}

@objc(TSWLUT3dlLoader)
@MainActor
public final class TSWLUT3dlLoader: NSObject {
    private let loader = LUT3dlLoader()
    @objc public override init() { super.init() }
    @objc public var type: Int {
        get { loader.type.rawValue }
        set { loader.type = TextureDataType(rawValue: newValue) ?? UnsignedByteType }
    }
    @objc(setTypeWithValue:) @discardableResult public func setType(_ type: Int) -> TSWLUT3dlLoader {
        loader.type = TextureDataType(rawValue: type) ?? UnsignedByteType
        return self
    }
    @objc(loadURL:onLoad:onError:)
    public func loadURL(
        _ url: String,
        onLoad: @escaping (TSWLUT3dlResult) -> Void,
        onError: @escaping (NSError) -> Void,
    ) {
        Task { @MainActor in
            do {
                guard let result = try await loader.loadAsync(url) as? LUT3dlResult else {
                    onError(tswLoaderError(1, "LUT3dlLoader: No LUT was loaded."))
                    return
                }
                onLoad(TSWLUT3dlResult(value: result))
            } catch { onError(tswLoaderNSError(error)) }
        }
    }
    @objc(parseText:error:) public func parseText(_ input: String) throws -> TSWLUT3dlResult {
        TSWLUT3dlResult(value: try loader.parse(input))
    }
}

@objc(TSWLUTCubeLoader)
@MainActor
public final class TSWLUTCubeLoader: NSObject {
    private let loader = LUTCubeLoader()
    @objc public override init() { super.init() }
    @objc public var type: Int {
        get { loader.type.rawValue }
        set { loader.type = TextureDataType(rawValue: newValue) ?? UnsignedByteType }
    }
    @objc(setTypeWithValue:) @discardableResult public func setType(_ type: Int) -> TSWLUTCubeLoader {
        loader.type = TextureDataType(rawValue: type) ?? UnsignedByteType
        return self
    }
    @objc(loadURL:onLoad:onError:)
    public func loadURL(
        _ url: String,
        onLoad: @escaping (TSWLUTCubeResult) -> Void,
        onError: @escaping (NSError) -> Void,
    ) {
        Task { @MainActor in
            do {
                guard let result = try await loader.loadAsync(url) as? LUTCubeResult else {
                    onError(tswLoaderError(1, "LUTCubeLoader: No LUT was loaded."))
                    return
                }
                onLoad(TSWLUTCubeResult(value: result))
            } catch { onError(tswLoaderNSError(error)) }
        }
    }
    @objc(parseText:error:) public func parseText(_ input: String) throws -> TSWLUTCubeResult {
        TSWLUTCubeResult(value: try loader.parse(input))
    }
}

@objc(TSWLUTImageLoader)
@MainActor
public final class TSWLUTImageLoader: NSObject {
    private let loader = LUTImageLoader()
    @objc public override init() { super.init() }
    @objc public var flip: Bool {
        get { loader.flip }
        set { loader.flip = newValue }
    }
    @objc(loadURL:onLoad:onError:)
    public func loadURL(
        _ url: String,
        onLoad: @escaping (TSWLUTImageResult) -> Void,
        onError: @escaping (NSError) -> Void,
    ) {
        loader.load(
            url,
            { result in onLoad(TSWLUTImageResult(value: result)) },
            nil,
            { error in onError(tswLoaderNSError(error)) },
        )
    }
    @objc(parseData:size:) public func parseData(_ data: [UInt8], size: Int) -> TSWLUTImageResult {
        TSWLUTImageResult(value: loader.parse(data, size: size))
    }
}

@objc(TSWMD2Loader)
@MainActor
public final class TSWMD2Loader: NSObject {
    private let loader = MD2Loader()
    @objc public override init() { super.init() }
    @objc(loadURL:onLoad:onError:)
    public func loadURL(
        _ url: String,
        onLoad: @escaping (TSWBufferGeometry) -> Void,
        onError: @escaping (NSError) -> Void,
    ) {
        Task { @MainActor in
            do {
                guard let geometry = try await loader.loadAsync(url) as? BufferGeometry else {
                    onError(tswLoaderError(1, "MD2Loader: No geometry was loaded."))
                    return
                }
                onLoad(TSWBufferGeometry(bufferGeometry: geometry))
            } catch { onError(tswLoaderNSError(error)) }
        }
    }
    @objc(parseData:error:) public func parseData(_ data: Data) throws -> TSWBufferGeometry {
        TSWBufferGeometry(bufferGeometry: try loader.parse(data))
    }
}

@objc(TSWMDDLoader)
@MainActor
public final class TSWMDDLoader: NSObject {
    private let loader = MDDLoader()
    @objc public override init() { super.init() }
    @objc(loadURL:onLoad:onError:)
    public func loadURL(
        _ url: String,
        onLoad: @escaping (TSWMDDLoaderResult) -> Void,
        onError: @escaping (NSError) -> Void,
    ) {
        Task { @MainActor in
            do {
                guard let result = try await loader.loadAsync(url) as? MDDLoaderResult else {
                    onError(tswLoaderError(1, "MDDLoader: No result was loaded."))
                    return
                }
                onLoad(TSWMDDLoaderResult(value: result))
            } catch { onError(tswLoaderNSError(error)) }
        }
    }
    @objc(parseData:error:) public func parseData(_ data: Data) throws -> TSWMDDLoaderResult {
        TSWMDDLoaderResult(value: try loader.parse(data))
    }
}

@objc(TSWMaterialLoader)
@MainActor
public final class TSWMaterialLoader: NSObject {
    private let loader = MaterialLoader()
    @objc public override init() { super.init() }
    @objc public var textures: [String: TSWTexture] {
        get { loader.textures.mapValues(TSWTexture.init(texture:)) }
        set { loader.textures = newValue.mapValues(\.texture) }
    }
    @objc(setTexturesWithValue:) @discardableResult public func setTextures(
        _ value: [String: TSWTexture]
    ) -> TSWMaterialLoader {
        loader.textures = value.mapValues(\.texture)
        return self
    }
    @objc(loadURL:onLoad:onError:)
    public func loadURL(_ url: String, onLoad: @escaping (TSWMaterial) -> Void, onError: @escaping (NSError) -> Void) {
        Task { @MainActor in
            do {
                guard let material = try await loader.loadAsync(url) as? Material else {
                    onError(tswLoaderError(1, "MaterialLoader: No material was loaded."))
                    return
                }
                onLoad(TSWMaterial(material: material))
            } catch { onError(tswLoaderNSError(error)) }
        }
    }
    @objc(parseJSON:) public func parseJSON(_ json: [String: Any]) -> TSWMaterial {
        TSWMaterial(material: loader.parse(json))
    }
    @objc(createMaterialFromType:) public func createMaterialFromType(_ type: String) -> TSWMaterial {
        TSWMaterial(material: MaterialLoader.createMaterialFromType(type))
    }
    @objc(createMaterialFromTypeStatic:) public static func createMaterialFromType(_ type: String) -> TSWMaterial {
        TSWMaterial(material: MaterialLoader.createMaterialFromType(type))
    }
}

@objc(TSWObjectLoader)
@MainActor
public final class TSWObjectLoader: NSObject {
    private let loader = ObjectLoader()
    @objc public override init() { super.init() }
    @objc(loadURL:onLoad:onError:)
    public func loadURL(_ url: String, onLoad: @escaping (TSWObject3D) -> Void, onError: @escaping (NSError) -> Void) {
        Task { @MainActor in
            do {
                guard let object = try await loader.loadAsync(url) as? Object3D else {
                    onError(tswLoaderError(1, "ObjectLoader: No object was loaded."))
                    return
                }
                onLoad(TSWObject3D(object: object))
            } catch { onError(tswLoaderNSError(error)) }
        }
    }
    @objc(parseJSON:) public func parseJSON(_ json: [String: Any]) -> TSWObject3D {
        TSWObject3D(object: loader.parse(json))
    }
    @objc(parseJSONAsync:completion:)
    public func parseJSONAsync(_ json: [String: Any], completion: @escaping (TSWObject3D?, NSError?) -> Void) {
        Task { @MainActor in
            do { completion(TSWObject3D(object: try await loader.parseAsync(json)), nil) } catch {
                completion(nil, tswLoaderNSError(error))
            }
        }
    }
}

@objc(TSWPCDLoader)
@MainActor
public final class TSWPCDLoader: NSObject {
    private let loader = PCDLoader()
    @objc public override init() { super.init() }
    @objc public var littleEndian: Bool {
        get { loader.littleEndian }
        set { loader.littleEndian = newValue }
    }
    @objc(loadURL:onLoad:onError:)
    public func loadURL(_ url: String, onLoad: @escaping (TSWPoints) -> Void, onError: @escaping (NSError) -> Void) {
        Task { @MainActor in
            do {
                guard let points = try await loader.loadAsync(url) as? Points else {
                    onError(tswLoaderError(1, "PCDLoader: No points were loaded."))
                    return
                }
                onLoad(TSWPoints(points: points))
            } catch { onError(tswLoaderNSError(error)) }
        }
    }
    @objc(parseData:error:) public func parseData(_ data: Data) throws -> TSWPoints {
        TSWPoints(points: try loader.parse(data))
    }
}

@objc(TSWPDBLoader)
@MainActor
public final class TSWPDBLoader: NSObject {
    private let loader = PDBLoader()
    @objc public override init() { super.init() }
    @objc(loadURL:onLoad:onError:)
    public func loadURL(
        _ url: String,
        onLoad: @escaping (TSWPDBLoaderResult) -> Void,
        onError: @escaping (NSError) -> Void,
    ) {
        Task { @MainActor in
            do {
                guard let result = try await loader.loadAsync(url) as? PDBLoaderResult else {
                    onError(tswLoaderError(1, "PDBLoader: No molecule was loaded."))
                    return
                }
                onLoad(TSWPDBLoaderResult(value: result))
            } catch { onError(tswLoaderNSError(error)) }
        }
    }
    @objc(parseText:) public func parseText(_ text: String) -> TSWPDBLoaderResult {
        TSWPDBLoaderResult(value: loader.parse(text))
    }
}

@objc(TSWRhino3dmLoader)
@MainActor
public final class TSWRhino3dmLoader: NSObject {
    private let loader = Rhino3dmLoader()
    @objc public override init() { super.init() }
    @objc public var libraryPath: String {
        get { loader.libraryPath }
        set { loader.libraryPath = newValue }
    }
    @objc public var url: String {
        get { loader.url }
        set { loader.url = newValue }
    }
    @objc public var workerLimit: Int {
        get { loader.workerLimit }
        set { loader.workerLimit = newValue }
    }
    @objc public var subdivisionLevel: Int {
        get { loader.subdivisionLevel }
        set { loader.subdivisionLevel = newValue }
    }
    @objc public var materials: [TSWMaterial] {
        get { loader.materials.map(TSWMaterial.init(material:)) }
        set { loader.materials = newValue.map(\.material) }
    }
    @objc public var warnings: [Any] {
        get { loader.warnings.map { $0 as Any } }
        set { loader.warnings = newValue.compactMap { $0 as? [String: Any] } }
    }
    @objc(setLibraryPathWithValue:) @discardableResult public func setLibraryPath(_ path: String) -> TSWRhino3dmLoader {
        _ = loader.setLibraryPath(path)
        return self
    }
    @objc(setWorkerLimitWithValue:) @discardableResult public func setWorkerLimit(_ limit: Int) -> TSWRhino3dmLoader {
        _ = loader.setWorkerLimit(limit)
        return self
    }
    @objc(setSubdivisionLevelWithValue:) @discardableResult public func setSubdivisionLevel(
        _ level: Int
    ) -> TSWRhino3dmLoader {
        _ = loader.setSubdivisionLevel(level)
        return self
    }
    @objc(loadURL:onLoad:onError:)
    public func loadURL(_ url: String, onLoad: @escaping (TSWObject3D) -> Void, onError: @escaping (NSError) -> Void) {
        Task { @MainActor in
            do { onLoad(TSWObject3D(object: try await loader.loadAsync(url))) } catch {
                onError(tswLoaderNSError(error))
            }
        }
    }
    @objc(parseData:error:) public func parseData(_ data: Data) throws -> TSWObject3D {
        TSWObject3D(object: try loader.parse(data))
    }
    @objc public func debug() { loader.debug() }
    @objc public func dispose() { loader.dispose() }
}

@objc(TSWSPLATLoader)
@MainActor
public final class TSWSPLATLoader: NSObject {
    private let loader = SPLATLoader()
    @objc public override init() { super.init() }
    @objc(loadURL:onLoad:onError:)
    public func loadURL(
        _ url: String,
        onLoad: @escaping (TSWBufferGeometry) -> Void,
        onError: @escaping (NSError) -> Void,
    ) {
        Task { @MainActor in
            do {
                guard let geometry = try await loader.loadAsync(url) as? BufferGeometry else {
                    onError(tswLoaderError(1, "SPLATLoader: No geometry was loaded."))
                    return
                }
                onLoad(TSWBufferGeometry(bufferGeometry: geometry))
            } catch { onError(tswLoaderNSError(error)) }
        }
    }
    @objc(parseData:error:) public func parseData(_ data: Data) throws -> TSWBufferGeometry {
        TSWBufferGeometry(bufferGeometry: try loader.parse(data))
    }
}

// MARK: - SVG, TDS, TTF, text, and archive loaders

@objc(TSWSVGLoader)
@MainActor
public final class TSWSVGLoader: NSObject {
    private let loader = SVGLoader()
    @objc public override init() { super.init() }
    @objc public var defaultDPI: CGFloat {
        get { loader.defaultDPI }
        set { loader.defaultDPI = newValue }
    }
    @objc public var defaultUnit: String {
        get { loader.defaultUnit }
        set { loader.defaultUnit = newValue }
    }
    @objc(loadURL:onLoad:onError:)
    public func loadURL(_ url: String, onLoad: @escaping (TSWSVGResult) -> Void, onError: @escaping (NSError) -> Void) {
        Task { @MainActor in
            do {
                guard let result = try await loader.loadAsync(url) as? SVGResult else {
                    onError(tswLoaderError(1, "SVGLoader: No SVG result was loaded."))
                    return
                }
                onLoad(TSWSVGResult(value: result))
            } catch { onError(tswLoaderNSError(error)) }
        }
    }
    @objc(parseText:error:) public func parseText(_ text: String) throws -> TSWSVGResult {
        TSWSVGResult(value: try loader.parse(text))
    }
    @objc(parseData:error:) public func parseData(_ data: Data) throws -> TSWSVGResult {
        TSWSVGResult(value: try loader.parse(data))
    }
    @objc(createShapes:) public static func createShapes(_ shapePath: TSWShapePath) -> [TSWShape] {
        SVGLoader.createShapes(shapePath.value).map { TSWShape(shape: $0) }
    }
    @objc(createFillMaterial:) public static func createFillMaterial(_ shapePath: TSWShapePath) -> TSWMaterial? {
        SVGLoader.createFillMaterial(shapePath.value).map(TSWMaterial.init(material:))
    }
    @objc(createStrokeMaterial:) public static func createStrokeMaterial(_ shapePath: TSWShapePath) -> TSWMaterial? {
        SVGLoader.createStrokeMaterial(shapePath.value).map(TSWMaterial.init(material:))
    }
    @objc(getStrokeStyleWithWidth:color:lineJoin:lineCap:miterLimit:)
    public static func getStrokeStyle(
        width: CGFloat,
        color: String,
        lineJoin: String,
        lineCap: String,
        miterLimit: CGFloat,
    ) -> TSWSVGStrokeStyle {
        TSWSVGStrokeStyle(
            value: SVGLoader.getStrokeStyle(
                width: width,
                color: color,
                lineJoin: lineJoin,
                lineCap: lineCap,
                miterLimit: miterLimit,
            )
        )
    }
    @objc(pointsToStroke:style:arcDivisions:minDistance:)
    public static func pointsToStroke(
        _ points: [TSWVector2],
        style: TSWSVGStrokeStyle,
        arcDivisions: CGFloat,
        minDistance: CGFloat,
    ) -> TSWBufferGeometry? {
        SVGLoader.pointsToStroke(points.map(\.value), style.value, arcDivisions, minDistance).map(
            TSWBufferGeometry.init(bufferGeometry:)
        )
    }
}

@objc(TSWTDSLoader)
@MainActor
public final class TSWTDSLoader: NSObject {
    private let loader = TDSLoader()
    @objc public override init() { super.init() }
    @objc public var debug: Bool {
        get { loader.debug }
        set { loader.debug = newValue }
    }
    @objc(loadURL:onLoad:onError:)
    public func loadURL(_ url: String, onLoad: @escaping (TSWGroup) -> Void, onError: @escaping (NSError) -> Void) {
        Task { @MainActor in
            do { onLoad(TSWGroup(group: try await loader.loadAsync(url))) } catch { onError(tswLoaderNSError(error)) }
        }
    }
    @objc(parseData:path:error:) public func parseData(_ data: Data, path: String) throws -> TSWGroup {
        TSWGroup(group: try loader.parse(data, path))
    }
}

@objc(TSWTTFLoader)
@MainActor
public final class TSWTTFLoader: NSObject {
    private let loader = TTFLoader()
    @objc public override init() { super.init() }
    @objc public var reversed: Bool {
        get { loader.reversed }
        set { loader.reversed = newValue }
    }
    @objc(loadURL:onLoad:onError:)
    public func loadURL(
        _ url: String,
        onLoad: @escaping (TSWTTFFontData) -> Void,
        onError: @escaping (NSError) -> Void,
    ) {
        Task { @MainActor in
            do {
                guard let font = try await loader.loadAsync(url) as? TTFFontData else {
                    onError(tswLoaderError(1, "TTFLoader: No font data was loaded."))
                    return
                }
                onLoad(TSWTTFFontData(value: font))
            } catch { onError(tswLoaderNSError(error)) }
        }
    }
    @objc(parseData:error:) public func parseData(_ data: Data) throws -> TSWTTFFontData {
        TSWTTFFontData(value: try loader.parse(data))
    }
}

@objc(TSWTextGeometry)
@MainActor
public final class TSWTextGeometry: TSWGeometry {
    public override init() {
        super.init(geometry: TextGeometry(""))
    }
    @objc(initWithText:) public init(text: String) {
        super.init(geometry: TextGeometry(text))
    }
    @objc(initWithText:options:) public init(text: String, options: TSWTextGeometryOptions) {
        super.init(geometry: TextGeometry(text, options: options.value))
    }
    init(textGeometry: TextGeometry) {
        super.init(geometry: textGeometry)
    }
}

@objc(TSWThreeMFLoader)
@MainActor
public final class TSWThreeMFLoader: NSObject {
    private let loader = ThreeMFLoader()
    @objc public override init() { super.init() }
    @objc(loadURL:onLoad:onError:)
    public func loadURL(_ url: String, onLoad: @escaping (TSWGroup) -> Void, onError: @escaping (NSError) -> Void) {
        Task { @MainActor in
            do {
                guard let group = try await loader.loadAsync(url) as? Group else {
                    onError(tswLoaderError(1, "ThreeMFLoader: No group was loaded."))
                    return
                }
                onLoad(TSWGroup(group: group))
            } catch { onError(tswLoaderNSError(error)) }
        }
    }
    @objc(parseData:error:) public func parseData(_ data: Data) throws -> TSWGroup {
        TSWGroup(group: try loader.parse(data))
    }
}

@objc(TSWUSDLoader)
@MainActor
public class TSWUSDLoader: NSObject {
    let loader: USDLoader
    public override init() {
        loader = USDLoader()
        super.init()
    }
    init(loader: USDLoader) {
        self.loader = loader
        super.init()
    }
    @objc(loadURL:onLoad:onError:)
    public func loadURL(_ url: String, onLoad: @escaping (TSWGroup) -> Void, onError: @escaping (NSError) -> Void) {
        Task { @MainActor in
            do {
                let group = try await loader.loadAsync(url)
                onLoad(TSWGroup(group: group))
            } catch { onError(tswLoaderNSError(error)) }
        }
    }
    @objc(parseData:path:error:) public func parseData(_ data: Data, path: String) throws -> TSWGroup {
        TSWGroup(group: try loader.parse(data, path))
    }
    @objc(parseText:path:error:) public func parseText(_ text: String, path: String) throws -> TSWGroup {
        TSWGroup(group: try loader.parse(text, path))
    }
}

@objc(TSWUSDZLoader)
@MainActor
public final class TSWUSDZLoader: TSWUSDLoader {
    public override convenience init() { self.init(loader: USDZLoader()) }
}

@objc(TSWVOXLoader)
@MainActor
public final class TSWVOXLoader: NSObject {
    private let loader = VOXLoader()
    @objc public override init() { super.init() }
    @objc(loadURL:onLoad:onError:)
    public func loadURL(_ url: String, onLoad: @escaping (TSWVOXResult) -> Void, onError: @escaping (NSError) -> Void) {
        Task { @MainActor in
            do {
                guard let result = try await loader.loadAsync(url) as? VOXResult else {
                    onError(tswLoaderError(1, "VOXLoader: No result was loaded."))
                    return
                }
                onLoad(TSWVOXResult(value: result))
            } catch { onError(tswLoaderNSError(error)) }
        }
    }
    @objc(parseData:error:) public func parseData(_ data: Data) throws -> TSWVOXResult {
        TSWVOXResult(value: try loader.parse(data))
    }
    @objc(buildMesh:) public static func buildMesh(_ chunk: TSWVOXChunk) -> TSWObject3D {
        TSWObject3D(object: VOXLoader.buildMesh(chunk.value))
    }
    @objc(buildData3DTexture:) public static func buildData3DTexture(_ chunk: TSWVOXChunk) -> TSWTexture {
        TSWTexture(texture: VOXLoader.buildData3DTexture(chunk.value))
    }
}

@objc(TSWXYZLoader)
@MainActor
public final class TSWXYZLoader: NSObject {
    private let loader = XYZLoader()
    @objc public override init() { super.init() }
    @objc(loadURL:onLoad:onError:)
    public func loadURL(
        _ url: String,
        onLoad: @escaping (TSWBufferGeometry) -> Void,
        onError: @escaping (NSError) -> Void,
    ) {
        Task { @MainActor in
            do {
                guard let geometry = try await loader.loadAsync(url) as? BufferGeometry else {
                    onError(tswLoaderError(1, "XYZLoader: No geometry was loaded."))
                    return
                }
                onLoad(TSWBufferGeometry(bufferGeometry: geometry))
            } catch { onError(tswLoaderNSError(error)) }
        }
    }
    @objc(parseText:) public func parseText(_ text: String) -> TSWBufferGeometry {
        TSWBufferGeometry(bufferGeometry: loader.parse(text))
    }
}

// MARK: - Feature loaders and utilities

@objc(TSWMeshoptDecoder)
@MainActor
public final class TSWMeshoptDecoder: NSObject {
    private let decoder: MeshoptDecoder
    public override convenience init() { self.init(decoder: MeshoptDecoder()) }
    init(decoder: MeshoptDecoder) {
        self.decoder = decoder
        super.init()
    }
    @objc public static var shared: TSWMeshoptDecoder { TSWMeshoptDecoder(decoder: MeshoptDecoder.shared) }
    @objc public var supported: Bool { decoder.supported }
    @objc(readyWithCompletion:)
    public func ready(completion: @escaping (NSError?) -> Void) {
        Task { @MainActor in
            do {
                try await decoder.ready()
                completion(nil)
            } catch { completion(tswLoaderNSError(error)) }
        }
    }
    @objc(decodeVertexBufferSource:count:size:filter:error:)
    public func decodeVertexBuffer(source: Data, count: Int, size: Int, filter: String) throws -> Data {
        var target: [UInt8] = []
        try decoder.decodeVertexBuffer(target: &target, count: count, size: size, source: source, filter: filter)
        return Data(target)
    }
    @objc(decodeIndexBufferSource:count:size:error:)
    public func decodeIndexBuffer(source: Data, count: Int, size: Int) throws -> Data {
        var target: [UInt8] = []
        try decoder.decodeIndexBuffer(target: &target, count: count, size: size, source: source)
        return Data(target)
    }
    @objc(decodeIndexSequenceSource:count:size:error:)
    public func decodeIndexSequence(source: Data, count: Int, size: Int) throws -> Data {
        var target: [UInt8] = []
        try decoder.decodeIndexSequence(target: &target, count: count, size: size, source: source)
        return Data(target)
    }
    @objc(decodeGltfBufferSource:count:size:mode:filter:error:)
    public func decodeGltfBuffer(source: Data, count: Int, size: Int, mode: String, filter: String) throws -> Data {
        Data(try decoder.decodeGltfBuffer(count: count, size: size, source: source, mode: mode, filter: filter))
    }
}

@objc(TSWDRACOExporter)
@MainActor
public final class TSWDRACOExporter: NSObject {
    private let exporter = DRACOExporter()
    @objc public override init() { super.init() }
    @objc public static var meshEdgebreakerEncoding: Int { DRACOExporter.MESH_EDGEBREAKER_ENCODING }
    @objc public static var meshSequentialEncoding: Int { DRACOExporter.MESH_SEQUENTIAL_ENCODING }
    @objc public static var pointCloud: Int { DRACOExporter.POINT_CLOUD }
    @objc public static var triangularMesh: Int { DRACOExporter.TRIANGULAR_MESH }
    @objc public static var pointCloudEncoding: Int { DRACOExporter.POINT_CLOUD_ENCODING }
    @objc public static var invalid: Int { DRACOExporter.INVALID }
    @objc public static var position: Int { DRACOExporter.POSITION }
    @objc public static var normal: Int { DRACOExporter.NORMAL }
    @objc public static var color: Int { DRACOExporter.COLOR }
    @objc public static var texCoord: Int { DRACOExporter.TEX_COORD }
    @objc public static var generic: Int { DRACOExporter.GENERIC }
    @objc(parseAsyncObject:options:completion:)
    public func parseAsync(
        _ object: TSWObject3D,
        options: TSWDRACOExporterOptions,
        completion: @escaping (Data?, NSError?) -> Void,
    ) {
        Task { @MainActor in
            do { completion(try await exporter.parseAsync(object.object, options.value), nil) } catch {
                completion(nil, tswLoaderNSError(error))
            }
        }
    }
    @objc(parseAsyncObject:completion:)
    public func parseAsync(_ object: TSWObject3D, completion: @escaping (Data?, NSError?) -> Void) {
        parseAsync(object, options: TSWDRACOExporterOptions(), completion: completion)
    }
    @objc(parseAndReturnError:) public func parseAndReturnError() throws -> Data {
        throw DRACOExporterError.deprecatedParse
    }
}

@objc(TSWGPGPUComputeNode)
@MainActor
public final class TSWGPGPUComputeNode: NSObject {
    private let value: GPGPUComputeNode
    init(value: GPGPUComputeNode) {
        self.value = value
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var dispatchSize: Int { value.dispatchSize }
    @objc public var workgroupSize: NSNumber? { value.workgroupSize.map { NSNumber(value: $0) } }
    @objc public func execute() { value.execute() }
}

@objc(TSWCountingSort)
@MainActor
public final class TSWCountingSort: NSObject {
    private let sort: CountingSort
    @objc(initWithCount:binCount:workgroupSize:) public init(count: Int, binCount: Int, workgroupSize: Int) {
        sort = CountingSort(count, binCount: binCount, workgroupSize: workgroupSize)
        super.init()
    }
    @objc(initWithCount:options:) public convenience init(count: Int, options: TSWCountingSortOptions) {
        self.init(count: count, binCount: options.binCount, workgroupSize: options.workgroupSize)
    }
    @objc public var count: Int { sort.count }
    @objc public var binCount: Int { sort.binCount }
    @objc public var workgroupSize: Int { sort.workgroupSize }
    @objc public var orderAttribute: TSWBufferAttribute { TSWBufferAttribute(attribute: sort.orderAttribute) }
    @objc public var orderRead: TSWBufferAttribute { TSWBufferAttribute(attribute: sort.orderRead) }
    @objc public var orderWrite: TSWBufferAttribute { TSWBufferAttribute(attribute: sort.orderWrite) }
    @objc public var binRead: TSWBufferAttribute { TSWBufferAttribute(attribute: sort.binRead) }
    @objc public var binWrite: TSWBufferAttribute { TSWBufferAttribute(attribute: sort.binWrite) }
    @objc public var histogramAtomic: TSWBufferAttribute { TSWBufferAttribute(attribute: sort.histogramAtomic) }
    @objc public var offsetAtomic: TSWBufferAttribute { TSWBufferAttribute(attribute: sort.offsetAtomic) }
    @objc(setBinNodeWithHandler:) public func setBinNode(handler: @escaping (Int) -> UInt32) {
        sort.setBinNode { index in handler(index) }
    }
    @objc(setConstantBinNodeWithHandler:) public func setBinNode(constant handler: @escaping () -> UInt32) {
        sort.setBinNode { handler() }
    }
    @objc(computeWithRenderer:) public func compute(renderer: TSWRenderer?) {
        if let renderer { sort.compute(renderer.renderer) } else { sort.compute() }
    }
    @objc(computeCPUWithHandler:) public func computeCPU(handler: @escaping (Int) -> UInt32) {
        sort.computeCPU { index in handler(index) }
    }
    @objc(computeCPUWithConstantHandler:) public func computeCPU(constant handler: @escaping () -> UInt32) {
        sort.computeCPU { handler() }
    }
    @objc public func enableWebGLBuffers() { sort.enableWebGLBuffers() }
}

@objc(TSWBitonicSort)
@MainActor
public final class TSWBitonicSort: NSObject {
    private let sort: BitonicSort
    @objc(initWithRenderer:dataBuffer:options:)
    public init(renderer: TSWRenderer?, dataBuffer: TSWBufferAttribute, options: TSWBitonicSortOptions) {
        sort = BitonicSort(renderer: renderer?.renderer, dataBuffer: dataBuffer.attribute, options: options.value)
        super.init()
    }
    @objc(initWithDataBuffer:options:)
    public convenience init(dataBuffer: TSWBufferAttribute, options: TSWBitonicSortOptions) {
        self.init(renderer: nil, dataBuffer: dataBuffer, options: options)
    }
    @objc public var renderer: TSWRenderer? {
        get { sort.renderer.map(TSWRenderer.init(renderer:)) }
        set { sort.renderer = newValue?.renderer }
    }
    @objc public var dataBuffer: TSWBufferAttribute {
        get { TSWBufferAttribute(attribute: sort.dataBuffer) }
        set { sort.dataBuffer = newValue.attribute }
    }
    @objc public var count: Int { sort.count }
    @objc public var dispatchSize: Int { sort.dispatchSize }
    @objc public var workgroupSize: Int { sort.workgroupSize }
    @objc public var localStorage: TSWBufferAttribute { TSWBufferAttribute(attribute: sort.localStorage) }
    @objc public var tempBuffer: TSWBufferAttribute { TSWBufferAttribute(attribute: sort.tempBuffer) }
    @objc public var infoStorage: TSWBufferAttribute { TSWBufferAttribute(attribute: sort.infoStorage) }
    @objc public var swapOpCount: Int { sort.swapOpCount }
    @objc public var stepCount: Int { sort.stepCount }
    @objc public var readBufferName: String {
        get { sort.readBufferName }
        set { sort.readBufferName = newValue }
    }
    @objc public var currentDispatch: Int {
        get { sort.currentDispatch }
        set { sort.currentDispatch = newValue }
    }
    @objc public var globalOpsRemaining: Int {
        get { sort.globalOpsRemaining }
        set { sort.globalOpsRemaining = newValue }
    }
    @objc public var globalOpsInSpan: Int {
        get { sort.globalOpsInSpan }
        set { sort.globalOpsInSpan = newValue }
    }
    @objc(computeStepWithRenderer:) public func computeStep(renderer: TSWRenderer?) {
        if let renderer { sort.computeStep(renderer.renderer) } else { sort.computeStep() }
    }
    @objc(computeWithRenderer:) public func compute(renderer: TSWRenderer?) {
        if let renderer { sort.compute(renderer.renderer) } else { sort.compute() }
    }
}

@objc(TSWGaussianSplatUtils)
@MainActor
public final class TSWGaussianSplatUtils: NSObject {
    @objc public static var shC0: CGFloat { GaussianSplatUtils.SH_C0 }
    @objc public static var shBandComponents: [Int] { GaussianSplatUtils.SH_BAND_COMPONENTS }
    @objc public static var shBandWords: [Int] { GaussianSplatUtils.SH_BAND_WORDS }
    @objc public static func sigmoid(_ value: CGFloat) -> CGFloat { GaussianSplatUtils.sigmoid(value) }
    @objc public static func sh0ToLinear(_ coefficient: CGFloat) -> CGFloat {
        GaussianSplatUtils.sh0ToLinear(coefficient)
    }
    @objc public static func linearToSH0(_ color: CGFloat) -> CGFloat { GaussianSplatUtils.linearToSH0(color) }
    @objc(writeColorBytes:offset:r:g:b:a:)
    public static func writeColorBytes(
        _ target: [CGFloat],
        offset: Int,
        r: CGFloat,
        g: CGFloat,
        b: CGFloat,
        a: CGFloat,
    ) -> [CGFloat] {
        var copy = target
        GaussianSplatUtils.writeColorBytes(&copy, offset, r, g, b, a)
        return copy
    }
    @objc(writeColorBytesFromSH0:offset:r:g:b:a:)
    public static func writeColorBytesFromSH0(
        _ target: [CGFloat],
        offset: Int,
        r: CGFloat,
        g: CGFloat,
        b: CGFloat,
        a: CGFloat,
    ) -> [CGFloat] {
        var copy = target
        GaussianSplatUtils.writeColorBytesFromSH0(&copy, offset, r, g, b, a)
        return copy
    }
    @objc(writeCovariance:offset:sx:sy:sz:qx:qy:qz:qw:)
    public static func writeCovariance(
        _ target: [CGFloat],
        offset: Int,
        sx: CGFloat,
        sy: CGFloat,
        sz: CGFloat,
        qx: CGFloat,
        qy: CGFloat,
        qz: CGFloat,
        qw: CGFloat,
    ) -> [CGFloat] {
        var copy = target
        GaussianSplatUtils.writeCovariance(&copy, offset, sx, sy, sz, qx, qy, qz, qw)
        return copy
    }
    @objc(createPackedSphericalHarmonicsBandWithCount:degree:)
    public static func createPackedSphericalHarmonicsBand(
        _ count: Int,
        _ degree: Int,
    ) -> TSWPackedSphericalHarmonicsBand {
        TSWPackedSphericalHarmonicsBand(value: GaussianSplatUtils.createPackedSphericalHarmonicsBand(count, degree))
    }
    @objc(createSphericalHarmonicsAttribute:count:degree:error:)
    public static func createSphericalHarmonicsAttribute(
        _ values: [UInt32],
        count: Int,
        degree: Int,
    ) throws -> TSWBufferAttribute {
        TSWBufferAttribute(attribute: try GaussianSplatUtils.createSphericalHarmonicsAttribute(values, count, degree))
    }
    @objc(getSphericalHarmonicsDegreeFromGeometry:error:)
    public static func getSphericalHarmonicsDegree(_ geometry: TSWBufferGeometry?) throws -> NSNumber {
        NSNumber(value: try GaussianSplatUtils.getSphericalHarmonicsDegree(geometry?.geometry))
    }
    @objc(createGaussianSplatGeometryCenters:covariances:colors:sphericalHarmonics:error:)
    public static func createGaussianSplatGeometry(
        centers: [CGFloat],
        covariances: [CGFloat],
        colors: [CGFloat],
        sphericalHarmonics: [String: Any],
    ) throws -> TSWBufferGeometry {
        let harmonics = sphericalHarmonics.compactMapValues { $0 as? [UInt32] }
        return TSWBufferGeometry(
            bufferGeometry: try GaussianSplatUtils.createGaussianSplatGeometry(
                centers,
                covariances,
                colors,
                harmonics,
            )
        )
    }
}

// MARK: - GLTF value and extension types

@objc(TSWGLTF)
@MainActor
public final class TSWGLTF: NSObject {
    private let value: GLTF
    init(value: GLTF) {
        self.value = value
        super.init()
    }
    @objc public var scene: TSWGroup { TSWGroup(group: value.scene) }
    @objc public var scenes: [TSWGroup] { value.scenes.map(TSWGroup.init(group:)) }
    @objc public var cameras: [TSWCamera] { value.cameras.map(TSWCamera.init(camera:)) }
    @objc public var animations: [TSWAnimationClip] { value.animations.map(TSWAnimationClip.init(clip:)) }
    @objc public var asset: [String: Any] { value.asset }
    @objc public var parser: TSWGLTFParser { TSWGLTFParser(value: value.parser) }
    @objc public var userData: [String: Any] {
        get { value.userData }
        set { value.userData = newValue }
    }
}

@objc(TSWGLTFParser)
@MainActor
public final class TSWGLTFParser: NSObject {
    let value: GLTFParser
    init(value: GLTFParser) {
        self.value = value
        super.init()
    }
    @objc public var json: [String: Any] { value.json }
    @objc public var fileLoader: TSWFileLoader { TSWFileLoader(loader: value.fileLoader) }
    @objc public var textureLoader: TSWLoader { TSWLoader(value: value.textureLoader) }
}

@objc(TSWGLTFLoaderExtension)
@MainActor
public protocol TSWGLTFLoaderExtension: AnyObject {
    @objc var name: String { get }
    @objc(loadMesh:error:) func loadMesh(_ meshIndex: Int) throws -> TSWObject3D
    @objc(loadMeshOrNil:) func loadMeshOrNil(_ meshIndex: Int) -> TSWObject3D?
}

@objc(TSWGLTFGaussianSplatLoaderExtension)
@MainActor
public final class TSWGLTFGaussianSplatLoaderExtension: NSObject, TSWGLTFLoaderExtension {
    private let value: GLTFGaussianSplatLoaderExtension
    @objc(initWithParser:) public init(parser: TSWGLTFParser) {
        value = GLTFGaussianSplatLoaderExtension(parser: parser.value)
        super.init()
    }
    init(value: GLTFGaussianSplatLoaderExtension) {
        self.value = value
        super.init()
    }
    @objc public var name: String { value.name }
    @objc public var parser: TSWGLTFParser { TSWGLTFParser(value: value.parser) }
    @objc(loadMesh:error:) public func loadMesh(_ meshIndex: Int) throws -> TSWObject3D {
        TSWObject3D(object: try value.loadMesh(meshIndex) ?? Object3D())
    }
    @objc(loadMeshOrNil:) public func loadMeshOrNil(_ meshIndex: Int) -> TSWObject3D? {
        try? value.loadMesh(meshIndex).map(TSWObject3D.init(object:))
    }
}

// MARK: - XR callback wrappers

@objc(TSWXRButtonSessionRequest)
@MainActor
public final class TSWXRButtonSessionRequest: NSObject {
    private let closure: XRButtonSessionRequest
    init(closure: @escaping XRButtonSessionRequest) {
        self.closure = closure
        super.init()
    }
    @objc(initWithHandler:)
    public init(handler: @escaping (String, [String: Any], @escaping (AnyObject?, NSError?) -> Void) -> Void) {
        closure = { mode, sessionInit in
            try await withCheckedThrowingContinuation { continuation in
                handler(mode, sessionInit) { session, error in
                    if let session = session as? XRButtonSession {
                        continuation.resume(returning: session)
                    } else {
                        continuation.resume(
                            throwing: error ?? tswLoaderError(1, "XRButtonSessionRequest: No session was created.")
                        )
                    }
                }
            }
        }
        super.init()
    }
    @objc(callWithMode:sessionInit:completion:)
    public func call(mode: String, sessionInit: [String: Any], completion: @escaping (AnyObject?, NSError?) -> Void) {
        Task { @MainActor in
            do { completion(try await closure(mode, sessionInit), nil) } catch {
                completion(nil, tswLoaderNSError(error))
            }
        }
    }
}

@objc(TSWXRButtonSessionOffer)
@MainActor
public final class TSWXRButtonSessionOffer: NSObject {
    private let closure: XRButtonSessionOffer
    init(closure: @escaping XRButtonSessionOffer) {
        self.closure = closure
        super.init()
    }
    @objc(initWithHandler:)
    public init(handler: @escaping (String, [String: Any], @escaping (AnyObject?, NSError?) -> Void) -> Void) {
        closure = { mode, sessionInit in
            try await withCheckedThrowingContinuation { continuation in
                handler(mode, sessionInit) { session, error in
                    if let session = session as? XRButtonSession {
                        continuation.resume(returning: session)
                    } else {
                        continuation.resume(
                            throwing: error ?? tswLoaderError(1, "XRButtonSessionOffer: No session was offered.")
                        )
                    }
                }
            }
        }
        super.init()
    }
    @objc(callWithMode:sessionInit:completion:)
    public func call(mode: String, sessionInit: [String: Any], completion: @escaping (AnyObject?, NSError?) -> Void) {
        Task { @MainActor in
            do { completion(try await closure(mode, sessionInit), nil) } catch {
                completion(nil, tswLoaderNSError(error))
            }
        }
    }
}

@objc(TSWXRControllerProfileResolver)
@MainActor
public final class TSWXRControllerProfileResolver: NSObject {
    private let closure: XRControllerProfileResolver
    init(closure: @escaping XRControllerProfileResolver) {
        self.closure = closure
        super.init()
    }
    @objc(initWithHandler:)
    public init(
        handler: @escaping (TSWWebXRInputSource, String, @escaping (String?, String?, NSError?) -> Void) -> Void
    ) {
        closure = { source, path in
            try await withCheckedThrowingContinuation { continuation in
                handler(TSWWebXRInputSource(value: source), path) { profile, assetPath, error in
                    if let profile, let assetPath {
                        continuation.resume(returning: (profile, assetPath))
                    } else {
                        continuation.resume(
                            throwing: error
                                ?? tswLoaderError(1, "XRControllerProfileResolver: No profile was resolved.")
                        )
                    }
                }
            }
        }
        super.init()
    }
    @objc(resolveInputSource:path:completion:)
    public func resolve(
        _ source: TSWWebXRInputSource,
        path: String,
        completion: @escaping (String?, String?, NSError?) -> Void,
    ) {
        Task { @MainActor in
            do {
                let result = try await closure(source.value, path)
                completion(result.profile, result.assetPath, nil)
            } catch { completion(nil, nil, tswLoaderNSError(error)) }
        }
    }
}

@objc(TSWXRControllerModelLoader)
@MainActor
public final class TSWXRControllerModelLoader: NSObject {
    private let closure: XRControllerModelLoader
    init(closure: @escaping XRControllerModelLoader) {
        self.closure = closure
        super.init()
    }
    @objc(initWithHandler:)
    public init(handler: @escaping (String, @escaping (TSWObject3D?, NSError?) -> Void) -> Void) {
        closure = { path in
            try await withCheckedThrowingContinuation { continuation in
                handler(path) { object, error in
                    if let object {
                        continuation.resume(returning: object.object)
                    } else {
                        continuation.resume(
                            throwing: error ?? tswLoaderError(1, "XRControllerModelLoader: No model was loaded.")
                        )
                    }
                }
            }
        }
        super.init()
    }
    @objc(loadModelAtPath:completion:)
    public func loadModel(at path: String, completion: @escaping (TSWObject3D?, NSError?) -> Void) {
        Task { @MainActor in
            do { completion(TSWObject3D(object: try await closure(path)), nil) } catch {
                completion(nil, tswLoaderNSError(error))
            }
        }
    }
}

extension TSWPoints {
    convenience init(points: Points) {
        self.init(geometry: TSWGeometry(geometry: points.geometry), material: TSWMaterial(material: points.material))
    }
}
