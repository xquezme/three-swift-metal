import CoreGraphics
import Foundation
import Metal
import Testing
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeNodes
import ThreeObjects
import ThreeRenderMetal
import ThreeTextures

@MainActor
private final class TestNodeRenderer: WebGLNodesRenderer {
    var toneMappingKey: String = "noToneMapping"
    var outputColorSpaceKey: String = "srgb"
    var toneMappingExposure: CGFloat = 1
    var supportsTextureCompare: Bool = true
    var shadowMapEnabled: Bool = true
    var cacheKey: String { toneMappingKey + outputColorSpaceKey }
    private(set) var beginCallCount = 0
    private(set) var finishCallCount = 0
    private(set) var renderFrame = 0

    func beginRender(_ scene: Object3D?) {
        beginCallCount += 1
    }

    func finishRender(_ scene: Object3D?) {
        finishCallCount += 1
    }

    func advanceRenderFrame() {
        renderFrame += 1
    }
}

@MainActor
private func compileNodeMSL(_ source: String) throws {
    let device = try #require(MTLCreateSystemDefaultDevice())
    do {
        _ = try device.makeLibrary(source: source, options: nil)
    } catch {
        Issue.record("Metal compilation failed: \(error.localizedDescription)\nSOURCE:\n\(source)")
        throw error
    }
}

@MainActor
@Suite("WebGLNodesHandler")
struct WebGLNodesHandlerTests {
    @Test("Renderer adapter reports compatibility and cache keys")
    func rendererCompatibilityAndCacheKeys() throws {
        _ = try #require(MTLCreateSystemDefaultDevice())
        let handler = WebGLNodesHandler()

        #expect(handler.hasCompatibility(Compatibility.TEXTURE_COMPARE))
        #expect(handler.hasCompatibility(Compatibility.textureCompare))
        #expect(!handler.hasCompatibility("unknown"))

        let renderer = TestNodeRenderer()
        handler.setRenderer(renderer)
        #expect(handler.renderer != nil)
        #expect(handler.getCacheKey() == "noToneMappingsrgb")

        renderer.toneMappingKey = "acesFilmic"
        renderer.outputColorSpaceKey = "srgb-linear"
        #expect(handler.getCacheKey() == "acesFilmicsrgb-linear")

        handler.setCacheKey("manual-key")
        #expect(handler.getCacheKey() == "manual-key")
        handler.setCacheKey(nil)
        #expect(handler.getCacheKey() == "acesFilmicsrgb-linear")

        let metalRenderer = try MetalRenderer(offscreenWidth: 8, offscreenHeight: 8)
        handler.setRenderer(metalRenderer)
        #expect(handler.renderer != nil)
        #expect(!handler.getCacheKey().isEmpty)
        let firstKey = handler.getCacheKey()
        metalRenderer.toneMapping = .acesFilmic
        #expect(handler.getCacheKey() != firstKey)
        #expect(handler.renderer is WebGLNodeRendererAdapter)
    }

    @Test("Builds a native node program with fog, uniform entries, and output conversion")
    func buildProgramWithFogAndOutput() throws {
        _ = try #require(MTLCreateSystemDefaultDevice())
        let handler = WebGLNodesHandler()
        let renderer = TestNodeRenderer()
        handler.setRenderer(renderer)

        let scene = Scene()
        scene.fog = Fog(0xff0000, 2, 10)
        let camera = PerspectiveCamera(45, 1, 0.1, 100)
        camera.position.set(0, 0, 5)

        let material = NodeMaterial()
        let tint = UniformNode(Color(0, 1, 0), nodeType: "color").setName("tint")
        material.colorNode = tint
        let geometry = PlaneGeometry(1, 1)
        let mesh = Mesh(geometry, material)
        scene.add(mesh)

        handler.renderStart(scene, camera: camera)
        #expect(handler.renderStack.count == 1)
        handler.setObject(mesh, material: material)
        let parameters = WebGLNodeShaderParameters()
        let builder = handler.build(material: material, object: mesh, parameters: parameters)

        #expect(parameters.shaderProgram != nil)
        #expect(parameters.program != nil)
        #expect(parameters.metalSource.contains("vertex NodeMaterialVaryings nodeMaterialVertex"))
        #expect(parameters.metalSource.contains("fragment float4 nodeMaterialFragment"))
        #expect(parameters.metalSource.contains("tint"))
        #expect(parameters.metalSource.contains("nodeFogBase"))
        #expect(parameters.metalSource.contains("nodeFoggedColor"))
        #expect(parameters.metalSource.contains("nodeOutputSRGB"))
        #expect(parameters.uniforms["tint"] != nil)
        #expect(parameters.uniforms["fogColor"] != nil)
        #expect(parameters.fogNode?.kind == .linear)
        #expect(parameters.fogNode?.near == 2)
        #expect(parameters.fogNode?.far == 10)
        #expect(parameters.lightsNode != nil)
        #expect(parameters.vertexFunction == "nodeMaterialVertex")
        #expect(parameters.fragmentFunction == "nodeMaterialFragment")
        #expect(builder.vertexShader.contains("nodeMaterialVertex"))
        #expect(builder.fragmentShader.contains("nodeMaterialFragment"))
        #expect(builder.outputNode != nil)
        #expect(material.latestBuilder === builder)
        #expect(material.fragmentNode == nil)
        #expect(builder.uniforms.fragment.contains(where: { $0.name == "tint" }))
        #expect(parameters.uniformsList.contains("tint"))

        try compileNodeMSL(parameters.metalSource)

        handler.renderEnd()
        #expect(handler.renderStack.isEmpty)
        #expect(renderer.beginCallCount == 1)
        #expect(renderer.finishCallCount == 1)
    }

    @Test("Collects uniform groups and updates geometry attributes")
    func uniformGroupsAndGeometryAttributes() throws {
        _ = try #require(MTLCreateSystemDefaultDevice())
        let handler = WebGLNodesHandler()
        let scene = Scene()
        let camera = PerspectiveCamera(45, 1, 0.1, 100)
        let material = NodeMaterial()

        let geometry = PlaneGeometry(1, 1)
        let colorAttribute = Float32BufferAttribute([1, 1, 1, 1], 4)
        geometry.setAttribute("color", colorAttribute)
        let bufferNode = BufferAttributeNode("color", attribute: colorAttribute)
        material.colorNode = bufferNode
        let opacity = UniformNode(CGFloat(0.75), nodeType: "float")
            .setName("opacityScale")
            .setGroup(uniformGroup("opacityGroup", order: 2))
        material.opacityNode = opacity

        let mesh = Mesh(geometry, material)
        scene.add(mesh)
        handler.renderStart(scene: scene, camera: camera)
        let parameters = WebGLNodeShaderParameters()
        let builder = handler.build(material: material, object: mesh, parameters: parameters)

        #expect(builder.bufferAttributes.count == 1)
        let entry = try #require(builder.bufferAttributes.first)
        #expect(entry.name == "color")
        #expect(entry.node === bufferNode)
        #expect(entry.attribute === colorAttribute)
        #expect(parameters.uniforms["opacityScale"] != nil)
        let opacityUniform = try #require(parameters.uniforms["opacityScale"])
        #expect((opacityUniform.value as? CGFloat) == 0.75)

        let group = try #require(builder.uniformGroups["opacityGroup"])
        #expect(group.name == "opacityGroup")
        #expect(group.uniforms.contains(where: { $0.name == "opacityScale" }))
        #expect(group.uniforms.first(where: { $0.name == "opacityScale" })?.node?.value as? CGFloat == 0.75)

        let groups = handler.collectUniformsGroups(builder: builder)
        let collected = try #require(groups.first(where: { $0.name == "opacityGroup" }))
        #expect(collected.uniforms.count == 1)
        #expect((collected.uniforms[0].value as? CGFloat) == 0.75)

        let target = BufferGeometry()
        let exposureCount = Box<Int>(0)
        _ = target.addEventListener("dispose") { _ in
            exposureCount.value += 1
        }
        handler.updateGeometryAttributes(builder: builder, geometry: target)
        #expect(target.attributes["color"] != nil)
        #expect(target.attributes["color"] === colorAttribute)
        #expect(exposureCount.value == 1)

        handler.renderEnd()
    }

    @Test("Updates scene lights, fog, environment, and render stack")
    func sceneContextLightsFogEnvironment() throws {
        let handler = WebGLNodesHandler()
        let renderer = TestNodeRenderer()
        handler.setRenderer(renderer)

        let scene = Scene()
        let ambient = AmbientLight(0xffffff, 0.5)
        let directional = DirectionalLight(0xff0000, 2)
        directional.castShadow = true
        directional.position.set(1, 2, 3)
        scene.add(ambient, directional)
        scene.fog = FogExp2(0x00ff00, 0.25)
        let environmentTexture = Texture(.data(Data([255, 0, 0, 255]), width: 1, height: 1))
        scene.environment = environmentTexture
        scene.environmentIntensity = 2

        let camera = PerspectiveCamera(45, 1, 0.1, 100)
        handler.renderStart(scene: scene, camera: camera)
        let context = try #require(handler.sceneContexts[ObjectIdentifier(scene)])
        #expect(context.lightsNode.lights.count == 2)
        #expect(context.lightsNode.ambientLights.count == 1)
        #expect(context.lightsNode.directionalLights.count == 1)
        #expect(context.lightsNode.shadowNodes.count == 1)
        let shadowNode = try #require(context.lightsNode.directionalLights.first?.shadowNode)
        #expect(shadowNode.isShadowNode)
        #expect(shadowNode.light === directional)

        let fogNode = try #require(context.fogNode)
        #expect(fogNode.kind == .exp2)
        #expect(fogNode.density == 0.25)
        #expect(fogNode.color.getHex() == 0x00ff00)
        let environmentNode = try #require(context.environmentNode)
        #expect(environmentNode.texture === environmentTexture)
        #expect(environmentNode.intensity == 2)

        let initialKey = context.getCacheKey()
        let point = PointLight(0x0000ff, 1)
        handler.updateLights([point])
        #expect(context.lightsNode.lights.count == 1)
        #expect(context.lightsNode.pointLights.count == 1)
        #expect(context.lightsNode.ambientLights.isEmpty)
        #expect(context.lightsNode.shadowNodes.isEmpty)
        #expect(context.getCacheKey() != initialKey)

        scene.fog = Fog(0xff0000, 1, 5)
        handler.renderStart(scene: scene, camera: camera)
        let linearFog = try #require(context.fogNode)
        #expect(linearFog.kind == .linear)
        #expect(linearFog.near == 1)
        #expect(linearFog.far == 5)
        #expect(handler.renderStack.count == 2)

        handler.renderEnd()
        #expect(handler.renderStack.count == 1)
        #expect(handler.nodeFrame.camera === camera)
        handler.renderEnd()
        #expect(handler.renderStack.isEmpty)
    }

    @Test("Caches programs, refreshes uniform values, and disposes groups")
    func programCacheAndDisposal() throws {
        _ = try #require(MTLCreateSystemDefaultDevice())
        let handler = WebGLNodesHandler()
        let scene = Scene()
        let camera = PerspectiveCamera(45, 1, 0.1, 100)
        let material = NodeMaterial()
        let tint = UniformNode(Color(0, 1, 0), nodeType: "color").setName("tint")
        material.colorNode = tint
        let mesh = Mesh(PlaneGeometry(1, 1), material)
        scene.add(mesh)

        handler.renderStart(scene: scene, camera: camera)
        handler.setObject(mesh, material: material)
        let parameters = WebGLNodeShaderParameters()
        let builder = handler.build(material: material, object: mesh, parameters: parameters)
        #expect(parameters.uniformsGroups.count == 1)

        let properties = WebGLNodeMaterialProperties()
        properties.uniforms = parameters.uniforms
        handler.onUpdateProgram(material: material, program: "main", materialProperties: properties)
        #expect(properties.currentProgram == AnyHashable("main"))
        #expect(properties.uniformsGroups.count == 1)
        #expect(properties.uniformsList.contains("tint"))
        #expect(properties.program != nil)
        #expect(properties.builder === builder)
        #expect(material.uniformsGroups.count == 1)
        let materialKey = ObjectIdentifier(material)
        let cached = try #require(handler.programCache[materialKey]?[AnyHashable("main")])

        tint.setValue(Color(0, 0, 1))
        handler.onUpdateProgram(material: material, program: "main", materialProperties: properties)
        let cachedAgain = try #require(handler.programCache[materialKey]?[AnyHashable("main")])
        #expect(cached === cachedAgain)
        let updated = try #require(properties.uniforms["tint"]?.value as? Color)
        #expect(updated.b == 1)
        #expect(updated.g == 0)

        var disposeCount = 0
        for group in cached.uniformsGroups {
            _ = group.addEventListener("dispose") { _ in
                disposeCount += 1
            }
        }
        material.dispose()
        #expect(handler.programCache[materialKey] == nil)
        #expect(disposeCount == cached.uniformsGroups.count)

        handler.renderEnd()
    }

    @Test("Updates render nodes and includes object shadow state in the cache key")
    func updateNodesAndCustomProgramCacheKey() throws {
        _ = try #require(MTLCreateSystemDefaultDevice())
        let handler = WebGLNodesHandler()
        let renderer = TestNodeRenderer()
        handler.setRenderer(renderer)
        let scene = Scene()
        let camera = PerspectiveCamera(45, 1, 0.1, 100)
        let material = NodeMaterial()
        material.colorNode = color(0xff0000)
        let updateNode = FloatNode(1)
        var updateCount = 0
        updateNode.onRenderUpdate { _ in
            updateCount += 1
        }
        material.opacityNode = updateNode
        let mesh = Mesh(PlaneGeometry(1, 1), material)
        scene.add(mesh)

        handler.renderStart(scene: scene, camera: camera)
        handler.setObject(mesh, material: material)
        let parameters = WebGLNodeShaderParameters()
        let builder = handler.build(material: material, object: mesh, parameters: parameters)
        #expect(builder.updateNodes.contains(where: { $0 === updateNode }))
        #expect(updateCount == 1)

        handler.updateNodes(builder.updateNodes)
        #expect(updateCount == 2)
        handler.updateNodes(builder.updateNodes)
        #expect(updateCount == 3)

        let keyBefore = handler.customProgramCacheKey()
        #expect(keyBefore.contains(material.customProgramCacheKey()))
        #expect(keyBefore.contains(handler.getCacheKey()))
        mesh.receiveShadow = true
        let keyAfter = handler.customProgramCacheKey()
        #expect(keyBefore != keyAfter)
        #expect(keyAfter.hasSuffix("true"))

        handler.updateRenderFrame()
        #expect(renderer.renderFrame == 1)
        handler.renderEnd()
    }
}

@MainActor
private final class Box<Value> {
    var value: Value

    init(_ value: Value) {
        self.value = value
    }
}
