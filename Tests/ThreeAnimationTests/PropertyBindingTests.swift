import CoreGraphics
import Foundation
import Testing
import ThreeAnimation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("PropertyBinding")
struct PropertyBindingTests {
    @Test("Instancing")
    func instancing() {
        let geometry = BoxGeometry()
        let material = MeshBasicMaterial()
        let mesh = Mesh(geometry, material)
        let path = ".material.opacity"
        let parsedPath = PropertyBinding.ParsedPath(
            nodeName: "",
            objectName: "material",
            propertyName: "opacity",
        )

        let object = PropertyBinding(mesh, path)
        #expect(object.path == path)

        let objectAll = PropertyBinding(mesh, path, parsedPath)
        #expect(objectAll.parsedPath.objectName == "material")
        #expect(objectAll.node === mesh)
    }

    @Test("sanitizeNodeName")
    func sanitizeNodeName() {
        #expect(
            PropertyBinding.sanitizeNodeName("valid-name-123_") == "valid-name-123_",
            "Leaves valid name intact.",
        )
        #expect(
            PropertyBinding.sanitizeNodeName("急須") == "急須",
            "Leaves non-latin unicode characters intact.",
        )
        #expect(
            PropertyBinding.sanitizeNodeName("space separated name 123_ -") == "space_separated_name_123__-",
            "Replaces spaces with underscores.",
        )
        #expect(
            PropertyBinding.sanitizeNodeName("\"Mátyás\" %_* 😇") == "\"Mátyás\"_%_*_😇",
            "Allows various punctuation and symbols.",
        )
        #expect(
            PropertyBinding.sanitizeNodeName("/invalid: name ^123.[_]") == "invalid_name_^123_",
            "Strips reserved characters.",
        )
    }

    @Test("parseTrackName")
    func parseTrackName() throws {
        let paths: [(String, PropertyBinding.ParsedPath)] = [
            (".property", .init(propertyName: "property")),
            ("nodeName.property", .init(nodeName: "nodeName", propertyName: "property")),
            ("a.property", .init(nodeName: "a", propertyName: "property")),
            ("no.de.Name.property", .init(nodeName: "no.de.Name", propertyName: "property")),
            ("no.d-e.Name.property", .init(nodeName: "no.d-e.Name", propertyName: "property")),
            (
                "nodeName.property[accessor]",
                .init(nodeName: "nodeName", propertyName: "property", propertyIndex: "accessor"),
            ),
            (
                "nodeName.material.property[accessor]",
                .init(
                    nodeName: "nodeName",
                    objectName: "material",
                    propertyName: "property",
                    propertyIndex: "accessor",
                ),
            ),
            (
                "no.de.Name.material.property",
                .init(nodeName: "no.de.Name", objectName: "material", propertyName: "property"),
            ),
            (
                "no.de.Name.material[materialIndex].property",
                .init(
                    nodeName: "no.de.Name",
                    objectName: "material",
                    objectIndex: "materialIndex",
                    propertyName: "property",
                ),
            ),
            (
                "uuid.property[accessor]",
                .init(nodeName: "uuid", propertyName: "property", propertyIndex: "accessor"),
            ),
            (
                "uuid.objectName[objectIndex].propertyName[propertyIndex]",
                .init(
                    nodeName: "uuid",
                    objectName: "objectName",
                    objectIndex: "objectIndex",
                    propertyName: "propertyName",
                    propertyIndex: "propertyIndex",
                ),
            ),
            ("parentName/nodeName.property", .init(nodeName: "nodeName", propertyName: "property")),
            ("parentName/no.de.Name.property", .init(nodeName: "no.de.Name", propertyName: "property")),
            (
                "parentName/parentName/nodeName.property[index]",
                .init(nodeName: "nodeName", propertyName: "property", propertyIndex: "index"),
            ),
            (
                ".bone[Armature.DEF_cog].position",
                .init(
                    objectName: "bone",
                    objectIndex: "Armature.DEF_cog",
                    propertyName: "position",
                ),
            ),
            (
                "scene:helium_balloon_model:helium_balloon_model.position",
                .init(nodeName: "helium_balloon_model", propertyName: "position"),
            ),
            ("急須.材料[零]", .init(nodeName: "急須", propertyName: "材料", propertyIndex: "零")),
            ("📦.🎨[🔴]", .init(nodeName: "📦", propertyName: "🎨", propertyIndex: "🔴")),
        ]

        for (path, expected) in paths {
            let parsed = try PropertyBinding.parseTrackName(path)
            #expect(parsed == expected, "Parses track name: \(path)")
        }
    }

    @Test("parseTrackName errors")
    func parseTrackNameErrors() {
        #expect(throws: AnimationError.self) {
            _ = try PropertyBinding.parseTrackName("not a valid path!")
        }
    }

    @Test("setValue")
    func setValue() {
        for path in [".material.opacity", ".material[opacity]"] {
            let originalValue: CGFloat = 0
            let expectedValue: CGFloat = 1

            let geometry = BoxGeometry()
            let material = MeshBasicMaterial()
            material.opacity = originalValue
            let mesh = Mesh(geometry, material)

            let binding = PropertyBinding(mesh, path, nil)
            binding.bind()

            #expect(
                material.opacity == originalValue,
                "Sets property of material with \"\(path)\" (pre-setValue)",
            )

            binding.setValue([expectedValue], 0)
            #expect(
                material.opacity == expectedValue,
                "Sets property of material with \"\(path)\" (post-setValue)",
            )
        }
    }

    @Test("object vector and component bindings")
    func objectVectorBindings() {
        let root = Object3D()

        let positionBinding = PropertyBinding(root, ".position")
        positionBinding.bind()
        #expect(positionBinding.bindingType == .hasFromToArray)
        positionBinding.setValue([1, 2, 3], 0)
        expectAnimationClose(root.position, Vector3(1, 2, 3))
        #expect(root.matrixWorldNeedsUpdate)
        var buffer = [CGFloat](repeating: 0, count: 3)
        root.position.set(4, 5, 6)
        positionBinding.getValue(&buffer, 0)
        #expect(buffer == [4, 5, 6])

        let positionX = PropertyBinding(root, ".position[x]")
        positionX.bind()
        #expect(positionX.bindingType == .arrayElement)
        positionX.setValue([10], 0)
        #expect(root.position.x == 10)
        positionX.getValue(&buffer, 0)
        #expect(buffer[0] == 10)

        let scaleZ = PropertyBinding(root, ".scale[z]")
        scaleZ.bind()
        scaleZ.setValue([7], 0)
        #expect(root.scale.z == 7)

        let scaleBinding = PropertyBinding(root, ".scale")
        scaleBinding.bind()
        scaleBinding.setValue([2, 3, 4], 0)
        expectAnimationClose(root.scale, Vector3(2, 3, 4))
    }

    @Test("rotation and quaternion bindings")
    func rotationBindings() {
        let root = Object3D()

        let rotationX = PropertyBinding(root, ".rotation[x]")
        rotationX.bind()
        rotationX.setValue([CGFloat.pi / 2], 0)
        expectAnimationClose(root.rotation.x, CGFloat.pi / 2)
        expectAnimationClose(root.quaternion.x, sin(CGFloat.pi / 4))
        expectAnimationClose(root.quaternion.w, cos(CGFloat.pi / 4))

        let rotation = PropertyBinding(root, ".rotation")
        rotation.bind()
        rotation.setValue([0, CGFloat.pi / 2, 0], 0)
        expectAnimationClose(root.rotation.y, CGFloat.pi / 2)
        expectAnimationClose(root.quaternion.y, sin(CGFloat.pi / 4))

        let quaternion = PropertyBinding(root, ".quaternion")
        quaternion.bind()
        #expect(quaternion.bindingType == .hasFromToArray)
        quaternion.setValue([0, 0, 0, 1], 0)
        expectAnimationClose(root.quaternion.x, 0)
        expectAnimationClose(root.quaternion.w, 1)
        expectAnimationClose(root.rotation.y, 0)

        let quaternionY = PropertyBinding(root, ".quaternion[y]")
        quaternionY.bind()
        quaternionY.setValue([0.5], 0)
        #expect(root.quaternion.y == 0.5)
    }

    @Test("object scalar and boolean bindings")
    func objectScalarBindings() {
        let root = Object3D()

        let visible = PropertyBinding(root, ".visible")
        visible.bind()
        #expect(visible.bindingType == .direct)
        var buffer = [CGFloat](repeating: 0, count: 1)
        visible.getValue(&buffer, 0)
        #expect(buffer == [1])
        visible.setValue([0], 0)
        #expect(root.visible == false)

        let castShadow = PropertyBinding(root, ".castShadow")
        castShadow.bind()
        castShadow.setValue([1], 0)
        #expect(root.castShadow == true)

        let renderOrder = PropertyBinding(root, ".renderOrder")
        renderOrder.bind()
        renderOrder.setValue([5], 0)
        #expect(root.renderOrder == 5)
        renderOrder.getValue(&buffer, 0)
        #expect(buffer[0] == 5)
    }

    @Test("material scalar boolean and color bindings")
    func materialBindings() {
        let material = MeshStandardMaterial()
        let mesh = Mesh(BoxGeometry(), material)

        let roughness = PropertyBinding(mesh, ".material.roughness")
        roughness.bind()
        #expect(roughness.targetObject === material)
        let versionBefore = material.version
        roughness.setValue([0.25], 0)
        #expect(material.roughness == 0.25)
        #expect(material.version > versionBefore)
        var buffer = [CGFloat](repeating: 0, count: 1)
        roughness.getValue(&buffer, 0)
        #expect(buffer[0] == 0.25)

        let transparent = PropertyBinding(mesh, ".material.transparent")
        transparent.bind()
        transparent.setValue([1], 0)
        #expect(material.transparent == true)

        let color = PropertyBinding(mesh, ".material.color")
        color.bind()
        #expect(color.bindingType == .hasFromToArray)
        color.setValue([0, 0.5, 1], 0)
        expectAnimationClose(material.color.r, 0, tolerance: 1e-3)
        expectAnimationClose(material.color.g, 0.5, tolerance: 1e-2)
        expectAnimationClose(material.color.b, 1, tolerance: 1e-3)
        var colorBuffer = [CGFloat](repeating: 0, count: 3)
        color.getValue(&colorBuffer, 0)
        expectAnimationClose(colorBuffer[0], 0, tolerance: 1e-3)
        expectAnimationClose(colorBuffer[1], 0.5, tolerance: 1e-2)
        expectAnimationClose(colorBuffer[2], 1, tolerance: 1e-3)

        let colorRed = PropertyBinding(mesh, ".material.color[r]")
        colorRed.bind()
        colorRed.setValue([1], 0)
        expectAnimationClose(material.color.r, 1, tolerance: 1e-3)
    }

    @Test("material array index")
    func materialArrayIndex() {
        let materialA = MeshBasicMaterial()
        let materialB = MeshBasicMaterial()
        let mesh = Mesh(BoxGeometry(), [materialA, materialB])
        let binding = PropertyBinding(mesh, ".material[1].opacity")
        binding.bind()
        binding.setValue([0.4], 0)
        #expect(materialB.opacity == 0.4)
        #expect(materialA.opacity == 1)
    }

    @Test("morph target influence binding")
    func morphTargetInfluenceBinding() {
        let mesh = Mesh(BoxGeometry(), MeshBasicMaterial())
        mesh.morphTargetInfluences = [0, 0]
        mesh.morphTargetDictionary = ["smile": 1]

        let binding = PropertyBinding(mesh, ".morphTargetInfluences[smile]")
        binding.bind()
        #expect(binding.bindingType == .arrayElement)
        binding.setValue([0.75], 0)
        #expect(mesh.morphTargetInfluences == [0, 0.75])
        var buffer = [CGFloat](repeating: 0, count: 1)
        binding.getValue(&buffer, 0)
        #expect(buffer[0] == 0.75)

        let indexed = PropertyBinding(mesh, ".morphTargetInfluences[0]")
        indexed.bind()
        indexed.setValue([0.25], 0)
        #expect(mesh.morphTargetInfluences == [0.25, 0.75])
    }

    @Test("findNode by child name uuid and skeleton bone")
    func findNode() {
        let root = Object3D()
        let child = Object3D()
        child.name = "child"
        root.add(child)

        let byName = PropertyBinding(root, "child.position")
        byName.bind()
        byName.setValue([1, 2, 3], 0)
        expectAnimationClose(child.position, Vector3(1, 2, 3))

        let byUUID = PropertyBinding(root, "\(child.uuid).position[x]")
        byUUID.bind()
        byUUID.setValue([9], 0)
        #expect(child.position.x == 9)

        let skinned = SkinnedMesh(BoxGeometry(), MeshBasicMaterial())
        let bone = Bone()
        bone.name = "arm"
        skinned.skeleton = Skeleton([bone])
        let boneBinding = PropertyBinding(skinned, "arm.position")
        boneBinding.bind()
        boneBinding.setValue([4, 5, 6], 0)
        expectAnimationClose(bone.position, Vector3(4, 5, 6))
    }

    @Test("unsupported properties are no-ops")
    func unsupportedProperties() {
        let mesh = Mesh(BoxGeometry(), MeshBasicMaterial())
        let binding = PropertyBinding(mesh, ".material.notAProperty")
        binding.bind()
        binding.setValue([1], 0)
        var buffer = [CGFloat](repeating: 0, count: 1)
        binding.getValue(&buffer, 0)
        #expect(buffer[0] == 0)
        #expect(binding.targetObject == nil)

        let mapBinding = PropertyBinding(mesh, ".material.map")
        mapBinding.bind()
        mapBinding.setValue([1], 0)
        #expect(mapBinding.targetObject == nil)
    }
}
