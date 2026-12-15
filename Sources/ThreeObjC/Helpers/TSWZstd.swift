import Foundation
import ThreeCodecs
import ThreeSwift

@objc(TSWZstd)
@MainActor
public final class TSWZstd: NSObject {
    @objc(decompressData:error:) public static func decompress(_ data: Data) throws -> Data {
        try Zstd.decompress(data)
    }
    @objc(decompressData:expectedSize:error:) public static func decompress(
        _ data: Data,
        expectedSize: Int,
    ) throws -> Data {
        try Zstd.decompress(data, expectedSize: expectedSize)
    }
}
