import CoreGraphics
import Foundation
import Testing
import ThreeMath

@testable import ThreeCore

private let identityElements: [CGFloat] = [
    1, 0, 0, 0,
    0, 1, 0, 0,
    0, 0, 1, 0,
    0, 0, 0, 1,
]

private func translationElements(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat) -> [CGFloat] {
    [
        1, 0, 0, 0,
        0, 1, 0, 0,
        0, 0, 1, 0,
        x, y, z, 1,
    ]
}

private func expectMatrix(_ matrix: Matrix4, _ expected: [CGFloat], tolerance: CGFloat = 0.001) {
    expectElementsClose(matrix.elements, expected, tolerance: tolerance)
}

@MainActor
@Suite("Object3D")
struct Object3DTests {
    @Test("Extending")
    func extending() {
        let object = Object3D()
        let base: EventDispatcher = object
        #expect(base === object)
    }

    @Test("Instancing")
    func instancing() {
        let object = Object3D()
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
        #expect(object.children.isEmpty)
        #expect(object.parent == nil)
    }

    @Test("type")
    func type() {
        let object = Object3D()
        #expect(object.type == "Object3D")
    }

    @Test("DEFAULT_UP")
    func defaultUp() {
        let currentDefaultUp = Object3D.DEFAULT_UP.clone()
        defer { Object3D.DEFAULT_UP = currentDefaultUp }

        #expect(Object3D.DEFAULT_UP.equals(Vector3(0, 1, 0)))

        let object = Object3D()
        #expect(object.up.equals(Vector3(0, 1, 0)))

        Object3D.DEFAULT_UP = Vector3(0, 0, 1)
        let object2 = Object3D()
        #expect(object2.up.equals(Vector3(0, 0, 1)))
    }

    @Test("DEFAULT_MATRIX_AUTO_UPDATE")
    func defaultMatrixAutoUpdate() {
        let currentDefault = Object3D.DEFAULT_MATRIX_AUTO_UPDATE
        defer { Object3D.DEFAULT_MATRIX_AUTO_UPDATE = currentDefault }

        #expect(currentDefault)

        let object = Object3D()
        #expect(object.matrixAutoUpdate)

        Object3D.DEFAULT_MATRIX_AUTO_UPDATE = false
        let object2 = Object3D()
        #expect(!object2.matrixAutoUpdate)
    }

    @Test("isObject3D")
    func isObject3D() {
        let object = Object3D()
        #expect(object.isObject3D)
    }

    @Test("applyMatrix4")
    func applyMatrix4() {
        let a = Object3D()
        var m = Matrix4()
        let expectedPos = Vector3(x, y, z)
        let expectedQuat = Quaternion(0.5 * CGFloat(2).squareRoot(), 0, 0, 0.5 * CGFloat(2).squareRoot())

        m.makeRotationX(.pi / 2)
        m.setPosition(Vector3(x, y, z))

        a.applyMatrix4(m)

        #expect(a.position.equals(expectedPos))
        #expect(abs(a.quaternion.x - expectedQuat.x) <= eps)
        #expect(abs(a.quaternion.y - expectedQuat.y) <= eps)
        #expect(abs(a.quaternion.z - expectedQuat.z) <= eps)
    }

    @Test("applyMatrix4 (pivot)")
    func applyMatrix4Pivot() {
        let object = Object3D()
        object.position.set(1, 2, 3)
        object.rotation.set(0.3, -0.7, 1.2)
        object.scale.set(2, 3, 4)
        object.pivot = Vector3(1, -2, 3)
        object.updateMatrix()

        var m = Matrix4()
        m.makeRotationY(0.4)
        m.setPosition(3, -2, 1)
        var expectedMatrix = m.clone()
        expectedMatrix.multiply(object.matrix)

        object.applyMatrix4(m)
        object.updateMatrix()

        #expect(matrixEquals4(object.matrix, expectedMatrix, tolerance: 0.001))
    }

    @Test("applyQuaternion")
    func applyQuaternion() {
        let a = Object3D()
        let sqrt = 0.5 * CGFloat(2).squareRoot()
        let quat = Quaternion(0, sqrt, 0, sqrt)
        let expected = Quaternion(sqrt / 2, sqrt / 2, 0, 0)

        a.quaternion.set(0.25, 0.25, 0.25, 0.25)
        a.applyQuaternion(quat)

        #expect(abs(a.quaternion.x - expected.x) <= eps)
        #expect(abs(a.quaternion.y - expected.y) <= eps)
        #expect(abs(a.quaternion.z - expected.z) <= eps)
    }

    @Test("setRotationFromAxisAngle")
    func setRotationFromAxisAngle() {
        let a = Object3D()
        var axis = Vector3(0, 1, 0)
        var angle = CGFloat.pi
        let expected = Euler(-.pi, 0, -.pi)
        var euler = Euler()

        a.setRotationFromAxisAngle(axis, angle)
        var world = Quaternion()
        a.getWorldQuaternion(&world)
        euler.setFromQuaternion(world)
        #expect(eulerEquals(euler, expected, tolerance: 0.001))

        axis.set(1, 0, 0)
        angle = 0
        let expected2 = Euler(0, 0, 0)

        a.setRotationFromAxisAngle(axis, angle)
        a.getWorldQuaternion(&world)
        euler.setFromQuaternion(world)
        #expect(eulerEquals(euler, expected2, tolerance: 0.001))
    }

    @Test("setRotationFromEuler")
    func setRotationFromEuler() {
        let a = Object3D()
        let rotation = Euler(45 / RadToDeg, 0, .pi)
        let expected = rotation.clone()
        var euler = Euler()
        var world = Quaternion()

        a.setRotationFromEuler(rotation)
        a.getWorldQuaternion(&world)
        euler.setFromQuaternion(world)
        #expect(eulerEquals(euler, expected, tolerance: 0.001))
    }

    @Test("setRotationFromMatrix")
    func setRotationFromMatrix() {
        let a = Object3D()
        var m = Matrix4()
        let eye = Vector3(0, 0, 0)
        let target = Vector3(0, 1, -1)
        let up = Vector3(0, 1, 0)
        var euler = Euler()
        var world = Quaternion()

        m.lookAt(eye, target, up)
        a.setRotationFromMatrix(m)
        a.getWorldQuaternion(&world)
        euler.setFromQuaternion(world)
        expectClose(euler.x * RadToDeg, 45, tolerance: 0.01)
    }

    @Test("setRotationFromQuaternion")
    func setRotationFromQuaternion() {
        let a = Object3D()
        var rotation = Quaternion()
        rotation.setFromEuler(Euler(.pi, 0, -.pi))
        var euler = Euler()
        var world = Quaternion()

        a.setRotationFromQuaternion(rotation)
        a.getWorldQuaternion(&world)
        euler.setFromQuaternion(world)
        #expect(eulerEquals(euler, Euler(.pi, 0, -.pi), tolerance: 0.001))
    }

    @Test("rotateX")
    func rotateX() {
        let obj = Object3D()
        let angleInRad: CGFloat = 1.562
        obj.rotateX(angleInRad)
        expectClose(obj.rotation.x, angleInRad, tolerance: 0.001)
    }

    @Test("rotateY")
    func rotateY() {
        let obj = Object3D()
        let angleInRad: CGFloat = -0.346
        obj.rotateY(angleInRad)
        expectClose(obj.rotation.y, angleInRad, tolerance: 0.001)
    }

    @Test("rotateZ")
    func rotateZ() {
        let obj = Object3D()
        let angleInRad: CGFloat = 1
        obj.rotateZ(angleInRad)
        expectClose(obj.rotation.z, angleInRad, tolerance: 0.001)
    }

    @Test("translateOnAxis")
    func translateOnAxis() {
        let obj = Object3D()
        obj.translateOnAxis(Vector3(1, 0, 0), 1)
        obj.translateOnAxis(Vector3(0, 1, 0), 1.23)
        obj.translateOnAxis(Vector3(0, 0, 1), -4.56)

        expectClose(obj.position.x, 1, tolerance: 0.001)
        expectClose(obj.position.y, 1.23, tolerance: 0.001)
        expectClose(obj.position.z, -4.56, tolerance: 0.001)
    }

    @Test("translateX")
    func translateX() {
        let obj = Object3D()
        obj.translateX(1.234)
        expectClose(obj.position.x, 1.234, tolerance: 0.001)
    }

    @Test("translateY")
    func translateY() {
        let obj = Object3D()
        obj.translateY(1.234)
        expectClose(obj.position.y, 1.234, tolerance: 0.001)
    }

    @Test("translateZ")
    func translateZ() {
        let obj = Object3D()
        obj.translateZ(1.234)
        expectClose(obj.position.z, 1.234, tolerance: 0.001)
    }

    @Test("localToWorld")
    func localToWorld() {
        var v = Vector3()
        let expectedPosition = Vector3(5, -1, -4)

        let parent = Object3D()
        let child = Object3D()

        parent.position.set(1, 0, 0)
        parent.rotation.set(0, .pi / 2, 0)
        parent.scale.set(2, 1, 1)

        child.position.set(0, 1, 0)
        child.rotation.set(.pi / 2, 0, 0)
        child.scale.set(1, 2, 1)

        parent.add(child)
        parent.updateMatrixWorld()

        v.set(2, 2, 2)
        child.localToWorld(&v)

        expectClose(v, expectedPosition, tolerance: 0.001)
    }

    @Test("worldToLocal")
    func worldToLocal() {
        var v = Vector3()
        let expectedPosition = Vector3(-1, 0.5, -1)

        let parent = Object3D()
        let child = Object3D()

        parent.position.set(1, 0, 0)
        parent.rotation.set(0, .pi / 2, 0)
        parent.scale.set(2, 1, 1)

        child.position.set(0, 1, 0)
        child.rotation.set(.pi / 2, 0, 0)
        child.scale.set(1, 2, 1)

        parent.add(child)
        parent.updateMatrixWorld()

        v.set(2, 2, 2)
        child.worldToLocal(&v)

        expectClose(v, expectedPosition, tolerance: 0.001)
    }

    @Test("lookAt")
    func lookAt() {
        let obj = Object3D()
        obj.lookAt(Vector3(0, -1, 1))
        expectClose(obj.rotation.x * RadToDeg, 45, tolerance: 0.01)
    }

    @Test("add/remove/removeFromParent/clear")
    func addRemove() {
        let a = Object3D()
        let child1 = Object3D()
        let child2 = Object3D()

        #expect(a.children.count == 0)

        a.add(child1)
        #expect(a.children.count == 1)
        #expect(a.children[0] === child1)

        a.add(child2)
        #expect(a.children.count == 2)
        #expect(a.children[1] === child2)
        #expect(a.children[0] === child1)

        a.remove(child1)
        #expect(a.children.count == 1)
        #expect(a.children[0] === child2)

        a.add(child1)
        a.remove(child1, child2)
        #expect(a.children.count == 0)

        child1.add(child2)
        #expect(child1.children.count == 1)
        a.add(child2)
        #expect(a.children.count == 1)
        #expect(a.children[0] === child2)
        #expect(child1.children.count == 0)

        a.add(child1)
        #expect(a.children.count == 2)
        a.clear()
        #expect(a.children.count == 0)
        #expect(child1.parent == nil)
        #expect(child2.parent == nil)

        a.add(child1)
        #expect(a.children.count == 1)
        child1.removeFromParent()
        #expect(a.children.count == 0)
        #expect(child1.parent == nil)
    }

    @Test("attach")
    func attach() {
        let object = Object3D()
        let oldParent = Object3D()
        let newParent = Object3D()
        var expectedMatrixWorld = Matrix4()

        object.position.set(1, 2, 3)
        object.rotation.set(.pi / 2, .pi / 3, .pi / 4)
        object.scale.set(2, 3, 4)
        newParent.position.set(4, 5, 6)
        newParent.rotation.set(.pi / 5, .pi / 6, .pi / 7)
        newParent.scale.set(5, 5, 5)

        object.updateMatrixWorld()
        newParent.updateMatrixWorld()
        expectedMatrixWorld.copy(object.matrixWorld)

        newParent.attach(object)

        #expect(object.parent === newParent)
        #expect(!oldParent.children.contains { $0 === object })
        #expect(matrixEquals4(expectedMatrixWorld, object.matrixWorld, tolerance: 0.001))

        object.position.set(1, 2, 3)
        object.rotation.set(.pi / 2, .pi / 3, .pi / 4)
        object.scale.set(2, 3, 4)
        oldParent.position.set(4, 5, 6)
        oldParent.rotation.set(.pi / 5, .pi / 6, .pi / 7)
        oldParent.scale.set(5, 5, 5)
        newParent.position.set(7, 8, 9)
        newParent.rotation.set(.pi / 8, .pi / 9, .pi / 10)
        newParent.scale.set(6, 6, 6)

        oldParent.add(object)
        oldParent.updateMatrixWorld()
        newParent.updateMatrixWorld()
        expectedMatrixWorld.copy(object.matrixWorld)

        newParent.attach(object)

        #expect(object.parent === newParent)
        #expect(newParent.children.contains { $0 === object })
        #expect(!oldParent.children.contains { $0 === object })
        #expect(matrixEquals4(expectedMatrixWorld, object.matrixWorld, tolerance: 0.001))
    }

    @Test("attach (pivot)")
    func attachPivot() {
        let object = Object3D()
        object.position.set(1, 2, 3)
        object.rotation.set(0.3, -0.7, 1.2)
        object.scale.set(2, 3, 4)
        object.pivot = Vector3(1, -2, 3)
        object.updateMatrixWorld()

        let expectedMatrixWorld = object.matrixWorld.clone()

        let parent = Object3D()
        parent.position.set(4, 5, 6)
        parent.rotation.set(0.2, 0.4, 0.6)
        parent.attach(object)

        #expect(matrixEquals4(object.matrixWorld, expectedMatrixWorld, tolerance: 0.001))
    }

    @Test("getObjectById/getObjectByName/getObjectByProperty")
    func getObjectBy() {
        let parent = Object3D()
        let childName = Object3D()
        let childId = Object3D()
        let childNothing = Object3D()

        parent.userData["prop"] = true
        childName.name = "foo"
        parent.add(childName, childId, childNothing)

        #expect(parent.getObjectByProperty("prop", true) === parent)
        #expect(parent.getObjectByName("foo") === childName)
        #expect(parent.getObjectById(parent.id + 2) === childId)
        #expect(parent.getObjectByProperty("no-property", "no-value") == nil)
    }

    @Test("getObjectsByProperty")
    func getObjectsByProperty() {
        let parent = Object3D()
        let childName = Object3D()
        let childNothing = Object3D()
        let childName2 = Object3D()
        let childName3 = Object3D()

        childName.name = "foo"
        childName2.name = "foo"
        childName3.name = "foo"
        childName2.add(childName3)
        childName.add(childName2)
        parent.add(childName, childNothing)

        let matches = parent.getObjectsByProperty("name", "foo")
        #expect(matches.count == 3)
        #expect(matches.allSatisfy { $0.name == "foo" })
    }

    @Test("getWorldPosition")
    func getWorldPosition() {
        let a = Object3D()
        let b = Object3D()
        let expectedSingle = Vector3(x, y, z)
        let expectedParent = Vector3(x, y, 0)
        let expectedChild = Vector3(x, y, 7)
        var position = Vector3()

        a.translateX(x)
        a.translateY(y)
        a.translateZ(z)

        a.getWorldPosition(&position)
        expectClose(position, expectedSingle, tolerance: 0.001)

        b.translateZ(7)
        a.add(b)
        a.translateZ(-z)

        a.getWorldPosition(&position)
        expectClose(position, expectedParent, tolerance: 0.001)
        b.getWorldPosition(&position)
        expectClose(position, expectedChild, tolerance: 0.001)
    }

    @Test("getWorldScale")
    func getWorldScale() {
        let a = Object3D()
        var m = Matrix4()
        m.makeScale(x, y, z)
        let expected = Vector3(x, y, z)
        var scale = Vector3()

        a.applyMatrix4(m)

        a.getWorldScale(&scale)
        expectClose(scale, expected, tolerance: 0.001)
    }

    @Test("getWorldDirection")
    func getWorldDirection() {
        let a = Object3D()
        let expected = Vector3(0, -0.5 * CGFloat(2).squareRoot(), 0.5 * CGFloat(2).squareRoot())
        var direction = Vector3()

        a.lookAt(Vector3(0, -1, 1))
        a.getWorldDirection(&direction)

        expectClose(direction, expected, tolerance: 0.001)
    }

    @Test("localTransformVariableInstantiation")
    func localTransformVariableInstantiation() {
        let a = Object3D()
        let b = Object3D()
        let c = Object3D()
        let d = Object3D()

        var direction = Vector3()
        a.getWorldDirection(&direction)
        a.lookAt(Vector3(0, -1, 1))
        #expect(true)

        var position = Vector3()
        b.getWorldPosition(&position)
        b.lookAt(Vector3(0, -1, 1))
        #expect(true)

        var quaternion = Quaternion()
        c.getWorldQuaternion(&quaternion)
        c.lookAt(Vector3(0, -1, 1))
        #expect(true)

        var scale = Vector3()
        d.getWorldScale(&scale)
        d.lookAt(Vector3(0, -1, 1))
        #expect(true)
    }

    @Test("traverse/traverseVisible/traverseAncestors")
    func traverse() {
        let a = Object3D()
        let b = Object3D()
        let c = Object3D()
        let d = Object3D()
        var names: [String] = []
        let expectedNormal = ["parent", "child", "childchild 1", "childchild 2"]
        let expectedVisible = ["parent", "child", "childchild 2"]
        let expectedAncestors = ["child", "parent"]

        a.name = "parent"
        b.name = "child"
        c.name = "childchild 1"
        c.visible = false
        d.name = "childchild 2"

        b.add(c)
        b.add(d)
        a.add(b)

        a.traverse { names.append($0.name) }
        #expect(names == expectedNormal)

        names = []
        a.traverseVisible { names.append($0.name) }
        #expect(names == expectedVisible)

        names = []
        c.traverseAncestors { names.append($0.name) }
        #expect(names == expectedAncestors)
    }

    @Test("updateMatrix")
    func updateMatrix() {
        let a = Object3D()
        a.position.set(2, 3, 4)
        a.quaternion.set(5, 6, 7, 8)
        a.scale.set(9, 10, 11)

        expectMatrix(a.matrix, identityElements)

        a.updateMatrix()

        expectMatrix(
            a.matrix,
            [
                -1521, 1548, -234, 0,
                -520, -1470, 1640, 0,
                1826, 44, -1331, 0,
                2, 3, 4, 1,
            ],
        )

        #expect(a.matrixWorldNeedsUpdate == true)
    }

    @Test("updateMatrixWorld")
    func updateMatrixWorld() {
        let parent = Object3D()
        let child = Object3D()

        parent.position.set(1, 2, 3)
        child.position.set(4, 5, 6)
        parent.add(child)

        parent.updateMatrixWorld()

        expectMatrix(parent.matrix, translationElements(1, 2, 3))
        expectMatrix(parent.matrixWorld, translationElements(1, 2, 3))
        expectMatrix(child.matrix, translationElements(4, 5, 6))
        expectMatrix(child.matrixWorld, translationElements(5, 7, 9))
        #expect(!(parent.matrixWorldNeedsUpdate || child.matrixWorldNeedsUpdate))

        parent.position.set(0, 0, 0)
        parent.updateMatrix()

        expectMatrix(parent.matrixWorld, translationElements(1, 2, 3))

        child.position.set(0, 0, 0)
        parent.updateMatrixWorld()

        parent.position.set(1, 2, 3)
        parent.matrixAutoUpdate = false
        child.matrixAutoUpdate = false
        parent.updateMatrixWorld()

        expectMatrix(parent.matrix, identityElements)
        expectMatrix(parent.matrixWorld, identityElements)
        expectMatrix(child.matrixWorld, identityElements)

        parent.position.set(3, 2, 1)
        parent.updateMatrix()

        parent.matrixAutoUpdate = true
        child.matrixAutoUpdate = true
        parent.matrixWorldNeedsUpdate = true
        child.matrixWorldAutoUpdate = false
        parent.updateMatrixWorld()

        expectMatrix(child.matrixWorld, identityElements)

        child.position.set(0, 0, 0)
        parent.position.set(1, 2, 3)
        child.matrixWorldAutoUpdate = true
        parent.updateMatrixWorld()

        expectMatrix(child.matrixWorld, translationElements(1, 2, 3))

        child.position.set(0, 0, 0)
        child.matrixAutoUpdate = true
        parent.updateMatrixWorld()

        parent.position.set(1, 2, 3)
        parent.updateMatrix()
        parent.matrixAutoUpdate = false
        parent.matrixWorldNeedsUpdate = false

        parent.updateMatrixWorld(true)

        expectMatrix(parent.matrixWorld, translationElements(1, 2, 3))

        parent.position.set(0, 0, 0)
        child.position.set(0, 0, 0)
        parent.matrixAutoUpdate = true
        child.matrixAutoUpdate = true
        parent.updateMatrixWorld()

        parent.position.set(1, 2, 3)
        child.position.set(4, 5, 6)

        child.updateMatrixWorld()

        expectMatrix(parent.matrix, identityElements)
        expectMatrix(parent.matrixWorld, identityElements)
        expectMatrix(child.matrixWorld, translationElements(4, 5, 6))
    }

    @Test("updateWorldMatrix")
    func updateWorldMatrix() {
        let object = Object3D()
        let parent = Object3D()
        let child = Object3D()

        parent.add(object)
        object.add(child)

        parent.position.set(1, 2, 3)
        object.position.set(4, 5, 6)
        child.position.set(7, 8, 9)

        object.updateWorldMatrix()

        expectMatrix(parent.matrix, identityElements)
        expectMatrix(parent.matrixWorld, identityElements)
        expectMatrix(object.matrix, translationElements(4, 5, 6))
        expectMatrix(object.matrixWorld, translationElements(4, 5, 6))
        expectMatrix(child.matrix, identityElements)
        expectMatrix(child.matrixWorld, identityElements)

        object.matrix.identity()
        object.matrixWorld.identity()
        object.updateWorldMatrix(true, false)

        expectMatrix(parent.matrix, translationElements(1, 2, 3))
        expectMatrix(parent.matrixWorld, translationElements(1, 2, 3))
        expectMatrix(object.matrix, translationElements(4, 5, 6))
        expectMatrix(object.matrixWorld, translationElements(5, 7, 9))
        expectMatrix(child.matrix, identityElements)
        expectMatrix(child.matrixWorld, identityElements)

        parent.matrix.identity()
        parent.matrixWorld.identity()
        object.matrix.identity()
        object.matrixWorld.identity()
        object.updateWorldMatrix(false, true)

        expectMatrix(parent.matrix, identityElements)
        expectMatrix(parent.matrixWorld, identityElements)
        expectMatrix(object.matrix, translationElements(4, 5, 6))
        expectMatrix(object.matrixWorld, translationElements(4, 5, 6))
        expectMatrix(child.matrix, translationElements(7, 8, 9))
        expectMatrix(child.matrixWorld, translationElements(11, 13, 15))

        object.matrix.identity()
        object.matrixWorld.identity()
        child.matrix.identity()
        child.matrixWorld.identity()
        object.updateWorldMatrix(true, true)

        expectMatrix(parent.matrix, translationElements(1, 2, 3))
        expectMatrix(parent.matrixWorld, translationElements(1, 2, 3))
        expectMatrix(object.matrix, translationElements(4, 5, 6))
        expectMatrix(object.matrixWorld, translationElements(5, 7, 9))
        expectMatrix(child.matrix, translationElements(7, 8, 9))
        expectMatrix(child.matrixWorld, translationElements(12, 15, 18))

        object.matrix.identity()
        object.matrixWorld.identity()
        object.matrixAutoUpdate = false
        object.matrixWorldNeedsUpdate = true
        object.updateWorldMatrix(true, false)

        expectMatrix(object.matrix, identityElements)
        expectMatrix(object.matrixWorld, translationElements(1, 2, 3))

        parent.matrixWorldAutoUpdate = false
        child.matrixWorldAutoUpdate = false
        child.matrixWorld.identity()
        parent.matrixWorld.identity()
        child.updateWorldMatrix(true, true)

        expectMatrix(child.matrixWorld, identityElements)
        expectMatrix(parent.matrixWorld, identityElements)
    }

    @Test("toJSON")
    func toJSON() {
        let a = Object3D()
        let child = Object3D()
        let childChild = Object3D()

        a.name = "a's name"
        a.matrix.set(
            1,
            1,
            1,
            1,
            1,
            1,
            1,
            1,
            1,
            1,
            1,
            1,
            1,
            1,
            1,
            1,
        )
        a.visible = false
        a.castShadow = true
        a.receiveShadow = true
        a.userData["foo"] = "bar"
        a.up.set(1, 0, 0)

        child.uuid = "5D4E9AE8-DA61-4912-A575-71A5BE3D72CD"
        childChild.uuid = "B43854B3-E970-4E85-BD41-AAF8D7BFA189"
        child.add(childChild)
        a.add(child)

        var out = a.toJSON()
        var object = out["object"] as? [String: Any] ?? [:]
        object["uuid"] = "0A1E4F43-CB5B-4097-8F82-DC2969C0B8C2"
        out["object"] = object

        let gold: [String: Any] = [
            "metadata": [
                "version": 4.7,
                "type": "Object",
                "generator": "Object3D.toJSON",
            ],
            "object": [
                "uuid": "0A1E4F43-CB5B-4097-8F82-DC2969C0B8C2",
                "type": "Object3D",
                "name": "a's name",
                "castShadow": true,
                "receiveShadow": true,
                "visible": false,
                "frustumCulled": true,
                "renderOrder": 0,
                "static": false,
                "matrixAutoUpdate": true,
                "userData": ["foo": "bar"],
                "layers": 1,
                "matrix": [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1],
                "up": [1, 0, 0],
                "children": [
                    [
                        "uuid": "5D4E9AE8-DA61-4912-A575-71A5BE3D72CD",
                        "type": "Object3D",
                        "name": "",
                        "castShadow": false,
                        "receiveShadow": false,
                        "visible": true,
                        "frustumCulled": true,
                        "renderOrder": 0,
                        "static": false,
                        "matrixAutoUpdate": true,
                        "layers": 1,
                        "matrix": [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1],
                        "up": [0, 1, 0],
                        "children": [
                            [
                                "uuid": "B43854B3-E970-4E85-BD41-AAF8D7BFA189",
                                "type": "Object3D",
                                "name": "",
                                "castShadow": false,
                                "receiveShadow": false,
                                "visible": true,
                                "frustumCulled": true,
                                "renderOrder": 0,
                                "static": false,
                                "matrixAutoUpdate": true,
                                "layers": 1,
                                "matrix": [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1],
                                "up": [0, 1, 0],
                            ]
                        ],
                    ]
                ],
            ],
        ]

        #expect(canonicalJSON(out) == canonicalJSON(gold))
    }

    @Test("clone")
    func clone() {
        let b = Object3D()
        let a = b.clone()

        #expect(a !== b)
        a.uuid = b.uuid
        expectObjectsEqual(a, b)
    }

    @Test("copy")
    func copy() {
        let a = Object3D()
        let b = Object3D()
        let child = Object3D()
        let childChild = Object3D()

        a.name = "original"
        b.name = "to-be-copied"

        b.position.set(x, y, z)
        b.quaternion.set(x, y, z, w)
        b.scale.set(2, 3, 4)

        b.matrix.set(
            1,
            1,
            1,
            1,
            1,
            1,
            1,
            1,
            1,
            1,
            1,
            1,
            1,
            1,
            1,
            1,
        )
        b.matrixWorld.set(
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
            2,
        )

        b.matrixAutoUpdate = false
        b.matrixWorldNeedsUpdate = true
        b.layers.mask = 2
        b.visible = false
        b.castShadow = true
        b.receiveShadow = true
        b.frustumCulled = false
        b.renderOrder = 1
        b.userData["foo"] = "bar"

        child.add(childChild)
        b.add(child)

        a.copy(b, recursive: true)

        #expect(a.uuid != b.uuid)
        #expect(a.children[0].uuid != b.children[0].uuid)
        #expect(a.children[0].children[0].uuid != b.children[0].children[0].uuid)

        a.uuid = b.uuid
        a.children[0].uuid = b.children[0].uuid
        a.children[0].children[0].uuid = b.children[0].children[0].uuid

        expectObjectsEqual(a, b)
    }

    @Test("events and children")
    func events() {
        let parent = Object3D()
        let child = Object3D()
        var events: [String] = []

        child.addEventListener("added") { _ in events.append("added") }
        child.addEventListener("removed") { _ in events.append("removed") }
        parent.addEventListener("childadded") { _ in events.append("childadded") }
        parent.addEventListener("childremoved") { _ in events.append("childremoved") }

        parent.add(child)
        parent.remove(child)

        #expect(events == ["added", "childadded", "removed", "childremoved"])
    }

    @Test("onBeforeRender and onAfterRender closures")
    func renderCallbacks() {
        let object = Object3D()
        var called: [String] = []
        object.onBeforeRender = { _, _, _, _, _, _ in called.append("before") }
        object.onAfterRender = { _, _, _, _, _, _ in called.append("after") }

        object.onBeforeRender?(nil, nil, nil, nil, nil, nil)
        object.onAfterRender?(nil, nil, nil, nil, nil, nil)

        #expect(called == ["before", "after"])
    }

    @Test("raycast default hook")
    func raycastHook() {
        let object = Object3D()
        let raycaster = Raycaster()
        var intersections: [Raycaster.Intersection] = []
        #expect(object.raycast(raycaster, &intersections))
        #expect(intersections.isEmpty)
    }

    @Test("getWorldQuaternion")
    func getWorldQuaternion() {
        let parent = Object3D()
        parent.rotation.set(0, .pi / 2, 0)
        let child = Object3D()
        child.position.set(1, 0, 0)
        parent.add(child)

        var q = Quaternion()
        child.getWorldQuaternion(&q)
        expectClose(
            q,
            Quaternion(0, 0.5 * CGFloat(2).squareRoot(), 0, 0.5 * CGFloat(2).squareRoot()),
            tolerance: 0.001,
        )
    }

    @Test("dispose event")
    func dispose() {
        let object = Object3D()
        var disposed = false
        object.addEventListener("dispose") { _ in disposed = true }
        object.dispose()
        #expect(disposed)
    }
}

@MainActor
private func expectObjectsEqual(_ a: Object3D, _ b: Object3D) {
    #expect(a.name == b.name)
    #expect(a.up.equals(b.up))
    #expect(a.position.equals(b.position))
    #expect(a.rotation.equals(b.rotation))
    #expect(a.quaternion.equals(b.quaternion))
    #expect(a.scale.equals(b.scale))
    #expect(a.pivot == b.pivot)
    #expect(a.matrix.equals(b.matrix))
    #expect(a.matrixWorld.equals(b.matrixWorld))
    #expect(a.matrixAutoUpdate == b.matrixAutoUpdate)
    #expect(a.matrixWorldAutoUpdate == b.matrixWorldAutoUpdate)
    #expect(a.matrixWorldNeedsUpdate == b.matrixWorldNeedsUpdate)
    #expect(a.layers == b.layers)
    #expect(a.visible == b.visible)
    #expect(a.castShadow == b.castShadow)
    #expect(a.receiveShadow == b.receiveShadow)
    #expect(a.frustumCulled == b.frustumCulled)
    #expect(a.renderOrder == b.renderOrder)
    #expect(a.static == b.static)
    #expect(a.children.count == b.children.count)
    #expect(canonicalJSON(a.userData) == canonicalJSON(b.userData))

    for (left, right) in zip(a.children, b.children) {
        expectObjectsEqual(left, right)
    }
}
