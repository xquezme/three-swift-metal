import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMath
import ThreeObjects

/// Errors thrown while exporting Draco-compressed geometry.
///
/// ```js
/// try {
///   await exporter.parseAsync( object, options );
/// } catch ( error ) {
///   console.error( error.message );
/// }
/// ```
///
/// ```swift
/// do {
///     _ = try await exporter.parseAsync(object, options)
/// } catch {
///     print(error.localizedDescription)
/// }
/// ```
public enum DRACOExporterError: Error, LocalizedError, Sendable, Equatable {
    /// The object is not a mesh or a point cloud.
    case unsupportedObject
    /// The geometry cannot be encoded.
    case encodingFailed
    /// The deprecated synchronous entry point was called.
    case deprecatedParse

    /// The human-readable error message.
    public var message: String {
        switch self {
        case .unsupportedObject:
            return "THREE.DRACOExporter: Unsupported object type."
        case .encodingFailed:
            return "THREE.DRACOExporter: Draco encoding failed."
        case .deprecatedParse:
            return "THREE.DRACOExporter: parse() has been replaced by parseAsync()."
        }
    }

    /// The localized description of the error.
    public var errorDescription: String? {
        message
    }
}

/// An exporter to compress geometry with the Draco library.
///
/// Standalone files contain vertex positions, normals, tex coords, and colors.
/// They do not contain materials, textures, animation, or node hierarchies.
///
/// The native encoder writes sequential Draco bitstreams for triangular meshes
/// and point clouds. The `encoderMethod` option is accepted for parity, but the
/// bitstream declares sequential encoding because edgebreaker encoding is not
/// implemented. Attributes use quantization, delta prediction, and rANS symbol
/// coding. The speed options tune the symbol compression level.
///
/// ```js
/// const exporter = new DRACOExporter();
/// const data = await exporter.parseAsync( mesh, options );
/// ```
///
/// ```swift
/// let exporter = DRACOExporter()
/// let data = try await exporter.parseAsync(mesh, options)
/// ```
@MainActor
public final class DRACOExporter {
    /// Edgebreaker encoding identifier.
    ///
    /// The native encoder currently writes sequential bitstreams for both
    /// values. The bitstream header declares sequential encoding.
    nonisolated public static let MESH_EDGEBREAKER_ENCODING = 1

    /// Sequential encoding identifier.
    nonisolated public static let MESH_SEQUENTIAL_ENCODING = 0

    /// Point cloud geometry type identifier.
    nonisolated public static let POINT_CLOUD = 0

    /// Triangular mesh geometry type identifier.
    nonisolated public static let TRIANGULAR_MESH = 1

    /// Point cloud encoding identifier.
    ///
    /// This value equals `POINT_CLOUD`, and the sequential encoder uses it for
    /// point cloud bitstreams.
    nonisolated public static let POINT_CLOUD_ENCODING = 0

    /// Invalid attribute type identifier.
    nonisolated public static let INVALID = -1

    /// Position attribute identifier.
    nonisolated public static let POSITION = 0

    /// Normal attribute identifier.
    nonisolated public static let NORMAL = 1

    /// Color attribute identifier.
    nonisolated public static let COLOR = 2

    /// Texture coordinate attribute identifier.
    nonisolated public static let TEX_COORD = 3

    /// Generic attribute identifier.
    nonisolated public static let GENERIC = 4

    /// Export options of `DRACOExporter`.
    ///
    /// ```js
    /// const options = {
    ///   encodeSpeed: 5,
    ///   decodeSpeed: 5,
    ///   encoderMethod: DRACOExporter.MESH_EDGEBREAKER_ENCODING,
    ///   quantization: [ 16, 8, 8, 8, 8 ],
    ///   exportUvs: true,
    ///   exportNormals: true,
    ///   exportColor: false
    /// };
    /// ```
    ///
    /// ```swift
    /// var options = DRACOExporter.Options()
    /// options.quantization = [16, 8, 8, 8, 8]
    /// options.exportColor = true
    /// ```
    @ThreeMemberwiseInit
    public struct Options: Sendable, Equatable {
        /// Decode speed setting from 0 (slowest compression) to 10 (fast).
        ///
        /// The encoder uses the larger of the encode and decode speeds.
        @ThreeInit(default: 5)
        public var decodeSpeed: Int

        /// Encode speed setting from 0 (slowest compression) to 10 (fast).
        ///
        /// The encoder uses the larger of the encode and decode speeds.
        @ThreeInit(default: 5)
        public var encodeSpeed: Int

        /// Encoding method identifier.
        ///
        /// The native encoder writes sequential bitstreams for both method
        /// values.
        @ThreeInit(default: DRACOExporter.MESH_EDGEBREAKER_ENCODING)
        public var encoderMethod: Int

        /// Quantization bit counts in attribute type order.
        ///
        /// The order is position, normal, color, tex coord, generic. A missing
        /// entry or a value of zero encodes the float attribute without
        /// quantization.
        @ThreeInit(default: [16, 8, 8, 8, 8])
        public var quantization: [Int]

        /// Whether to export texture coordinates.
        @ThreeInit(default: true)
        public var exportUvs: Bool

        /// Whether to export normals.
        @ThreeInit(default: true)
        public var exportNormals: Bool

        /// Whether to export colors.
        @ThreeInit(default: false)
        public var exportColor: Bool
    }

    /// Creates a new Draco exporter.
    public init() {}

    /// Parses the given mesh or point cloud and generates the Draco output.
    ///
    /// ```js
    /// const exporter = new DRACOExporter();
    /// const data = await exporter.parseAsync( mesh, options );
    /// ```
    ///
    /// ```swift
    /// let exporter = DRACOExporter()
    /// let data = try await exporter.parseAsync(mesh, options)
    /// ```
    public func parseAsync(_ object: Object3D, _ options: Options = Options()) async throws -> Data {
        try encode(object, options)
    }

    /// Parses the given mesh or point cloud and generates the Draco output.
    ///
    /// ```js
    /// const exporter = new DRACOExporter();
    /// const data = await exporter.parseAsync( mesh, options );
    /// ```
    ///
    /// ```swift
    /// let exporter = DRACOExporter()
    /// let data = try await exporter.parseAsync(object: mesh, options: options)
    /// ```
    public func parseAsync(object: Object3D, options: Options = Options()) async throws -> Data {
        try encode(object, options)
    }

    /// Parses the given mesh or point cloud.
    ///
    /// This entry point is replaced by `parseAsync(_:_:)`.
    ///
    /// ```js
    /// const exporter = new DRACOExporter();
    /// const data = exporter.parse( mesh, options );
    /// ```
    ///
    /// ```swift
    /// let exporter = DRACOExporter()
    /// let data = try exporter.parse()
    /// ```
    @available(*, deprecated, message: "Use parseAsync(_:_:) instead.")
    public func parse() throws -> Data {
        throw DRACOExporterError.deprecatedParse
    }

    static func vertexColorSRGBArray(_ attribute: any GeometryAttribute) -> [CGFloat] {
        let count = attribute.count
        let itemSize = attribute.itemSize
        var array = [CGFloat](repeating: 0, count: count * itemSize)
        var color = Color()

        for index in 0..<count {
            color.r = attribute.getX(index)
            color.g = attribute.getY(index)
            color.b = attribute.getZ(index)
            ColorManagement.workingToColorSpace(&color, SRGBColorSpace)
            guard itemSize > 0 else {
                continue
            }
            let offset = index * itemSize
            if itemSize >= 1 {
                array[offset] = color.r
            }
            if itemSize >= 2 {
                array[offset + 1] = color.g
            }
            if itemSize >= 3 {
                array[offset + 2] = color.b
            }
            if itemSize == 4 {
                array[offset + 3] = attribute.getW(index)
            }
        }

        return array
    }

    private func encode(_ object: Object3D, _ options: Options) throws -> Data {
        if let mesh = object as? Mesh {
            return try encodeMesh(mesh, options: options)
        }
        if let points = object as? Points {
            return try encodePointCloud(points, options: options)
        }
        throw DRACOExporterError.unsupportedObject
    }

    private func encodeMesh(_ mesh: Mesh, options: Options) throws -> Data {
        let geometry = mesh.geometry
        guard let position = geometry.getAttribute("position"), position.count > 0 else {
            throw DRACOExporterError.encodingFailed
        }

        let pointCount = position.count
        var attributes: [PreparedAttribute] = []
        attributes.append(
            try prepareAttribute(
                type: DRACOExporter.POSITION,
                source: position,
                bits: quantizationBits(options, for: DRACOExporter.POSITION),
                pointCount: pointCount,
            )
        )

        if options.exportNormals, let normal = geometry.getAttribute("normal") {
            attributes.append(
                try prepareAttribute(
                    type: DRACOExporter.NORMAL,
                    source: normal,
                    bits: quantizationBits(options, for: DRACOExporter.NORMAL),
                    pointCount: pointCount,
                )
            )
        }
        if options.exportUvs, let uv = geometry.getAttribute("uv") {
            attributes.append(
                try prepareAttribute(
                    type: DRACOExporter.TEX_COORD,
                    source: uv,
                    bits: quantizationBits(options, for: DRACOExporter.TEX_COORD),
                    pointCount: pointCount,
                )
            )
        }
        if options.exportColor, let color = geometry.getAttribute("color") {
            attributes.append(
                try prepareAttribute(
                    type: DRACOExporter.COLOR,
                    source: color,
                    bits: quantizationBits(options, for: DRACOExporter.COLOR),
                    pointCount: pointCount,
                    colorSRGB: true,
                )
            )
        }

        var faceIndices: [Int] = []
        if let index = geometry.getIndex() {
            let numFaces = index.count / 3
            faceIndices.reserveCapacity(numFaces * 3)
            for i in 0..<(numFaces * 3) {
                let vertex = Int(index.getX(i))
                guard vertex >= 0, vertex < pointCount else {
                    throw DRACOExporterError.encodingFailed
                }
                faceIndices.append(vertex)
            }
        } else {
            let numFaces = pointCount / 3
            faceIndices.reserveCapacity(numFaces * 3)
            for i in 0..<(numFaces * 3) {
                faceIndices.append(i)
            }
        }

        var writer = DRACOByteWriter()
        writer.appendASCII("DRACO")
        writer.append(2)
        writer.append(2)
        writer.append(1)
        writer.append(0)
        writer.appendUInt16(0)

        writer.appendVarint(UInt32(faceIndices.count / 3))
        writer.appendVarint(UInt32(pointCount))
        writer.append(1)

        if pointCount < 256 {
            for value in faceIndices {
                writer.append(UInt8(truncatingIfNeeded: value))
            }
        } else if pointCount < (1 << 16) {
            for value in faceIndices {
                writer.appendUInt16(UInt16(truncatingIfNeeded: value))
            }
        } else if pointCount < (1 << 21) {
            for value in faceIndices {
                writer.appendVarint(UInt32(value))
            }
        } else {
            for value in faceIndices {
                writer.appendUInt32(UInt32(value))
            }
        }

        try writeAttributes(attributes, pointCount: pointCount, options: options, writer: &writer)
        return Data(writer.bytes)
    }

    private func encodePointCloud(_ points: Points, options: Options) throws -> Data {
        let geometry = points.geometry
        guard let position = geometry.getAttribute("position"), position.count > 0 else {
            throw DRACOExporterError.encodingFailed
        }

        let pointCount = position.count
        var attributes: [PreparedAttribute] = []
        attributes.append(
            try prepareAttribute(
                type: DRACOExporter.POSITION,
                source: position,
                bits: quantizationBits(options, for: DRACOExporter.POSITION),
                pointCount: pointCount,
            )
        )

        if options.exportColor, let color = geometry.getAttribute("color") {
            attributes.append(
                try prepareAttribute(
                    type: DRACOExporter.COLOR,
                    source: color,
                    bits: quantizationBits(options, for: DRACOExporter.COLOR),
                    pointCount: pointCount,
                    colorSRGB: true,
                )
            )
        }

        var writer = DRACOByteWriter()
        writer.appendASCII("DRACO")
        writer.append(2)
        writer.append(3)
        writer.append(0)
        writer.append(0)
        writer.appendUInt16(0)
        writer.appendInt32(Int32(pointCount))

        try writeAttributes(attributes, pointCount: pointCount, options: options, writer: &writer)
        return Data(writer.bytes)
    }

    private func quantizationBits(_ options: Options, for type: Int) -> Int {
        guard type >= 0, type < options.quantization.count else {
            return -1
        }
        return options.quantization[type]
    }

    private func prepareAttribute(
        type: Int,
        source: any GeometryAttribute,
        bits: Int,
        pointCount: Int,
        colorSRGB: Bool = false,
    ) throws -> PreparedAttribute {
        guard source.count == pointCount, source.itemSize > 0 else {
            throw DRACOExporterError.encodingFailed
        }

        let components = source.itemSize
        let values: [CGFloat]
        if colorSRGB {
            values = DRACOExporter.vertexColorSRGBArray(source)
        } else {
            values = DRACOFloatValues(source)
        }

        if bits <= 0 {
            return PreparedAttribute(
                type: type,
                components: components,
                kind: .generic,
                rawFloats: values,
            )
        }

        if type == DRACOExporter.NORMAL {
            guard components == 3, bits >= 2, bits <= 30 else {
                throw DRACOExporterError.encodingFailed
            }
            let portable = try DRACONormalEncoder.quantize(values, pointCount: pointCount, bits: bits)
            return PreparedAttribute(
                type: type,
                components: components,
                kind: .normal(portable: portable, bits: bits),
                rawFloats: nil,
            )
        }

        guard bits >= 1, bits <= 30 else {
            throw DRACOExporterError.encodingFailed
        }
        let quantization = try DRACOQuantizationTransform.compute(values: values, components: components, bits: bits)
        let portable = quantization.quantize(values: values, components: components, pointCount: pointCount)
        return PreparedAttribute(
            type: type,
            components: components,
            kind: .quantization(portable: portable, parameters: quantization),
            rawFloats: nil,
        )
    }

    private func writeAttributes(
        _ attributes: [PreparedAttribute],
        pointCount: Int,
        options: Options,
        writer: inout DRACOByteWriter,
    ) throws {
        let speed = max(options.encodeSpeed, options.decodeSpeed)
        let compressionLevel = (0...10).contains(speed) ? 10 - speed : 7
        writer.append(1)
        writer.appendVarint(UInt32(attributes.count))

        for (index, attribute) in attributes.enumerated() {
            writer.append(UInt8(attribute.type))
            writer.append(DRACODataType.float32)
            writer.append(UInt8(attribute.components))
            writer.append(0)
            writer.appendVarint(UInt32(index))
        }

        for attribute in attributes {
            writer.append(attribute.sequentialEncoderType)
        }

        for attribute in attributes {
            switch attribute.kind {
            case .generic:
                guard let rawFloats = attribute.rawFloats else {
                    throw DRACOExporterError.encodingFailed
                }
                for value in rawFloats {
                    writer.appendFloat(value)
                }
            case .quantization(let portable, _):
                let wrapped = try DRACOWrapTransform.encode(values: portable, components: attribute.components)
                writer.appendInt8(0)
                writer.appendInt8(1)
                writer.append(1)
                try DRACOSymbolEncoder.writeSymbols(
                    wrapped.symbols,
                    components: attribute.components,
                    compressionLevel: compressionLevel,
                    writer: &writer,
                )
                writer.appendInt32(wrapped.minValue)
                writer.appendInt32(wrapped.maxValue)
            case .normal(let portable, let bits):
                let maxQuantizedValue = Int32((UInt32(1) << UInt32(bits)) - 1)
                let centerValue = (maxQuantizedValue - 1) / 2
                let symbols = DRACONormalEncoder.canonicalizedSymbols(
                    values: portable,
                    pointCount: pointCount,
                    maxQuantizedValue: maxQuantizedValue,
                    centerValue: centerValue,
                )
                writer.appendInt8(0)
                writer.appendInt8(3)
                writer.append(1)
                try DRACOSymbolEncoder.writeSymbols(
                    symbols,
                    components: 2,
                    compressionLevel: compressionLevel,
                    writer: &writer,
                )
                writer.appendInt32(maxQuantizedValue)
                writer.appendInt32(centerValue)
            }
        }

        for attribute in attributes {
            switch attribute.kind {
            case .generic:
                break
            case .quantization(_, let parameters):
                for value in parameters.minValues {
                    writer.appendFloat(value)
                }
                writer.appendFloat(parameters.range)
                writer.append(UInt8(parameters.bits))
            case .normal(_, let bits):
                writer.append(UInt8(bits))
            }
        }
    }
}

private enum DRACODataType {
    static let float32: UInt8 = 9
}

@MainActor
private func DRACOFloatValues(_ attribute: any GeometryAttribute) -> [CGFloat] {
    let count = attribute.count
    let components = attribute.itemSize
    var values = [CGFloat](repeating: 0, count: count * components)
    for index in 0..<count {
        let offset = index * components
        for component in 0..<components {
            let value: CGFloat
            switch component {
            case 0:
                value = attribute.getX(index)
            case 1:
                value = attribute.getY(index)
            case 2:
                value = attribute.getZ(index)
            case 3:
                value = attribute.getW(index)
            default:
                value = attribute.array[offset + component]
            }
            values[offset + component] = value
        }
    }
    return values
}

private struct PreparedAttribute {
    enum Kind {
        case generic
        case quantization(portable: [Int32], parameters: DRACOQuantizationTransform)
        case normal(portable: [Int32], bits: Int)
    }

    let type: Int
    let components: Int
    let kind: Kind
    let rawFloats: [CGFloat]?

    var sequentialEncoderType: UInt8 {
        switch kind {
        case .generic:
            return 0
        case .quantization:
            return 2
        case .normal:
            return 3
        }
    }
}

private struct DRACOQuantizationTransform {
    let minValues: [CGFloat]
    let range: CGFloat
    let bits: Int

    static func compute(values: [CGFloat], components: Int, bits: Int) throws -> DRACOQuantizationTransform {
        guard components > 0, values.count >= components else {
            throw DRACOExporterError.encodingFailed
        }
        guard bits >= 1, bits <= 30 else {
            throw DRACOExporterError.encodingFailed
        }

        var minValues = [CGFloat](repeating: 0, count: components)
        var maxValues = [CGFloat](repeating: 0, count: components)
        for component in 0..<components {
            let value = values[component]
            guard value.isFinite else {
                throw DRACOExporterError.encodingFailed
            }
            minValues[component] = value
            maxValues[component] = value
        }

        for offset in stride(from: components, to: values.count, by: components) {
            for component in 0..<components {
                let value = values[offset + component]
                guard value.isFinite else {
                    throw DRACOExporterError.encodingFailed
                }
                if value < minValues[component] {
                    minValues[component] = value
                }
                if value > maxValues[component] {
                    maxValues[component] = value
                }
            }
        }

        var range: CGFloat = 0
        for component in 0..<components {
            let difference = maxValues[component] - minValues[component]
            guard difference.isFinite else {
                throw DRACOExporterError.encodingFailed
            }
            if difference > range {
                range = difference
            }
        }
        if range == 0 {
            range = 1
        }

        return DRACOQuantizationTransform(minValues: minValues, range: range, bits: bits)
    }

    func quantize(values: [CGFloat], components: Int, pointCount: Int) -> [Int32] {
        let maxQuantizedValue = CGFloat((UInt32(1) << UInt32(bits)) - 1)
        let inverseDelta = maxQuantizedValue / range
        var portable = [Int32](repeating: 0, count: pointCount * components)
        for point in 0..<pointCount {
            let sourceOffset = point * components
            for component in 0..<components {
                let value = values[sourceOffset + component] - minValues[component]
                let scaled = value * inverseDelta
                portable[sourceOffset + component] = Int32(floor(scaled + 0.5))
            }
        }
        return portable
    }
}

private enum DRACOWrapTransform {
    struct Encoded {
        let symbols: [UInt32]
        let minValue: Int32
        let maxValue: Int32
    }

    static func encode(values: [Int32], components: Int) throws -> Encoded {
        guard !values.isEmpty, components > 0, values.count % components == 0 else {
            throw DRACOExporterError.encodingFailed
        }

        var minValue = values[0]
        var maxValue = values[0]
        for value in values.dropFirst() {
            if value < minValue {
                minValue = value
            } else if value > maxValue {
                maxValue = value
            }
        }

        let difference = Int64(maxValue) - Int64(minValue)
        if difference < 0 || difference >= Int64(Int32.max) {
            throw DRACOExporterError.encodingFailed
        }

        let maxDifference = Int32(difference + 1)
        var maxCorrection = maxDifference / 2
        let minCorrection = -maxCorrection
        if maxDifference & 1 == 0 {
            maxCorrection -= 1
        }

        func correction(original: Int32, predicted: Int32) -> Int32 {
            let clampedPredicted = min(maxValue, max(minValue, predicted))
            var value = original &- clampedPredicted
            if value < minCorrection {
                value &+= maxDifference
            } else if value > maxCorrection {
                value &-= maxDifference
            }
            return value
        }

        let entryCount = values.count / components
        var symbols = [UInt32](repeating: 0, count: values.count)
        for entry in stride(from: entryCount - 1, through: 1, by: -1) {
            for component in 0..<components {
                let index = entry * components + component
                let previous = (entry - 1) * components + component
                let value = correction(original: values[index], predicted: values[previous])
                symbols[index] = symbol(for: value)
            }
        }
        for component in 0..<components {
            let value = correction(original: values[component], predicted: 0)
            symbols[component] = symbol(for: value)
        }

        return Encoded(symbols: symbols, minValue: minValue, maxValue: maxValue)
    }

    private static func symbol(for value: Int32) -> UInt32 {
        if value >= 0 {
            return UInt32(value) << 1
        }
        let magnitude = -(value + 1)
        return (UInt32(magnitude) << 1) | 1
    }
}

private enum DRACONormalEncoder {
    static func quantize(_ values: [CGFloat], pointCount: Int, bits: Int) throws -> [Int32] {
        guard bits >= 2, bits <= 30, values.count == pointCount * 3 else {
            throw DRACOExporterError.encodingFailed
        }

        let maxQuantizedValue = (Int32(1) << Int32(bits)) - 1
        let maxValue = maxQuantizedValue - 1
        let centerValue = maxValue / 2
        var portable = [Int32](repeating: 0, count: pointCount * 2)

        for point in 0..<pointCount {
            let x = Double(values[point * 3])
            let y = Double(values[point * 3 + 1])
            let z = Double(values[point * 3 + 2])
            guard x.isFinite, y.isFinite, z.isFinite else {
                throw DRACOExporterError.encodingFailed
            }

            let absSum = abs(x) + abs(y) + abs(z)
            var scaledX: Double
            var scaledY: Double
            var scaledZ: Double
            if absSum > 1e-6 {
                let scale = 1.0 / absSum
                scaledX = x * scale
                scaledY = y * scale
                scaledZ = z * scale
            } else {
                scaledX = 1
                scaledY = 0
                scaledZ = 0
            }

            var intVector = [
                Int32(floor(scaledX * Double(centerValue) + 0.5)),
                Int32(floor(scaledY * Double(centerValue) + 0.5)),
                0,
            ]
            intVector[2] = centerValue - abs(intVector[0]) - abs(intVector[1])
            if intVector[2] < 0 {
                if intVector[1] > 0 {
                    intVector[1] += intVector[2]
                } else {
                    intVector[1] -= intVector[2]
                }
                intVector[2] = 0
            }
            if scaledZ < 0 {
                intVector[2] = -intVector[2]
            }

            var s: Int32
            var t: Int32
            if intVector[0] >= 0 {
                s = intVector[1] + centerValue
                t = intVector[2] + centerValue
            } else {
                s = intVector[1] < 0 ? abs(intVector[2]) : (maxValue - abs(intVector[2]))
                t = intVector[2] < 0 ? abs(intVector[1]) : (maxValue - abs(intVector[1]))
            }

            canonicalize(&s, t: &t, maxValue: maxValue, centerValue: centerValue)
            portable[point * 2] = s
            portable[point * 2 + 1] = t
        }

        return portable
    }

    private static func canonicalize(_ s: inout Int32, t: inout Int32, maxValue: Int32, centerValue: Int32) {
        if (s == 0 && t == 0) || (s == 0 && t == maxValue) || (s == maxValue && t == 0) {
            s = maxValue
            t = maxValue
        } else if s == 0 && t > centerValue {
            t = centerValue - (t - centerValue)
        } else if s == maxValue && t < centerValue {
            t = centerValue + (centerValue - t)
        } else if t == maxValue && s < centerValue {
            s = centerValue + (centerValue - s)
        } else if t == 0 && s > centerValue {
            s = centerValue - (s - centerValue)
        }
    }

    static func canonicalizedSymbols(
        values: [Int32],
        pointCount: Int,
        maxQuantizedValue: Int32,
        centerValue: Int32,
    ) -> [UInt32] {
        var symbols = [UInt32](repeating: 0, count: pointCount * 2)
        guard pointCount > 0 else {
            return symbols
        }

        for point in stride(from: pointCount - 1, through: 1, by: -1) {
            let original = (values[point * 2], values[point * 2 + 1])
            let predicted = (values[(point - 1) * 2], values[(point - 1) * 2 + 1])
            let corr = correction(
                original: original,
                predicted: predicted,
                maxQuantizedValue: maxQuantizedValue,
                centerValue: centerValue,
            )
            symbols[point * 2] = UInt32(corr.0)
            symbols[point * 2 + 1] = UInt32(corr.1)
        }
        let first = correction(
            original: (values[0], values[1]),
            predicted: (0, 0),
            maxQuantizedValue: maxQuantizedValue,
            centerValue: centerValue,
        )
        symbols[0] = UInt32(first.0)
        symbols[1] = UInt32(first.1)
        return symbols
    }

    private static func correction(
        original: (Int32, Int32),
        predicted: (Int32, Int32),
        maxQuantizedValue: Int32,
        centerValue: Int32,
    ) -> (Int32, Int32) {
        var orig = (original.0 - centerValue, original.1 - centerValue)
        var pred = (predicted.0 - centerValue, predicted.1 - centerValue)

        if !isInDiamond(pred.0, pred.1, centerValue: centerValue) {
            invertDiamond(&orig.0, &orig.1, centerValue: centerValue)
            invertDiamond(&pred.0, &pred.1, centerValue: centerValue)
        }

        if !isInBottomLeft(pred.0, pred.1) {
            let rotationCount = rotationCount(pred.0, pred.1)
            orig = rotate(orig.0, orig.1, rotationCount)
            pred = rotate(pred.0, pred.1, rotationCount)
        }

        var corr = (orig.0 - pred.0, orig.1 - pred.1)
        corr.0 = makePositive(corr.0, maxQuantizedValue: maxQuantizedValue)
        corr.1 = makePositive(corr.1, maxQuantizedValue: maxQuantizedValue)
        return corr
    }

    private static func isInDiamond(_ s: Int32, _ t: Int32, centerValue: Int32) -> Bool {
        abs(s) + abs(t) <= centerValue
    }

    private static func invertDiamond(_ s: inout Int32, _ t: inout Int32, centerValue: Int32) {
        let signS: Int32
        let signT: Int32
        if s >= 0 && t >= 0 {
            signS = 1
            signT = 1
        } else if s <= 0 && t <= 0 {
            signS = -1
            signT = -1
        } else {
            signS = s > 0 ? 1 : -1
            signT = t > 0 ? 1 : -1
        }

        let cornerS = UInt32(bitPattern: signS * centerValue)
        let cornerT = UInt32(bitPattern: signT * centerValue)
        var us = UInt32(bitPattern: s)
        var ut = UInt32(bitPattern: t)
        us = us &+ us &- cornerS
        ut = ut &+ ut &- cornerT
        if signS * signT >= 0 {
            let temporary = us
            us = 0 &- ut
            ut = 0 &- temporary
        } else {
            swap(&us, &ut)
        }
        us = us &+ cornerS
        ut = ut &+ cornerT
        s = Int32(bitPattern: us)
        t = Int32(bitPattern: ut)
        s /= 2
        t /= 2
    }

    private static func isInBottomLeft(_ s: Int32, _ t: Int32) -> Bool {
        if s == 0 && t == 0 {
            return true
        }
        return s < 0 && t <= 0
    }

    private static func rotationCount(_ x: Int32, _ y: Int32) -> Int32 {
        if x == 0 {
            if y == 0 {
                return 0
            } else if y > 0 {
                return 3
            } else {
                return 1
            }
        } else if x > 0 {
            if y >= 0 {
                return 2
            } else {
                return 1
            }
        } else {
            if y <= 0 {
                return 0
            } else {
                return 3
            }
        }
    }

    private static func rotate(_ x: Int32, _ y: Int32, _ count: Int32) -> (Int32, Int32) {
        switch count {
        case 1:
            return (y, -x)
        case 2:
            return (-x, -y)
        case 3:
            return (-y, x)
        default:
            return (x, y)
        }
    }

    private static func makePositive(_ value: Int32, maxQuantizedValue: Int32) -> Int32 {
        value < 0 ? value + maxQuantizedValue : value
    }
}

private enum DRACOSymbolEncoder {
    static func writeSymbols(
        _ symbols: [UInt32],
        components: Int,
        compressionLevel: Int,
        writer: inout DRACOByteWriter,
    ) throws {
        guard !symbols.isEmpty, components > 0, symbols.count % components == 0 else {
            throw DRACOExporterError.encodingFailed
        }

        var maxSymbol: UInt32 = 0
        for symbol in symbols where symbol > maxSymbol {
            maxSymbol = symbol
        }
        let maxValueBitLength = dracoMostSignificantBit(max(1, maxSymbol)) + 1

        if maxValueBitLength > 18 {
            try writeTaggedSymbols(symbols, components: components, writer: &writer)
        } else {
            try writeRawSymbols(
                symbols,
                components: components,
                maxSymbol: maxSymbol,
                compressionLevel: compressionLevel,
                writer: &writer,
            )
        }
    }

    private static func writeRawSymbols(
        _ symbols: [UInt32],
        components: Int,
        maxSymbol: UInt32,
        compressionLevel: Int,
        writer: inout DRACOByteWriter,
    ) throws {
        var frequencies = [UInt64](repeating: 0, count: Int(maxSymbol) + 1)
        for symbol in symbols {
            frequencies[Int(symbol)] += 1
        }
        let numUniqueSymbols = frequencies.reduce(0) { $0 + ($1 > 0 ? 1 : 0) }
        let symbolBits = numUniqueSymbols > 0 ? dracoMostSignificantBit(UInt32(numUniqueSymbols)) : 0
        guard symbolBits + 1 <= 18 else {
            throw DRACOExporterError.encodingFailed
        }

        var bitLength = symbolBits + 1
        if compressionLevel < 4 {
            bitLength -= 2
        } else if compressionLevel < 6 {
            bitLength -= 1
        } else if compressionLevel > 9 {
            bitLength += 2
        } else if compressionLevel > 7 {
            bitLength += 1
        }
        bitLength = min(max(1, bitLength), 18)

        writer.append(1)
        writer.append(UInt8(bitLength))

        let precisionBits = dracoRansPrecisionBits(bitLength)
        let table = try DRACORansTable(frequencies: frequencies, precisionBits: precisionBits)
        table.write(to: &writer)
        let encoded = table.encode(symbolsToWrite: symbols.reversed())
        writer.appendVarint(UInt64(encoded.count))
        writer.append(encoded)
    }

    private static func writeTaggedSymbols(
        _ symbols: [UInt32],
        components: Int,
        writer: inout DRACOByteWriter,
    ) throws {
        let entryCount = symbols.count / components
        var bitLengths = [UInt32](repeating: 0, count: entryCount)
        var frequencies = [UInt64](repeating: 0, count: 33)

        for entry in 0..<entryCount {
            var maxComponent: UInt32 = 0
            for component in 0..<components {
                let value = symbols[entry * components + component]
                if value > maxComponent {
                    maxComponent = value
                }
            }
            let bitLength = dracoMostSignificantBit(maxComponent) + 1
            bitLengths[entry] = UInt32(bitLength)
            frequencies[bitLength] += 1
        }

        writer.append(0)
        let precisionBits = dracoRansPrecisionBits(5)
        let table = try DRACORansTable(frequencies: frequencies, precisionBits: precisionBits)
        table.write(to: &writer)
        let encodedTags = table.encode(symbolsToWrite: bitLengths.reversed())
        writer.appendVarint(UInt64(encodedTags.count))
        writer.append(encodedTags)

        var bitWriter = DRACOBitWriter()
        for entry in 0..<entryCount {
            let bitLength = Int(bitLengths[entry])
            for component in 0..<components {
                bitWriter.putBits(symbols[entry * components + component], count: bitLength)
            }
        }
        bitWriter.finish()
        writer.append(bitWriter.bytes)
    }
}

private struct DRACORansTable {
    let probabilities: [UInt32]
    let cumulative: [UInt32]
    let precisionBits: Int

    init(frequencies input: [UInt64], precisionBits: Int) throws {
        guard precisionBits >= 12, precisionBits <= 20 else {
            throw DRACOExporterError.encodingFailed
        }
        var lastValid = -1
        var totalFrequency: UInt64 = 0
        for index in 0..<input.count where input[index] > 0 {
            lastValid = index
            totalFrequency += input[index]
        }
        guard lastValid >= 0, totalFrequency > 0 else {
            throw DRACOExporterError.encodingFailed
        }

        let numSymbols = lastValid + 1
        let frequencies = Array(input.prefix(numSymbols))
        let precision = 1 << precisionBits
        var present: [Int] = []
        present.reserveCapacity(numSymbols)
        for index in 0..<numSymbols where frequencies[index] > 0 {
            present.append(index)
        }
        guard !present.isEmpty, present.count <= precision else {
            throw DRACOExporterError.encodingFailed
        }

        var probabilities = [UInt32](repeating: 0, count: numSymbols)
        for index in present {
            probabilities[index] = 1
        }

        let remaining = precision - present.count
        var fractional: [(Double, Int)] = []
        fractional.reserveCapacity(present.count)
        var extraSum = 0
        if remaining > 0 {
            for index in present {
                let exact = Double(frequencies[index]) * Double(remaining) / Double(totalFrequency)
                let extra = Int(floor(exact))
                probabilities[index] += UInt32(extra)
                extraSum += extra
                fractional.append((exact - Double(extra), index))
            }
        }

        var leftover = remaining - extraSum
        fractional.sort { $0.0 > $1.0 }
        var fractionalIndex = 0
        while leftover > 0 {
            let index = fractional[fractionalIndex % fractional.count].1
            probabilities[index] += 1
            leftover -= 1
            fractionalIndex += 1
        }

        var cumulative = [UInt32](repeating: 0, count: numSymbols)
        var total: UInt32 = 0
        for index in 0..<numSymbols {
            cumulative[index] = total
            total += probabilities[index]
        }
        guard total == UInt32(precision) else {
            throw DRACOExporterError.encodingFailed
        }

        self.probabilities = probabilities
        self.cumulative = cumulative
        self.precisionBits = precisionBits
    }

    func write(to writer: inout DRACOByteWriter) {
        writer.appendVarint(UInt32(probabilities.count))
        var index = 0
        while index < probabilities.count {
            let probability = probabilities[index]
            if probability == 0 {
                var offset = 0
                while offset < 63 {
                    let nextIndex = index + offset + 1
                    if nextIndex >= probabilities.count || probabilities[nextIndex] > 0 {
                        break
                    }
                    offset += 1
                }
                writer.append(UInt8((offset << 2) | 3))
                index += offset
            } else {
                var extraBytes = 0
                if probability >= (1 << 6) {
                    extraBytes += 1
                    if probability >= (1 << 14) {
                        extraBytes += 1
                    }
                }
                writer.append(UInt8(truncatingIfNeeded: (probability << 2) | UInt32(extraBytes & 3)))
                for byteIndex in 0..<extraBytes {
                    let shift = 8 * (byteIndex + 1) - 2
                    writer.append(UInt8(truncatingIfNeeded: probability >> UInt32(shift)))
                }
            }
            index += 1
        }
    }

    func encode(symbolsToWrite: ReversedCollection<[UInt32]>) -> [UInt8] {
        encode(Array(symbolsToWrite))
    }

    func encode(_ symbolsToWrite: [UInt32]) -> [UInt8] {
        let precision = UInt64(1) << UInt64(precisionBits)
        let base = precision * 4
        var state = base
        var bytes: [UInt8] = []

        for symbol in symbolsToWrite {
            let index = Int(symbol)
            let probability = UInt64(probabilities[index])
            let threshold = 4 * 256 * probability
            while state >= threshold {
                bytes.append(UInt8(truncatingIfNeeded: state & 0xff))
                state >>= 8
            }
            state = (state / probability) * precision + (state % probability) + UInt64(cumulative[index])
        }

        let finalState = state - base
        if finalState < (1 << 6) {
            bytes.append(UInt8(finalState))
        } else if finalState < (1 << 14) {
            let value = UInt32((1 << 14) | finalState)
            bytes.append(UInt8(truncatingIfNeeded: value))
            bytes.append(UInt8(truncatingIfNeeded: value >> 8))
        } else if finalState < (1 << 22) {
            let value = UInt32((2 << 22) | finalState)
            bytes.append(UInt8(truncatingIfNeeded: value))
            bytes.append(UInt8(truncatingIfNeeded: value >> 8))
            bytes.append(UInt8(truncatingIfNeeded: value >> 16))
        } else {
            let value = UInt32((3 << 30) | finalState)
            bytes.append(UInt8(truncatingIfNeeded: value))
            bytes.append(UInt8(truncatingIfNeeded: value >> 8))
            bytes.append(UInt8(truncatingIfNeeded: value >> 16))
            bytes.append(UInt8(truncatingIfNeeded: value >> 24))
        }
        return bytes
    }
}

private struct DRACOBitWriter {
    var bytes: [UInt8] = []
    private var current: UInt8 = 0
    private var bitOffset = 0

    mutating func putBits(_ value: UInt32, count: Int) {
        guard count > 0 else {
            return
        }
        for bit in 0..<count {
            let bitValue = UInt8((value >> UInt32(bit)) & 1)
            current |= bitValue << UInt8(bitOffset)
            bitOffset += 1
            if bitOffset == 8 {
                bytes.append(current)
                current = 0
                bitOffset = 0
            }
        }
    }

    mutating func finish() {
        if bitOffset > 0 {
            bytes.append(current)
            current = 0
            bitOffset = 0
        }
    }
}

private struct DRACOByteWriter {
    var bytes: [UInt8] = []

    mutating func append(_ value: UInt8) {
        bytes.append(value)
    }

    mutating func appendInt8(_ value: Int8) {
        bytes.append(UInt8(bitPattern: value))
    }

    mutating func appendASCII(_ string: String) {
        bytes.append(contentsOf: string.utf8)
    }

    mutating func appendUInt16(_ value: UInt16) {
        bytes.append(UInt8(truncatingIfNeeded: value))
        bytes.append(UInt8(truncatingIfNeeded: value >> 8))
    }

    mutating func appendUInt32(_ value: UInt32) {
        bytes.append(UInt8(truncatingIfNeeded: value))
        bytes.append(UInt8(truncatingIfNeeded: value >> 8))
        bytes.append(UInt8(truncatingIfNeeded: value >> 16))
        bytes.append(UInt8(truncatingIfNeeded: value >> 24))
    }

    mutating func appendInt32(_ value: Int32) {
        appendUInt32(UInt32(bitPattern: value))
    }

    mutating func appendFloat(_ value: CGFloat) {
        appendUInt32(value.floatBitPattern)
    }

    mutating func appendVarint(_ value: UInt32) {
        var remaining = value
        while remaining >= 0x80 {
            bytes.append(UInt8(truncatingIfNeeded: (remaining & 0x7f) | 0x80))
            remaining >>= 7
        }
        bytes.append(UInt8(truncatingIfNeeded: remaining))
    }

    mutating func appendVarint(_ value: UInt64) {
        var remaining = value
        while remaining >= 0x80 {
            bytes.append(UInt8(truncatingIfNeeded: (remaining & 0x7f) | 0x80))
            remaining >>= 7
        }
        bytes.append(UInt8(truncatingIfNeeded: remaining))
    }

    mutating func append(_ values: [UInt8]) {
        bytes.append(contentsOf: values)
    }
}

private func dracoMostSignificantBit(_ value: UInt32) -> Int {
    value == 0 ? 0 : 31 - value.leadingZeroBitCount
}

private func dracoRansPrecisionBits(_ symbolBitLength: Int) -> Int {
    let unclamped = (3 * symbolBitLength) / 2
    return min(20, max(12, unclamped))
}
