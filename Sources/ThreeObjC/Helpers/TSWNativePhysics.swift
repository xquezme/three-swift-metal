import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWNativePhysicsBody)
@MainActor
public final class TSWNativePhysicsBody: NSObject {
    let body: NativePhysicsBody?
    public override init() {
        self.body = nil
        super.init()
    }
    init(body: NativePhysicsBody) {
        self.body = body
        super.init()
    }
    @objc public var mass: CGFloat {
        get { body?.mass ?? 0 }
        set { body?.mass = newValue }
    }
    @objc public var restitution: CGFloat {
        get { body?.restitution ?? 0 }
        set { body?.restitution = newValue }
    }
    @objc public var position: TSWVector3 { TSWVector3(value: body?.position ?? Vector3()) }
    @objc public var linearVelocity: TSWVector3 { TSWVector3(value: body?.linearVelocity ?? Vector3()) }
}

@objc(TSWAmmoPhysics)
@MainActor
public final class TSWAmmoPhysics: NSObject {
    let physics: AmmoPhysics
    public override init() {
        self.physics = AmmoPhysics()
        super.init()
    }
    @objc public func addScene(_ scene: TSWObject3D) { physics.addScene(scene.object) }
    @objc public func addMesh(_ mesh: TSWMesh, mass: CGFloat, restitution: CGFloat) {
        physics.addMesh(mesh.mesh, mass: mass, restitution: restitution)
    }
    @objc public func setMeshPosition(_ mesh: TSWMesh, _ position: TSWVector3, index: Int) {
        physics.setMeshPosition(mesh.mesh, position.value, index)
    }
    @objc public func step(_ deltaTime: CGFloat) { physics.step(deltaTime) }
    @objc public func dispose() { physics.dispose() }
}

@objc(TSWJoltPhysics)
@MainActor
public final class TSWJoltPhysics: NSObject {
    let physics: JoltPhysics
    public override init() {
        self.physics = JoltPhysics()
        super.init()
    }
    @objc public func addScene(_ scene: TSWObject3D) { physics.addScene(scene.object) }
    @objc public func addMesh(_ mesh: TSWMesh, mass: CGFloat, restitution: CGFloat) {
        physics.addMesh(mesh.mesh, mass: mass, restitution: restitution)
    }
    @objc public func setMeshPosition(_ mesh: TSWMesh, _ position: TSWVector3, index: Int) {
        physics.setMeshPosition(mesh.mesh, position.value, index)
    }
    @objc public func setMeshVelocity(_ mesh: TSWMesh, _ velocity: TSWVector3, index: Int) {
        physics.setMeshVelocity(mesh.mesh, velocity.value, index)
    }
    @objc public func step(_ deltaTime: CGFloat) { physics.step(deltaTime) }
    @objc public func dispose() { physics.dispose() }
}

@objc(TSWRapierPhysics)
@MainActor
public final class TSWRapierPhysics: NSObject {
    let physics: RapierPhysics
    public override init() {
        self.physics = RapierPhysics()
        super.init()
    }
    @objc public func addScene(_ scene: TSWObject3D) { physics.addScene(scene.object) }
    @objc public func addMesh(_ mesh: TSWMesh, mass: CGFloat, restitution: CGFloat) {
        physics.addMesh(mesh.mesh, mass: mass, restitution: restitution)
    }
    @objc public func removeMesh(_ mesh: TSWMesh) { physics.removeMesh(mesh.mesh) }
    @objc public func setMeshPosition(_ mesh: TSWMesh, _ position: TSWVector3, index: Int) {
        physics.setMeshPosition(mesh.mesh, position.value, index)
    }
    @objc public func setMeshVelocity(_ mesh: TSWMesh, _ velocity: TSWVector3, index: Int) {
        physics.setMeshVelocity(mesh.mesh, velocity.value, index)
    }
    @objc public func applyImpulse(_ mesh: TSWMesh, _ impulse: TSWVector3, index: Int) {
        physics.applyImpulse(mesh.mesh, impulse.value, index)
    }
    @objc public func step(_ deltaTime: CGFloat) { physics.step(deltaTime) }
    @objc public func dispose() { physics.dispose() }
}
