import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeObjects

/// One drawable object collected for a scene render, with the keys used by Three.js render-list sorting.
@MainActor
struct SceneRenderItem {
    /// The drawable family selected for this render item.
    enum Kind: Sendable {
        case mesh
        case line
        case lineSegments
        case lineLoop
        case points
        case sprite
    }

    let object: Object3D
    let kind: Kind
    let geometry: BufferGeometry?
    let material: Material
    let groupOrder: Int
    let renderOrder: Int
    let z: CGFloat
    let id: Int
}

/// Opaque and transparent draw lists sorted with the Three.js painter sort rules.
@MainActor
struct SceneRenderList {
    var opaque: [SceneRenderItem] = []
    var transparent: [SceneRenderItem] = []

    mutating func append(_ item: SceneRenderItem) {
        let isTransmissive = ((item.material as? MeshPhysicalMaterial)?.transmission ?? 0) > 0
        if item.material.transparent || isTransmissive {
            transparent.append(item)
        } else {
            opaque.append(item)
        }
    }

    mutating func sort() {
        opaque.sort { a, b in
            if a.groupOrder != b.groupOrder { return a.groupOrder < b.groupOrder }
            if a.renderOrder != b.renderOrder { return a.renderOrder < b.renderOrder }
            if a.material.id != b.material.id { return a.material.id < b.material.id }
            if a.z != b.z { return a.z < b.z }
            return a.id < b.id
        }
        transparent.sort { a, b in
            if a.groupOrder != b.groupOrder { return a.groupOrder < b.groupOrder }
            if a.renderOrder != b.renderOrder { return a.renderOrder < b.renderOrder }
            if a.z != b.z { return a.z > b.z }
            return a.id < b.id
        }
    }
}
