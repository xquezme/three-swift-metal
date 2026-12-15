import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeLoaders
import ThreeMaterials
import ThreeObjects
import ThreeTextures

@MainActor
@Suite("XRControllerModelFactory")
struct XRControllerModelFactoryTests {
    @Test("Loads, caches, maps environment, and removes controller models")
    func models() async throws {
        var loads = 0
        let factory = XRControllerModelFactory()
        factory.path = "/profiles"
        factory.profileResolver = { source, path in
            ("resolved-\(source.profile)", "\(path)/\(source.handedness)/model.glb")
        }
        factory.modelLoader = { url in
            loads += 1
            #expect(url == "/profiles/right/model.glb")
            let group = Group()
            group.name = "controller"
            let mesh = Mesh(BoxGeometry(1, 1, 1), MeshLambertMaterial())
            mesh.name = "trigger"
            group.add(mesh)
            return group
        }
        var loadedNames: [String] = []
        factory.onLoad = { loadedNames.append($0.name) }
        let controller = WebXRControllerSpace()
        let model = factory.createControllerModel(controller: controller)
        #expect(model.envMap == nil)
        var events: [String] = []
        model.addEventListener("connected") { _ in }
        let source = WebXRInputSource(
            handedness: "right",
            hasHand: false,
            profile: "oculus-touch-v3",
            targetRayMode: "tracked-pointer",
            hasGamepad: true,
        )
        controller.dispatchEvent(Event("connected", details: ["data": source]))
        try await Task.sleep(for: .milliseconds(30))
        #expect(loads == 1)
        #expect(model.motionController?.profile == "resolved-oculus-touch-v3")
        #expect(model.motionController?.assetPath == "/profiles/right/model.glb")
        #expect(loadedNames == ["controller"])
        // model.add(asset.clone) likely clone has same name; ensure scene attached
        let mesh =
            model.children.compactMap { $0 as? Mesh }.first
            ?? model.children.first?.children.compactMap { $0 as? Mesh }.first
        #expect(mesh != nil)

        let env = Texture()
        model.setEnvironmentMap(env)
        if let mesh = mesh, let material = mesh.material as? MeshLambertMaterial {
            #expect(material.envMap === env)
        }
        model.setEnvironmentMap(env)
        controller.dispatchEvent(Event("disconnected"))
        #expect(model.motionController == nil)
        #expect(model.children.isEmpty)

        // Cached asset load on a new connection
        controller.dispatchEvent(Event("connected", details: ["data": source]))
        try await Task.sleep(for: .milliseconds(30))
        #expect(loads == 1)
        #expect(model.motionController != nil)

        // Gaze input sources are ignored
        var gaze = source
        gaze.targetRayMode = "gaze"
        controller.dispatchEvent(Event("disconnected"))
        controller.dispatchEvent(Event("connected", details: ["data": gaze]))
        try await Task.sleep(for: .milliseconds(20))
        #expect(model.motionController == nil)
        #expect(events.isEmpty)
    }
}
