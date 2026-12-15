import AVFoundation
import CoreGraphics
import Foundation
import ImageIO
import Testing
import ThreeCodecs
import ThreeCore
import ThreeLoaders

func makeTemporaryDirectory() throws -> URL {
    let directory = FileManager.default.temporaryDirectory
        .appendingPathComponent("three-loaders-tests-\(UUID().uuidString)", isDirectory: true)
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    return directory
}

func writeTemporaryFile(name: String, data: Data, in directory: URL) throws -> URL {
    let url = directory.appendingPathComponent(name)
    try data.write(to: url)
    return url
}

func makeTestPNGData(width: Int = 2, height: Int = 2) -> Data {
    let colorSpace = CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB()
    let context = CGContext(
        data: nil,
        width: width,
        height: height,
        bitsPerComponent: 8,
        bytesPerRow: width * 4,
        space: colorSpace,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue,
    )
    context?.setFillColor(red: 1, green: 0.5, blue: 0, alpha: 1)
    context?.fill(CGRect(x: 0, y: 0, width: width, height: height))
    guard let image = context?.makeImage() else { return Data() }
    let output = NSMutableData()
    guard let destination = CGImageDestinationCreateWithData(output, "public.png" as CFString, 1, nil) else {
        return Data()
    }
    CGImageDestinationAddImage(destination, image, nil)
    CGImageDestinationFinalize(destination)
    return output as Data
}

func writeTestPNG(name: String, in directory: URL, width: Int = 2, height: Int = 2) throws -> URL {
    try writeTemporaryFile(name: name, data: makeTestPNGData(width: width, height: height), in: directory)
}

func makeStoredZip(entries: [(path: String, data: Data)]) -> Data {
    var archive = Data()
    var central = Data()

    func appendUInt16(_ value: UInt16, to data: inout Data) {
        data.append(UInt8(value & 0xff))
        data.append(UInt8(value >> 8))
    }

    func appendUInt32(_ value: UInt32, to data: inout Data) {
        data.append(UInt8(value & 0xff))
        data.append(UInt8((value >> 8) & 0xff))
        data.append(UInt8((value >> 16) & 0xff))
        data.append(UInt8((value >> 24) & 0xff))
    }

    for entry in entries {
        let name = Data(entry.path.utf8)
        let offset = UInt32(archive.count)
        let crc = CRC32.checksum(entry.data)
        appendUInt32(0x0403_4B50, to: &archive)
        appendUInt16(20, to: &archive)
        appendUInt16(0, to: &archive)
        appendUInt16(0, to: &archive)
        appendUInt16(0, to: &archive)
        appendUInt16(0, to: &archive)
        appendUInt32(crc, to: &archive)
        appendUInt32(UInt32(entry.data.count), to: &archive)
        appendUInt32(UInt32(entry.data.count), to: &archive)
        appendUInt16(UInt16(name.count), to: &archive)
        appendUInt16(0, to: &archive)
        archive.append(name)
        archive.append(entry.data)

        appendUInt32(0x0201_4B50, to: &central)
        appendUInt16(20, to: &central)
        appendUInt16(20, to: &central)
        appendUInt16(0, to: &central)
        appendUInt16(0, to: &central)
        appendUInt16(0, to: &central)
        appendUInt16(0, to: &central)
        appendUInt32(crc, to: &central)
        appendUInt32(UInt32(entry.data.count), to: &central)
        appendUInt32(UInt32(entry.data.count), to: &central)
        appendUInt16(UInt16(name.count), to: &central)
        appendUInt16(0, to: &central)
        appendUInt16(0, to: &central)
        appendUInt16(0, to: &central)
        appendUInt16(0, to: &central)
        appendUInt32(0, to: &central)
        appendUInt32(offset, to: &central)
        central.append(name)
    }

    let centralOffset = UInt32(archive.count)
    archive.append(central)
    appendUInt32(0x0605_4B50, to: &archive)
    appendUInt16(0, to: &archive)
    appendUInt16(0, to: &archive)
    appendUInt16(UInt16(entries.count), to: &archive)
    appendUInt16(UInt16(entries.count), to: &archive)
    appendUInt32(UInt32(central.count), to: &archive)
    appendUInt32(centralOffset, to: &archive)
    appendUInt16(0, to: &archive)
    return archive
}

func zlibStoredStream(_ data: Data) -> Data {
    var output = Data([0x78, 0x01])
    let bytes = [UInt8](data)
    var offset = 0
    repeat {
        let count = min(65_535, bytes.count - offset)
        let isFinal = offset + count >= bytes.count
        output.append(isFinal ? 0x01 : 0x00)
        let length = UInt16(count)
        output.append(UInt8(length & 0xff))
        output.append(UInt8(length >> 8))
        let complement = ~length
        output.append(UInt8(complement & 0xff))
        output.append(UInt8(complement >> 8))
        output.append(contentsOf: bytes[offset..<(offset + count)])
        offset += count
    } while offset < bytes.count
    let adler = Adler32.checksum(data)
    output.append(UInt8((adler >> 24) & 0xff))
    output.append(UInt8((adler >> 16) & 0xff))
    output.append(UInt8((adler >> 8) & 0xff))
    output.append(UInt8(adler & 0xff))
    return output
}

func writeTestWAV(name: String, in directory: URL, frameCount: Int = 8) throws -> URL {
    let url = directory.appendingPathComponent(name)
    guard let format = AVAudioFormat(standardFormatWithSampleRate: 44_100, channels: 1),
        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(frameCount))
    else {
        throw LoaderError("Unable to allocate a test audio buffer.")
    }
    buffer.frameLength = AVAudioFrameCount(frameCount)
    if let channel = buffer.floatChannelData?[0] {
        for frame in 0..<frameCount {
            channel[frame] = Float(sin(CGFloat(frame) * 0.25))
        }
    }
    let file = try AVAudioFile(forWriting: url, settings: format.settings)
    try file.write(from: buffer)
    return url
}

func appendLE16(_ data: inout Data, _ value: UInt16) {
    data.append(UInt8(truncatingIfNeeded: value))
    data.append(UInt8(truncatingIfNeeded: value >> 8))
}

func appendLE32(_ data: inout Data, _ value: UInt32) {
    data.append(UInt8(truncatingIfNeeded: value))
    data.append(UInt8(truncatingIfNeeded: value >> 8))
    data.append(UInt8(truncatingIfNeeded: value >> 16))
    data.append(UInt8(truncatingIfNeeded: value >> 24))
}

func appendLE64(_ data: inout Data, _ value: UInt64) {
    for shift in stride(from: 0, to: 64, by: 8) {
        data.append(UInt8(truncatingIfNeeded: value >> UInt64(shift)))
    }
}

func appendLEFloat(_ data: inout Data, _ value: CGFloat) {
    appendLE32(&data, value.floatBitPattern)
}

func makeTestKTX2Data(
    vkFormat: UInt32,
    width: UInt32,
    height: UInt32,
    levels: [[UInt8]],
    faceCount: UInt32 = 1,
    supercompressionScheme: UInt32 = 0,
    typeSize: UInt32 = 4,
) -> Data {
    let identifier: [UInt8] = [171, 75, 84, 88, 32, 50, 48, 187, 13, 10, 26, 10]
    let levelIndexEnd = 80 + 24 * levels.count
    var data = Data()
    data.append(contentsOf: identifier)
    appendLE32(&data, vkFormat)
    appendLE32(&data, typeSize)
    appendLE32(&data, width)
    appendLE32(&data, height)
    appendLE32(&data, 0)
    appendLE32(&data, 0)
    appendLE32(&data, faceCount)
    appendLE32(&data, UInt32(levels.count))
    appendLE32(&data, supercompressionScheme)
    appendLE32(&data, 0)
    appendLE32(&data, 0)
    appendLE32(&data, 0)
    appendLE32(&data, 0)
    appendLE64(&data, 0)
    appendLE64(&data, 0)
    var offset = UInt64(levelIndexEnd)
    for level in levels {
        appendLE64(&data, offset)
        appendLE64(&data, UInt64(level.count))
        appendLE64(&data, UInt64(level.count))
        offset += UInt64(level.count)
    }
    for level in levels {
        data.append(contentsOf: level)
    }
    return data
}

@MainActor
func awaitLoaderCallback<T>(
    _ start: (@escaping (T) -> Void, @escaping (Error) -> Void) -> Void
) async throws -> T {
    var result: T?
    try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
        start(
            { value in
                result = value
                continuation.resume()
            },
            { error in continuation.resume(throwing: error) },
        )
    }
    guard let result else {
        throw LoaderError("Loader callback did not produce a result.")
    }
    return result
}
