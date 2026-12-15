import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeLoaders
import ThreeMath
import ThreeObjects

@MainActor
@Suite("XRHandModels")
struct XRHandModelsTests {
    private func handController() -> WebXRControllerSpace {
        let space = WebXRControllerSpace()
        let wrist = WebXRControllerSpace()
        wrist.visible = true
        wrist.position.set(1, 2, 3)
        wrist.jointName = "wrist"
        wrist.jointRadius = 0.02
        space.joints["wrist"] = wrist
        let tip = WebXRControllerSpace()
        tip.visible = false
        tip.jointName = "index-finger-tip"
        space.joints["index-finger-tip"] = tip
        return space
    }

    @Test("Primitive hand models update instances from visible joints")
    func primitive() {
        let controller = handController()
        let model = XRHandModel(controller: controller)
        let primitive = XRHandPrimitiveModel(
            handModel: model,
            controller: controller,
            options: ["primitive": "box"],
        )
        #expect(primitive.handMesh.count == 30)
        #expect(primitive.handMesh.frustumCulled == false)
        #expect(primitive.handMesh.castShadow)
        #expect(primitive.handMesh.receiveShadow)
        #expect(primitive.handMesh.instanceMatrix.usage == .dynamicDraw)
        #expect(primitive.joints.count == 25)
        primitive.updateMesh()
        #expect(primitive.handMesh.count == 1)
        var matrix = Matrix4()
        primitive.handMesh.getMatrixAt(0, &matrix)
        #expect(abs(matrix.elements[12] - 1) < 1e-5)
        #expect(abs(matrix.elements[14] - 3) < 1e-5)
        model.updateMatrixWorld(true)
        #expect(primitive.handMesh.count == 1)
        let sphereModel = XRHandModel(controller: controller)
        let sphere = XRHandPrimitiveModel(handModel: sphereModel, controller: controller)
        #expect(sphere.handMesh.geometry is SphereGeometry)
    }

    @Test("Mesh hand models update bones from tracked joints")
    func mesh() {
        let controller = handController()
        let model = XRHandModel(controller: controller)
        let bone = Bone()
        bone.jointName = "wrist"
        let mesh = XRHandMeshModel(handModel: model, controller: controller, bones: [bone])
        mesh.updateMesh()
        #expect(abs(bone.position.x - 1) < 1e-5)
        #expect(abs(bone.position.y - 2) < 1e-5)
        #expect(abs(bone.position.z - 3) < 1e-5)
        #expect(mesh.bones.count == 1)
    }

    @Test("Factory creates sphere, box, and mesh profiles")
    func factory() {
        let controller = handController()
        controller.handedness = "left"
        let factory = XRHandModelFactory().setPath("/tmp/hands/")
        #expect(factory.path == "/tmp/hands/")
        let spheres = factory.createHandModel(controller: controller)
        #expect(spheres.controller === controller)
        #expect(spheres.mesh is InstancedMesh)
        let boxes = factory.createHandModel(controller: controller, profile: "boxes")
        #expect(boxes.mesh is InstancedMesh)
        let meshModel = XRHandModel(controller: controller)
        let bone = Bone()
        bone.jointName = "wrist"
        let mesh = XRHandMeshModel(handModel: meshModel, controller: controller, bones: [bone])
        #expect(mesh.controller === controller)
        #expect(mesh.handModel === meshModel)
        meshModel.updateMatrixWorld(true)
    }
}
