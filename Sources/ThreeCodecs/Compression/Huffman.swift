struct Huffman {
    private let counts: [Int]
    private let symbols: [Int]

    var isEmpty: Bool { symbols.isEmpty }

    init(lengths: [Int], allowIncomplete: Bool = false, allowEmpty: Bool = false) throws {
        var counts = [Int](repeating: 0, count: 16)
        for length in lengths {
            guard length >= 0, length <= 15 else { throw InflateError.invalidHuffmanTree }
            if length > 0 { counts[length] += 1 }
        }

        var left = 1
        var maxLength = 0
        for length in 1...15 {
            left <<= 1
            left -= counts[length]
            guard left >= 0 else { throw InflateError.invalidHuffmanTree }
            if counts[length] > 0 { maxLength = length }
        }

        let total = counts.reduce(0, +)
        if total == 0 {
            guard allowEmpty else { throw InflateError.invalidHuffmanTree }
        } else if left > 0, !allowIncomplete, maxLength != 1 {
            throw InflateError.invalidHuffmanTree
        }

        var offsets = [Int](repeating: 0, count: 16)
        var running = 0
        for length in 1...15 {
            offsets[length] = running
            running += counts[length]
        }
        var symbols = [Int](repeating: 0, count: total)
        var next = offsets
        for (symbol, length) in lengths.enumerated() where length > 0 {
            symbols[next[length]] = symbol
            next[length] += 1
        }

        self.counts = counts
        self.symbols = symbols
    }

    func decode(_ reader: inout BitReader) throws -> Int {
        var code = 0
        var first = 0
        var index = 0
        for length in 1...15 {
            code |= try reader.readBits(1)
            let count = counts[length]
            if code >= first, code - first < count {
                return symbols[index + code - first]
            }
            index += count
            first = (first + count) << 1
            code <<= 1
        }
        throw InflateError.invalidHuffmanTree
    }
}
