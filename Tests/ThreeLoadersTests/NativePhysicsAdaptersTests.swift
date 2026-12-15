import CoreGraphics
import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeLoaders
import ThreeMaterials
import ThreeMath
import ThreeObjects

@MainActor
@Suite("NativePhysicsAdapters")
struct NativePhysicsAdaptersTests {
    private func makeScene() -> (Scene, Mesh, Mesh) {
        let scene = Scene()
        let ground = Mesh(BoxGeometry(10, 1, 10), MeshBasicMaterial())
        ground.position.set(0, -0.5, 0)
        ground.userData["physics"] = ["mass": CGFloat(0), "restitution": CGFloat(0)] as [String: Any]
        scene.add(ground)
        let box = Mesh(BoxGeometry(1, 1, 1), MeshBasicMaterial())
        box.position.set(0, 3, 0)
        box.userData["physics"] = ["mass": CGFloat(1), "restitution": CGFloat(0)] as [String: Any]
        scene.add(box)
        return (scene, ground, box)
    }

    @Test("Ammo, Jolt, and Rapier adapters step bodies and sync transforms")
    func adapters() async throws {
        let (scene, ground, box) = makeScene()
        let ammo = await AmmoPhysics.create()
        ammo.addScene(scene)
        for _ in 0..<240 { ammo.step(1.0 / 60.0) }
        #expect(abs(box.position.y - 0.5) < 0.3)
        #expect(abs(box.quaternion.w - 1) < 0.2)
        ammo.setMeshPosition(box, Vector3(2, 4, 0))
        #expect(box.position.x == 2 && box.position.y == 4)
        ammo.dispose()

        let jolt = await JoltPhysics.create()
        jolt.addScene(scene)
        box.position.set(0, 3, 0)
        jolt.setMeshPosition(box, Vector3(0, 3, 0))
        for _ in 0..<120 { jolt.step(1.0 / 60.0) }
        #expect(box.position.y < 3)
        #expect(ground.position.y == -0.5)
        jolt.dispose()

        let rapier = await RapierPhysics.create(gravity: Vector3())
        Scene().add(box)
        box.position.set(0, 0, 0)
        rapier.addMesh(box, mass: 1, restitution: 0)
        rapier.applyImpulse(box, Vector3(2, 0, 0))
        rapier.step(1.0 / 60.0)
        #expect(box.position.x > 0)
        rapier.removeMesh(box)
        let before = box.position.x
        rapier.step(1.0 / 60.0)
        #expect(box.position.x == before)
        rapier.addHeightfield(ground, width: 2, depth: 2, heights: [0, 0, 0, 0], scale: Vector3(1, 1, 1))
        rapier.dispose()
    }
}
