import AVFoundation
import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWEXRCompression)
@MainActor
public final class TSWEXRCompression: NSObject {
    @objc public static let none: Int = EXRCompression.none.rawValue
    @objc public static let rle: Int = EXRCompression.rle.rawValue
    @objc public static let zips: Int = EXRCompression.zips.rawValue
    @objc public static let zip: Int = EXRCompression.zip.rawValue
    @objc public static let piz: Int = EXRCompression.piz.rawValue

    @objc(valueName:)
    public static func valueName(_ rawValue: Int) -> String {
        EXRCompression(rawValue: rawValue).map { "\($0)" } ?? "unknown"
    }
}

@objc(TSWEXRExportError)
@MainActor
public final class TSWEXRExportError: NSObject {
    @objc public static let unsupportedInputCode: Int = 0
    @objc public static let unsupportedTextureTypeCode: Int = 1
    @objc public static let unsupportedTextureFormatCode: Int = 2
    @objc public static let invalidImageDataCode: Int = 3
    @objc public static let dataTypeMismatchCode: Int = 4
    @objc public static let invalidDimensionsCode: Int = 5
    @objc public static let unsupportedOutputTypeCode: Int = 6
    @objc public static let unsupportedCompressionCode: Int = 7

    @objc public let code: Int
    @objc public let message: String
    @objc public var errorDescription: String? { message }
    @objc public var nsError: NSError {
        NSError(domain: "TSWEXRExportErrorDomain", code: code, userInfo: [NSLocalizedDescriptionKey: message])
    }

    @objc(initWithCode:message:)
    public init(code: Int, message: String) {
        self.code = code
        self.message = message
        super.init()
    }

    init(error: EXRExportError) {
        let code: Int
        switch error {
        case .unsupportedInput: code = 0
        case .unsupportedTextureType: code = 1
        case .unsupportedTextureFormat: code = 2
        case .invalidImageData: code = 3
        case .dataTypeMismatch: code = 4
        case .invalidDimensions: code = 5
        case .unsupportedOutputType: code = 6
        case .unsupportedCompression: code = 7
        }
        self.code = code
        self.message = error.description
        super.init()
    }
}

@objc(TSWUSDZExportError)
@MainActor
public final class TSWUSDZExportError: NSObject {
    @objc public static let compressedTextureRequiresTextureUtilsCode: Int = 0
    @objc public static let invalidDecompressedTextureCode: Int = 1
    @objc public static let invalidImageDataCode: Int = 2
    @objc public static let unsupportedTextureImageCode: Int = 3
    @objc public static let unsupportedTextureFormatCode: Int = 4
    @objc public static let imageEncodingFailedCode: Int = 5
    @objc public static let archiveTooLargeCode: Int = 6

    @objc public let code: Int
    @objc public let message: String
    @objc public var errorDescription: String? { message }
    @objc public var nsError: NSError {
        NSError(domain: "TSWUSDZExportErrorDomain", code: code, userInfo: [NSLocalizedDescriptionKey: message])
    }

    @objc(initWithCode:message:)
    public init(code: Int, message: String) {
        self.code = code
        self.message = message
        super.init()
    }

    init(error: USDZExportError) {
        let code: Int
        switch error {
        case .compressedTextureRequiresTextureUtils: code = 0
        case .invalidDecompressedTexture: code = 1
        case .invalidImageData: code = 2
        case .unsupportedTextureImage: code = 3
        case .unsupportedTextureFormat: code = 4
        case .imageEncodingFailed: code = 5
        case .archiveTooLarge: code = 6
        }
        self.code = code
        self.message = error.description
        super.init()
    }
}

@MainActor
@objc(TSWUSDZTextureUtils)
public protocol TSWUSDZTextureUtils: AnyObject {
    @objc(decompressTexture:error:)
    func decompress(_ texture: TSWCompressedTexture) throws -> TSWTexture
}

@objc(TSWPLYExportResult)
@MainActor
public final class TSWPLYExportResult: NSObject {
    let value: PLYExportResult

    init(value: PLYExportResult) {
        self.value = value
        super.init()
    }

    @objc(initWithASCIIString:)
    public convenience init(asciiString: String) {
        self.init(value: .ascii(asciiString))
    }

    @objc(initWithBinaryData:)
    public convenience init(binaryData: Data) {
        self.init(value: .binary(binaryData))
    }

    @objc public var string: String? { value.string }
    @objc public var data: Data? { value.data }
    @objc public var isASCII: Bool {
        if case .ascii = value { return true }
        return false
    }
    @objc public var isBinary: Bool {
        if case .binary = value { return true }
        return false
    }
}

@objc(TSWSTLExportResult)
@MainActor
public final class TSWSTLExportResult: NSObject {
    let value: STLExportResult

    init(value: STLExportResult) {
        self.value = value
        super.init()
    }

    @objc(initWithASCIIString:)
    public convenience init(asciiString: String) {
        self.init(value: .ascii(asciiString))
    }

    @objc(initWithBinaryData:)
    public convenience init(binaryData: Data) {
        self.init(value: .binary(binaryData))
    }

    @objc public var string: String? { value.string }
    @objc public var data: Data? { value.data }
    @objc public var isASCII: Bool {
        if case .ascii = value { return true }
        return false
    }
    @objc public var isBinary: Bool {
        if case .binary = value { return true }
        return false
    }
}

@objc(TSWAudioSourceType)
@MainActor
public final class TSWAudioSourceType: NSObject {
    @objc public static let empty: String = AudioSourceType.empty.rawValue
    @objc public static let audioNode: String = AudioSourceType.audioNode.rawValue
    @objc public static let mediaNode: String = AudioSourceType.mediaNode.rawValue
    @objc public static let mediaStreamNode: String = AudioSourceType.mediaStreamNode.rawValue
    @objc public static let buffer: String = AudioSourceType.buffer.rawValue

    @objc public static func allValues() -> [String] {
        AudioSourceType.allCases.map(\.rawValue)
    }
}

@objc(TSWAudioDistanceModel)
@MainActor
public final class TSWAudioDistanceModel: NSObject {
    @objc public static let linear: String = AudioDistanceModel.linear.rawValue
    @objc public static let inverse: String = AudioDistanceModel.inverse.rawValue
    @objc public static let exponential: String = AudioDistanceModel.exponential.rawValue

    @objc public static func allValues() -> [String] {
        AudioDistanceModel.allCases.map(\.rawValue)
    }
}

@objc(TSWAudioContextError)
@MainActor
public final class TSWAudioContextError: NSObject {
    @objc public static let audioHardwareUnavailableCode: Int = 0
    @objc public static let invalidAudioFormatCode: Int = 1
    @objc public static let engineStartFailedCode: Int = 2
    @objc public static let manualRenderingUnavailableCode: Int = 3
    @objc public static let offlineRenderBufferTooLargeCode: Int = 4
    @objc public static let offlineRenderFailedCode: Int = 5

    @objc public let code: Int
    @objc public let message: String
    @objc public var errorDescription: String? { message }
    @objc public var nsError: NSError {
        NSError(domain: "TSWAudioContextErrorDomain", code: code, userInfo: [NSLocalizedDescriptionKey: message])
    }

    @objc(initWithCode:message:)
    public init(code: Int, message: String) {
        self.code = code
        self.message = message
        super.init()
    }

    init(error: AudioContextError) {
        let code: Int
        switch error {
        case .audioHardwareUnavailable: code = 0
        case .invalidAudioFormat: code = 1
        case .engineStartFailed: code = 2
        case .manualRenderingUnavailable: code = 3
        case .offlineRenderBufferTooLarge: code = 4
        case .offlineRenderFailed: code = 5
        }
        self.code = code
        self.message = error.errorDescription ?? String(describing: error)
        super.init()
    }
}

@objc(TSWAnalyserNode)
@MainActor
public final class TSWAnalyserNode: NSObject {
    let value: AnalyserNode

    public override init() {
        value = AnalyserNode()
        super.init()
    }

    @objc(initWithFFTSize:)
    public init(fftSize: Int) {
        value = AnalyserNode(fftSize: fftSize)
        super.init()
    }

    @objc public var fftSize: Int {
        get { value.fftSize }
        set { value.fftSize = newValue }
    }

    @objc public var frequencyBinCount: Int { value.frequencyBinCount }

    @objc public var smoothingTimeConstant: CGFloat {
        get { value.smoothingTimeConstant }
        set { value.smoothingTimeConstant = newValue }
    }

    @objc public var minDecibels: CGFloat {
        get { value.minDecibels }
        set { value.minDecibels = newValue }
    }

    @objc public var maxDecibels: CGFloat {
        get { value.maxDecibels }
        set { value.maxDecibels = newValue }
    }

    @objc public var sampleRate: Double { value.sampleRate }

    @objc(processBuffer:)
    public func process(_ buffer: AVAudioPCMBuffer) {
        value.process(buffer)
    }

    @objc(processSamples:sampleRate:)
    public func process(samples: [CGFloat], sampleRate: Double) {
        value.process(samples, sampleRate: sampleRate)
    }

    @objc public func getByteFrequencyData() -> [UInt8] { value.getByteFrequencyData() }
    @objc public func getFloatFrequencyData() -> [CGFloat] { value.getFloatFrequencyData() }
    @objc public func getByteTimeDomainData() -> [UInt8] { value.getByteTimeDomainData() }
    @objc public func getFloatTimeDomainData() -> [CGFloat] { value.getFloatTimeDomainData() }
}

@objc(TSWAudioContext)
@MainActor
public final class TSWAudioContext: NSObject {
    let context: AudioContext

    private init(context: AudioContext) {
        self.context = context
        super.init()
    }

    public override convenience init() {
        self.init(context: AudioContext())
    }

    @objc(initWithFormat:)
    public convenience init(format: AVAudioFormat?) {
        self.init(context: AudioContext(format: format))
    }

    @objc(initWithFormat:now:)
    public convenience init(format: AVAudioFormat?, now: @escaping () -> CGFloat) {
        self.init(context: AudioContext(format: format, now: { now() }))
    }

    @objc public static func getContext() -> TSWAudioContext {
        TSWAudioContext(context: AudioContext.getContext())
    }

    @objc(setContext:)
    public static func setContext(_ context: TSWAudioContext) {
        AudioContext.setContext(context.context)
    }

    @objc public var engine: AVAudioEngine { context.engine }
    @objc public var destination: AVAudioMixerNode { context.destination }
    @objc public var processingFormat: AVAudioFormat { context.processingFormat }
    @objc public var currentTime: CGFloat { context.currentTime }
    @objc public var sampleRate: Double { context.sampleRate }
    @objc public var isRunning: Bool { context.isRunning }
    @objc public var isOfflineRendering: Bool { context.isOfflineRendering }

    @objc(attachNode:)
    public func attach(_ node: AVAudioNode) {
        context.attach(node)
    }

    @objc(startAndReturnError:)
    public func start() throws {
        try context.start()
    }

    @objc(startOfflineWithFormat:maximumFrameCount:error:)
    public func startOffline(format: AVAudioFormat?, maximumFrameCount: AVAudioFrameCount) throws {
        try context.startOffline(format: format, maximumFrameCount: maximumFrameCount)
    }

    @objc(renderOffline:error:)
    public func renderOffline(_ frameCount: AVAudioFrameCount) throws -> AVAudioPCMBuffer {
        try context.renderOffline(frameCount)
    }

    @objc public func stop() {
        context.stop()
    }
}
