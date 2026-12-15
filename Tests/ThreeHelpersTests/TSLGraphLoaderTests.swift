import Foundation
import Synchronization
import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMaterials
import ThreeMath
import ThreeNodes
import ThreeObjects

private let tslBasicGraphCode = """
    // Expected material: MeshBasicNodeMaterial
    function tslGraph(material) {
        const _node0 = time;
        const _node1 = normalWorld;
        const _node2 = color("#00a9ff");
        const _node3 = color("#ffffff");
        const _node4 = add(_node1, _node0);
        const _node5 = mx_fractal_noise_float(_node4, 3, 3, 0.4, 0.5);
        const _node6 = mix(_node2, _node3, _node5);
        const _node7 = add(_node5, 0.6);

        material.colorNode = _node6;
        material.opacityNode = _node7;
        material.transparent = true;
        material.depthWrite = true;

        const uniforms = {};

        return { uniforms };
    }
    """

private let tslPhongGraphCode = """
    // Expected material: MeshPhongNodeMaterial
    function tslGraph(material) {
        const _node0 = positionWorld;
        const _node1 = time;
        const _node2 = color("#29fcff");
        const _node3 = mul(_node0, 3.7);
        const _node4 = add(_node3, _node1);
        const _node5 = mx_worley_noise_float(_node4, 1);
        const _node6 = add(_node5, _node2);

        material.colorNode = _node6;
        material.opacityNode = float(1);

        const uniforms = {};

        return { uniforms };
    }
    """

private let tslPhysicalGraphCode = """
    // Expected material: MeshStandardNodeMaterial
    function tslGraph(material) {
        const _node0 = positionWorld;
        const _node1 = triNoise3D(_node0, 1, 0);

        material.colorNode = _node1;
        material.roughnessNode = float(1);
        material.metalnessNode = float(0);

        const uniforms = {};

        return { uniforms };
    }
    """

private let tslStandardGraphCode = """
    // Expected material: MeshStandardNodeMaterial
    function tslGraph(material) {
        const _node0 = normalWorld;
        const _node1 = positionWorld;
        const _node2 = color("#a4fb47");
        const _node3 = color("#044813");
        const _node4 = clamp(_node0.y, 0, 1);
        const _node5 = triNoise3D(_node1, 1, 0);
        const _node6 = mul(_node1, 66.7);
        const _node7 = mx_fractal_noise_float(_node6, 4, 2, 0.5, 0.5);
        const _node8 = clamp(_node7, 0, 1);
        const _node9 = mix(_node3, _node2, _node8);
        const _node10 = mix(_node5, _node9, _node4);

        material.colorNode = _node10;
        material.roughnessNode = float(1);
        material.metalnessNode = float(0);

        const uniforms = {};

        return { uniforms };
    }
    """

@MainActor
private let tslBasicImports: [[String: Any]] = [
    [
        "from": "three/tsl",
        "imports": [
            "add", "color", "float", "mix", "mx_fractal_noise_float",
            "normalWorld", "time", "vec3",
        ],
    ]
]

@MainActor
private let tslPhongImports: [[String: Any]] = [
    [
        "from": "three/tsl",
        "imports": [
            "add", "color", "float", "mul", "mx_worley_noise_float",
            "positionWorld", "time", "vec3",
        ],
    ]
]

@MainActor
private let tslPhysicalImports: [[String: Any]] = [
    [
        "from": "three/tsl",
        "imports": [
            "color", "float", "positionWorld", "triNoise3D", "vec3",
        ],
    ]
]

@MainActor
private let tslStandardImports: [[String: Any]] = [
    [
        "from": "three/tsl",
        "imports": [
            "clamp", "color", "float", "mix", "mul", "mx_fractal_noise_float",
            "normalWorld", "positionWorld", "triNoise3D", "vec3",
        ],
    ]
]

private func tslMaterialJSON(code: String, imports: [[String: Any]]) -> [String: Any] {
    ["code": code, "error": NSNull(), "imports": imports]
}

@MainActor
@Suite("TSLGraphLoader", .serialized)
struct TSLGraphLoaderTests {
    @Test("Parses a material graph, applies it to a scene mesh, and builds shader source")
    func parsesAndAppliesBasicGraph() throws {
        let loader = TSLGraphLoader()
        let function = try loader.parseMaterial(
            tslMaterialJSON(
                code: tslBasicGraphCode,
                imports: tslBasicImports,
            )
        )

        let material = MeshBasicNodeMaterial()
        material.depthWrite = false
        material.userData["graphId"] = "mat_4-basic"

        let mesh = Mesh(BoxGeometry(1, 1, 1), material)
        let scene = Scene()
        scene.add(mesh)

        let applier = TSLGraphLoaderApplier(tslGraphFns: ["mat_4-basic": function])
        let version = material.version
        applier.apply(scene)

        #expect(material.colorNode != nil)
        #expect(material.opacityNode != nil)
        #expect(material.transparent)
        #expect(material.depthWrite)
        #expect(material.version > version)

        let program = try material.buildShaderProgram(geometry: mesh.geometry)
        #expect(program.errors.isEmpty)
        #expect(program.source.contains("mx_fractal_noise_float"))
        #expect(program.source.contains("rotl32"))
    }

    @Test("Applies material graph assignments from the sample graph set")
    func parsesSampleMaterials() throws {
        let loader = TSLGraphLoader()
        let functions = try loader.parseMaterials([
            "mat_4-basic": tslMaterialJSON(code: tslBasicGraphCode, imports: tslBasicImports),
            "mat_3-phong": tslMaterialJSON(code: tslPhongGraphCode, imports: tslPhongImports),
            "mat_1-physical": tslMaterialJSON(code: tslPhysicalGraphCode, imports: tslPhysicalImports),
            "mat_2-standard": tslMaterialJSON(code: tslStandardGraphCode, imports: tslStandardImports),
        ])
        #expect(functions.count == 4)

        let standard = NodeMaterial()
        try #require(functions["mat_2-standard"] != nil)
        functions["mat_2-standard"]?(standard)
        #expect(standard.colorNode != nil)
        #expect(standard.userData["tslGraph.roughnessNode"] as? Node != nil)
        #expect(standard.userData["tslGraph.metalnessNode"] as? Node != nil)
        let standardProgram = try standard.buildShaderProgram(geometry: BoxGeometry(1, 1, 1))
        #expect(standardProgram.errors.isEmpty)
        #expect(standardProgram.source.contains("mx_fractal_noise_float"))
        #expect(standardProgram.source.contains("triNoise3D"))

        let physical = NodeMaterial()
        functions["mat_1-physical"]?(physical)
        #expect(physical.colorNode != nil)
        #expect(physical.userData["tslGraph.roughnessNode"] as? Node != nil)
        #expect(physical.userData["tslGraph.metalnessNode"] as? Node != nil)
        let physicalProgram = try physical.buildShaderProgram(geometry: BoxGeometry(1, 1, 1))
        #expect(physicalProgram.errors.isEmpty)
        #expect(physicalProgram.source.contains("triNoise3D"))

        let phong = NodeMaterial()
        functions["mat_3-phong"]?(phong)
        #expect(phong.colorNode != nil)
        #expect(phong.opacityNode != nil)
        let phongProgram = try phong.buildShaderProgram(geometry: BoxGeometry(1, 1, 1))
        #expect(phongProgram.errors.isEmpty)
        #expect(phongProgram.source.contains("mx_worley_noise_float"))

        let basic = MeshBasicNodeMaterial()
        functions["mat_4-basic"]?(basic)
        #expect(basic.transparent)
        #expect(basic.depthWrite)
    }

    @Test("Round-trips persistent graph and code storage")
    func storageRoundTrip() throws {
        let suiteName = "TSLGraphLoaderTests-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defaults.removePersistentDomain(forName: suiteName)
        let previous = TSLGraphLoader.storage
        TSLGraphLoader.storage = defaults
        defer {
            TSLGraphLoader.storage = previous
            defaults.removePersistentDomain(forName: suiteName)
        }

        #expect(TSLGraphLoader.hasGraphs == false)
        #expect(TSLGraphLoader.getGraph("missing") == nil)
        let emptyCodes = TSLGraphLoader.getCodes()
        #expect((emptyCodes["materials"] as? [String: Any])?.isEmpty == true)

        TSLGraphLoader.setGraph("g1", ["nodes": [["id": "n1"]], "label": "Graph 1"])
        #expect(defaults.string(forKey: "tsl-graph:g1") != nil)
        let storedGraph = TSLGraphLoader.getGraph("g1") as? [String: Any]
        #expect(storedGraph?["label"] as? String == "Graph 1")

        let document: [String: Any] = [
            "codes": [
                "materials": [
                    "mat_4-basic": tslMaterialJSON(code: tslBasicGraphCode, imports: tslBasicImports)
                ]
            ],
            "graphs": [
                "mat_4-basic": ["nodes": [], "edges": []]
            ],
        ]
        try TSLGraphLoader.setGraphs(document)
        #expect(TSLGraphLoader.hasGraphs)
        #expect(TSLGraphLoader.getGraph("mat_4-basic") != nil)
        #expect(TSLGraphLoader.getGraph("g1") == nil)
        #expect(defaults.string(forKey: "tsl-graph-code") != nil)
        let codes = TSLGraphLoader.getCodes()
        #expect((codes["materials"] as? [String: Any])?.count == 1)

        #expect(throws: TSLGraphLoaderError.self) {
            try TSLGraphLoader.setGraphs(["codes": [:]])
        }

        TSLGraphLoader.deleteGraph("mat_4-basic")
        #expect(TSLGraphLoader.getGraph("mat_4-basic") == nil)

        TSLGraphLoader.clearGraphs()
        #expect(TSLGraphLoader.hasGraphs == false)
        #expect(defaults.string(forKey: "tsl-graph-code") == nil)
        #expect(defaults.string(forKey: "tsl-graph:mat_4-basic") == nil)
    }

    @Test("Parses import documents and stores their graph data")
    func parsesImportDocument() throws {
        let suiteName = "TSLGraphLoaderTests-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defaults.removePersistentDomain(forName: suiteName)
        let previous = TSLGraphLoader.storage
        TSLGraphLoader.storage = defaults
        defer {
            TSLGraphLoader.storage = previous
            defaults.removePersistentDomain(forName: suiteName)
        }

        let document: [String: Any] = [
            "codes": [
                "materials": [
                    "mat_4-basic": tslMaterialJSON(code: tslBasicGraphCode, imports: tslBasicImports)
                ]
            ],
            "graphs": [
                "mat_4-basic": ["nodes": [], "edges": []]
            ],
        ]
        let loader = TSLGraphLoader()
        let applier = try loader.parse(document)
        #expect(applier.tslGraphFns["mat_4-basic"] != nil)
        #expect(TSLGraphLoader.hasGraphs)
        let graph = TSLGraphLoader.getGraph("mat_4-basic") as? [String: Any]
        #expect(graph != nil)

        let single = try loader.parse([
            "material": tslMaterialJSON(code: tslBasicGraphCode, imports: tslBasicImports)
        ])
        #expect(single.tslGraphFns["tslGraph"] != nil)
    }

    @Test("Reports unsupported functions and imports through ThreeCore logging")
    func unsupportedNamesLogErrors() throws {
        let received = Mutex<[String]>([])
        setConsoleFunction { method, message in
            received.withLock { $0.append("\(method): \(message)") }
        }
        defer { setConsoleFunction(nil) }

        let code = """
            function tslGraph(material) {
                const _node0 = mysteryNode(time);
                material.colorNode = _node0;
            }
            """
        let loader = TSLGraphLoader()
        do {
            _ = try loader.parseMaterial(["code": code, "imports": []])
            Issue.record("Expected parsing to fail.")
        } catch let error as TSLGraphLoaderError {
            #expect(error.message.contains("mysteryNode"))
        } catch {
            Issue.record("Unexpected error: \(error)")
        }
        let functionErrors = received.withLock { $0 }
        #expect(
            functionErrors.contains {
                $0.hasPrefix("error:") && $0.contains("Unsupported function mysteryNode")
            }
        )

        let imports: [[String: Any]] = [
            ["from": "three/tsl", "imports": ["add", "notARealImport"]],
            ["from": "three/nope", "imports": []],
        ]
        let parsed = try? loader.parseMaterial(["code": tslBasicGraphCode, "imports": imports])
        #expect(parsed != nil)
        let importErrors = received.withLock { $0 }
        #expect(
            importErrors.contains {
                $0.contains("TSLGraph: Import notARealImport not found in three/tsl.")
            }
        )
        #expect(
            importErrors.contains {
                $0.contains("TSLGraph: Library three/nope not found.")
            }
        )
    }

    @Test("Loads a graph JSON file asynchronously")
    func loadsFromFile() async throws {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("tsl-graph-\(UUID().uuidString).json")
        let document: [String: Any] = [
            "material": tslMaterialJSON(code: tslBasicGraphCode, imports: tslBasicImports)
        ]
        let data = try JSONSerialization.data(withJSONObject: document)
        try data.write(to: url)
        defer { try? FileManager.default.removeItem(at: url) }

        let loader = TSLGraphLoader()
        let applier = try await loader.loadAsync(url.path)
        let material = MeshBasicNodeMaterial()
        material.userData["graphId"] = "tslGraph"
        let mesh = Mesh(BoxGeometry(1, 1, 1), material)
        let scene = Scene()
        scene.add(mesh)
        applier.apply(scene)
        #expect(material.colorNode != nil)
        #expect(material.transparent)
        let program = try material.buildShaderProgram(geometry: mesh.geometry)
        #expect(program.errors.isEmpty)
    }
}
