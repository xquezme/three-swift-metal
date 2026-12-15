import Foundation
import Testing
import ThreeCodecs

@Suite("Checksums")
struct ChecksumsTests {
    @Test("CRC32 known vectors")
    func crc32KnownVectors() {
        #expect(CRC32.checksum(Data()) == 0)
        #expect(CRC32.checksum(Data("123456789".utf8)) == 0xCBF4_3926)
        #expect(CRC32.checksum(Data("Wikipedia".utf8)) == 0xADAA_C02E)
        #expect(CRC32.checksum(Data([0x00, 0xFF, 0x10, 0x80])) == 0x38A6_7A80)
    }

    @Test("CRC32 over a longer payload")
    func crc32LongerPayload() {
        let payload = Data(repeating: 0xFF, count: 10_000)
        #expect(CRC32.checksum(payload) == 0x133C_790D)
    }

    @Test("Adler32 known vectors")
    func adler32KnownVectors() {
        #expect(Adler32.checksum(Data()) == 1)
        #expect(Adler32.checksum(Data("123456789".utf8)) == 0x091E_01DE)
        #expect(Adler32.checksum(Data("Wikipedia".utf8)) == 0x11E6_0398)
    }

    @Test("Adler32 over a payload larger than the modulus")
    func adler32LongerPayload() {
        let payload = Data(repeating: 0xFF, count: 10_000)
        #expect(Adler32.checksum(payload) == 0xB623_EB2B)
    }
}
