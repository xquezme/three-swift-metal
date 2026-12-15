import Foundation

/// CRC-32 checksum (ISO 3309 / ITU-T V.42, reflected polynomial `0xEDB88320`).
public enum CRC32: Sendable {
    private static let table: [UInt32] = {
        var table = [UInt32](repeating: 0, count: 256)
        for index in 0..<256 {
            var value = UInt32(index)
            for _ in 0..<8 {
                if value & 1 == 1 {
                    value = 0xEDB8_8320 ^ (value >> 1)
                } else {
                    value >>= 1
                }
            }
            table[index] = value
        }
        return table
    }()

    /// Returns the CRC-32 checksum of `data`.
    public static func checksum(_ data: Data) -> UInt32 {
        var crc: UInt32 = 0xFFFF_FFFF
        for byte in data {
            crc = table[Int((crc ^ UInt32(byte)) & 0xFF)] ^ (crc >> 8)
        }
        return crc ^ 0xFFFF_FFFF
    }
}

/// Adler-32 checksum (RFC 1950, moduli 65521).
public enum Adler32: Sendable {
    /// Returns the Adler-32 checksum of `data`.
    public static func checksum(_ data: Data) -> UInt32 {
        let modulus: UInt32 = 65_521
        var low: UInt32 = 1
        var high: UInt32 = 0
        for byte in data {
            low += UInt32(byte)
            if low >= modulus { low -= modulus }
            high += low
            if high >= modulus { high -= modulus }
        }
        return (high << 16) | low
    }
}
