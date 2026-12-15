import CoreGraphics
import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeMath
import ThreeObjects

@testable import ThreeLoaders

@MainActor
@Suite("DRACOExporter")
struct DRACOExporterTests {
    private func triangleGeometry(
        includeNormals: Bool = true,
        includeUvs: Bool = true,
        includeColor: Bool = true,
    ) -> BufferGeometry {
        let geometry = BufferGeometry()
        geometry.setAttribute(
            "position",
            Float32BufferAttribute([0, 0, 0, 1, 0, 0, 0, 1, 0], 3),
        )
        if includeNormals {
            geometry.setAttribute(
                "normal",
                Float32BufferAttribute([0, 0, 1, 0, 0, 1, 0, 0, 1], 3),
            )
        }
        if includeUvs {
            geometry.setAttribute(
                "uv",
                Float32BufferAttribute([0, 0, 1, 0, 0, 1], 2),
            )
        }
        if includeColor {
            geometry.setAttribute(
                "color",
                Float32BufferAttribute([0.5, 0.25, 1, 1, 0.5, 0.25, 0.1, 0.2, 0.3], 3),
            )
        }
        geometry.setIndex([0, 1, 2])
        return geometry
    }

    private func pointGeometry() -> BufferGeometry {
        let geometry = BufferGeometry()
        geometry.setAttribute(
            "position",
            Float32BufferAttribute([0, 0, 0, 1, 2, 3, -1, 0.5, 2], 3),
        )
        geometry.setAttribute(
            "color",
            Float32BufferAttribute([0.5, 0.25, 1, 1, 0.5, 0.25, 0.1, 0.2, 0.3], 3),
        )
        return geometry
    }

    private func header(_ data: Data) -> [UInt8] {
        Array(data.prefix(11))
    }

    @Test("Constants match Three.js values")
    func constants() {
        #expect(DRACOExporter.MESH_EDGEBREAKER_ENCODING == 1)
        #expect(DRACOExporter.MESH_SEQUENTIAL_ENCODING == 0)
        #expect(DRACOExporter.POINT_CLOUD == 0)
        #expect(DRACOExporter.POINT_CLOUD_ENCODING == 0)
        #expect(DRACOExporter.TRIANGULAR_MESH == 1)
        #expect(DRACOExporter.INVALID == -1)
        #expect(DRACOExporter.POSITION == 0)
        #expect(DRACOExporter.NORMAL == 1)
        #expect(DRACOExporter.COLOR == 2)
        #expect(DRACOExporter.TEX_COORD == 3)
        #expect(DRACOExporter.GENERIC == 4)
    }

    @Test("Default options match Three.js defaults")
    func defaultOptions() {
        let options = DRACOExporter.Options()
        #expect(options.decodeSpeed == 5)
        #expect(options.encodeSpeed == 5)
        #expect(options.encoderMethod == DRACOExporter.MESH_EDGEBREAKER_ENCODING)
        #expect(options.quantization == [16, 8, 8, 8, 8])
        #expect(options.exportUvs)
        #expect(options.exportNormals)
        #expect(!options.exportColor)
    }

    @Test("Mesh export emits a sequential Draco mesh bitstream")
    func meshHeader() async throws {
        let mesh = Mesh(triangleGeometry())
        let data = try await DRACOExporter().parseAsync(mesh)
        #expect(data.count > 20)
        let bytes = [UInt8](data)
        #expect(Array(bytes.prefix(5)) == Array("DRACO".utf8))
        #expect(bytes[5] == 2)
        #expect(bytes[6] == 2)
        #expect(bytes[7] == DRACOExporter.TRIANGULAR_MESH)
        #expect(bytes[8] == DRACOExporter.MESH_SEQUENTIAL_ENCODING)
        #expect(bytes[9] == 0)
        #expect(bytes[10] == 0)
        #expect(header(data).count == 11)
    }

    @Test("Labeled parseAsync overload matches unlabeled overload")
    func labeledOverload() async throws {
        let mesh = Mesh(triangleGeometry())
        let exporter = DRACOExporter()
        let unlabeled = try await exporter.parseAsync(mesh)
        let labeled = try await exporter.parseAsync(object: mesh, options: DRACOExporter.Options())
        #expect(unlabeled == labeled)
    }

    @Test("Point cloud export emits a sequential Draco point cloud bitstream")
    func pointCloudHeader() async throws {
        let points = Points(pointGeometry())
        let data = try await DRACOExporter().parseAsync(points)
        let bytes = [UInt8](data)
        #expect(Array(bytes.prefix(5)) == Array("DRACO".utf8))
        #expect(bytes[5] == 2)
        #expect(bytes[6] == 3)
        #expect(bytes[7] == DRACOExporter.POINT_CLOUD)
        #expect(bytes[8] == DRACOExporter.MESH_SEQUENTIAL_ENCODING)
        #expect(bytes[9] == 0)
        #expect(bytes[10] == 0)
        let count =
            UInt32(bytes[11])
            | (UInt32(bytes[12]) << 8)
            | (UInt32(bytes[13]) << 16)
            | (UInt32(bytes[14]) << 24)
        #expect(count == 3)
    }

    @Test("Speed options change symbol coding")
    func speedOptions() async throws {
        let mesh = Mesh(triangleGeometry())
        let exporter = DRACOExporter()
        var fast = DRACOExporter.Options()
        fast.encodeSpeed = 10
        fast.decodeSpeed = 10
        var slow = DRACOExporter.Options()
        slow.encodeSpeed = 0
        slow.decodeSpeed = 0
        let fastData = try await exporter.parseAsync(mesh, fast)
        let slowData = try await exporter.parseAsync(mesh, slow)
        #expect(fastData != slowData)
        #expect(Array(fastData.prefix(5)) == Array("DRACO".utf8))
        #expect(Array(slowData.prefix(5)) == Array("DRACO".utf8))
    }

    @Test("Quantization option changes the output")
    func quantizationOption() async throws {
        let mesh = Mesh(triangleGeometry())
        let exporter = DRACOExporter()
        let defaults = try await exporter.parseAsync(mesh)
        var options = DRACOExporter.Options()
        options.quantization = [8, 8, 8, 8, 8]
        let reduced = try await exporter.parseAsync(mesh, options)
        #expect(defaults != reduced)
        #expect(Array(reduced.prefix(5)) == Array("DRACO".utf8))

        options.quantization = [20, 8, 8, 8, 8]
        let highPrecision = try await exporter.parseAsync(mesh, options)
        #expect(highPrecision != defaults)
        #expect(Array(highPrecision.prefix(5)) == Array("DRACO".utf8))
    }

    @Test("Attribute export toggles change the output")
    func attributeToggles() async throws {
        let mesh = Mesh(triangleGeometry())
        let exporter = DRACOExporter()

        let withNormals = try await exporter.parseAsync(mesh)
        var withoutNormals = DRACOExporter.Options()
        withoutNormals.exportNormals = false
        #expect(try await exporter.parseAsync(mesh, withoutNormals) != withNormals)

        var withoutUvs = DRACOExporter.Options()
        withoutUvs.exportUvs = false
        #expect(try await exporter.parseAsync(mesh, withoutUvs) != withNormals)

        var withColor = DRACOExporter.Options()
        withColor.exportColor = true
        let colored = try await exporter.parseAsync(mesh, withColor)
        #expect(colored != withNormals)

        var noAttributes = DRACOExporter.Options()
        noAttributes.exportNormals = false
        noAttributes.exportUvs = false
        let positionOnly = try await exporter.parseAsync(mesh, noAttributes)
        #expect(positionOnly != withNormals)
        #expect(positionOnly.count < withNormals.count)
    }

    @Test("Point cloud color export follows exportColor")
    func pointCloudColorToggle() async throws {
        let points = Points(pointGeometry())
        let exporter = DRACOExporter()
        let plain = try await exporter.parseAsync(points)
        var options = DRACOExporter.Options()
        options.exportColor = true
        let colored = try await exporter.parseAsync(points, options)
        #expect(colored != plain)
        var noColor = DRACOExporter.Options()
        noColor.exportNormals = false
        noColor.exportUvs = false
        #expect(try await exporter.parseAsync(points, noColor) == plain)
    }

    @Test("Vertex colors convert from working space to sRGB")
    func colorSRGBConversion() throws {
        let previousEnabled = ColorManagement.enabled
        ColorManagement.enabled = true
        defer { ColorManagement.enabled = previousEnabled }
        let values: [CGFloat] = [0.5, 0.25, 1]
        let attribute = Float32BufferAttribute(values, 3)
        let converted = DRACOExporter.vertexColorSRGBArray(attribute)
        var expected = Color()
        expected.r = values[0]
        expected.g = values[1]
        expected.b = values[2]
        ColorManagement.workingToColorSpace(&expected, SRGBColorSpace)
        #expect(converted.count == 3)
        #expect(converted[0] == expected.r)
        #expect(converted[1] == expected.g)
        #expect(converted[2] == expected.b)
        #expect(abs(converted[0] - values[0]) > 0.01)
        #expect(converted[1] > values[1])
        #expect(abs(converted[2] - 1) < 0.0001)
    }

    @Test("Vertex color conversion preserves alpha")
    func colorAlphaPreservation() throws {
        let previousEnabled = ColorManagement.enabled
        ColorManagement.enabled = true
        defer { ColorManagement.enabled = previousEnabled }
        let values: [CGFloat] = [0.5, 0.25, 0.5, 0.25]
        let attribute = Float32BufferAttribute(values, 4)
        let converted = DRACOExporter.vertexColorSRGBArray(attribute)
        #expect(converted.count == 4)
        #expect(converted[3] == 0.25)
        #expect(converted[0] > 0.5)
    }

    @Test("Colored mesh export uses the sRGB converted color attribute")
    func coloredMeshExport() async throws {
        let geometry = triangleGeometry()
        let mesh = Mesh(geometry)
        var options = DRACOExporter.Options()
        options.exportColor = true
        let data = try await DRACOExporter().parseAsync(mesh, options)
        #expect(Array(data.prefix(5)) == Array("DRACO".utf8))
        #expect(data.count > 20)
    }

    @Test("Unsupported object throws the Three.js error message")
    func unsupportedObject() async {
        let exporter = DRACOExporter()
        await #expect(throws: DRACOExporterError.unsupportedObject) {
            _ = try await exporter.parseAsync(Object3D())
        }
        #expect(DRACOExporterError.unsupportedObject.message == "THREE.DRACOExporter: Unsupported object type.")
    }

    @Test("Deprecated parse throws the replacement message")
    func deprecatedParse() {
        let exporter = DRACOExporter()
        #expect(throws: DRACOExporterError.deprecatedParse) {
            _ = try exporter.parse()
        }
        #expect(
            DRACOExporterError.deprecatedParse.message
                == "THREE.DRACOExporter: parse() has been replaced by parseAsync()."
        )
    }

    @Test("Unindexed geometry encodes triangle faces")
    func unindexedGeometry() async throws {
        let geometry = BufferGeometry()
        geometry.setAttribute(
            "position",
            Float32BufferAttribute([0, 0, 0, 1, 0, 0, 0, 1, 0], 3),
        )
        let mesh = Mesh(geometry)
        let data = try await DRACOExporter().parseAsync(mesh)
        #expect(Array(data.prefix(5)) == Array("DRACO".utf8))
        #expect(data.count > 20)
    }

    @Test("Quantized attributes disabled with zero bits encode raw floats")
    func zeroQuantizationBits() async throws {
        let mesh = Mesh(triangleGeometry())
        let exporter = DRACOExporter()
        let defaults = try await exporter.parseAsync(mesh)
        var options = DRACOExporter.Options()
        options.quantization = [0, 0, 0, 0, 0]
        let raw = try await exporter.parseAsync(mesh, options)
        #expect(raw != defaults)
        #expect(Array(raw.prefix(5)) == Array("DRACO".utf8))
    }
}
