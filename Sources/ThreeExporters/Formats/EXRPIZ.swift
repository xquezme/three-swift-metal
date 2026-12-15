import Foundation

enum EXRPIZ {
    private static let ushortRange = 1 << 16
    private static let bitmapSize = ushortRange >> 3
    private static let aOffset = 1 << 15
    private static let mOffset = 1 << 15
    private static let modMask = (1 << 16) - 1
    private static let hufEncSize = (1 << 16) + 1
    private static let shortZeroCodeRun = 59
    private static let longZeroCodeRun = 63
    private static let shortestLongRun = 2 + longZeroCodeRun - shortZeroCodeRun
    private static let longestLongRun = 255 + shortestLongRun

    static func compress(
        _ data: [UInt8],
        width: Int,
        channels: Int,
        sampleSize: Int,
    ) -> [UInt8]? {
        guard width > 0, channels > 0, sampleSize == 2 || sampleSize == 4 else {
            return nil
        }
        let wcount = sampleSize / 2
        let bpl = width * sampleSize
        let ny = data.count / (bpl * channels)
        guard ny > 0 else { return nil }
        let ndata = data.count / 2

        var buffer = [UInt16](repeating: 0, count: ndata)
        for y in 0..<ny {
            for c in 0..<channels {
                let src = (y * channels + c) * bpl
                let dst = (c * ny + y) * bpl / 2
                for i in 0..<(bpl / 2) {
                    let low = UInt16(data[src + 2 * i])
                    let high = UInt16(data[src + 2 * i + 1]) << 8
                    buffer[dst + i] = low | high
                }
            }
        }

        var bitmap = [UInt8](repeating: 0, count: bitmapSize)
        for value in buffer {
            let index = Int(value)
            bitmap[index >> 3] |= UInt8(1 << (index & 7))
        }
        bitmap[0] &= ~UInt8(1)

        var minNonZero = bitmapSize - 1
        var maxNonZero = 0
        for index in 0..<bitmapSize where bitmap[index] != 0 {
            if minNonZero > index { minNonZero = index }
            if maxNonZero < index { maxNonZero = index }
        }

        var lut = [UInt16](repeating: 0, count: ushortRange)
        var k = 0
        for index in 0..<ushortRange where index == 0 || (bitmap[index >> 3] & UInt8(1 << (index & 7))) != 0 {
            lut[index] = UInt16(k)
            k += 1
        }
        let maxValue = k - 1

        for index in 0..<ndata {
            buffer[index] = lut[Int(buffer[index])]
        }

        for c in 0..<channels {
            for j in 0..<wcount {
                wav2Encode(
                    &buffer,
                    j: c * width * ny * wcount + j,
                    nx: width,
                    ox: wcount,
                    ny: ny,
                    oy: wcount * width,
                    mx: maxValue,
                )
            }
        }

        let bitmapLength = minNonZero <= maxNonZero ? maxNonZero - minNonZero + 1 : 0
        guard let huf = hufCompress(buffer, maxLength: data.count) else {
            return nil
        }

        var output = [UInt8](repeating: 0, count: 8 + bitmapLength + huf.count)
        writeUInt16(&output, 0, UInt16(minNonZero))
        writeUInt16(&output, 2, UInt16(maxNonZero))
        if bitmapLength > 0 {
            output[4..<(4 + bitmapLength)] = bitmap[minNonZero..<(minNonZero + bitmapLength)]
        }
        writeUInt32(&output, 4 + bitmapLength, UInt32(huf.count))
        output[(8 + bitmapLength)...] = huf[...]
        return output
    }

    private static func wenc14(_ a: Int, _ b: Int) -> (low: Int, high: Int) {
        let as_ = Int(Int16(truncatingIfNeeded: a))
        let bs_ = Int(Int16(truncatingIfNeeded: b))
        let low = ((as_ + bs_) >> 1) & 0xffff
        let high = (as_ - bs_) & 0xffff
        return (low, high)
    }

    private static func wenc16(_ a: Int, _ b: Int) -> (low: Int, high: Int) {
        let ao = (a + aOffset) & modMask
        var m = (ao + b) >> 1
        let d = ao - b
        if d < 0 {
            m = (m + mOffset) & modMask
        }
        return (m, d & modMask)
    }

    private static func wav2Encode(
        _ buffer: inout [UInt16],
        j start: Int,
        nx: Int,
        ox: Int,
        ny: Int,
        oy: Int,
        mx: Int,
    ) {
        let use14 = mx < (1 << 14)
        let n = nx > ny ? ny : nx

        func encodePair(_ a: UInt16, _ b: UInt16) -> (UInt16, UInt16) {
            let pair = use14 ? wenc14(Int(a), Int(b)) : wenc16(Int(a), Int(b))
            return (UInt16(pair.low), UInt16(pair.high))
        }

        var p = 1
        var p2 = 2
        while p2 <= n {
            var py = start
            let ey = start + oy * (ny - p2)
            let oy1 = oy * p
            let oy2 = oy * p2
            let ox1 = ox * p
            let ox2 = ox * p2

            while py <= ey {
                var px = py
                let ex = py + ox * (nx - p2)

                while px <= ex {
                    let p01 = px + ox1
                    let p10 = px + oy1
                    let p11 = p10 + ox1

                    let (i00, i01) = encodePair(buffer[px], buffer[p01])
                    let (i10, i11) = encodePair(buffer[p10], buffer[p11])
                    let (o00, o10) = encodePair(i00, i10)
                    let (o01, o11) = encodePair(i01, i11)
                    buffer[px] = o00
                    buffer[p10] = o10
                    buffer[p01] = o01
                    buffer[p11] = o11

                    px += ox2
                }

                if (nx & p) != 0 {
                    let p10 = px + oy1
                    let (low, high) = encodePair(buffer[px], buffer[p10])
                    buffer[px] = low
                    buffer[p10] = high
                }

                py += oy2
            }

            if (ny & p) != 0 {
                var px = py
                let ex = py + ox * (nx - p2)
                while px <= ex {
                    let p01 = px + ox1
                    let (low, high) = encodePair(buffer[px], buffer[p01])
                    buffer[px] = low
                    buffer[p01] = high
                    px += ox2
                }
            }

            p = p2
            p2 <<= 1
        }
    }

    private struct EncTable {
        let codes: [UInt64]
        let lengths: [UInt8]
        let im: Int
        let iM: Int
    }

    private struct BitWriter {
        var out: [UInt8]
        var offset: Int
        var c: Int
        var lc: Int
        var overflow: Bool

        mutating func outputBits(_ bitCount: Int, _ bits: Int) {
            var remaining = bitCount
            while remaining > 0 {
                let k = min(remaining, 16)
                remaining -= k
                let mask = (1 << k) - 1
                let chunk = (bits >> remaining) & mask
                c = (c << k) | chunk
                lc += k
                while lc >= 8 {
                    lc -= 8
                    if offset < out.count {
                        out[offset] = UInt8(truncatingIfNeeded: c >> lc)
                        offset += 1
                    } else {
                        overflow = true
                    }
                }
                c &= (1 << lc) - 1
            }
        }
    }

    private static func hufCompress(_ raw: [UInt16], maxLength: Int) -> [UInt8]? {
        guard !raw.isEmpty else { return nil }
        var freq = [Int](repeating: 0, count: hufEncSize)
        for value in raw {
            freq[Int(value)] += 1
        }
        guard let table = hufBuildEncTable(freq) else { return nil }

        var out = [UInt8](repeating: 0, count: maxLength)
        var writer = BitWriter(out: out, offset: 20, c: 0, lc: 0, overflow: false)

        hufPackEncTable(table, &writer)
        let tableLength = writer.offset - 20
        let dataStart = writer.offset
        writer.c = 0
        writer.lc = 0
        hufEncode(table, raw, &writer)

        let nBits = (writer.offset - dataStart) * 8 + writer.lc
        let length = dataStart + (nBits + 7) / 8
        if writer.overflow || length >= maxLength {
            return nil
        }

        out = writer.out
        writeUInt32(&out, 0, UInt32(table.im))
        writeUInt32(&out, 4, UInt32(table.iM))
        writeUInt32(&out, 8, UInt32(tableLength))
        writeUInt32(&out, 12, UInt32(nBits))
        writeUInt32(&out, 16, 0)
        return Array(out[0..<length])
    }

    private static func hufBuildEncTable(_ inputFrq: [Int]) -> EncTable? {
        var frq = inputFrq
        var hlink = [Int](repeating: 0, count: hufEncSize)
        var heap: [Int] = []
        var im = 0
        while im < hufEncSize && frq[im] == 0 {
            im += 1
        }
        guard im < hufEncSize else { return nil }

        var iM = 0
        for index in im..<hufEncSize {
            hlink[index] = index
            if frq[index] != 0 {
                heap.append(index)
                iM = index
            }
        }
        iM += 1
        guard iM < hufEncSize else { return nil }
        frq[iM] = 1
        heap.append(iM)

        var nf = heap.count
        let greater: (Int, Int) -> Bool = { a, b in
            frq[a] > frq[b] || (frq[a] == frq[b] && a > b)
        }
        makeHeap(&heap, len: nf, greater: greater)

        var lengths = [Int](repeating: 0, count: hufEncSize)
        while nf > 1 {
            let mm = heap[0]
            popHeap(&heap, len: nf, greater: greater)
            nf -= 1
            let m = heap[0]
            popHeap(&heap, len: nf, greater: greater)
            frq[m] += frq[mm]
            pushHeap(&heap, len: nf, greater: greater)

            var j = m
            while true {
                lengths[j] += 1
                if hlink[j] == j {
                    hlink[j] = mm
                    break
                }
                j = hlink[j]
            }
            j = mm
            while true {
                lengths[j] += 1
                if hlink[j] == j { break }
                j = hlink[j]
            }
        }

        var n = [Int](repeating: 0, count: 59)
        for length in lengths {
            if length > 58 { return nil }
            n[length] += 1
        }

        var c = 0
        for index in stride(from: 58, through: 1, by: -1) {
            let nc = (c + n[index]) / 2
            n[index] = c
            c = nc
        }

        var codes = [UInt64](repeating: 0, count: hufEncSize)
        var encodedLengths = [UInt8](repeating: 0, count: hufEncSize)
        for index in 0..<hufEncSize where lengths[index] > 0 {
            let length = lengths[index]
            codes[index] = UInt64(n[length])
            n[length] += 1
            encodedLengths[index] = UInt8(length)
        }
        return EncTable(codes: codes, lengths: encodedLengths, im: im, iM: iM)
    }

    private static func pushHeapHole(
        _ heap: inout [Int],
        holeIndex: Int,
        topIndex: Int,
        value: Int,
        greater: (Int, Int) -> Bool,
    ) {
        var holeIndex = holeIndex
        var parent = (holeIndex - 1) / 2
        while holeIndex > topIndex && greater(heap[parent], value) {
            heap[holeIndex] = heap[parent]
            holeIndex = parent
            parent = (holeIndex - 1) / 2
        }
        heap[holeIndex] = value
    }

    private static func adjustHeap(
        _ heap: inout [Int],
        holeIndex: Int,
        len: Int,
        value: Int,
        greater: (Int, Int) -> Bool,
    ) {
        let topIndex = holeIndex
        var holeIndex = holeIndex
        var secondChild = holeIndex

        while secondChild < (len - 1) / 2 {
            secondChild = 2 * (secondChild + 1)
            if greater(heap[secondChild], heap[secondChild - 1]) {
                secondChild -= 1
            }
            heap[holeIndex] = heap[secondChild]
            holeIndex = secondChild
        }

        if (len & 1) == 0 && secondChild == (len - 2) / 2 {
            secondChild = 2 * (secondChild + 1)
            heap[holeIndex] = heap[secondChild - 1]
            holeIndex = secondChild - 1
        }

        pushHeapHole(&heap, holeIndex: holeIndex, topIndex: topIndex, value: value, greater: greater)
    }

    private static func makeHeap(_ heap: inout [Int], len: Int, greater: (Int, Int) -> Bool) {
        guard len >= 2 else { return }
        for parent in stride(from: (len - 2) / 2, through: 0, by: -1) {
            adjustHeap(&heap, holeIndex: parent, len: len, value: heap[parent], greater: greater)
        }
    }

    private static func pushHeap(_ heap: inout [Int], len: Int, greater: (Int, Int) -> Bool) {
        pushHeapHole(&heap, holeIndex: len - 1, topIndex: 0, value: heap[len - 1], greater: greater)
    }

    private static func popHeap(_ heap: inout [Int], len: Int, greater: (Int, Int) -> Bool) {
        guard len > 1 else { return }
        let last = len - 1
        let value = heap[last]
        heap[last] = heap[0]
        adjustHeap(&heap, holeIndex: 0, len: last, value: value, greater: greater)
    }

    private static func hufPackEncTable(_ table: EncTable, _ writer: inout BitWriter) {
        let lengths = table.lengths
        var im = table.im
        let iM = table.iM

        while im <= iM {
            let l = Int(lengths[im])
            if l == 0 {
                var zerun = 1
                while im < iM && zerun < longestLongRun {
                    if lengths[im + 1] > 0 { break }
                    im += 1
                    zerun += 1
                }
                if zerun >= 2 {
                    if zerun >= shortestLongRun {
                        writer.outputBits(6, longZeroCodeRun)
                        writer.outputBits(8, zerun - shortestLongRun)
                    } else {
                        writer.outputBits(6, shortZeroCodeRun + zerun - 2)
                    }
                    im += 1
                    continue
                }
            }
            writer.outputBits(6, l)
            im += 1
        }

        if writer.lc > 0 {
            writer.outputBits(8 - writer.lc, 0)
        }
    }

    private static func hufEncode(_ table: EncTable, _ raw: [UInt16], _ writer: inout BitWriter) {
        let codes = table.codes
        let lengths = table.lengths
        let rlc = table.iM

        func sendCode(_ s: Int, _ runCount: Int, _ writer: inout BitWriter) {
            let symbolLength = Int(lengths[s])
            let rlcLength = Int(lengths[rlc])
            if symbolLength + rlcLength + 8 < symbolLength * runCount {
                writer.outputBits(symbolLength, Int(codes[s]))
                writer.outputBits(rlcLength, Int(codes[rlc]))
                writer.outputBits(8, runCount)
            } else {
                for _ in 0...runCount {
                    writer.outputBits(symbolLength, Int(codes[s]))
                }
            }
        }

        var s = Int(raw[0])
        var cs = 0
        if raw.count > 1 {
            for index in 1..<raw.count {
                let ns = Int(raw[index])
                if cs == 255 || s != ns {
                    sendCode(s, cs, &writer)
                    cs = 0
                    s = ns
                } else {
                    cs += 1
                }
            }
        }
        sendCode(s, cs, &writer)

        if writer.lc > 0 {
            if writer.offset < writer.out.count {
                writer.out[writer.offset] = UInt8(
                    truncatingIfNeeded: (writer.c << (8 - writer.lc)) & 0xff
                )
            } else {
                writer.overflow = true
            }
        }
    }

    private static func writeUInt16(_ buffer: inout [UInt8], _ offset: Int, _ value: UInt16) {
        buffer[offset] = UInt8(truncatingIfNeeded: value)
        buffer[offset + 1] = UInt8(truncatingIfNeeded: value >> 8)
    }

    private static func writeUInt32(_ buffer: inout [UInt8], _ offset: Int, _ value: UInt32) {
        for byte in 0..<4 {
            buffer[offset + byte] = UInt8(truncatingIfNeeded: value >> UInt32(byte * 8))
        }
    }
}
