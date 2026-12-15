import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeLoaders
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeTextures

@MainActor
private func serializeObjectTree(_ object: Object3D) -> [String: Any] {
    var geometries: [[String: Any]] = []
    var materials: [[String: Any]] = []
    var texturesByUUID: [String: [String: Any]] = [:]
    var imagesByUUID: [String: [String: Any]] = [:]
    var geometryUUIDs = Set<String>()
    var materialUUIDs = Set<String>()

    func serializeGeometry(_ geometry: BufferGeometry) -> String {
        if !geometryUUIDs.contains(geometry.uuid) {
            geometryUUIDs.insert(geometry.uuid)
            var json = geometry.toJSON()
            json.removeValue(forKey: "metadata")
            geometries.append(json)
        }
        return geometry.uuid
    }

    func collectTextures(_ json: [String: Any]) {
        if let textures = json["textures"] as? [[String: Any]] {
            for texture in textures {
                guard let uuid = texture["uuid"] as? String, texturesByUUID[uuid] == nil else { continue }
                var copy = texture
                copy.removeValue(forKey: "metadata")
                texturesByUUID[uuid] = copy
            }
        }
        if let images = json["images"] as? [[String: Any]] {
            for image in images {
                guard let uuid = image["uuid"] as? String, imagesByUUID[uuid] == nil else { continue }
                var copy = image
                copy.removeValue(forKey: "metadata")
                imagesByUUID[uuid] = copy
            }
        }
    }

    func serializeMaterial(_ material: Material) -> String {
        if !materialUUIDs.contains(material.uuid) {
            materialUUIDs.insert(material.uuid)
            var json = material.toJSON()
            collectTextures(json)
            json.removeValue(forKey: "metadata")
            json.removeValue(forKey: "textures")
            json.removeValue(forKey: "images")
            materials.append(json)
        }
        return material.uuid
    }

    func serializeObject(_ object: Object3D) -> [String: Any] {
        let root = object.toJSON()
        var data = root["object"] as? [String: Any] ?? [:]

        if object.children.isEmpty {
            data.removeValue(forKey: "children")
        } else {
            data["children"] = object.children.map { serializeObject($0) }
        }

        if let mesh = object as? Mesh {
            data["geometry"] = serializeGeometry(mesh.geometry)
            if let array = mesh.materialArray, !array.isEmpty {
                data["material"] = array.map { serializeMaterial($0) }
            } else {
                data["material"] = serializeMaterial(mesh.material)
            }
            if let instanced = object as? InstancedMesh {
                data["count"] = instanced.count
                data["instanceMatrix"] = instanced.instanceMatrix.toJSON()
                if let color = instanced.instanceColor {
                    data["instanceColor"] = color.toJSON()
                }
            }
        } else if let line = object as? Line {
            data["geometry"] = serializeGeometry(line.geometry)
            if let array = line.materialArray, !array.isEmpty {
                data["material"] = array.map { serializeMaterial($0) }
            } else {
                data["material"] = serializeMaterial(line.material)
            }
        } else if let points = object as? Points {
            data["geometry"] = serializeGeometry(points.geometry)
            if let array = points.materialArray, !array.isEmpty {
                data["material"] = array.map { serializeMaterial($0) }
            } else {
                data["material"] = serializeMaterial(points.material)
            }
        } else if let sprite = object as? Sprite {
            data["material"] = serializeMaterial(sprite.material)
        }

        return data
    }

    let objectJSON = serializeObject(object)
    var result: [String: Any] = [
        "metadata": [
            "version": 4.7,
            "type": "Object",
            "generator": "Object3D.toJSON",
        ],
        "object": objectJSON,
    ]
    if !geometries.isEmpty { result["geometries"] = geometries }
    if !materials.isEmpty { result["materials"] = materials }
    if !texturesByUUID.isEmpty {
        result["textures"] = texturesByUUID.keys.sorted().compactMap { texturesByUUID[$0] }
    }
    if !imagesByUUID.isEmpty {
        result["images"] = imagesByUUID.keys.sorted().compactMap { imagesByUUID[$0] }
    }
    return result
}

@MainActor
@Suite("ObjectLoader")
struct ObjectLoaderTests {
    @Test("Extending")
    func extending() {
        let object = ObjectLoader()
        let base: Loader = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = ObjectLoader()
        #expect(object.priority == "auto")
        #expect(object.resourcePath == "")
    }

    @Test("parse (pivot)")
    func parsePivot() {
        let object = Object3D()
        object.position.set(1, 2, 3)
        object.rotation.set(0.3, -0.7, 1.2)
        object.scale.set(2, 3, 4)
        object.pivot = Vector3(1, -2, 3)
        object.updateMatrix()

        let loaded = ObjectLoader().parse(object.toJSON())
        #expect(loaded.pivot == object.pivot, "Pivot is restored")
        #expect(loaded.position.distanceTo(object.position) < 0.0001, "Position is restored")
    }

    @Test("parse (Sprite center)")
    func parseSpriteCenter() {
        let sprite = Sprite()
        sprite.center.set(0.5, 0)
        let loaded = ObjectLoader().parse(sprite.toJSON()) as? Sprite
        #expect(loaded?.center.x == 0.5)
        #expect(loaded?.center.y == 0)
    }

    @Test("parse scene toJSON")
    func parseSceneToJSON() async throws {
        let scene = Scene()
        scene.name = "main"
        scene.background = Color(0x102030)
        scene.fog = Fog(0xcccccc, 10, 15)
        scene.backgroundBlurriness = 0.5
        scene.backgroundIntensity = 2
        scene.backgroundRotation.set(1, 2, 3)
        scene.environmentIntensity = 0.25
        scene.environmentRotation.set(4, 5, 6)

        let json = scene.toJSON()
        let loaded = try await ObjectLoader().parseAsync(json)
        guard let loadedScene = loaded as? Scene else {
            Issue.record("Expected Scene")
            return
        }
        #expect(loadedScene.name == "main")
        #expect((loadedScene.fog as? Fog)?.color == Color(0xcccccc))
        #expect((loadedScene.fog as? Fog)?.near == 10)
        #expect((loadedScene.fog as? Fog)?.far == 15)
        #expect(loadedScene.backgroundBlurriness == 0.5)
        #expect(loadedScene.backgroundIntensity == 2)
        #expect(loadedScene.backgroundRotation.x == 1)
        #expect(loadedScene.backgroundRotation.y == 2)
        #expect(loadedScene.backgroundRotation.z == 3)
        #expect(loadedScene.environmentIntensity == 0.25)
    }

    @Test("parse camera toJSON")
    func parseCameraToJSON() async throws {
        let camera = PerspectiveCamera(60, 1.5, 0.1, 1000)
        camera.name = "camera"
        camera.position.set(1, 2, 3)
        camera.updateMatrix()
        let loaded = try await ObjectLoader().parseAsync(camera.toJSON())
        guard let loadedCamera = loaded as? PerspectiveCamera else {
            Issue.record("Expected PerspectiveCamera")
            return
        }
        #expect(loadedCamera.name == "camera")
        #expect(loadedCamera.fov == 60)
        #expect(loadedCamera.aspect == 1.5)
        #expect(loadedCamera.near == 0.1)
        #expect(loadedCamera.far == 1000)
        #expect(loadedCamera.position.distanceTo(camera.position) < 0.0001)
    }

    @Test("full round-trip")
    func fullRoundTrip() async throws {
        let scene = Scene()
        scene.name = "scene"
        scene.background = Color(0x336699)
        scene.fog = Fog(0xcccccc, 10, 15)
        scene.backgroundRotation.set(0.1, 0.2, 0.3)

        let texture = Texture()
        texture.name = "embedded-map"

        let standard = MeshStandardMaterial()
        standard.name = "standard"
        standard.color.setHex(0x00ff00)
        standard.roughness = 0.5
        standard.metalness = 0.25
        standard.transparent = true
        standard.opacity = 0.8
        standard.map = texture
        let basic = MeshBasicMaterial()
        basic.name = "basic"
        basic.color.setHex(0xff0000)
        let box = BoxGeometry(2, 3, 4)
        box.name = "box"
        let mesh = Mesh(box, [standard, basic])
        mesh.name = "mesh"
        mesh.position.set(1, 2, 3)
        mesh.castShadow = true
        mesh.updateMatrix()

        let lineGeometry = BufferGeometry()
        lineGeometry.setAttribute(
            "position",
            BufferAttribute(TypedArray([0, 0, 0, 1, 1, 1], kind: .float32), 3),
        )
        let lineMaterial = LineBasicMaterial(parameters: .init(color: 0x0000ff))
        let line = Line(lineGeometry, lineMaterial)
        line.name = "line"
        line.updateMatrix()

        let pointsGeometry = BufferGeometry()
        pointsGeometry.setAttribute(
            "position",
            BufferAttribute(TypedArray([0, 1, 2, 3, 4, 5], kind: .float32), 3),
        )
        let pointsMaterial = PointsMaterial(parameters: .init(color: 0x00ffff, size: 2))
        let points = Points(pointsGeometry, pointsMaterial)
        points.name = "points"
        points.updateMatrix()

        let camera = PerspectiveCamera(60, 1.5, 0.1, 1000)
        camera.name = "camera"
        camera.position.set(0, 5, 10)
        camera.updateMatrix()

        let target = Object3D()
        target.name = "target"
        let directional = DirectionalLight(0xffaa00, 2)
        directional.name = "sun"
        directional.position.set(3, 4, 5)
        directional.target = target
        directional.updateMatrix()

        let spot = SpotLight(0xffffff, 3, 100, 0.5, 0.25, 2)
        spot.name = "spot"
        spot.position.set(0, 8, 0)
        spot.updateMatrix()

        let sprite = Sprite(SpriteMaterial(parameters: .init(color: 0xffffff)))
        sprite.name = "sprite"
        sprite.center.set(0.5, 0)
        sprite.updateMatrix()

        scene.add(mesh, line, points, camera, directional, target, spot, sprite)

        var root = serializeObjectTree(scene)
        let imageUUID = "image-uuid"
        var textures = root["textures"] as? [[String: Any]] ?? []
        textures.removeAll { ($0["uuid"] as? String) == texture.uuid }
        textures.append([
            "uuid": texture.uuid,
            "image": imageUUID,
            "name": "embedded-map",
            "mapping": UVMapping.rawValue,
            "channel": 0,
            "offset": [0, 0],
            "repeat": [1, 1],
            "center": [0, 0],
            "rotation": 0,
            "wrap": [ClampToEdgeWrapping.rawValue, ClampToEdgeWrapping.rawValue],
            "format": RGBAFormat.rawValue,
            "type": UnsignedByteType.rawValue,
            "colorSpace": "srgb",
            "minFilter": LinearFilter.rawValue,
            "magFilter": LinearFilter.rawValue,
            "anisotropy": 1,
            "flipY": true,
            "generateMipmaps": true,
            "premultiplyAlpha": false,
            "unpackAlignment": 4,
            "normalized": false,
        ])
        root["textures"] = textures
        root["images"] = [
            [
                "uuid": imageUUID,
                "type": "Uint8Array",
                "data": [
                    255, 0, 0, 255,
                    0, 255, 0, 255,
                    0, 0, 255, 255,
                    255, 255, 0, 255,
                ],
                "width": 2,
                "height": 2,
            ]
        ]

        let loaded = try await ObjectLoader().parseAsync(root)
        guard let loadedScene = loaded as? Scene else {
            Issue.record("Expected Scene")
            return
        }
        #expect(loadedScene.name == "scene")
        #expect((loadedScene.fog as? Fog)?.near == 10)
        #expect((loadedScene.fog as? Fog)?.far == 15)

        let loadedMesh = loadedScene.getObjectByName("mesh") as? Mesh
        #expect(loadedMesh != nil)
        let loadedBox = loadedMesh?.geometry as? BoxGeometry
        #expect(loadedBox?.name == "box")
        #expect(loadedBox?.uuid == box.uuid)
        #expect(loadedBox?.parameters.width == 2)
        #expect(loadedBox?.parameters.height == 3)
        #expect(loadedBox?.parameters.depth == 4)
        #expect(loadedMesh?.materialArray?.count == 2)
        #expect(loadedMesh?.materialArray?[0] is MeshStandardMaterial)
        let loadedStandard = loadedMesh?.materialArray?[0] as? MeshStandardMaterial
        #expect(loadedStandard?.name == "standard")
        #expect(loadedStandard?.color == Color(0x00ff00))
        #expect(loadedStandard?.roughness == 0.5)
        #expect(loadedStandard?.metalness == 0.25)
        #expect(loadedStandard?.transparent == true)
        #expect(loadedStandard?.opacity == 0.8)
        #expect(loadedStandard?.map?.uuid == texture.uuid)
        #expect(loadedStandard?.map?.name == "embedded-map")
        if case .typedArray(let pixels, let width, let height, _)? = loadedStandard?.map?.image {
            #expect(width == 2)
            #expect(height == 2)
            #expect(pixels?.length == 16)
        } else {
            Issue.record("Expected an embedded data texture image")
        }
        let loadedBasic = loadedMesh?.materialArray?[1] as? MeshBasicMaterial
        #expect(loadedBasic?.name == "basic")
        #expect(loadedBasic?.color == Color(0xff0000))
        #expect(loadedMesh?.position.x == 1)
        #expect(loadedMesh?.position.y == 2)
        #expect(loadedMesh?.position.z == 3)
        #expect(loadedMesh?.castShadow == true)

        let loadedLine = loadedScene.getObjectByName("line") as? Line
        #expect(loadedLine != nil)
        #expect(loadedLine?.geometry.getAttribute("position")?.count == 2)
        #expect((loadedLine?.material as? LineBasicMaterial)?.color == Color(0x0000ff))

        let loadedPoints = loadedScene.getObjectByName("points") as? Points
        #expect(loadedPoints != nil)
        #expect(loadedPoints?.geometry.getAttribute("position")?.count == 2)
        #expect((loadedPoints?.material as? PointsMaterial)?.color == Color(0x00ffff))
        #expect((loadedPoints?.material as? PointsMaterial)?.size == 2)

        let loadedCamera = loadedScene.getObjectByName("camera") as? PerspectiveCamera
        #expect(loadedCamera?.fov == 60)
        #expect(loadedCamera?.aspect == 1.5)
        #expect(loadedCamera?.near == 0.1)
        #expect(loadedCamera?.far == 1000)

        let loadedSun = loadedScene.getObjectByName("sun") as? DirectionalLight
        #expect(loadedSun?.color == Color(0xffaa00))
        #expect(loadedSun?.intensity == 2)
        let loadedTarget = loadedScene.getObjectByName("target")
        #expect(loadedSun?.target === loadedTarget)

        let loadedSpot = loadedScene.getObjectByName("spot") as? SpotLight
        #expect(loadedSpot?.intensity == 3)
        #expect(loadedSpot?.distance == 100)
        #expect(loadedSpot?.angle == 0.5)
        #expect(loadedSpot?.penumbra == 0.25)
        #expect(loadedSpot?.decay == 2)

        let loadedSprite = loadedScene.getObjectByName("sprite") as? Sprite
        #expect(loadedSprite?.center.x == 0.5)
        #expect(loadedSprite?.center.y == 0)
    }

    @Test("load JSON file with image reference")
    func loadJSONFileWithImage() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let imageURL = try writeTestPNG(name: "image.png", in: directory, width: 3, height: 2)

        let material = MeshBasicMaterial()
        let texture = Texture()
        material.map = texture
        let json: [String: Any] = [
            "metadata": [
                "version": 4.7,
                "type": "Object",
                "generator": "Object3D.toJSON",
            ],
            "images": [
                [
                    "uuid": "image-uuid",
                    "url": "image.png",
                ]
            ],
            "textures": [
                [
                    "uuid": texture.uuid,
                    "image": "image-uuid",
                    "name": "loaded-map",
                ]
            ],
            "materials": [material.toJSON()],
            "geometries": [BufferGeometry().toJSON()],
            "object": [
                "uuid": "mesh-uuid",
                "type": "Mesh",
                "name": "mesh",
                "geometry": "geometry-uuid",
                "material": material.uuid,
            ],
        ]
        let jsonData = try JSONSerialization.data(withJSONObject: json)
        let jsonURL = try writeTemporaryFile(name: "scene.json", data: jsonData, in: directory)

        let loader = ObjectLoader()
        let loaded = try await loader.loadAsync(jsonURL.path) as? Object3D
        guard let mesh = loaded as? Mesh else {
            Issue.record("Expected Mesh")
            return
        }
        #expect(imageURL.lastPathComponent == "image.png")
        #expect(mesh.name == "mesh")
        #expect((mesh.material as? MeshBasicMaterial)?.map?.name == "loaded-map")
        let image = (mesh.material as? MeshBasicMaterial)?.map?.image
        if case .cgImage = image {
            let map = (mesh.material as? MeshBasicMaterial)?.map
            #expect(map?.width == 3)
            #expect(map?.height == 2)
        } else {
            Issue.record("Expected loaded image source")
        }
    }

    @Test("load errors")
    func loadErrors() async throws {
        let directory = try makeTemporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }

        let loader = ObjectLoader()
        await #expect(throws: LoaderError.self) {
            _ = try await loader.loadAsync("/missing/object.json")
        }

        let malformed = try writeTemporaryFile(name: "bad.json", data: Data("not json".utf8), in: directory)
        await #expect(throws: LoaderError.self) {
            _ = try await loader.loadAsync(malformed.path)
        }

        let geometryDocument: [String: Any] = [
            "metadata": [
                "version": 4.7,
                "type": "Geometry",
                "generator": "BufferGeometry.toJSON",
            ],
            "object": [:],
        ]
        let geometryData = try JSONSerialization.data(withJSONObject: geometryDocument)
        let geometryURL = try writeTemporaryFile(name: "geometry.json", data: geometryData, in: directory)
        await #expect(throws: LoaderError.self) {
            _ = try await loader.loadAsync(geometryURL.path)
        }
    }
}
