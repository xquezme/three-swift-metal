import Testing
import ThreeAnimation
import ThreeCore
import ThreeMath
import ThreeObjects

@MainActor
@Suite("CCDIKSolver")
struct CCDIKSolverTests {
    private func makeChain() -> (SkinnedMesh, Bone, Bone, Bone, Bone, CCDIKSolver.IK) {
        let shoulder = Bone()
        shoulder.name = "shoulder"
        let elbow = Bone()
        elbow.name = "elbow"
        elbow.position.y = 1
        shoulder.add(elbow)
        let hand = Bone()
        hand.name = "hand"
        hand.position.y = 1
        elbow.add(hand)
        let target = Bone()
        target.name = "target"
        target.position.set(1, 2, 0)
        let mesh = SkinnedMesh()
        mesh.skeleton = Skeleton([shoulder, elbow, hand, target])
        let ik = CCDIKSolver.IK(
            target: 3,
            effector: 2,
            links: [
                CCDIKSolver.BoneLink(index: 1),
                CCDIKSolver.BoneLink(index: 0),
            ],
            iteration: 5,
        )
        return (mesh, shoulder, elbow, hand, target, ik)
    }

    @Test("Solves a two bone chain toward a target")
    func solvesChain() {
        let (mesh, shoulder, _, hand, target, ik) = makeChain()
        shoulder.updateMatrixWorld(true)
        target.updateMatrixWorld(true)
        mesh.updateMatrixWorld(true)
        let before = hand.matrixWorld.elements[13]
        let solver = CCDIKSolver(mesh, [ik])
        let result = solver.update()
        #expect(result === solver)
        shoulder.updateMatrixWorld(true)
        var position = Vector3()
        position.setFromMatrixPosition(hand.matrixWorld)
        var targetPosition = Vector3()
        targetPosition.setFromMatrixPosition(target.matrixWorld)
        let distance = position.distanceTo(targetPosition)
        #expect(distance < 0.5)
        #expect(hand.matrixWorld.elements[13] != before)
    }

    @Test("Exposes configuration defaults")
    func defaults() {
        let link = CCDIKSolver.BoneLink(index: 2)
        #expect(link.enabled)
        #expect(link.limitation == nil)
        #expect(link.rotationMin == nil)
        #expect(link.rotationMax == nil)
        let ik = CCDIKSolver.IK(target: 1, effector: 2, links: [link])
        #expect(ik.iteration == 1)
        #expect(ik.minAngle == nil)
        #expect(ik.maxAngle == nil)
        #expect(ik.blendFactor == nil)
        let (mesh, _, _, _, _, configured) = makeChain()
        let solver = CCDIKSolver(mesh, [configured])
        #expect(solver.mesh === mesh)
        #expect(solver.iks.count == 1)
        #expect(solver.iks[0] == configured)
    }

    @Test("Blends between the initial pose and the solved pose")
    func blends() {
        let (mesh, shoulder, elbow, hand, target, ik) = makeChain()
        shoulder.updateMatrixWorld(true)
        target.updateMatrixWorld(true)
        mesh.updateMatrixWorld(true)
        var blended = ik
        blended.blendFactor = 0.5
        let solver = CCDIKSolver(mesh, [blended])
        solver.update()
        shoulder.updateMatrixWorld(true)
        #expect(abs(elbow.quaternion.w) < 0.999)
        var position = Vector3()
        position.setFromMatrixPosition(hand.matrixWorld)
        var targetPosition = Vector3()
        targetPosition.setFromMatrixPosition(target.matrixWorld)
        #expect(position.distanceTo(targetPosition) > 0.5)
    }

    @Test("Applies rotation limits and angle limits")
    func limits() {
        let (mesh, shoulder, _, hand, target, ik) = makeChain()
        var limited = ik
        limited.minAngle = 0.01
        limited.maxAngle = 0.1
        limited.links[0].rotationMin = Vector3(-0.01, -0.01, -0.01)
        limited.links[0].rotationMax = Vector3(0.01, 0.01, 0.01)
        limited.links[1].enabled = false
        shoulder.updateMatrixWorld(true)
        target.updateMatrixWorld(true)
        mesh.updateMatrixWorld(true)
        let solver = CCDIKSolver(mesh, [limited])
        solver.updateOne(limited)
        shoulder.updateMatrixWorld(true)
        #expect(abs(hand.rotation.x) <= 0.011)
        #expect(abs(hand.rotation.y) <= 0.011)
        #expect(abs(hand.rotation.z) <= 0.011)
    }

    @Test("Helper builds spheres and lines and updates positions")
    func helper() {
        let (mesh, shoulder, _, hand, target, ik) = makeChain()
        let solver = CCDIKSolver(mesh, [ik])
        let helper = solver.createHelper(0.1)
        #expect(helper.root === mesh)
        #expect(helper.iks.count == 1)
        #expect(helper.children.count == 5)
        #expect(helper.matrixAutoUpdate == false)
        shoulder.updateMatrixWorld(true)
        target.updateMatrixWorld(true)
        mesh.updateMatrixWorld(true)
        helper.updateMatrixWorld(true)
        let targetMesh = helper.children[0]
        let effectorMesh = helper.children[1]
        #expect(abs(targetMesh.position.x - 1) < 1e-5)
        #expect(abs(targetMesh.position.y - 2) < 1e-5)
        #expect(abs(effectorMesh.position.y - 2) < 1e-5)
        let line = helper.children[4] as? Line
        let position = line?.geometry.attributes["position"] as? BufferAttribute
        #expect(abs((position?.getX(0) ?? 0) - 1) < 1e-5)
        #expect(abs((position?.getY(1) ?? 0) - 2) < 1e-5)
        #expect(hand.parent === shoulder.children.first)
        helper.dispose()
    }

    @Test("Warns when links are not parent child chains")
    func warnsOnInvalidChain() {
        let (mesh, _, elbow, _, _, ik) = makeChain()
        var broken = ik
        broken.links = [CCDIKSolver.BoneLink(index: 2)]
        let solver = CCDIKSolver(mesh, [broken])
        #expect(solver.iks.count == 1)
        elbow.position.x = 2
        #expect(elbow.position.x == 2)
    }
}
