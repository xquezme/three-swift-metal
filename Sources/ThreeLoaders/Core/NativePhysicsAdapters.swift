import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMath
import ThreeObjects

/// A rigid body inside a native physics simulation.
@MainActor
public final class NativePhysicsBody {
    public let mesh: Mesh
    public let instanceIndex: Int
    public var position: Vector3
    public var quaternion: Quaternion
    public var linearVelocity = Vector3()
    public var angularVelocity = Vector3()
    public var mass: CGFloat
    public var restitution: CGFloat
    let isStatic: Bool
    let halfExtents: Vector3
    let radius: CGFloat
    let isSphere: Bool

    init(
        mesh: Mesh,
        instanceIndex: Int,
        position: Vector3,
        quaternion: Quaternion,
        mass: CGFloat,
        restitution: CGFloat,
        halfExtents: Vector3,
        radius: CGFloat,
        isSphere: Bool,
    ) {
        self.mesh = mesh
        self.instanceIndex = instanceIndex
        self.position = position
        self.quaternion = quaternion
        self.mass = mass
        self.restitution = restitution
        self.isStatic = mass <= 0
        self.halfExtents = halfExtents
        self.radius = radius
        self.isSphere = isSphere
    }
}

@MainActor
final class NativePhysicsWorld {
    var gravity: Vector3
    var bodies: [NativePhysicsBody] = []

    init(gravity: Vector3) {
        self.gravity = gravity
    }

    func addMesh(_ mesh: Mesh, mass: CGFloat = 0, restitution: CGFloat = 0) {
        let geometry = mesh.geometry
        geometry.computeBoundingBox()
        var size = Vector3()
        if let box = geometry.boundingBox {
            size.x = box.max.x - box.min.x
            size.y = box.max.y - box.min.y
            size.z = box.max.z - box.min.z
        } else {
            size.x = 1
            size.y = 1
            size.z = 1
        }
        let scaledSize = Vector3(size.x * abs(mesh.scale.x), size.y * abs(mesh.scale.y), size.z * abs(mesh.scale.z))
        let type = geometry.type
        let isSphere = type == "SphereGeometry" || type == "IcosahedronGeometry"
        let radius = max(scaledSize.x, max(scaledSize.y, scaledSize.z)) / 2
        let half = Vector3(scaledSize.x / 2, scaledSize.y / 2, scaledSize.z / 2)
        if let instanced = mesh as? InstancedMesh {
            let count = instanced.count
            for index in 0..<count {
                let offset = index * 16
                guard offset + 14 < instanced.instanceMatrix.array.length else { continue }
                let array = instanced.instanceMatrix.array
                let position = Vector3(array[offset + 12], array[offset + 13], array[offset + 14])
                var rotation = Matrix4()
                for i in 0..<16 { rotation.elements[i] = array[offset + i] }
                rotation.elements[12] = 0
                rotation.elements[13] = 0
                rotation.elements[14] = 0
                var quaternion = Quaternion()
                quaternion.setFromRotationMatrix(rotation)
                bodies.append(
                    NativePhysicsBody(
                        mesh: mesh,
                        instanceIndex: index,
                        position: position,
                        quaternion: quaternion,
                        mass: mass,
                        restitution: restitution,
                        halfExtents: half,
                        radius: radius,
                        isSphere: isSphere,
                    )
                )
            }
        } else {
            bodies.append(
                NativePhysicsBody(
                    mesh: mesh,
                    instanceIndex: 0,
                    position: mesh.position.clone(),
                    quaternion: mesh.quaternion.clone(),
                    mass: mass,
                    restitution: restitution,
                    halfExtents: half,
                    radius: radius,
                    isSphere: isSphere,
                )
            )
        }
    }

    func removeMesh(_ mesh: Mesh) {
        bodies.removeAll { $0.mesh === mesh }
    }

    func setMeshPosition(_ mesh: Mesh, _ position: Vector3, _ index: Int = 0) {
        for body in bodies where body.mesh === mesh && body.instanceIndex == index {
            body.position.copy(position)
            body.linearVelocity.set(0, 0, 0)
            body.angularVelocity.set(0, 0, 0)
            sync(body)
        }
    }

    func setMeshVelocity(_ mesh: Mesh, _ velocity: Vector3, _ index: Int = 0) {
        for body in bodies where body.mesh === mesh && body.instanceIndex == index {
            body.linearVelocity.copy(velocity)
        }
    }

    func applyImpulse(_ mesh: Mesh, _ impulse: Vector3, _ index: Int = 0) {
        for body in bodies where body.mesh === mesh && body.instanceIndex == index && !body.isStatic {
            let invMass = body.mass > 0 ? 1 / body.mass : 1
            body.linearVelocity.x += impulse.x * invMass
            body.linearVelocity.y += impulse.y * invMass
            body.linearVelocity.z += impulse.z * invMass
        }
    }

    func addHeightfield(_ mesh: Mesh, width: Int, depth: Int, heights: [CGFloat], scale: Vector3) {
        _ = width
        _ = depth
        _ = heights
        mesh.geometry.computeBoundingBox()
        let size =
            mesh.geometry.boundingBox.map {
                Vector3(($0.max.x - $0.min.x) * scale.x, max(0.01, scale.y), ($0.max.z - $0.min.z) * scale.z)
            } ?? Vector3(1, 0.01, 1)
        let body = NativePhysicsBody(
            mesh: mesh,
            instanceIndex: -1,
            position: mesh.position.clone(),
            quaternion: mesh.quaternion.clone(),
            mass: 0,
            restitution: 0,
            halfExtents: Vector3(size.x / 2, size.y / 2, size.z / 2),
            radius: max(size.x, size.z) / 2,
            isSphere: false,
        )
        bodies.append(body)
    }

    func step(_ deltaTime: CGFloat) {
        let dt = max(0, min(deltaTime, 1.0 / 30.0))
        if dt == 0 { return }
        for body in bodies where !body.isStatic {
            let invMass = body.mass > 0 ? 1 / body.mass : 1
            let damping = pow(0.99, dt * 60)
            body.linearVelocity.x = (body.linearVelocity.x + gravity.x * dt) * damping
            body.linearVelocity.y = (body.linearVelocity.y + gravity.y * dt) * damping
            body.linearVelocity.z = (body.linearVelocity.z + gravity.z * dt) * damping
            body.position.x += body.linearVelocity.x * dt
            body.position.y += body.linearVelocity.y * dt
            body.position.z += body.linearVelocity.z * dt
            let speed = body.angularVelocity.length()
            if speed > 0 {
                let angle = speed * dt
                let axis = Vector3(
                    body.angularVelocity.x / speed,
                    body.angularVelocity.y / speed,
                    body.angularVelocity.z / speed,
                )
                let delta = Quaternion(
                    axis.x * sin(angle / 2),
                    axis.y * sin(angle / 2),
                    axis.z * sin(angle / 2),
                    cos(angle / 2),
                )
                body.quaternion.multiply(delta)
                body.quaternion.normalize()
                _ = invMass
            }
        }
        for i in 0..<bodies.count {
            for j in (i + 1)..<bodies.count {
                resolve(bodies[i], bodies[j])
            }
        }
        for body in bodies where !body.isStatic {
            sync(body)
        }
    }

    private func resolve(_ a: NativePhysicsBody, _ b: NativePhysicsBody) {
        guard !(a.isStatic && b.isStatic) else { return }
        let dx = b.position.x - a.position.x
        let dy = b.position.y - a.position.y
        let dz = b.position.z - a.position.z
        if a.isSphere && b.isSphere {
            let distance = sqrt(dx * dx + dy * dy + dz * dz)
            let minDistance = a.radius + b.radius
            guard distance < minDistance, distance > 1e-8 else { return }
            applyContact(a, b, Vector3(dx / distance, dy / distance, dz / distance), minDistance - distance)
            return
        }
        if a.isSphere || b.isSphere {
            let sphere = a.isSphere ? a : b
            let box = a.isSphere ? b : a
            let center = Vector3(
                sphere.position.x - box.position.x,
                sphere.position.y - box.position.y,
                sphere.position.z - box.position.z,
            )
            let clamped = Vector3(
                max(-box.halfExtents.x, min(box.halfExtents.x, center.x)) + box.position.x,
                max(-box.halfExtents.y, min(box.halfExtents.y, center.y)) + box.position.y,
                max(-box.halfExtents.z, min(box.halfExtents.z, center.z)) + box.position.z,
            )
            let sphereCenter = sphere.position
            let diff = Vector3(sphereCenter.x - clamped.x, sphereCenter.y - clamped.y, sphereCenter.z - clamped.z)
            let distance = diff.length()
            if distance < sphere.radius {
                let normal =
                    distance > 1e-8
                    ? Vector3(diff.x / distance, diff.y / distance, diff.z / distance) : Vector3(0, 1, 0)
                applyContact(
                    sphere.isStatic ? box : sphere,
                    sphere.isStatic ? sphere : box,
                    Vector3(-normal.x, -normal.y, -normal.z),
                    sphere.radius - distance,
                )
            }
            return
        }
        let overlapX = a.halfExtents.x + b.halfExtents.x - abs(dx)
        let overlapY = a.halfExtents.y + b.halfExtents.y - abs(dy)
        let overlapZ = a.halfExtents.z + b.halfExtents.z - abs(dz)
        guard overlapX > 0, overlapY > 0, overlapZ > 0 else { return }
        if overlapX <= overlapY && overlapX <= overlapZ {
            applyContact(a, b, Vector3(dx >= 0 ? 1 : -1, 0, 0), overlapX)
        } else if overlapY <= overlapX && overlapY <= overlapZ {
            applyContact(a, b, Vector3(0, dy >= 0 ? 1 : -1, 0), overlapY)
        } else {
            applyContact(a, b, Vector3(0, 0, dz >= 0 ? 1 : -1), overlapZ)
        }
    }

    private func applyContact(
        _ a: NativePhysicsBody,
        _ b: NativePhysicsBody,
        _ normal: Vector3,
        _ penetration: CGFloat,
    ) {
        let invA = a.isStatic ? 0 : (a.mass > 0 ? 1 / a.mass : 1)
        let invB = b.isStatic ? 0 : (b.mass > 0 ? 1 / b.mass : 1)
        let totalInv = invA + invB
        guard totalInv > 0 else { return }
        if invA > 0 {
            a.position.x -= normal.x * penetration * invA / totalInv
            a.position.y -= normal.y * penetration * invA / totalInv
            a.position.z -= normal.z * penetration * invA / totalInv
        }
        if invB > 0 {
            b.position.x += normal.x * penetration * invB / totalInv
            b.position.y += normal.y * penetration * invB / totalInv
            b.position.z += normal.z * penetration * invB / totalInv
        }
        let rvx = b.linearVelocity.x - a.linearVelocity.x
        let rvy = b.linearVelocity.y - a.linearVelocity.y
        let rvz = b.linearVelocity.z - a.linearVelocity.z
        let closing = rvx * normal.x + rvy * normal.y + rvz * normal.z
        if closing < 0 {
            let restitution = min(max(a.restitution, b.restitution), 1)
            let impulse = -(1 + restitution) * closing / totalInv
            if invA > 0 {
                a.linearVelocity.x -= normal.x * impulse * invA
                a.linearVelocity.y -= normal.y * impulse * invA
                a.linearVelocity.z -= normal.z * impulse * invA
            }
            if invB > 0 {
                b.linearVelocity.x += normal.x * impulse * invB
                b.linearVelocity.y += normal.y * impulse * invB
                b.linearVelocity.z += normal.z * impulse * invB
            }
        }
    }

    private func sync(_ body: NativePhysicsBody) {
        if let instanced = body.mesh as? InstancedMesh, body.instanceIndex >= 0 {
            let offset = body.instanceIndex * 16
            guard offset + 15 < instanced.instanceMatrix.array.length else { return }
            let x = body.quaternion.x
            let y = body.quaternion.y
            let z = body.quaternion.z
            let w = body.quaternion.w
            let x2 = x + x
            let y2 = y + y
            let z2 = z + z
            let xx = x * x2
            let xy = x * y2
            let xz = x * z2
            let yy = y * y2
            let yz = y * z2
            let zz = z * z2
            let wx = w * x2
            let wy = w * y2
            let wz = w * z2
            let array = instanced.instanceMatrix.array
            array[offset] = 1 - (yy + zz)
            array[offset + 1] = xy + wz
            array[offset + 2] = xz - wy
            array[offset + 3] = 0
            array[offset + 4] = xy - wz
            array[offset + 5] = 1 - (xx + zz)
            array[offset + 6] = yz + wx
            array[offset + 7] = 0
            array[offset + 8] = xz + wy
            array[offset + 9] = yz - wx
            array[offset + 10] = 1 - (xx + yy)
            array[offset + 11] = 0
            array[offset + 12] = body.position.x
            array[offset + 13] = body.position.y
            array[offset + 14] = body.position.z
            array[offset + 15] = 1
            instanced.instanceMatrix.needsUpdate = true
            instanced.computeBoundingSphere()
        } else {
            body.mesh.position.copy(body.position)
            body.mesh.quaternion.copy(body.quaternion)
        }
    }
}

@MainActor private func physicsParams(_ mesh: Object3D) -> (mass: CGFloat, restitution: CGFloat)? {
    guard let dict = mesh.userData["physics"] as? [String: Any] else { return nil }
    var mass: CGFloat = 0
    if let value = dict["mass"] as? CGFloat {
        mass = value
    } else if let value = dict["mass"] as? Double {
        mass = CGFloat(value)
    } else if let value = dict["mass"] as? NSNumber {
        mass = value.doubleValue
    }
    var restitution: CGFloat = 0
    if let value = dict["restitution"] as? CGFloat {
        restitution = value
    } else if let value = dict["restitution"] as? Double {
        restitution = CGFloat(value)
    } else if let value = dict["restitution"] as? NSNumber {
        restitution = value.doubleValue
    }
    return (mass, restitution)
}

@MainActor private func addSceneBodies(_ object: Object3D, _ world: NativePhysicsWorld) {
    if let mesh = object as? Mesh, mesh is InstancedMesh || !(mesh.geometry.type.isEmpty) {
        if let params = physicsParams(mesh) {
            world.addMesh(mesh, mass: params.mass, restitution: params.restitution)
            return
        }
    }
    for child in object.children { addSceneBodies(child, world) }
}

/// Native equivalent of the WebXR physics `AmmoPhysics` simulation.
@MainActor
public final class AmmoPhysics {
    let world: NativePhysicsWorld
    public init(gravity: Vector3 = Vector3(0, -9.8, 0)) {
        self.world = NativePhysicsWorld(gravity: gravity)
    }
    public static func create(gravity: Vector3 = Vector3(0, -9.8, 0)) async -> AmmoPhysics {
        AmmoPhysics(gravity: gravity)
    }
    public func addScene(_ scene: Object3D) { addSceneBodies(scene, world) }
    public func addMesh(_ mesh: Mesh, mass: CGFloat = 0, restitution: CGFloat = 0) {
        world.addMesh(mesh, mass: mass, restitution: restitution)
    }
    public func setMeshPosition(_ mesh: Mesh, _ position: Vector3, _ index: Int = 0) {
        world.setMeshPosition(mesh, position, index)
    }
    public func step(_ deltaTime: CGFloat) { world.step(deltaTime) }
    public func dispose() { world.bodies.removeAll() }
}

/// Native equivalent of the WebXR physics `JoltPhysics` simulation.
@MainActor
public final class JoltPhysics {
    let world: NativePhysicsWorld
    public init(gravity: Vector3 = Vector3(0, -9.8, 0)) {
        self.world = NativePhysicsWorld(gravity: gravity)
    }
    public static func create(gravity: Vector3 = Vector3(0, -9.8, 0)) async -> JoltPhysics {
        JoltPhysics(gravity: gravity)
    }
    public func addScene(_ scene: Object3D) { addSceneBodies(scene, world) }
    public func addMesh(_ mesh: Mesh, mass: CGFloat = 0, restitution: CGFloat = 0) {
        world.addMesh(mesh, mass: mass, restitution: restitution)
    }
    public func setMeshPosition(_ mesh: Mesh, _ position: Vector3, _ index: Int = 0) {
        world.setMeshPosition(mesh, position, index)
    }
    public func setMeshVelocity(_ mesh: Mesh, _ velocity: Vector3, _ index: Int = 0) {
        world.setMeshVelocity(mesh, velocity, index)
    }
    public func step(_ deltaTime: CGFloat) { world.step(deltaTime) }
    public func dispose() { world.bodies.removeAll() }
}

/// Native equivalent of the WebXR physics `RapierPhysics` simulation.
@MainActor
public final class RapierPhysics {
    let world: NativePhysicsWorld
    public init(gravity: Vector3 = Vector3(0, -9.8, 0)) {
        self.world = NativePhysicsWorld(gravity: gravity)
    }
    public static func create(gravity: Vector3 = Vector3(0, -9.8, 0)) async -> RapierPhysics {
        RapierPhysics(gravity: gravity)
    }
    public func addScene(_ scene: Object3D) { addSceneBodies(scene, world) }
    public func addMesh(_ mesh: Mesh, mass: CGFloat = 0, restitution: CGFloat = 0) {
        world.addMesh(mesh, mass: mass, restitution: restitution)
    }
    public func removeMesh(_ mesh: Mesh) { world.removeMesh(mesh) }
    public func setMeshPosition(_ mesh: Mesh, _ position: Vector3, _ index: Int = 0) {
        world.setMeshPosition(mesh, position, index)
    }
    public func setMeshVelocity(_ mesh: Mesh, _ velocity: Vector3, _ index: Int = 0) {
        world.setMeshVelocity(mesh, velocity, index)
    }
    public func addHeightfield(_ mesh: Mesh, width: Int, depth: Int, heights: [CGFloat], scale: Vector3) {
        world.addHeightfield(mesh, width: width, depth: depth, heights: heights, scale: scale)
    }
    public func applyImpulse(_ mesh: Mesh, _ impulse: Vector3, _ index: Int = 0) {
        world.applyImpulse(mesh, impulse, index)
    }
    public func step(_ deltaTime: CGFloat) { world.step(deltaTime) }
    public func dispose() { world.bodies.removeAll() }
}
