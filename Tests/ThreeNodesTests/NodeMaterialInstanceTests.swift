import Testing
import ThreeCore
import ThreeMaterials
import ThreeMath
import ThreeNodes
import ThreeTextures

@MainActor
private final class SetupProbeMaterial: NodeMaterial {
    var receivedBuilder: NodeBuilder?

    override func setup(_ builder: NodeBuilder) {
        receivedBuilder = builder
    }

    required init() {
        super.init()
    }
}

@MainActor
private final class PlainProbeMaterial: Material {
    required init() {
        super.init()
    }
}

/// Tests NodeMaterialInstance shared shaders, independent instances, and material delegation.
@MainActor
@Suite("NodeMaterialInstance")
struct NodeMaterialInstanceTests {
    @Test("shared shader and independent instances")
    func sharedShaderAndIndependentInstances() throws {
        let base = NodeMaterial()
        base.colorNode = materialReference("myColor", "color")
        base.transparent = true
        let a = NodeMaterialInstance(base)
        let b = NodeMaterialInstance(base)

        #expect(a is Material)
        let arbitraryMaterial: AnyObject = a
        #expect(!(arbitraryMaterial is NodeMaterial))
        #expect(a.type == "NodeMaterialInstance")
        #expect(a.nodeMaterial === base)
        #expect(a.colorNode === base.colorNode)
        #expect(NodeLibrary().fromMaterial(a) === a)
        #expect(a.transparent)
        #expect(a.id != base.id)
        #expect(a.id != b.id)
        #expect(a.uuid != base.uuid)
        #expect(a.uuid != b.uuid)
        #expect(a.customProgramCacheKey() == b.customProgramCacheKey())
        let key = a.customProgramCacheKey()
        a.myColor = Color(1, 0, 0)
        #expect(a.customProgramCacheKey() == key)
        #expect(b.myColor == nil)

        let programA = try a.buildShaderProgram()
        let bindingA = try #require(programA.uniforms.first(where: { $0.name == "myColor" }))
        #expect(bindingA.node?.value as? Color == Color(1, 0, 0))
        b.myColor = Color(0, 1, 0)
        let programB = try b.buildShaderProgram()
        let bindingB = try #require(programB.uniforms.first(where: { $0.name == "myColor" }))
        #expect(bindingB.node?.value as? Color == Color(0, 1, 0))
    }

    @Test("delegates shader setup with the instance material")
    func delegatesSetupWithInstanceMaterial() {
        let base = SetupProbeMaterial()
        let material = NodeMaterialInstance(base)
        let builder = NodeBuilder(material: material)

        material.build(builder)

        #expect(base.receivedBuilder === builder)
        #expect(builder.material === material)
    }

    @Test("read-only node properties reflect the node material")
    func readOnlyNodeProperties() {
        let base = NodeMaterial()
        base.colorNode = materialReference("myColor", "color")
        let material = NodeMaterialInstance(base)

        #expect(material.colorNode === base.colorNode)
        #expect(material.positionNode == nil)
        base.positionNode = materialReference("offset", "vec3")
        #expect(material.positionNode === base.positionNode)
        let builder = NodeBuilder(material: material)
        #expect(NodeMaterialObserver.containsNode(builder))
        #expect(material.clone().colorNode === base.colorNode)
    }

    @Test("node material updates reach all instances")
    func nodeMaterialUpdates() {
        let base = NodeMaterial()
        let a = NodeMaterialInstance(base)
        let b = NodeMaterialInstance(base)
        let key = a.customProgramCacheKey()

        #expect(a.version == 0)

        base.needsUpdate = true
        #expect(a.version == 1)
        #expect(b.version == 1)
        #expect(a.customProgramCacheKey() != key)

        a.needsUpdate = true
        #expect(a.version == 1)
        #expect(base.version == 1)
        #expect(a.clone().version == 1)
    }

    @Test("requires a node material")
    func requiresNodeMaterial() {
        let expected = NodeMaterialInstanceError.requiresNodeMaterial
        #expect(expected.message == "THREE.NodeMaterialInstance: The parameter must be a NodeMaterial.")

        #expect(throws: expected) {
            _ = try NodeMaterialInstance(nil)
        }
        #expect(throws: expected) {
            _ = try NodeMaterialInstance.create()
        }
        #expect(throws: expected) {
            _ = try NodeMaterialInstance.create(nil)
        }
        #expect(throws: expected) {
            _ = try NodeMaterialInstance(Material())
        }
        #expect(throws: expected) {
            _ = try NodeMaterialInstance.create(Material())
        }
        #expect(throws: expected) {
            _ = try NodeMaterialInstance(PlainProbeMaterial())
        }
        #expect(throws: expected) {
            _ = try NodeMaterialInstance(MeshBasicMaterial())
        }
        #expect(throws: expected) {
            _ = try NodeMaterialInstance.create(MeshBasicMaterial())
        }
        #expect(throws: expected) {
            _ = try NodeMaterialInstance.create(PlainProbeMaterial())
        }
    }

    @Test("validated initializers accept node materials")
    func validatedInitializersAcceptNodeMaterials() throws {
        let base = NodeMaterial()
        let baseMaterial: Material = base
        let validated = try NodeMaterialInstance(baseMaterial)
        #expect(validated.nodeMaterial === base)

        let subclass = SetupProbeMaterial()
        let created = try NodeMaterialInstance.create(subclass)
        #expect(created.nodeMaterial === subclass)
        #expect(created.type == "NodeMaterialInstance")
        #expect(created.isNodeMaterialInstance)
    }

    @Test("required initializer does not trap through the material metatype")
    func requiredInitializerDoesNotTrap() throws {
        let materialType: Material.Type = NodeMaterialInstance.self
        let material = try #require(materialType.init() as? NodeMaterialInstance)
        #expect(material.type == "NodeMaterialInstance")
        #expect(material.isNodeMaterialInstance)
        #expect(material.nodeMaterial.type == "NodeMaterial")
        #expect(material.colorNode == nil)
    }

    @Test("clone")
    func clone() {
        let base = NodeMaterial()
        base.colorNode = materialReference("myColor", "color")
        let material = NodeMaterialInstance(base)
        material.opacity = 0.5
        material.myColor = Color(1, 0, 0)
        let clone = material.clone()

        #expect(clone.isNodeMaterialInstance)
        #expect(clone.nodeMaterial === base)
        #expect(clone.colorNode === base.colorNode)
        #expect(clone.opacity == 0.5)
        #expect(clone.id != material.id)
        #expect(clone.uuid != material.uuid)
        #expect(clone.customProgramCacheKey() == material.customProgramCacheKey())
        #expect(clone.myColor as? Color == material.myColor as? Color)
    }

    @Test("independent user data")
    func independentUserData() {
        let base = NodeMaterial()
        let texture = Texture()
        base.userData = [
            "phase": 1,
            "tint": Color(1, 0, 0),
            "map": texture,
        ]
        let a = NodeMaterialInstance(base)
        let b = NodeMaterialInstance(base)

        #expect(a.userData["phase"] as? Int == 1)
        #expect((a.userData["tint"] as? Color)?.isColor == true)
        #expect(a.userData["map"] as? Texture === texture)

        a.userData["phase"] = 2
        if var tint = a.userData["tint"] as? Color {
            tint.setRGB(0, 1, 0)
            a.userData["tint"] = tint
        }
        #expect(b.userData["phase"] as? Int == 1)
        #expect(b.userData["tint"] as? Color == Color(1, 0, 0))

        let clone = a.clone()
        #expect(clone.userData["phase"] as? Int == 2)
        #expect((clone.userData["tint"] as? Color)?.isColor == true)
        #expect(clone.userData["tint"] as? Color == a.userData["tint"] as? Color)
        clone.userData["phase"] = 3
        #expect(a.userData["phase"] as? Int == 2)
    }

    @Test("independent disposal")
    func independentDisposal() {
        let base = NodeMaterial()
        var baseDisposed = false
        base.addEventListener("dispose") { _ in baseDisposed = true }
        let material = NodeMaterialInstance(base)
        var disposed = 0
        material.addEventListener("dispose") { _ in disposed += 1 }
        material.dispose()
        #expect(disposed == 1)
        #expect(!baseDisposed)
    }
}
