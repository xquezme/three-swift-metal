struct BitReader {
    private let bytes: [UInt8]
    private let start: Int
    private var byteIndex: Int
    private var bitBuffer: UInt32 = 0
    private var bitCount = 0
    private(set) var bitsConsumed = 0

    init(_ bytes: [UInt8], start: Int = 0) {
        self.bytes = bytes
        self.start = start
        self.byteIndex = start
    }

    var byteOffset: Int {
        (bitsConsumed + 7) / 8
    }

    mutating func readBits(_ count: Int) throws -> Int {
        if count == 0 { return 0 }
        while bitCount < count {
            guard byteIndex < bytes.count else { throw InflateError.truncatedInput }
            bitBuffer |= UInt32(bytes[byteIndex]) << UInt32(bitCount)
            byteIndex += 1
            bitCount += 8
        }
        let mask: UInt32 = (1 << UInt32(count)) - 1
        let value = Int(bitBuffer & mask)
        bitBuffer >>= UInt32(count)
        bitCount -= count
        bitsConsumed += count
        return value
    }

    mutating func alignToByte() {
        let discard = bitCount % 8
        guard discard > 0 else { return }
        bitBuffer >>= UInt32(discard)
        bitCount -= discard
        bitsConsumed += discard
    }
}
