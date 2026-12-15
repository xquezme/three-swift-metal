import Foundation
import Testing
import ThreeCodecs

@Suite("Zstd")
struct ZstdTests {
    private func decode(_ base64: String) -> Data {
        Data(base64Encoded: base64)!
    }

    @Test("Decodes single, compressed, and multi-block frames with checksums")
    func decompress() throws {
        let z1 = decode("KLUv/WRwAu0AALBoZWxsbyB6c3RhbmRhcmQgd29ybGQKAQCuZjWbr8b7KA==")
        let expected1 = String(repeating: "hello zstandard world\n", count: 40)
        #expect(try Zstd.decompress(z1) == Data(expected1.utf8))

        let z2 = decode(
            "KLUv/WS4ClUIAAQQAwoRGB8mLTQ7QklQV15lbHN6gYiPlp2kq7K5wMfO1dzj6vH4/wYNFBsiKTA3PkVMU1phaG92fYSLkpmgp661vMPK0djf5u30+wIJEBceJSwzOkFIT1ZdZGtyeYCHjpWco6qxuL/GzdTb4unw9/4FDBMaISgvNj1ES1JZYGdudXyDipGYn6attLvCydDX3uXs8/oBCA8WHSQrMjlAR05VXGNqcXh/ho2Um6KpsLe+xczT2uHo7/b9BAsSGSAnLjU8Q0pRWF9mbXR7gomQl56lrLO6wcjP1t3k6/L5AAcOFRwjKjE4P0ZNVFtiaXB3foWMk5qhqK+2vcTL0tng5+71/AEAALUa8NcULIpisw=="
        )
        let expected2 = Data((0..<3000).map { UInt8((($0 * 7 + 3) & 255)) })
        #expect(try Zstd.decompress(z2) == expected2)

        let z3 = decode(
            "KLUv/aTgnwIAjAEAVAJhYmMgMDEyMzQ1Njc4OSB6c3RkIG11bHRpIGJsb2NrIGRhdGEKAgCS/ncqPzE3BE0AAAhjAQDcHx0IAeiOXUA="
        )
        let expected3 = String(repeating: "abcabcabc 0123456789 zstd multi block data\n", count: 4000)
        #expect(try Zstd.decompress(z3) == Data(expected3.utf8))
    }

    @Test("Rejects malformed and mismatched frames")
    func errors() throws {
        #expect(throws: ZstdError.self) { _ = try Zstd.decompress(Data()) }
        #expect(throws: ZstdError.self) { _ = try Zstd.decompress(Data([1, 2, 3, 4, 5, 6])) }
        let z1 = decode("KLUv/WRwAu0AALBoZWxsbyB6c3RhbmRhcmQgd29ybGQKAQCuZjWbr8b7KA==")
        #expect(throws: ZstdError.self) { _ = try Zstd.decompress(z1, expectedSize: 1) }
        #expect(throws: ZstdError.self) { _ = try Zstd.decompress(z1 + Data([0])) }
        var damaged = z1
        damaged[damaged.count - 1] ^= 0xff
        #expect(throws: ZstdError.self) { _ = try Zstd.decompress(damaged) }
    }
}
