import Testing
import ThreeSwift

@MainActor
@Suite("ThreeSwift umbrella")
struct UmbrellaTests {
    @Test("Scene graph, math, geometry, material, and renderer types are re-exported")
    func coreTypes() {
        let scene = Scene()
        let camera = PerspectiveCamera(60, 1, 0.1, 100)
        let mesh = Mesh(BoxGeometry(1, 1, 1), MeshBasicMaterial())
        scene.add(mesh)

        #expect(scene.children.count == 1)
        #expect(camera.type == "PerspectiveCamera")
        #expect(mesh.type == "Mesh")
        #expect(Vector3(1, 2, 3).z == 3)

        let rendererType: MetalRenderer.Type = WebGLRenderer.self
        #expect(rendererType == MetalRenderer.self)
    }

    @Test("Controls, animation, helpers, audio, loaders, and exporters are re-exported")
    func addonTypes() {
        let camera = PerspectiveCamera(60, 1, 0.1, 100)
        let controls = OrbitControls(camera)
        #expect(controls.object === camera)

        let mixer = AnimationMixer()
        #expect(mixer.time == 0)

        let arrow = ArrowHelper()
        #expect(arrow.type == "ArrowHelper")

        let loader = OBJLoader()
        #expect(loader is Loader)

        let gltfLoader = GLTFLoader()
        #expect(gltfLoader is Loader)

        let exporter = OBJExporter()
        #expect(exporter.parse(Scene()).isEmpty)

        let context = AudioContext(now: { 0 })
        AudioContext.setContext(context)
        let listener = AudioListener()
        #expect(listener.context === context)
    }

    @Test("Node system and TSL types are re-exported")
    func nodeTypes() {
        let material = NodeMaterial()
        material.colorNode = color(0xff0000)
        #expect(material.isNodeMaterial)
        let builder = NodeBuilder()
        #expect(builder.build(float(1).add(2)) == "(1.0f + 2.0f)")
        let basic = MeshBasicNodeMaterial()
        #expect(basic.type == "MeshBasicNodeMaterial")
    }

    @Test("Post-processing types are re-exported")
    func postprocessingTypes() {
        let copyPass = ShaderPass(shader: .copy)
        #expect(copyPass.textureID == "tDiffuse")
        #expect(copyPass.isPass)
        let pass: Pass = copyPass
        #expect(pass.needsSwap)
        let renderPassType: RenderPass.Type = RenderPass.self
        let composerType: EffectComposer.Type = EffectComposer.self
        #expect(renderPassType == RenderPass.self)
        #expect(composerType == EffectComposer.self)
    }

    @Test("DSL builders and geometry/material factories are re-exported")
    func dslBuilders() {
        let scene = Scene {
            Group {
                Mesh(geometry: .box(1, 1, 1)) {
                    MeshStandardMaterial(parameters: .init(color: 0x00ff00))
                }
            }
        }

        #expect(scene.children.count == 1)
        let group = scene.children.first as? Group
        #expect(group?.children.count == 1)
        let mesh = group?.children.first as? Mesh
        #expect(mesh?.geometry is BoxGeometry)
        #expect(mesh?.material is MeshStandardMaterial)
    }
}
