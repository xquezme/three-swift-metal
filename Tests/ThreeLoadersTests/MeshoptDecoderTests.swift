import CoreGraphics
import Foundation
import Testing
import ThreeLoaders

@MainActor
@Suite("MeshoptDecoder")
struct MeshoptDecoderTests {
    private func literalVertexData(_ bytes: [UInt8], size: Int = 4) -> Data {
        var buffer: [UInt8] = [0xa1]
        buffer.append(contentsOf: [UInt8](repeating: 0xff, count: size / 4))
        buffer.append(contentsOf: bytes)
        let tailSize = size + size / 4
        let pad = max(0, 24 - tailSize)
        buffer.append(contentsOf: [UInt8](repeating: 0, count: pad))
        buffer.append(contentsOf: [UInt8](repeating: 0, count: size))
        buffer.append(contentsOf: [UInt8](repeating: 0, count: size / 4))
        return Data(buffer)
    }

    private func zigzagEncoded(_ bytes: [UInt8]) -> [UInt8] {
        bytes.map { byte in
            let signed = Int(Int8(bitPattern: byte))
            return UInt8(truncatingIfNeeded: (signed << 1) ^ (signed >> 31))
        }
    }

    @Test("Decodes vertex, index, and sequence buffers")
    func decodeBuffers() async throws {
        let decoder = MeshoptDecoder()
        #expect(decoder.supported)
        try await decoder.ready()
        var vertex: [UInt8] = []
        try decoder.decodeVertexBuffer(target: &vertex, count: 1, size: 4, source: literalVertexData([2, 4, 6, 8]))
        #expect(vertex == [1, 2, 3, 4])
        #expect(throws: MeshoptDecoderError.self) {
            var bad: [UInt8] = []
            try decoder.decodeVertexBuffer(target: &bad, count: 1, size: 4, source: Data([0]))
        }

        var indices: [UInt8] = []
        let indexSource = Data([0xe1, 0xfe, 0x00] + [UInt8](repeating: 0, count: 16))
        try decoder.decodeIndexBuffer(target: &indices, count: 3, size: 4, source: indexSource)
        #expect(indices == [0, 0, 0, 0, 1, 0, 0, 0, 2, 0, 0, 0])

        var sequence: [UInt8] = []
        let sequenceSource = Data([0xd1, 0x14, 0x08, 0, 0, 0, 0])
        try decoder.decodeIndexSequence(target: &sequence, count: 2, size: 4, source: sequenceSource)
        #expect(sequence == [5, 0, 0, 0, 7, 0, 0, 0])

        let gltf = try decoder.decodeGltfBuffer(
            count: 1,
            size: 4,
            source: literalVertexData([18, 16, 14, 12]),
            mode: "ATTRIBUTES",
        )
        #expect(gltf == [9, 8, 7, 6])
        #expect(throws: MeshoptDecoderError.unsupportedMode("OTHER")) {
            _ = try decoder.decodeGltfBuffer(count: 1, size: 4, source: Data(), mode: "OTHER")
        }
    }

    @Test("Applies vertex decode filters")
    func filters() throws {
        let decoder = MeshoptDecoder()
        var oct: [UInt8] = []
        try decoder.decodeVertexBuffer(
            target: &oct,
            count: 1,
            size: 4,
            source: literalVertexData([128, 128, 0, 0]),
            filter: "OCTAHEDRAL",
        )
        #expect(oct == [204, 204, 152, 0])
        #expect(throws: MeshoptDecoderError.self) {
            var bad: [UInt8] = []
            try decoder.decodeVertexBuffer(
                target: &bad,
                count: 1,
                size: 4,
                source: literalVertexData([0, 0, 0, 0]),
                filter: "QUATERNION",
            )
        }
        var quat: [UInt8] = []
        try decoder.decodeVertexBuffer(
            target: &quat,
            count: 1,
            size: 8,
            source: literalVertexData(zigzagEncoded([100, 0, 0, 0, 0, 0, 0, 1]), size: 8),
            filter: "QUATERNION",
        )
        #expect(quat == [34, 123, 242, 34, 0, 0, 0, 0])
        var exp: [UInt8] = []
        try decoder.decodeVertexBuffer(
            target: &exp,
            count: 1,
            size: 4,
            source: literalVertexData(zigzagEncoded([2, 0, 0, 127])),
            filter: "EXPONENTIAL",
        )
        #expect(exp == [0, 0, 128, 127])
        var color: [UInt8] = []
        try decoder.decodeVertexBuffer(
            target: &color,
            count: 1,
            size: 4,
            source: literalVertexData(zigzagEncoded([100, 10, 250, 200])),
            filter: "COLOR",
        )
        #expect(color == [116, 94, 96, 144])
    }

    private func hex(_ string: String) -> Data {
        let bytes = string.split(separator: " ").map { UInt8($0, radix: 16)! }
        return Data(bytes)
    }

    private func floatBytes(_ values: [CGFloat]) -> [UInt8] {
        var result: [UInt8] = []
        for value in values {
            let bits = value.floatBitPattern
            result.append(UInt8(bits & 0xff))
            result.append(UInt8((bits >> 8) & 0xff))
            result.append(UInt8((bits >> 16) & 0xff))
            result.append(UInt8((bits >> 24) & 0xff))
        }
        return result
    }

    private func uint32Bytes(_ values: [UInt32]) -> [UInt8] {
        var result: [UInt8] = []
        for value in values {
            result.append(UInt8(value & 0xff))
            result.append(UInt8((value >> 8) & 0xff))
            result.append(UInt8((value >> 16) & 0xff))
            result.append(UInt8((value >> 24) & 0xff))
        }
        return result
    }

    @Test("Matches meshoptimizer encoder output vectors")
    func encoderVectors() throws {
        let decoder = MeshoptDecoder()
        let vertexSource = hex(
            "a1 fa fa fa fa 00 40 c0 28 00 02 7f 82 00 40 3f 90 00 00 7f 80 00 80 00 50 00 fe 81 82 00 c0 40 ff 00 00 7f 7f 00 00 00 00 00 00 80 3f 00 00 00 40 00 00 40 40 00 00 80 40 00 00 01 00"
        )
        var vertex: [UInt8] = []
        try decoder.decodeVertexBuffer(target: &vertex, count: 4, size: 16, source: vertexSource)
        let expectedVertex = floatBytes([
            1, 2, 3, 4,
            5, 2.5, -1, 7,
            0, 0, 0, 0,
            9.25, 3.125, 10.5, -4,
        ])
        #expect(vertex == expectedVertex)

        let indexSource = hex("e1 f0 00 02 ff 21 02 00 76 87 56 67 78 a9 86 65 89 68 98 01 69 00 00")
        var indices: [UInt8] = []
        try decoder.decodeIndexBuffer(target: &indices, count: 12, size: 4, source: indexSource)
        let expectedDecodedIndices: [UInt32] = [0, 1, 2, 0, 2, 3, 0, 3, 1, 1, 2, 3]
        #expect(indices == uint32Bytes(expectedDecodedIndices))

        let sequenceSource = hex("d1 00 04 04 00 04 0a 0c 06 02 04 04 04 00 00 00 00")
        var sequence: [UInt8] = []
        try decoder.decodeIndexSequence(target: &sequence, count: 12, size: 4, source: sequenceSource)
        let sequenceIndices: [UInt32] = [0, 1, 2, 2, 3, 0, 3, 1, 0, 1, 2, 3]
        #expect(sequence == uint32Bytes(sequenceIndices))

        var u16Indices: [UInt8] = []
        try decoder.decodeIndexBuffer(target: &u16Indices, count: 12, size: 2, source: indexSource)
        #expect(
            u16Indices == uint32Bytes(expectedDecodedIndices).enumerated().filter { $0.offset % 4 < 2 }.map(\.element)
        )
    }
}
