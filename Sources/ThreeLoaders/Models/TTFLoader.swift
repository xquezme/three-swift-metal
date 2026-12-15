import CoreGraphics
import Foundation
import ThreeCore
import ThreeMacros

/// The typeface data produced by `TTFLoader`.
///
/// The structure matches the JSON consumed by Three.js font and text geometry
/// APIs: a per-character glyph map, font metrics scaled to a resolution of
/// 1000 units, and raw font bounding box and metadata values.
@ThreeMemberwiseInit
public struct TTFFontData: Sendable {
    /// A single glyph outline and horizontal metrics.
    @ThreeMemberwiseInit
    public struct Glyph: Sendable, Equatable {
        /// The horizontal advance, scaled to the typeface resolution.
        @ThreeInit(default: 0)
        public var ha: Int
        /// The minimum x value of the glyph bounding box, scaled to the typeface resolution.
        @ThreeInit(default: 0)
        public var xMin: Int
        /// The maximum x value of the glyph bounding box, scaled to the typeface resolution.
        @ThreeInit(default: 0)
        public var xMax: Int
        /// The outline commands: `m`, `l`, `q`, `b`, and `z` with rounded coordinates.
        @ThreeInit(default: "")
        public var o: String
    }

    /// The font bounding box in raw font units.
    @ThreeMemberwiseInit
    public struct BoundingBox: Sendable, Equatable {
        @ThreeInit(default: 0)
        public var xMin: Int
        @ThreeInit(default: 0)
        public var xMax: Int
        @ThreeInit(default: 0)
        public var yMin: Int
        @ThreeInit(default: 0)
        public var yMax: Int
    }

    /// Glyph data keyed by the Unicode character string.
    @ThreeInit(default: [:])
    public var glyphs: [String: Glyph]
    /// The font's full name, or family name when no full name is present.
    @ThreeInit(default: "")
    public var familyName: String
    /// The ascender scaled to the typeface resolution.
    @ThreeInit(default: 0)
    public var ascender: Int
    /// The descender scaled to the typeface resolution.
    @ThreeInit(default: 0)
    public var descender: Int
    /// The underline position from the `post` table.
    @ThreeInit(default: 0)
    public var underlinePosition: Int
    /// The underline thickness from the `post` table.
    @ThreeInit(default: 0)
    public var underlineThickness: Int
    /// The raw font bounding box.
    public var boundingBox: BoundingBox = BoundingBox()
    /// The typeface resolution, always `1000`.
    @ThreeInit(default: 1000)
    public var resolution: Int
    /// Decoded name-table strings keyed by OpenType name keys.
    @ThreeInit(default: [:])
    public var originalFontInformation: [String: String]
}

private struct TTFPoint {
    var x: CGFloat
    var y: CGFloat
    var onCurve: Bool
}

private struct TTFCommand {
    var type: String
    var x: CGFloat?
    var y: CGFloat?
    var x1: CGFloat?
    var y1: CGFloat?
    var x2: CGFloat?
    var y2: CGFloat?
}

private struct TTFByteReader {
    let bytes: [UInt8]
    var offset: Int
    let end: Int

    init(_ bytes: [UInt8], offset: Int = 0, end: Int? = nil) {
        self.bytes = bytes
        self.offset = offset
        self.end = min(end ?? bytes.count, bytes.count)
    }

    var remaining: Int { end - offset }

    mutating func readUInt8() throws -> UInt8 {
        guard offset < end else { throw LoaderError("TTFLoader: Unexpected end of font data.") }
        defer { offset += 1 }
        return bytes[offset]
    }

    mutating func readInt8() throws -> Int8 {
        Int8(bitPattern: try readUInt8())
    }

    mutating func readUInt16() throws -> UInt16 {
        guard offset + 2 <= end else { throw LoaderError("TTFLoader: Unexpected end of font data.") }
        defer { offset += 2 }
        return (UInt16(bytes[offset]) << 8) | UInt16(bytes[offset + 1])
    }

    mutating func readInt16() throws -> Int16 {
        Int16(bitPattern: try readUInt16())
    }

    mutating func readUInt32() throws -> UInt32 {
        guard offset + 4 <= end else { throw LoaderError("TTFLoader: Unexpected end of font data.") }
        defer { offset += 4 }
        return (UInt32(bytes[offset]) << 24)
            | (UInt32(bytes[offset + 1]) << 16)
            | (UInt32(bytes[offset + 2]) << 8)
            | UInt32(bytes[offset + 3])
    }

    mutating func readInt32() throws -> Int32 {
        Int32(bitPattern: try readUInt32())
    }

    mutating func skip(_ count: Int) throws {
        guard count >= 0, offset + count <= end else {
            throw LoaderError("TTFLoader: Unexpected end of font data.")
        }
        offset += count
    }

    mutating func readBytes(_ count: Int) throws -> [UInt8] {
        guard count >= 0, offset + count <= end else {
            throw LoaderError("TTFLoader: Unexpected end of font data.")
        }
        defer { offset += count }
        return Array(bytes[offset..<(offset + count)])
    }

    mutating func readF2Dot14() throws -> CGFloat {
        CGFloat(try readInt16()) / 16384
    }
}

private struct TTFTableRecord {
    let offset: Int
    let length: Int
}

/// Loads TrueType fonts (`.ttf`) and converts them into typeface data.
///
/// The loader reads the `head`, `maxp`, `hhea`, `hmtx`, `cmap`, `loca`, `glyf`,
/// `name`, and `post` tables and emits quadratic outline commands per Unicode
/// character using the same 1000-unit scaling as Three.js. Unicode `cmap`
/// formats 4 and 12, simple glyphs, and composite glyphs are supported. CFF
/// (`OTTO`) fonts and font collections are not supported.
///
/// ```js
/// const loader = new TTFLoader();
/// const json = await loader.loadAsync( 'fonts/ttf/kenpixel.ttf' );
/// const font = new THREE.Font( json );
/// ```
///
/// ```swift
/// let loader = TTFLoader()
/// let font = try await loader.loadAsync("fonts/ttf/kenpixel.ttf") as? TTFFontData
/// ```
@MainActor
open class TTFLoader: Loader {
    /// Whether outline commands are reversed before conversion.
    public var reversed: Bool = false

    public override init(_ manager: LoadingManager? = nil) {
        super.init(manager)
    }

    /// Starts loading a TTF file from the given URL.
    ///
    /// ```js
    /// loader.load( 'font.ttf', ( json ) => console.log( json.glyphs ) );
    /// ```
    ///
    /// ```swift
    /// loader.load("font.ttf") { font in
    ///     print(font.glyphs.count)
    /// }
    /// ```
    public func load(
        _ url: String,
        _ onLoad: ((TTFFontData) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
    ) {
        startLoad(url, onLoad: onLoad, onProgress: onProgress, onError: onError)
    }

    open override func load(
        _ url: String,
        _ onLoad: ((Any) -> Void)? = nil,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
        _ onError: ((Error) -> Void)? = nil,
    ) {
        startLoad(
            url,
            onLoad: onLoad.map { callback in { font in callback(font) } },
            onProgress: onProgress,
            onError: onError,
        )
    }

    /// Loads a TTF file asynchronously.
    ///
    /// ```js
    /// const json = await loader.loadAsync( 'font.ttf' );
    /// ```
    ///
    /// ```swift
    /// let font = try await loader.loadAsync("font.ttf") as? TTFFontData
    /// ```
    open override func loadAsync(
        _ url: String,
        _ onProgress: ((Loader.Progress) -> Void)? = nil,
    ) async throws -> Any {
        var result: TTFFontData?
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            startLoad(
                url,
                onLoad: { loaded in
                    result = loaded
                    continuation.resume()
                },
                onProgress: onProgress,
                onError: { error in continuation.resume(throwing: error) },
            )
        }
        guard let result else {
            throw LoaderError("TTFLoader: No font was loaded for \"\(url)\".")
        }
        return result
    }

    /// Parses TrueType data and returns typeface data.
    ///
    /// ```js
    /// const json = loader.parse( arraybuffer );
    /// ```
    ///
    /// ```swift
    /// let font = try loader.parse(data)
    /// ```
    public func parse(_ buffer: Data) throws -> TTFFontData {
        let bytes = [UInt8](buffer)
        guard bytes.count >= 12 else {
            throw LoaderError("TTFLoader: Not enough data to contain a font header.")
        }
        var reader = TTFByteReader(bytes)
        let scalerType = try reader.readUInt32()
        guard scalerType == 0x0001_0000 || scalerType == 0x7472_7565 else {
            if scalerType == 0x4F54_544F {
                throw LoaderError("TTFLoader: CFF-flavored OpenType fonts are not supported.")
            } else if scalerType == 0x7474_6366 {
                throw LoaderError("TTFLoader: Font collections are not supported.")
            }
            throw LoaderError("TTFLoader: Unknown font format.")
        }
        let numTables = Int(try reader.readUInt16())
        _ = try reader.readUInt16()
        _ = try reader.readUInt16()
        _ = try reader.readUInt16()
        guard numTables > 0, 12 + numTables * 16 <= bytes.count else {
            throw LoaderError("TTFLoader: Invalid table directory.")
        }

        var tables: [String: TTFTableRecord] = [:]
        for _ in 0..<numTables {
            let tagBytes = try reader.readBytes(4)
            let tag = String(decoding: tagBytes, as: UTF8.self)
            _ = try reader.readUInt32()
            let offset = Int(try reader.readUInt32())
            let length = Int(try reader.readUInt32())
            guard offset >= 0, length >= 0, offset + length <= bytes.count else {
                throw LoaderError("TTFLoader: Table \"\(tag)\" is out of range.")
            }
            tables[tag] = TTFTableRecord(offset: offset, length: length)
        }

        func table(_ tag: String, required: Bool = true) throws -> [UInt8] {
            guard let record = tables[tag] else {
                if required {
                    throw LoaderError("TTFLoader: Missing required \"\(tag)\" table.")
                }
                return []
            }
            return Array(bytes[record.offset..<(record.offset + record.length)])
        }

        let headBytes = try table("head")
        guard headBytes.count >= 54 else {
            throw LoaderError("TTFLoader: Truncated \"head\" table.")
        }
        var head = TTFByteReader(headBytes)
        head.offset = 18
        let unitsPerEm = Int(try head.readUInt16())
        guard unitsPerEm > 0 else { throw LoaderError("TTFLoader: Invalid unitsPerEm value.") }
        let headXMin = Int(try head.readInt16())
        _ = try head.readInt16()
        _ = try head.readInt16()
        _ = try head.readInt16()
        head.offset = 36
        let xMin = Int(try head.readInt16())
        let yMin = Int(try head.readInt16())
        let xMax = Int(try head.readInt16())
        let yMax = Int(try head.readInt16())
        head.offset = 50
        let indexToLocFormat = Int(try head.readInt16())
        guard indexToLocFormat == 0 || indexToLocFormat == 1 else {
            throw LoaderError("TTFLoader: Unsupported indexToLocFormat \(indexToLocFormat).")
        }
        _ = headXMin

        let maxpBytes = try table("maxp")
        guard maxpBytes.count >= 6 else { throw LoaderError("TTFLoader: Truncated \"maxp\" table.") }
        var maxp = TTFByteReader(maxpBytes)
        maxp.offset = 4
        let numGlyphs = Int(try maxp.readUInt16())
        guard numGlyphs > 0 else { throw LoaderError("TTFLoader: Font contains no glyphs.") }

        let hheaBytes = try table("hhea")
        guard hheaBytes.count >= 36 else { throw LoaderError("TTFLoader: Truncated \"hhea\" table.") }
        var hhea = TTFByteReader(hheaBytes)
        hhea.offset = 4
        let ascenderUnits = Int(try hhea.readInt16())
        let descenderUnits = Int(try hhea.readInt16())
        hhea.offset = 34
        let numberOfHMetrics = Int(try hhea.readUInt16())
        guard numberOfHMetrics >= 1, numberOfHMetrics <= numGlyphs else {
            throw LoaderError("TTFLoader: Invalid numberOfHMetrics value.")
        }

        let hmtxBytes = try table("hmtx")
        let hmtxRequired = numberOfHMetrics * 4 + (numGlyphs - numberOfHMetrics) * 2
        guard hmtxBytes.count >= hmtxRequired else {
            throw LoaderError("TTFLoader: Truncated \"hmtx\" table.")
        }
        var hmtx = TTFByteReader(hmtxBytes)
        var advanceWidths: [Int] = []
        advanceWidths.reserveCapacity(numGlyphs)
        for _ in 0..<numberOfHMetrics {
            let advance = Int(try hmtx.readUInt16())
            _ = try hmtx.readInt16()
            advanceWidths.append(advance)
        }
        let lastAdvance = advanceWidths.last ?? 0
        while advanceWidths.count < numGlyphs {
            advanceWidths.append(lastAdvance)
        }

        let postBytes = try table("post", required: false)
        var underlinePosition = 0
        var underlineThickness = 0
        if postBytes.count >= 12 {
            var post = TTFByteReader(postBytes)
            post.offset = 8
            underlinePosition = Int(try post.readInt16())
            underlineThickness = Int(try post.readInt16())
        }

        let nameInfo = parseNameTable(try table("name", required: false))
        let cmapMapping = try parseCMap(try table("cmap"))

        let locaBytes = try table("loca")
        var locaReader = TTFByteReader(locaBytes)
        var locaOffsets: [Int] = []
        locaOffsets.reserveCapacity(numGlyphs + 1)
        for _ in 0...numGlyphs {
            if indexToLocFormat == 1 {
                locaOffsets.append(Int(try locaReader.readUInt32()))
            } else {
                locaOffsets.append(Int(try locaReader.readUInt16()) * 2)
            }
        }

        let glyfBytes = try table("glyf")
        for offset in locaOffsets {
            guard offset >= 0, offset <= glyfBytes.count else {
                throw LoaderError("TTFLoader: Invalid glyph offset in \"loca\" table.")
            }
        }

        func parseGlyphHeader(_ glyphIndex: Int) throws -> (numContours: Int, xMin: Int, xMax: Int) {
            let start = locaOffsets[glyphIndex]
            let end = locaOffsets[glyphIndex + 1]
            guard end >= start else {
                throw LoaderError("TTFLoader: Invalid glyph range.")
            }
            guard end > start else { return (0, 0, 0) }
            var glyphReader = TTFByteReader(glyfBytes, offset: start, end: end)
            let numContours = Int(try glyphReader.readInt16())
            let glyphXMin = Int(try glyphReader.readInt16())
            _ = try glyphReader.readInt16()
            let glyphXMax = Int(try glyphReader.readInt16())
            _ = try glyphReader.readInt16()
            return (numContours, glyphXMin, glyphXMax)
        }

        func parseSimpleContours(_ glyphReader: inout TTFByteReader, numContours: Int) throws -> [[TTFPoint]] {
            guard numContours >= 0 else {
                throw LoaderError("TTFLoader: Invalid simple glyph contour count.")
            }
            var endPoints: [Int] = []
            endPoints.reserveCapacity(numContours)
            for _ in 0..<numContours {
                endPoints.append(Int(try glyphReader.readUInt16()))
            }
            let instructionLength = Int(try glyphReader.readUInt16())
            try glyphReader.skip(instructionLength)
            let pointCount: Int
            if let last = endPoints.last {
                pointCount = last + 1
            } else {
                pointCount = 0
            }
            guard pointCount >= 0, pointCount <= 100_000 else {
                throw LoaderError("TTFLoader: Invalid glyph point count.")
            }
            var flags: [UInt8] = []
            flags.reserveCapacity(pointCount)
            while flags.count < pointCount {
                let flag = try glyphReader.readUInt8()
                flags.append(flag)
                if flag & 0x08 != 0 {
                    let repeatCount = Int(try glyphReader.readUInt8())
                    guard flags.count + repeatCount <= pointCount else {
                        throw LoaderError("TTFLoader: Repeated glyph flags exceed point count.")
                    }
                    for _ in 0..<repeatCount {
                        flags.append(flag)
                    }
                }
            }
            var xCoordinates: [Int] = []
            xCoordinates.reserveCapacity(pointCount)
            var currentX = 0
            for flag in flags {
                let delta: Int
                if flag & 0x02 != 0 {
                    let magnitude = Int(try glyphReader.readUInt8())
                    delta = flag & 0x10 != 0 ? magnitude : -magnitude
                } else if flag & 0x10 != 0 {
                    delta = 0
                } else {
                    delta = Int(try glyphReader.readInt16())
                }
                currentX += delta
                xCoordinates.append(currentX)
            }
            var yCoordinates: [Int] = []
            yCoordinates.reserveCapacity(pointCount)
            var currentY = 0
            for flag in flags {
                let delta: Int
                if flag & 0x04 != 0 {
                    let magnitude = Int(try glyphReader.readUInt8())
                    delta = flag & 0x20 != 0 ? magnitude : -magnitude
                } else if flag & 0x20 != 0 {
                    delta = 0
                } else {
                    delta = Int(try glyphReader.readInt16())
                }
                currentY += delta
                yCoordinates.append(currentY)
            }
            var points: [TTFPoint] = []
            points.reserveCapacity(pointCount)
            for index in 0..<pointCount {
                points.append(
                    TTFPoint(
                        x: CGFloat(xCoordinates[index]),
                        y: CGFloat(yCoordinates[index]),
                        onCurve: flags[index] & 0x01 != 0,
                    )
                )
            }
            var contours: [[TTFPoint]] = []
            var start = 0
            for endPoint in endPoints {
                guard endPoint >= start, endPoint < pointCount else {
                    throw LoaderError("TTFLoader: Invalid contour end point.")
                }
                contours.append(Array(points[start...endPoint]))
                start = endPoint + 1
            }
            return contours
        }

        func parseContours(glyphIndex: Int, depth: Int) throws -> [[TTFPoint]] {
            guard depth < 16 else {
                throw LoaderError("TTFLoader: Composite glyph nesting is too deep.")
            }
            guard glyphIndex >= 0, glyphIndex < numGlyphs else {
                throw LoaderError("TTFLoader: Glyph index out of range.")
            }
            let start = locaOffsets[glyphIndex]
            let end = locaOffsets[glyphIndex + 1]
            guard end >= start else { throw LoaderError("TTFLoader: Invalid glyph range.") }
            guard end > start else { return [] }
            var glyphReader = TTFByteReader(glyfBytes, offset: start, end: end)
            let numContours = Int(try glyphReader.readInt16())
            try glyphReader.skip(8)
            if numContours >= 0 {
                return try parseSimpleContours(&glyphReader, numContours: numContours)
            }
            guard numContours == -1 else {
                throw LoaderError("TTFLoader: Unsupported glyph contour count \(numContours).")
            }
            var allContours: [[TTFPoint]] = []
            while true {
                let flags = try glyphReader.readUInt16()
                let componentIndex = Int(try glyphReader.readUInt16())
                let arg1: Int
                let arg2: Int
                if flags & 0x0001 != 0 {
                    arg1 = Int(try glyphReader.readInt16())
                    arg2 = Int(try glyphReader.readInt16())
                } else {
                    arg1 = Int(try glyphReader.readInt8())
                    arg2 = Int(try glyphReader.readInt8())
                }
                var dx: CGFloat = 0
                var dy: CGFloat = 0
                if flags & 0x0002 != 0 {
                    dx = CGFloat(arg1)
                    dy = CGFloat(arg2)
                }
                var scaleX: CGFloat = 1
                var scaleY: CGFloat = 1
                var scale01: CGFloat = 0
                var scale10: CGFloat = 0
                if flags & 0x0008 != 0 {
                    let scale = try glyphReader.readF2Dot14()
                    scaleX = scale
                    scaleY = scale
                } else if flags & 0x0040 != 0 {
                    scaleX = try glyphReader.readF2Dot14()
                    scaleY = try glyphReader.readF2Dot14()
                } else if flags & 0x0080 != 0 {
                    scaleX = try glyphReader.readF2Dot14()
                    scale01 = try glyphReader.readF2Dot14()
                    scale10 = try glyphReader.readF2Dot14()
                    scaleY = try glyphReader.readF2Dot14()
                }
                guard componentIndex != glyphIndex else {
                    throw LoaderError("TTFLoader: Cyclic composite glyph reference.")
                }
                let componentContours = try parseContours(glyphIndex: componentIndex, depth: depth + 1)
                for contour in componentContours {
                    let transformed = contour.map { point in
                        TTFPoint(
                            x: scaleX * point.x + scale01 * point.y + dx,
                            y: scale10 * point.x + scaleY * point.y + dy,
                            onCurve: point.onCurve,
                        )
                    }
                    allContours.append(transformed)
                }
                if flags & 0x0020 == 0 {
                    if flags & 0x0100 != 0 {
                        let instructionLength = Int(try glyphReader.readUInt16())
                        try glyphReader.skip(instructionLength)
                    }
                    break
                }
                if flags & 0x0100 != 0 {
                    let instructionLength = Int(try glyphReader.readUInt16())
                    try glyphReader.skip(instructionLength)
                }
            }
            return allContours
        }

        func commands(for contours: [[TTFPoint]]) -> [TTFCommand] {
            var output: [TTFCommand] = []
            for contour in contours where !contour.isEmpty {
                let count = contour.count
                let start: TTFPoint
                let indices: [Int]
                if contour[0].onCurve {
                    start = contour[0]
                    indices = count > 1 ? Array(1..<count) : []
                } else if contour[count - 1].onCurve {
                    start = contour[count - 1]
                    indices = count > 1 ? Array(0..<(count - 1)) : []
                } else {
                    let first = contour[0]
                    let last = contour[count - 1]
                    start = TTFPoint(
                        x: (first.x + last.x) / 2,
                        y: (first.y + last.y) / 2,
                        onCurve: true,
                    )
                    indices = Array(0..<count)
                }
                output.append(TTFCommand(type: "m", x: start.x, y: start.y))
                var index = 0
                while index < indices.count {
                    let point = contour[indices[index]]
                    if point.onCurve {
                        output.append(TTFCommand(type: "l", x: point.x, y: point.y))
                        index += 1
                    } else if index + 1 < indices.count {
                        let next = contour[indices[index + 1]]
                        if next.onCurve {
                            output.append(TTFCommand(type: "q", x: next.x, y: next.y, x1: point.x, y1: point.y))
                            index += 2
                        } else {
                            let mid = TTFPoint(
                                x: (point.x + next.x) / 2,
                                y: (point.y + next.y) / 2,
                                onCurve: true,
                            )
                            output.append(TTFCommand(type: "q", x: mid.x, y: mid.y, x1: point.x, y1: point.y))
                            index += 1
                        }
                    } else {
                        output.append(TTFCommand(type: "q", x: start.x, y: start.y, x1: point.x, y1: point.y))
                        index += 1
                    }
                }
                output.append(TTFCommand(type: "z"))
            }
            return output
        }

        func reverseCommands(_ commands: [TTFCommand]) -> [TTFCommand] {
            var paths: [[TTFCommand]] = []
            var currentIndex: Int?
            for command in commands {
                if command.type == "m" {
                    paths.append([command])
                    currentIndex = paths.count - 1
                } else if command.type != "z", let index = currentIndex {
                    paths[index].append(command)
                }
            }
            var reversed: [TTFCommand] = []
            for path in paths where !path.isEmpty {
                let lastCommand = path[path.count - 1]
                reversed.append(TTFCommand(type: "m", x: lastCommand.x, y: lastCommand.y))
                var index = path.count - 1
                while index > 0 {
                    let command = path[index]
                    var result = TTFCommand(type: command.type)
                    if let x2 = command.x2, let y2 = command.y2 {
                        result.x1 = x2
                        result.y1 = y2
                        result.x2 = command.x1
                        result.y2 = command.y1
                    } else if let x1 = command.x1, let y1 = command.y1 {
                        result.x1 = x1
                        result.y1 = y1
                    }
                    result.x = path[index - 1].x
                    result.y = path[index - 1].y
                    reversed.append(result)
                    index -= 1
                }
            }
            return reversed
        }

        let scale = 100_000.0 / (Double(unitsPerEm) * 72.0)
        func scaled(_ value: CGFloat) -> Int {
            Int((Double(value) * scale).rounded())
        }
        func scaled(_ value: Int) -> Int {
            Int((Double(value) * scale).rounded())
        }
        func serialize(_ commands: [TTFCommand]) -> String {
            var output = ""
            for command in commands {
                var type = command.type.lowercased()
                if type == "c" { type = "b" }
                output += type + " "
                if let x = command.x, let y = command.y {
                    output += "\(scaled(x)) \(scaled(y)) "
                }
                if let x1 = command.x1, let y1 = command.y1 {
                    output += "\(scaled(x1)) \(scaled(y1)) "
                }
                if let x2 = command.x2, let y2 = command.y2 {
                    output += "\(scaled(x2)) \(scaled(y2)) "
                }
            }
            return output
        }

        var glyphs: [String: TTFFontData.Glyph] = [:]
        for (unicode, glyphIndex) in cmapMapping {
            guard let scalar = UnicodeScalar(unicode), glyphIndex >= 0, glyphIndex < numGlyphs else {
                continue
            }
            let header = try? parseGlyphHeader(glyphIndex)
            let contours = try? parseContours(glyphIndex: glyphIndex, depth: 0)
            let generated = commands(for: contours ?? [])
            let finalCommands = reversed ? reverseCommands(generated) : generated
            let glyph = TTFFontData.Glyph(
                ha: scaled(advanceWidths[glyphIndex]),
                xMin: scaled(header?.xMin ?? 0),
                xMax: scaled(header?.xMax ?? 0),
                o: serialize(finalCommands),
            )
            glyphs[String(scalar)] = glyph
        }

        return TTFFontData(
            glyphs: glyphs,
            familyName: nameInfo.fullName ?? nameInfo.familyName ?? "",
            ascender: scaled(ascenderUnits),
            descender: scaled(descenderUnits),
            underlinePosition: underlinePosition,
            underlineThickness: underlineThickness,
            boundingBox: .init(xMin: xMin, xMax: xMax, yMin: yMin, yMax: yMax),
            resolution: 1000,
            originalFontInformation: nameInfo.information,
        )
    }

    /// Parses TTF data through the untyped `Loader` entry point.
    open override func parse(_ data: Any) -> Any? {
        guard let data = data as? Data else { return nil }
        return try? parse(data)
    }

    private struct TTFNameInfo {
        var fullName: String?
        var familyName: String?
        var information: [String: String]
    }

    private func parseNameTable(_ table: [UInt8]) -> TTFNameInfo {
        guard table.count >= 6 else {
            return TTFNameInfo(fullName: nil, familyName: nil, information: [:])
        }
        var reader = TTFByteReader(table)
        guard let format = try? reader.readUInt16(), let count = try? reader.readUInt16(),
            let stringOffset = try? reader.readUInt16()
        else {
            return TTFNameInfo(fullName: nil, familyName: nil, information: [:])
        }
        _ = format
        let keys: [Int: String] = [
            0: "copyright", 1: "fontFamily", 2: "fontSubfamily", 3: "uniqueSubFamily",
            4: "fullName", 5: "version", 6: "postScriptName", 7: "trademark",
            8: "manufacturer", 9: "designer", 10: "description", 11: "vendorURL",
            12: "designerURL", 13: "license", 14: "licenseURL",
        ]
        var records: [(nameID: Int, language: Int, platform: Int, bytes: [UInt8])] = []
        for _ in 0..<Int(count) {
            guard let platform = try? reader.readUInt16(),
                let encoding = try? reader.readUInt16(),
                let language = try? reader.readUInt16(),
                let nameID = try? reader.readUInt16(),
                let length = try? reader.readUInt16(),
                let offset = try? reader.readUInt16()
            else { break }
            let start = Int(stringOffset) + Int(offset)
            guard start >= 0, start + Int(length) <= table.count else { continue }
            var storage = TTFByteReader(table, offset: start, end: start + Int(length))
            guard let bytes = try? storage.readBytes(Int(length)) else { continue }
            records.append((Int(nameID), Int(language), Int(platform), bytes))
            _ = encoding
        }
        func decode(_ record: (nameID: Int, language: Int, platform: Int, bytes: [UInt8])) -> String? {
            if record.platform == 0 || record.platform == 3 {
                var scalars = String.UnicodeScalarView()
                var index = 0
                while index + 1 < record.bytes.count {
                    let unit = (UInt16(record.bytes[index]) << 8) | UInt16(record.bytes[index + 1])
                    if let scalar = UnicodeScalar(unit) {
                        scalars.append(scalar)
                    }
                    index += 2
                }
                return String(scalars)
            }
            return String(bytes: record.bytes, encoding: .utf8)
        }
        var information: [String: String] = [:]
        for nameID in keys.keys.sorted() {
            guard let key = keys[nameID] else { continue }
            let matches = records.filter { $0.nameID == nameID }
            guard !matches.isEmpty else { continue }
            let english =
                matches.first { $0.platform == 3 && $0.language == 0x0409 }
                ?? matches.first { $0.platform == 1 && $0.language == 0 }
                ?? matches.first
            if let chosen = english, let value = decode(chosen) {
                information[key] = value
            }
        }
        return TTFNameInfo(
            fullName: information["fullName"],
            familyName: information["fontFamily"],
            information: information,
        )
    }

    private func parseCMap(_ table: [UInt8]) throws -> [Int: Int] {
        guard table.count >= 4 else { throw LoaderError("TTFLoader: Truncated \"cmap\" table.") }
        var reader = TTFByteReader(table)
        _ = try reader.readUInt16()
        let numTables = Int(try reader.readUInt16())
        struct CMapRecord {
            let platform: Int
            let encoding: Int
            let offset: Int
        }
        var records: [CMapRecord] = []
        for _ in 0..<numTables {
            let platform = Int(try reader.readUInt16())
            let encoding = Int(try reader.readUInt16())
            let offset = Int(try reader.readUInt32())
            records.append(CMapRecord(platform: platform, encoding: encoding, offset: offset))
        }
        func score(_ record: CMapRecord) -> Int {
            if record.platform == 3 && record.encoding == 10 { return 5 }
            if record.platform == 3 && record.encoding == 1 { return 4 }
            if record.platform == 0 { return 3 }
            if record.platform == 3 && record.encoding == 0 { return 2 }
            return 0
        }
        let sorted = records.sorted { score($0) > score($1) }
        for record in sorted where score(record) > 0 {
            guard record.offset >= 0, record.offset + 4 <= table.count else { continue }
            var subReader = TTFByteReader(table, offset: record.offset)
            guard let format = try? subReader.readUInt16() else { continue }
            if format == 4, let mapping = try? parseCMapFormat4(table, offset: record.offset), !mapping.isEmpty {
                return mapping
            }
            if format == 12, let mapping = try? parseCMapFormat12(table, offset: record.offset), !mapping.isEmpty {
                return mapping
            }
        }
        throw LoaderError("TTFLoader: No supported cmap subtable found.")
    }

    private func parseCMapFormat4(_ table: [UInt8], offset: Int) throws -> [Int: Int] {
        var reader = TTFByteReader(table, offset: offset)
        _ = try reader.readUInt16()
        let length = Int(try reader.readUInt16())
        let tableEnd = min(offset + length, table.count)
        guard length >= 14, offset + length <= table.count else {
            throw LoaderError("TTFLoader: Truncated format 4 cmap subtable.")
        }
        _ = try reader.readUInt16()
        let segCountX2 = Int(try reader.readUInt16())
        let segCount = segCountX2 / 2
        guard segCount > 0 else { throw LoaderError("TTFLoader: Invalid cmap segment count.") }
        _ = try reader.readUInt16()
        _ = try reader.readUInt16()
        _ = try reader.readUInt16()
        var endCodes: [Int] = []
        for _ in 0..<segCount { endCodes.append(Int(try reader.readUInt16())) }
        _ = try reader.readUInt16()
        var startCodes: [Int] = []
        for _ in 0..<segCount { startCodes.append(Int(try reader.readUInt16())) }
        var idDeltas: [Int] = []
        for _ in 0..<segCount { idDeltas.append(Int(try reader.readInt16())) }
        let idRangeOffsetStart = reader.offset
        var idRangeOffsets: [Int] = []
        for _ in 0..<segCount { idRangeOffsets.append(Int(try reader.readUInt16())) }

        var mapping: [Int: Int] = [:]
        for segment in 0..<segCount {
            let start = startCodes[segment]
            let end = endCodes[segment]
            guard start <= end, start != 0xFFFF else { continue }
            for code in start...end {
                guard code <= 0xFFFF else { continue }
                let glyph: Int
                if idRangeOffsets[segment] == 0 {
                    glyph = (code + idDeltas[segment]) & 0xFFFF
                } else {
                    let address = idRangeOffsetStart + segment * 2 + idRangeOffsets[segment] + (code - start) * 2
                    guard address + 2 <= tableEnd else { continue }
                    let raw = (UInt16(table[address]) << 8) | UInt16(table[address + 1])
                    if raw == 0 {
                        glyph = 0
                    } else {
                        glyph = (Int(raw) + idDeltas[segment]) & 0xFFFF
                    }
                }
                if glyph != 0 {
                    mapping[code] = glyph
                    if mapping.count > 500_000 {
                        throw LoaderError("TTFLoader: cmap contains too many mappings.")
                    }
                }
            }
        }
        return mapping
    }

    private func parseCMapFormat12(_ table: [UInt8], offset: Int) throws -> [Int: Int] {
        var reader = TTFByteReader(table, offset: offset)
        _ = try reader.readUInt16()
        _ = try reader.readUInt16()
        let length = Int(try reader.readUInt32())
        guard length >= 16, offset + length <= table.count else {
            throw LoaderError("TTFLoader: Truncated format 12 cmap subtable.")
        }
        _ = try reader.readUInt32()
        let numGroups = Int(try reader.readUInt32())
        guard numGroups >= 0, numGroups <= 100_000 else {
            throw LoaderError("TTFLoader: Invalid format 12 cmap group count.")
        }
        var mapping: [Int: Int] = [:]
        for _ in 0..<numGroups {
            let startChar = Int(try reader.readUInt32())
            let endChar = Int(try reader.readUInt32())
            let startGlyph = Int(try reader.readUInt32())
            guard startChar <= endChar, endChar <= 0x10FFFF else {
                throw LoaderError("TTFLoader: Invalid format 12 cmap group.")
            }
            for code in startChar...endChar {
                guard mapping.count <= 500_000 else {
                    throw LoaderError("TTFLoader: cmap contains too many mappings.")
                }
                mapping[code] = startGlyph + (code - startChar)
            }
        }
        return mapping
    }

    private func startLoad(
        _ url: String,
        onLoad: ((TTFFontData) -> Void)?,
        onProgress: ((Loader.Progress) -> Void)?,
        onError: ((Error) -> Void)?,
    ) {
        let fileLoader = FileLoader(manager)
        fileLoader.setPriority(priority)
        fileLoader.setCache(cache)
        fileLoader.setPath(path)
        fileLoader.setResponseType("arraybuffer")
        fileLoader.setRequestHeader(requestHeader)
        fileLoader.setWithCredentials(withCredentials)
        fileLoader.load(
            url,
            { payload in
                guard let data = payload as? Data else {
                    let error = LoaderError("TTFLoader: Expected binary TTF data for \"\(url)\".")
                    onError?(error)
                    self.manager.itemError(url)
                    return
                }
                do {
                    onLoad?(try self.parse(data))
                } catch {
                    onError?(error)
                    self.manager.itemError(url)
                }
            },
            onProgress,
            onError,
        )
    }
}
