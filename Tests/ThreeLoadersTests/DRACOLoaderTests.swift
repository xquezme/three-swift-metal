import CoreGraphics
import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeLoaders
import ThreeMath
import ThreeObjects

@MainActor
@Suite("DRACOLoader")
struct DRACOLoaderTests {
    private static func base64Data(_ text: String) -> Data {
        guard let data = Data(base64Encoded: text, options: .ignoreUnknownCharacters) else {
            fatalError("Invalid embedded Draco fixture")
        }
        return data
    }

    private static let edgeGridBase64 = """
            RFJBQ08CAgEBAAAAGSADIAMACu/T6lOt6lPVqhr/ARH/AsxC/wLMQv8CzEIE/wABAAAAAQAAAgAAAQAJAwAAAgEBCQMAAQMB
        AwkCAAICAQIJAwADAgEBAQEHgAiRH2kDaQM/3Avca2kDkQJFBLUB/x+RAkUE//vc////79zc3P/////////7tQEdzFQfOBWF
        YhM/h8Mqlq0qcjNC6axfMPNoLr3Rf4sAAAAA/wMAAAAAgL8AAIC/AACAvgAAAEAKBgMBAAkPXQ9dDwdJIQcI5kKMJ62J5Bjz
        GOgV+wSjil6BXjGPgV4Rz+Hgbj9/QUI7qgTvO7jHc9jPX5DQDv8AAAB/AAAAAQKaQQgFAQEACQPtEe0RCRcLkQKRAgh1ZCKl
        klt7T////j8sjBV6hwkKAi6IICgXAAAAAQJ4QQAAAAD/AAAAAAAAAAAAAAAAAABACAEBAQAJA9kjPQoPzQwhBQjcPjP/ERZP
        gP////4/oA+AFgKhEAAAkgAA0hBCBABQCgAAGwEAAAAA/wAAAAAAAAAAAAAAAAAAAAAAgD8I
        """

    private static let edgeSeamsBase64 = """
        RFJBQ08CAgEBAAAAIzADMAMAD1/XPlWtPlXVqj5VVa2qAf8BEf8CiUTvBV4dZKuC7wVeHWSrggT/AAEAAAABAQACAQABAAkD
        AAACAQEJAwABAwEDCQIAAgIBAgkDAAMCBAEBAA0XoQ59BfUVzQwDUQfVAQwh37+GWJEKWj9Clk8k+f/mI8n/CyuSAFgEAAAR
        JQmAqACADgBATIAARgAAfgC4AQD2ASAHAM4AoAIACAIAoBOAAJ0AAIEAwBkATAAAxkgCYB8AAMwGAPgFABAEAOAHgBsAcgDQ
        AQD4AQDQCQCATgAADQAgCAAQCBH/AiNBHqsGw/Con6eAAAAAAAAA/w8AAAAAgL8AAIC/4JR5vgAAAEAMBgMBAAkP+QodFAft
        IAmY775V22LRq4HpFeMS8RouTNJrmF/IX+BbvEPUaySPKm5BQXyxAp+53K6h/x7voV+vMaq4BQXx7xDF4lsIfKY6Bf8AAAB/
        AAAAAQJJQggFAQEACQPNDGkOaQY1A2kGmQmZCZkBEKH7q4UWiyCcSgeIUJr7n6KS/7I/TMApkxgCIga4VEFUREgGEP9iKBhK
        AwB2pID4oQgiyAhKliQAAAABAltCAAAAAP8AAAAAAAAAAAAAAAAAAEAIBAEBAAkDASjNBAs1A2kGmQkLqr+nvtV3y5/CX4GS
        /9LFf1XGAFYAEjABAKQABAQAPMAEgAYAjv/2kAH4oAQAAAGB8g8AALhAIAAa7APYyXgKgAOAlXAGVQPsyoIEQAPAhoAAAAAA
        /wAAAAAAAAAAAAAA/CRZPgAAgD8I
        """

    private static let pointCloudBase64 = """
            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
        AEKxNjkAAIA/CAAAAAAAAAAAAACAPwg=
        """

    private static let pointCloudIntsBase64 = """
            RFJBQ08CAwABAAA8AAAAAQUACQMAAAICBAABBAMDAAIEBQIAAwQBAgAEBg8AAAA8AAAAFhgU6bxW8++N98KE5gKoxdF/Asnn
        L7MF6VmrKbjOkicD51jTYSEkLjoMBkbmbbTqI02Rc6z41s6YMg9AG0wnKW0zJiyCXRqMu/rArK0WaGgpC/3kuOja2O9zIV1j
        oJ4/SwsGyjruqpWD/wKqQAEBAAEBAAEBAAEBAAEBAAEBAAEBAAEBAAEBAAEBAAEBAAEBAAEBAAEBAAEBAAEBAAEBAAEBAAEB
        AAEBAAEBAAEBAAEBAAEBAAEBAAEBAAEBAAEBAJwDAADk4cUHByTggNzf4R18MEcHAcAP/wBgfXgIaAEQcsL/sso/TSQK49XV
        Hoo6KlHC5cjP2P/wcDiNl0ewIgjxXRO6XnzR/ziDYyzTLQS5/1fG/KB4bdZAI4uRUS8VYHD4f7YF1r0UN8O/HKh8xEuvZh1L
        EPzIFTsChIlXw5od5eLZvwEjl+JsREgxqNUwUtiE+RcQo1+8wiUgerwLxxDs1f8WcGyLl0BjxAts19Sd3/Nft6nxeoAIAwx3
        oi92bOHr/2fD0yNBHz9PY8PTHPxVGFAov5LwKCv+a6MwhvCwOC8PIoj+ucc8rvj/kwb+Q/1LVmUDvGRTMKCF2GLghUAAADS2
        WilPOsnF//3QVAevKxuwFKcucwV4Vef/xQ6qKfr1K+D4XxL4P0SCXu/4zybTHl6iAgNMSA65L9P7p40UDi/wmwIfwFlQd7pC
        v0O7qsRr8fQYd0yGkpO5VfyXpdR/eKnmayMNzblBgPYu//rlugsv9K6FNIFHQX6XvOzfikK74ZVWM48t81hLuJ7D+//Sj1cm
        Mjg7LSf+5270qvAUBVGpRh/aNHKHxxT46xTDdq/BPCscsBwBIiSCwf4vFgoMvMhu1lIB8XmguVgo/S8K4A4AXT6wgApY3gvk
        BwE0MMAHEPjgANoDJL4MZA8R3Kc7/rHBQRdANrxWuIl5CAwrm1j+WWeEZQCdsSzB15ZyQAFc1PwGmB9Sf4yAJPffz0TAAwrA
        lH9QIIEJoCrpN6Q0RxmAB0wlQXE7S2PbFhn8G8EkQwAJaFGFrybqOwFoovITDYVQsm0WzOY/Ji5bOAwAkNUDEX3mPCIs/p8I
        DXYBmH+GsCGO2z4N6f6jRzOAHtFtSFEP4IGuRaD8oyBAuwD2xxZiwy/v1lfIpfuvBhGpAlbe4Yk/MzfZAyAZ01v6hCK0cKoG
        vP88jEoIgIMDhHnz2Kk6UYo6/TtMLxAA0j8wIA8OBrpTLAP+ENJBArKUWEJgsJx/GhjxDwn8hxDhDoDg4oEisoKUBwr9Y4UH
        BsD/lsEN5+iGZ71RnydjWgK45/0LPx9lCo4daP6DAwtEADXhnQGnJcytcLOYne4AXuw4h19I02gDEFvgH1SSMh7oqenKfwpC
        qgrAe7KLGLndZFqHa0z+zWKuGQAruY6iVxTyQAC0UPoJjrKIZXFme/cfFwt0BgAAEbtjAAAAAAAAJQD/4uCxCBihMO77d7FQ
        iQA4d/QVDoELRdEGKvc/FwAAAEAEAAAAAAAAADgAAAAAAgAAACAAABAUCQEGAAABAA0BB2AAACgAAFJBAAAAABQBAQAAAAA0
        AAwAAAAGoCGAQCAAAAAAACM4DL8iTk2/AACAvwAAQEAK7y7pCb+7Ac8PrgF/nQE=
        """

    private static var edgeGrid: Data { base64Data(edgeGridBase64) }
    private static var edgeSeams: Data { base64Data(edgeSeamsBase64) }
    private static var pointCloudMixed: Data { base64Data(pointCloudBase64) }
    private static var pointCloudInts: Data { base64Data(pointCloudIntsBase64) }

    private static func components(
        _ geometry: BufferGeometry,
        _ name: String,
        limit: Int? = nil,
    ) -> [CGFloat] {
        guard let attribute = geometry.getAttribute(name) as? BufferAttribute else {
            return []
        }
        let count = limit ?? attribute.count
        return (0..<count).flatMap { index in
            (0..<attribute.itemSize).map { component in
                attribute.getComponent(index, component)
            }
        }
    }

    private static func expectComponents(
        _ geometry: BufferGeometry,
        _ name: String,
        _ expected: [CGFloat],
        accuracy: CGFloat = 0.000001,
    ) {
        let actual = components(
            geometry,
            name,
            limit: expected.count / max(1, geometry.getAttribute(name)?.itemSize ?? 1),
        )
        #expect(actual.count == expected.count)
        for (index, pair) in zip(actual, expected).enumerated() {
            #expect(abs(pair.0 - pair.1) <= accuracy, "component \(index): \(pair.0) vs \(pair.1)")
        }
    }

    @Test("Instancing and configuration")
    func instancing() {
        let loader = DRACOLoader()
        #expect(loader.decoderPath == "")
        #expect(loader.workerLimit == 4)
        #expect(loader.decoderConfig.isEmpty)
        let base: Loader = loader
        #expect(base === loader)
        #expect(loader.setDecoderPath("/draco/") === loader)
        #expect(loader.decoderPath == "/draco/")
        loader.setDecoderConfig(["type": "js"])
        #expect(loader.decoderConfig["type"] as? String == "js")
        loader.setWorkerLimit(0)
        #expect(loader.workerLimit == 1)
        loader.preload()
        loader.dispose()
        #expect(loader.decoderConfig.isEmpty)
    }

    @Test("Invalid data reports invalidData")
    func invalidData() {
        let loader = DRACOLoader()
        do {
            _ = try loader.parse(Data([1, 2, 3]))
            Issue.record("Expected invalidData")
        } catch let error as DRACOLoaderError {
            guard case .invalidData = error else {
                Issue.record("Unexpected error \(error)")
                return
            }
        } catch {
            Issue.record("Unexpected error type \(error)")
        }
        do {
            _ = try loader.decodeDracoFile(Data())
            Issue.record("Expected invalidData")
        } catch let error as DRACOLoaderError {
            guard case .invalidData = error else {
                Issue.record("Unexpected error \(error)")
                return
            }
        } catch {
            Issue.record("Unexpected error type \(error)")
        }
        var received: Error?
        loader.parse(
            Data("not draco".utf8),
            onLoad: { _ in Issue.record("Unexpected geometry") },
            onError: { error in received = error },
        )
        if case .invalidData? = received as? DRACOLoaderError {
            // Expected.
        } else {
            Issue.record("Unexpected callback error \(String(describing: received))")
        }
        let base: Loader = loader
        #expect(base.parse(Data([1, 2, 3])) == nil)
        #expect((base.parse(Self.edgeGrid) as? BufferGeometry)?.getAttribute("position")?.count == 25)
        var header = Self.edgeGrid
        header[5] = 3
        do {
            _ = try loader.parse(header)
            Issue.record("Expected unsupported version error")
        } catch let error as DRACOLoaderError {
            guard case .invalidData = error else {
                Issue.record("Unexpected error \(error)")
                return
            }
        } catch {
            Issue.record("Unexpected error \(error)")
        }
        let truncated = Self.edgeGrid.prefix(80)
        do {
            _ = try loader.parse(Data(truncated))
            Issue.record("Expected truncated data error")
        } catch let error as DRACOLoaderError {
            guard case .invalidData = error else {
                Issue.record("Unexpected error \(error)")
                return
            }
        } catch {
            Issue.record("Unexpected truncated error \(error)")
        }
    }

    @Test("Sequential mesh exporter round-trip")
    func meshRoundTrip() async throws {
        let geometry = BufferGeometry()
        geometry.setAttribute(
            "position",
            Float32BufferAttribute([0, 0, 0, 1, 0, 0, 0, 1, 0.25], 3),
        )
        geometry.setAttribute(
            "normal",
            Float32BufferAttribute([0, 0, 1, 0, 0, 1, 0, 0, 1], 3),
        )
        geometry.setAttribute(
            "uv",
            Float32BufferAttribute([0, 0, 1, 0, 0, 1], 2),
        )
        geometry.setAttribute(
            "color",
            Float32BufferAttribute([0.5, 0.25, 1, 1, 0.5, 0.25, 0.1, 0.2, 0.3], 3),
        )
        geometry.setIndex([0, 1, 2])
        let mesh = Mesh(geometry)
        var options = DRACOExporter.Options()
        options.exportColor = true
        let data = try await DRACOExporter().parseAsync(mesh, options)
        let loaded = try DRACOLoader().parse(data)
        #expect(loaded.getAttribute("position")?.count == 3)
        #expect(loaded.getIndex()?.count == 3)
        #expect(loaded.getAttribute("normal")?.count == 3)
        #expect(loaded.getAttribute("uv")?.count == 3)
        #expect(loaded.getAttribute("color")?.count == 3)
        let index = loaded.getIndex()!
        #expect((0..<3).map { Int(index.getX($0)) } == [0, 1, 2])
        Self.expectComponents(loaded, "position", [0, 0, 0, 1, 0, 0, 0, 1, 0.25], accuracy: 0.001)
        Self.expectComponents(loaded, "normal", [0, 0, 1, 0, 0, 1, 0, 0, 1], accuracy: 0.03)
        Self.expectComponents(loaded, "uv", [0, 0, 1, 0, 0, 1], accuracy: 0.03)
        Self.expectComponents(loaded, "color", [0.5, 0.25, 1, 1, 0.5, 0.25, 0.1, 0.2, 0.3], accuracy: 0.05)

        let linear = try DRACOLoader().decodeDracoFile(data)
        #expect(linear.getAttribute("position")?.count == 3)
        #expect(linear.getAttribute("color")?.count == 3)
    }

    @Test("Sequential point cloud exporter round-trip")
    func pointCloudRoundTrip() async throws {
        let geometry = BufferGeometry()
        geometry.setAttribute(
            "position",
            Float32BufferAttribute([0, 0, 0, 1, 2, 3, -1, 0.5, 2], 3),
        )
        geometry.setAttribute(
            "color",
            Float32BufferAttribute([0.5, 0.25, 1, 1, 0.5, 0.25, 0.1, 0.2, 0.3], 3),
        )
        let points = Points(geometry)
        var options = DRACOExporter.Options()
        options.exportColor = true
        let data = try await DRACOExporter().parseAsync(points, options)
        let loaded = try DRACOLoader().parse(data)
        #expect(loaded.getIndex() == nil)
        #expect(loaded.getAttribute("position")?.count == 3)
        #expect(loaded.getAttribute("color")?.count == 3)
        Self.expectComponents(loaded, "position", [0, 0, 0, 1, 2, 3, -1, 0.5, 2], accuracy: 0.001)
        Self.expectComponents(loaded, "color", [0.5, 0.25, 1, 1, 0.5, 0.25, 0.1, 0.2, 0.3], accuracy: 0.01)
    }

    @Test("Edgebreaker mesh fixture decodes")
    func edgebreakerFixture() throws {
        let loaded = try DRACOLoader().decodeDracoFile(Self.edgeGrid)
        #expect(loaded.attributes.keys.sorted() == ["color", "normal", "position", "uv"])
        #expect(loaded.getAttribute("position")?.count == 25)
        #expect(loaded.getAttribute("normal")?.count == 25)
        #expect(loaded.getAttribute("uv")?.count == 25)
        #expect(loaded.getAttribute("color")?.count == 25)
        let index = try #require(loaded.getIndex())
        #expect(index.count == 96)
        let faces = (0..<index.count).map { Int(index.getX($0)) }
        #expect(Array(faces.prefix(12)) == [0, 1, 2, 2, 1, 3, 4, 3, 5, 3, 1, 5])
        #expect(Array(faces.suffix(6)) == [8, 9, 23, 9, 24, 23])
        Self.expectComponents(
            loaded,
            "position",
            [
                0.0009775161743164062, -0.4995112419128418, 0.17619746923446655,
                0.0009775161743164062, 0.0009775161743164062, 0.00024437904357910156,
            ],
        )
        Self.expectComponents(
            loaded,
            "normal",
            [
                0, 0.48109763860702515, 0.8766669631004333,
                0, 0.6192857623100281, 0.7851657271385193,
            ],
        )
        Self.expectComponents(
            loaded,
            "uv",
            [
                1.003921627998352, 0.501960813999176,
                1.003921627998352, 1.003921627998352,
                1.4980392456054688, 0.501960813999176,
            ],
        )
        Self.expectComponents(
            loaded,
            "color",
            [
                0.501960813999176, 0.250980406999588, 0.8549020290374756,
                0.501960813999176, 0.501960813999176, 0.501960813999176,
                0.7490196228027344, 0.250980406999588, 0.501960813999176,
            ],
        )
    }

    @Test("Edgebreaker attribute seams preserve duplicated positions")
    func edgebreakerSeams() throws {
        let loaded = try DRACOLoader().decodeDracoFile(Self.edgeSeams)
        #expect(loaded.getAttribute("position")?.count == 40)
        #expect(loaded.getIndex()?.count == 48 * 3)
        #expect(loaded.getAttribute("uv")?.count == 40)
        let position = try #require(loaded.getAttribute("position") as? BufferAttribute)
        let uv = try #require(loaded.getAttribute("uv") as? BufferAttribute)
        var uvValuesByPosition: [String: Set<String>] = [:]
        for point in 0..<position.count {
            let key = String(
                format: "%.3f/%.3f/%.3f",
                position.getComponent(point, 0),
                position.getComponent(point, 1),
                position.getComponent(point, 2),
            )
            let uvKey = String(
                format: "%.3f/%.3f",
                uv.getComponent(point, 0),
                uv.getComponent(point, 1),
            )
            uvValuesByPosition[key, default: []].insert(uvKey)
        }
        #expect(uvValuesByPosition.values.contains { $0.count > 1 })
        Self.expectComponents(
            loaded,
            "position",
            [
                -0.4285714030265808, -0.4998778700828552, 0.13819724321365356,
                -0.4285714030265808, 0.0002442598342895508, -2.0116567611694336e-05,
            ],
        )
        Self.expectComponents(
            loaded,
            "uv",
            [
                0.572549045085907, 0.501960813999176,
                0.572549045085907, 1.003921627998352,
                0.7686275243759155, 0.501960813999176,
            ],
        )
        Self.expectComponents(
            loaded,
            "color",
            [
                0.2862745225429535, 0.250980406999588, 0.623819887638092,
                0.2862745225429535, 0.501960813999176, 0.623819887638092,
            ],
        )
    }

    @Test("KD-tree point cloud fixture decodes")
    func kdTreePointCloud() throws {
        let loaded = try DRACOLoader().decodeDracoFile(Self.pointCloudMixed)
        #expect(loaded.getIndex() == nil)
        #expect(loaded.getAttribute("position")?.count == 120)
        #expect(loaded.getAttribute("normal")?.count == 120)
        #expect(loaded.getAttribute("color")?.count == 120)
        #expect(loaded.getAttribute("uv")?.count == 120)
        Self.expectComponents(
            loaded,
            "position",
            [
                0.5975492596626282, 0.2684755325317383, 0.37829911708831787,
                0.6366499066352844, 0.17267882823944092, 0.36070382595062256,
            ],
        )
        Self.expectComponents(
            loaded,
            "normal",
            [
                0.5980784296989441, 0.2718336582183838, 0.3803921937942505,
                0.6372941136360168, 0.16987287998199463, 0.3647059202194214,
            ],
        )
        Self.expectComponents(
            loaded,
            "color",
            [
                0.7059259414672852, 0.6901960968971252, 0.8315468430519104,
                0.6314161419868469, 0.6823529601097107, 0.9335076212882996,
            ],
        )
        Self.expectComponents(
            loaded,
            "uv",
            [
                0.6901960968971252, 0.8352941870689392,
                0.6823529601097107, 0.6666666865348816,
                0.7058823704719543, 0,
            ],
        )
    }

    @Test("KD-tree integer point cloud fixture decodes")
    func kdTreeIntegerPointCloud() throws {
        let loaded = try DRACOLoader().decodeDracoFile(Self.pointCloudInts)
        #expect(loaded.getIndex() == nil)
        #expect(
            loaded.attributes.keys.sorted() == [
                "color", "generic_2", "generic_3", "generic_4", "position",
            ]
        )
        #expect(loaded.getAttribute("position")?.count == 60)
        #expect(loaded.getAttribute("color")?.count == 60)
        Self.expectComponents(
            loaded,
            "position",
            [
                0.8540279269218445, -0.45299986004829407, 1.8973608016967773,
            ],
        )
        Self.expectComponents(
            loaded,
            "color",
            [
                29, 115, 31, 255, 39, 137, 77, 255,
            ],
        )
        Self.expectComponents(
            loaded,
            "generic_2",
            [
                135, -567, 15000, 245, -629, 15000,
            ],
        )
        Self.expectComponents(
            loaded,
            "generic_3",
            [
                -31, 101, 3, 87, -99, 129,
            ],
        )
        Self.expectComponents(
            loaded,
            "generic_4",
            [
                -46, -51, -32, -57, 53, -39,
            ],
        )
    }

    @Test("Geometry metadata is skipped")
    func metadataSkipping() throws {
        var data = Self.edgeGrid
        let metadata: [UInt8] = [
            1, 0,
            1, 1, 107, 1, 118, 0,
            1, 1, 103, 4, 116, 101, 115, 116, 1, 3, 115, 117, 98, 1, 1, 115, 1, 120, 0,
        ]
        data[10] |= 0x80
        data.insert(contentsOf: metadata, at: 11)
        let loaded = try DRACOLoader().decodeDracoFile(data)
        #expect(loaded.getAttribute("position")?.count == 25)
        #expect(loaded.getIndex()?.count == 96)
        Self.expectComponents(
            loaded,
            "position",
            [
                0.0009775161743164062, -0.4995112419128418, 0.17619746923446655,
            ],
        )
    }

    @Test("Load reads a Draco file")
    func loadReadable() async throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("ThreeSwiftDraco-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let file = directory.appendingPathComponent("grid.drc")
        try Self.edgeGrid.write(to: file)
        let loaded = try await DRACOLoader().loadAsync(file.path)
        #expect(loaded.getAttribute("position")?.count == 25)
        #expect(loaded.getIndex()?.count == 96)
    }

    @Test("Load reports missing files")
    func loadMissing() async throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("ThreeSwiftDraco-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let missing = directory.appendingPathComponent("missing.drc").path
        do {
            _ = try await DRACOLoader().loadAsync(missing)
            Issue.record("Expected missing file error")
        } catch is LoaderError {
            // Expected.
        } catch {
            Issue.record("Unexpected error \(error)")
        }
    }
}
