import Testing
import ThreeCore
import ThreeMaterials
import ThreeMath
import ThreeNodes
import ThreeTextures

/// Tests NodeMaterialObserver node detection across materials, instances, and context overrides.
@MainActor
@Suite("NodeMaterialObserver")
struct NodeMaterialObserverTests {
    @Test("detects node properties on a node material")
    func detectsNodeMaterialProperties() {
        let material = NodeMaterial()
        let builder = NodeBuilder(material: material)
        #expect(!NodeMaterialObserver.containsNode(builder))
        #expect(!NodeMaterialObserver(builder: builder).hasNode)

        material.colorNode = color(0xff0000)
        #expect(NodeMaterialObserver.containsNode(builder))
        let observer = NodeMaterialObserver(builder: builder)
        #expect(observer.hasNode)
        #expect(observer.containsNode(builder))
    }

    @Test("detects delegated node properties on a node material instance")
    func detectsInstanceNodeProperties() {
        let base = NodeMaterial()
        base.positionNode = materialReference("offset", "vec3")
        let instance = NodeMaterialInstance(base)
        let builder = NodeBuilder(material: instance)

        #expect(NodeMaterialObserver.containsNode(builder))
        #expect(NodeMaterialObserver(builder: builder).hasNode)
    }

    @Test("detects context node overrides")
    func detectsContextOverrides() {
        let material = NodeMaterial()
        let builder = NodeBuilder(material: material)
        #expect(!NodeMaterialObserver.containsNode(builder))

        builder.context.modelViewMatrix = Matrix4()
        #expect(NodeMaterialObserver.containsNode(builder))

        let other = NodeBuilder(material: NodeMaterial())
        other.context.getAO = true
        #expect(NodeMaterialObserver.containsNode(other))

        let shadow = NodeBuilder(material: NodeMaterial())
        shadow.context.getShadow = true
        #expect(NodeMaterialObserver.containsNode(shadow))

        let gi = NodeBuilder(material: NodeMaterial())
        gi.context.getGI = true
        #expect(NodeMaterialObserver.containsNode(gi))
    }

    @Test("observer refresh uniform list includes material color and opacity")
    func refreshUniforms() {
        let observer = NodeMaterialObserver(builder: NodeBuilder(material: NodeMaterial()))
        #expect(observer.refreshUniforms.contains("color"))
        #expect(observer.refreshUniforms.contains("opacity"))
        #expect(observer.renderId == 0)
    }
}
