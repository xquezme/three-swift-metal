import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeObjects

/// Solves inverse kinematics with the cyclic coordinate descent algorithm.
///
/// ``CCDIKSolver`` is designed to work with instances of ``SkinnedMesh``.
///
/// ```js
/// const solver = new CCDIKSolver( mesh, iks );
/// solver.update();
/// ```
///
/// ```swift
/// let solver = CCDIKSolver(mesh, iks)
/// solver.update()
/// ```
@MainActor
public final class CCDIKSolver {
    /// The target and effector configuration for an IK chain.
    @ThreeMemberwiseInit
    public struct IK: Sendable, Equatable {
        /// The target bone index in the skeleton bone array.
        public var target: Int
        /// The effector bone index in the skeleton bone array.
        public var effector: Int
        /// The links in the chain.
        public var links: [BoneLink]
        /// The number of solver iterations.
        @ThreeInit(default: 1)
        public var iteration: Int
        /// The minimum rotation angle in a step, in radians.
        @ThreeInit(default: nil)
        public var minAngle: CGFloat?
        /// The maximum rotation angle in a step, in radians.
        @ThreeInit(default: nil)
        public var maxAngle: CGFloat?
        /// The blend factor applied to this chain.
        @ThreeInit(default: nil)
        public var blendFactor: CGFloat?
    }

    /// A link in an IK chain.
    @ThreeMemberwiseInit
    public struct BoneLink: Sendable, Equatable {
        /// The bone index in the skeleton bone array.
        public var index: Int
        /// The rotation axis limitation.
        @ThreeInit(default: nil)
        public var limitation: Vector3?
        /// The minimum rotation limit in radians.
        @ThreeInit(default: nil)
        public var rotationMin: Vector3?
        /// The maximum rotation limit in radians.
        @ThreeInit(default: nil)
        public var rotationMax: Vector3?
        /// Whether the link participates in solving.
        @ThreeInit(default: true)
        public var enabled: Bool
    }

    /// The skinned mesh.
    public var mesh: SkinnedMesh

    /// The IK objects.
    public var iks: [IK]

    private var initialQuaternions: [[Quaternion]]
    private var workingQuaternion = Quaternion()

    /// Creates a solver for the given skinned mesh and IK chains.
    public init(_ mesh: SkinnedMesh, _ iks: [IK] = []) {
        self.mesh = mesh
        self.iks = iks
        initialQuaternions = iks.map { ik in
            (0..<ik.links.count).map { _ in Quaternion() }
        }
        validate()
    }

    /// Updates all IK chains.
    @discardableResult
    public func update(globalBlendFactor: CGFloat = 1.0) -> CCDIKSolver {
        for index in 0..<iks.count {
            _ = updateOne(iks[index], chainIndex: index, overrideBlend: globalBlendFactor)
        }
        return self
    }

    /// Updates one IK chain.
    @discardableResult
    public func updateOne(_ ik: IK, overrideBlend: CGFloat = 1.0) -> CCDIKSolver {
        guard let index = iks.firstIndex(of: ik) else {
            return self
        }
        return updateOne(ik, chainIndex: index, overrideBlend: overrideBlend)
    }

    private func updateOne(
        _ ik: IK,
        chainIndex: Int,
        overrideBlend: CGFloat,
    ) -> CCDIKSolver {
        let chainBlend = ik.blendFactor ?? overrideBlend
        let bones = mesh.skeleton.bones
        let effector = bones[ik.effector]
        let target = bones[ik.target]
        var targetPos = Vector3()
        targetPos.setFromMatrixPosition(target.matrixWorld)
        let links = ik.links
        let iteration = max(ik.iteration, 1)

        if chainBlend < 1.0 {
            for j in 0..<links.count {
                initialQuaternions[chainIndex][j].copy(bones[links[j].index].quaternion)
            }
        }

        var linkPos = Vector3()
        var invLinkQ = Quaternion()
        var linkScale = Vector3()
        var effectorPos = Vector3()
        var effectorVec = Vector3()
        var targetVec = Vector3()
        var axis = Vector3()
        var vector = Vector3()
        var center = Vector3()
        var quaternion = Quaternion()

        for _ in 0..<iteration {
            var rotated = false
            for j in 0..<links.count {
                if !links[j].enabled {
                    break
                }
                let link = bones[links[j].index]
                let limitation = links[j].limitation
                let rotationMin = links[j].rotationMin
                let rotationMax = links[j].rotationMax

                link.matrixWorld.decompose(&linkPos, &invLinkQ, &linkScale)
                invLinkQ.invert()
                effectorPos.setFromMatrixPosition(effector.matrixWorld)

                effectorVec.subVectors(effectorPos, linkPos)
                effectorVec.applyQuaternion(invLinkQ)
                effectorVec.normalize()

                targetVec.subVectors(targetPos, linkPos)
                targetVec.applyQuaternion(invLinkQ)
                targetVec.normalize()

                var angle = targetVec.dot(effectorVec)
                if angle > 1.0 {
                    angle = 1.0
                } else if angle < -1.0 {
                    angle = -1.0
                }
                angle = CGFloat(acos(Double(angle)))

                if angle < 1e-5 {
                    continue
                }
                if let minAngle = ik.minAngle, angle < minAngle {
                    angle = minAngle
                }
                if let maxAngle = ik.maxAngle, angle > maxAngle {
                    angle = maxAngle
                }

                axis.crossVectors(effectorVec, targetVec)
                axis.normalize()
                quaternion.setFromAxisAngle(axis, angle)
                link.quaternion.multiply(quaternion)

                if let limitation {
                    var c = link.quaternion.w
                    if c > 1.0 {
                        c = 1.0
                    }
                    let dot =
                        link.quaternion.x * limitation.x
                        + link.quaternion.y * limitation.y
                        + link.quaternion.z * limitation.z
                    let sign: CGFloat = dot < 0 ? -1 : 1
                    let c2 = sign * CGFloat(sqrt(Double(max(0, 1 - c * c))))
                    link.quaternion.set(
                        limitation.x * c2,
                        limitation.y * c2,
                        limitation.z * c2,
                        c,
                    )
                }

                if rotationMin != nil || rotationMax != nil {
                    vector.setFromEuler(link.rotation)
                    if let rotationMin, let rotationMax {
                        center.addVectors(rotationMin, rotationMax)
                        center.multiplyScalar(0.5)
                        vector.x =
                            center.x
                            + MathUtils.euclideanModulo(vector.x - center.x + CGFloat.pi, 2 * CGFloat.pi)
                            - CGFloat.pi
                        vector.y =
                            center.y
                            + MathUtils.euclideanModulo(vector.y - center.y + CGFloat.pi, 2 * CGFloat.pi)
                            - CGFloat.pi
                        vector.z =
                            center.z
                            + MathUtils.euclideanModulo(vector.z - center.z + CGFloat.pi, 2 * CGFloat.pi)
                            - CGFloat.pi
                    }
                    if let rotationMin {
                        vector.max(rotationMin)
                    }
                    if let rotationMax {
                        vector.min(rotationMax)
                    }
                    link.rotation.setFromVector3(vector)
                }

                link.updateMatrixWorld(true)
                rotated = true
            }
            if !rotated {
                break
            }
        }

        if chainBlend < 1.0 {
            for j in 0..<links.count {
                let link = bones[links[j].index]
                workingQuaternion.copy(initialQuaternions[chainIndex][j])
                workingQuaternion.slerp(link.quaternion, chainBlend)
                link.quaternion.copy(workingQuaternion)
                link.updateMatrixWorld(true)
            }
        }

        return self
    }

    /// Creates a helper for visualizing the IK chains.
    public func createHelper(_ sphereSize: CGFloat) -> CCDIKHelper {
        CCDIKHelper(mesh, iks, sphereSize)
    }

    private func validate() {
        let bones = mesh.skeleton.bones
        for ik in iks {
            let effector = bones[ik.effector]
            var link0 = effector
            for link in ik.links {
                let link1 = bones[link.index]
                if link0.parent !== link1 {
                    ThreeCore.warn(
                        "THREE.CCDIKSolver: bone \(link0.name) is not the child of bone \(link1.name)"
                    )
                }
                link0 = link1
            }
        }
    }
}

/// Helper for visualizing IK bones.
///
/// ```js
/// const helper = solver.createHelper( 0.25 );
/// scene.add( helper );
/// ```
///
/// ```swift
/// let helper = solver.createHelper(0.25)
/// scene.add(helper)
/// ```
@MainActor
public final class CCDIKHelper: Object3D {
    /// The skinned mesh this helper refers to.
    public var root: SkinnedMesh

    /// The IK objects.
    public var iks: [CCDIKSolver.IK]

    /// The sphere geometry shared by the helper meshes.
    public var sphereGeometry: SphereGeometry

    /// The material for target spheres.
    public var targetSphereMaterial: MeshBasicMaterial

    /// The material for effector spheres.
    public var effectorSphereMaterial: MeshBasicMaterial

    /// The material for link spheres.
    public var linkSphereMaterial: MeshBasicMaterial

    /// The material for chain lines.
    public var lineMaterial: LineBasicMaterial

    /// Creates an IK helper for the given mesh and chains.
    public init(
        _ mesh: SkinnedMesh,
        _ iks: [CCDIKSolver.IK] = [],
        _ sphereSize: CGFloat = 0.25,
    ) {
        root = mesh
        self.iks = iks
        sphereGeometry = SphereGeometry(sphereSize, 16, 8)
        targetSphereMaterial = MeshBasicMaterial(
            parameters: .init(
                transparent: true,
                depthTest: false,
                depthWrite: false,
                color: Color(0xff8888),
            )
        )
        effectorSphereMaterial = MeshBasicMaterial(
            parameters: .init(
                transparent: true,
                depthTest: false,
                depthWrite: false,
                color: Color(0x88ff88),
            )
        )
        linkSphereMaterial = MeshBasicMaterial(
            parameters: .init(
                transparent: true,
                depthTest: false,
                depthWrite: false,
                color: Color(0x8888ff),
            )
        )
        lineMaterial = LineBasicMaterial(
            parameters: .init(
                transparent: true,
                depthTest: false,
                depthWrite: false,
                color: Color(0xff0000),
            )
        )
        super.init()
        matrix.copy(mesh.matrixWorld)
        matrixAutoUpdate = false
        initialize()
    }

    public required init() {
        root = SkinnedMesh()
        iks = []
        sphereGeometry = SphereGeometry()
        targetSphereMaterial = MeshBasicMaterial()
        effectorSphereMaterial = MeshBasicMaterial()
        linkSphereMaterial = MeshBasicMaterial()
        lineMaterial = LineBasicMaterial()
        super.init()
        matrixAutoUpdate = false
        initialize()
    }

    private func initialize() {
        for ik in iks {
            add(Mesh(sphereGeometry, targetSphereMaterial))
            add(Mesh(sphereGeometry, effectorSphereMaterial))
            for _ in ik.links {
                add(Mesh(sphereGeometry, linkSphereMaterial))
            }
            let geometry = BufferGeometry()
            let vertices = [CGFloat](repeating: 0, count: (2 + ik.links.count) * 3)
            geometry.setAttribute("position", Float32BufferAttribute(vertices, 3))
            add(Line(geometry, lineMaterial))
        }
    }

    private func getPosition(_ bone: Bone, _ matrixWorldInv: Matrix4) -> Vector3 {
        var vector = Vector3()
        vector.setFromMatrixPosition(bone.matrixWorld)
        vector.applyMatrix4(matrixWorldInv)
        return vector
    }

    private func setPosition(
        _ attribute: BufferAttribute,
        _ index: Int,
        _ bone: Bone,
        _ matrixWorldInv: Matrix4,
    ) {
        let value = getPosition(bone, matrixWorldInv)
        attribute.setXYZ(index, value.x, value.y, value.z)
    }

    public override func updateMatrixWorld(_ force: Bool = false) {
        let mesh = root
        if visible {
            var offset = 0
            let bones = mesh.skeleton.bones
            var matrixWorldInv = Matrix4()
            matrixWorldInv.copy(mesh.matrixWorld)
            matrixWorldInv.invert()
            for ik in iks {
                let targetBone = bones[ik.target]
                let effectorBone = bones[ik.effector]
                let targetMesh = children[offset]
                offset += 1
                let effectorMesh = children[offset]
                offset += 1
                targetMesh.position.copy(getPosition(targetBone, matrixWorldInv))
                effectorMesh.position.copy(getPosition(effectorBone, matrixWorldInv))
                for link in ik.links {
                    let linkBone = bones[link.index]
                    let linkMesh = children[offset]
                    offset += 1
                    linkMesh.position.copy(getPosition(linkBone, matrixWorldInv))
                }
                let line = children[offset]
                offset += 1
                if let line = line as? Line,
                    let attribute = line.geometry.attributes["position"] as? BufferAttribute
                {
                    setPosition(attribute, 0, targetBone, matrixWorldInv)
                    setPosition(attribute, 1, effectorBone, matrixWorldInv)
                    for (index, link) in ik.links.enumerated() {
                        setPosition(attribute, index + 2, bones[link.index], matrixWorldInv)
                    }
                    attribute.needsUpdate = true
                }
            }
        }
        matrix.copy(mesh.matrixWorld)
        super.updateMatrixWorld(force)
    }

    /// Frees the GPU-related resources allocated by this instance.
    public override func dispose() {
        sphereGeometry.dispose()
        targetSphereMaterial.dispose()
        effectorSphereMaterial.dispose()
        linkSphereMaterial.dispose()
        lineMaterial.dispose()
        for child in children {
            if let line = child as? Line {
                line.geometry.dispose()
            }
        }
    }
}
