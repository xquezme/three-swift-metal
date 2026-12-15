import Testing
import ThreeAnimation
import ThreeCore
import ThreeMath
import ThreeObjects

@MainActor
private func expectGroupState(
    _ testIndex: Int,
    _ group: AnimationObjectGroup,
    _ bindings: PropertyBindingList,
    _ path: String,
    _ cached: Int,
    _ roots: [Object3D],
) {
    var rootNodes: [Object3D] = []
    var pathsOk = true
    for index in group.nCachedObjects_..<bindings.count {
        let binding = bindings[index]
        if binding?.path != path {
            pathsOk = false
        }
        if let node = binding?.rootNode as? Object3D {
            rootNodes.append(node)
        }
    }

    var nodesOk = true
    for root in roots where !rootNodes.contains(where: { $0 === root }) {
        nodesOk = false
    }

    #expect(pathsOk, "\(testIndex) paths")
    #expect(nodesOk, "\(testIndex) nodes")
    #expect(group.nCachedObjects_ == cached, "\(testIndex) cache size")
    #expect(bindings.count - group.nCachedObjects_ == roots.count, "\(testIndex) object count")
}

@MainActor
@Suite("AnimationObjectGroup")
struct AnimationObjectGroupTests {
    @Test("Instancing")
    func instancing() {
        let groupA = AnimationObjectGroup()
        #expect(groupA.uuid.isEmpty == false)
        #expect(groupA.stats.objects.total == 0)
        #expect(groupA.stats.bindingsPerObject == 0)
    }

    @Test("isAnimationObjectGroup")
    func isAnimationObjectGroup() {
        let object = AnimationObjectGroup()
        #expect(object.isAnimationObjectGroup, "AnimationObjectGroup.isAnimationObjectGroup should be true")
    }

    @Test("smoke test")
    func smokeTest() {
        let objectA = Object3D()
        let objectB = Object3D()
        let objectC = Object3D()

        let pathA = "object.position"
        let pathB = "object.rotation"
        let pathC = "object.scale"

        let parsedPathA = try! PropertyBinding.parseTrackName(pathA)
        let parsedPathB = try! PropertyBinding.parseTrackName(pathB)
        let parsedPathC = try! PropertyBinding.parseTrackName(pathC)

        let groupA = AnimationObjectGroup()
        #expect(groupA is AnimationObjectGroup, "constructor (w/o args)")

        let bindingsAA = groupA.subscribe_(pathA, parsedPathA)
        expectGroupState(0, groupA, bindingsAA, pathA, 0, [])

        let groupB = AnimationObjectGroup(objectA, objectB)
        #expect(groupB is AnimationObjectGroup, "constructor (with args)")

        let bindingsBB = groupB.subscribe_(pathB, parsedPathB)
        expectGroupState(1, groupB, bindingsBB, pathB, 0, [objectA, objectB])

        groupA.add(objectA, objectB)
        expectGroupState(2, groupA, bindingsAA, pathA, 0, [objectA, objectB])

        groupB.add(objectC)
        expectGroupState(3, groupB, bindingsBB, pathB, 0, [objectA, objectB, objectC])

        groupA.remove(objectA, objectC)
        expectGroupState(4, groupA, bindingsAA, pathA, 1, [objectB])

        groupB.remove(objectA, objectB, objectC)
        expectGroupState(5, groupB, bindingsBB, pathB, 3, [])

        groupA.add(objectC)
        expectGroupState(6, groupA, bindingsAA, pathA, 1, [objectB, objectC])
        let bindingsAC = groupA.subscribe_(pathC, parsedPathC)
        expectGroupState(7, groupA, bindingsAC, pathC, 1, [objectB, objectC])

        let bindingsBC = groupB.subscribe_(pathC, parsedPathC)
        groupB.add(objectA, objectB)
        expectGroupState(8, groupB, bindingsBB, pathB, 1, [objectA, objectB])

        let copyOfBindingsBC = (0..<bindingsBC.count).map { bindingsBC[$0] }
        groupB.unsubscribe_(pathC)
        groupB.add(objectC)
        #expect(bindingsBC.count == copyOfBindingsBC.count, "no more update after unsubscribe")
        for index in 0..<copyOfBindingsBC.count {
            #expect(bindingsBC[index] === copyOfBindingsBC[index], "no more update after unsubscribe")
        }

        groupB.uncache(objectA)
        expectGroupState(9, groupB, bindingsBB, pathB, 0, [objectB, objectC])

        groupA.uncache(objectA)
        expectGroupState(10, groupA, bindingsAC, pathC, 0, [objectB, objectC])
    }
}
