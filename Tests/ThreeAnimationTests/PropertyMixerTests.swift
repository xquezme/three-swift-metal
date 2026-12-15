import CoreGraphics
import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects

@testable import ThreeAnimation

@MainActor
@Suite("PropertyMixer")
struct PropertyMixerTests {
    @Test("Instancing")
    func instancing() {
        let root = Object3D()
        let binding = PropertyBinding(root, ".position")
        let mixer = PropertyMixer(binding, "vector", 3)
        #expect(mixer.binding === binding)
        #expect(mixer.valueSize == 3)
        #expect(mixer.buffer.count == 15)
        #expect(mixer.cumulativeWeight == 0)
        #expect(mixer.cumulativeWeightAdditive == 0)
        #expect(mixer.useCount == 0)
        #expect(mixer.referenceCount == 0)
    }

    @Test("quaternion buffer layout")
    func quaternionLayout() {
        let root = Object3D()
        let binding = PropertyBinding(root, ".quaternion")
        let mixer = PropertyMixer(binding, "quaternion", 4)
        #expect(mixer.buffer.count == 24)
    }

    @Test("accumulate and apply")
    func accumulateAndApply() {
        let root = Object3D()
        let binding = PropertyBinding(root, ".position")
        binding.bind()
        let mixer = PropertyMixer(binding, "vector", 3)
        mixer.saveOriginalState()

        mixer.setIncoming([1, 2, 3])
        mixer.accumulate(0, 1)
        mixer.apply(0)

        expectAnimationClose(root.position, Vector3(1, 2, 3))
        expectAnimationClose(mixer.cumulativeWeight, 0)
    }

    @Test("weighted accumulation blends with original state")
    func weightedAccumulation() {
        let root = Object3D()
        root.position.set(10, 0, 0)
        let binding = PropertyBinding(root, ".position")
        binding.bind()
        let mixer = PropertyMixer(binding, "vector", 3)
        mixer.saveOriginalState()

        mixer.setIncoming([0, 10, 0])
        mixer.accumulate(0, 0.25)
        mixer.apply(0)

        expectAnimationClose(root.position, Vector3(7.5, 2.5, 0))
    }

    @Test("save and restore original state")
    func saveAndRestore() {
        let material = MeshBasicMaterial()
        material.opacity = 0.2
        let mesh = Mesh(BoxGeometry(), material)
        let binding = PropertyBinding(mesh, ".material.opacity")
        binding.bind()
        let mixer = PropertyMixer(binding, "number", 1)
        mixer.saveOriginalState()

        mixer.setIncoming([0.9])
        mixer.accumulate(0, 1)
        mixer.apply(0)
        expectAnimationClose(material.opacity, 0.9)

        mixer.restoreOriginalState()
        expectAnimationClose(material.opacity, 0.2)
    }

    @Test("additive accumulation")
    func additiveAccumulation() {
        let material = MeshBasicMaterial()
        material.opacity = 0.2
        let mesh = Mesh(BoxGeometry(), material)
        let binding = PropertyBinding(mesh, ".material.opacity")
        binding.bind()
        let mixer = PropertyMixer(binding, "number", 1)
        mixer.saveOriginalState()

        mixer.setIncoming([0.5])
        mixer.accumulateAdditive(1)
        mixer.apply(0)
        expectAnimationClose(material.opacity, 0.7)
    }

    @Test("quaternion slerp accumulation")
    func quaternionAccumulation() {
        let root = Object3D()
        let binding = PropertyBinding(root, ".quaternion")
        binding.bind()
        let mixer = PropertyMixer(binding, "quaternion", 4)
        mixer.saveOriginalState()

        let halfAngle = CGFloat.pi / 4
        mixer.setIncoming([0, sin(halfAngle / 2), 0, cos(halfAngle / 2)])
        mixer.accumulate(0, 1)
        mixer.apply(0)
        expectAnimationClose(root.quaternion.y, sin(CGFloat.pi / 8), tolerance: 1e-3)
        expectAnimationClose(root.quaternion.w, cos(CGFloat.pi / 8), tolerance: 1e-3)
    }
}
