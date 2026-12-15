import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects

/// A simple room environment for development lighting.
///
/// ```js
/// const environment = new DebugEnvironment();
/// const envMap = pmremGenerator.fromScene( environment ).texture;
/// ```
///
/// ```swift
/// let environment = DebugEnvironment()
/// let environmentMap = pmremGenerator.fromScene(environment).texture
/// ```
@MainActor
public final class DebugEnvironment: Scene {
    public required init() {
        super.init()
        let geometry = BoxGeometry()
        geometry.deleteAttribute("uv")
        let roomMaterial = MeshStandardMaterial()
        roomMaterial.metalness = 0
        roomMaterial.side = BackSide
        let room = Mesh(geometry, roomMaterial)
        room.scale.setScalar(10)
        add(room)
        add(PointLight(0xffffff, 50, 0, 2))

        let lights: [(Color, Vector3, Vector3)] = [
            (Color(0xff0000), Vector3(-5, 2, 0), Vector3(0.1, 1, 1)),
            (Color(0x00ff00), Vector3(0, 5, 0), Vector3(1, 0.1, 1)),
            (Color(0x0000ff), Vector3(2, 1, 5), Vector3(1.5, 2, 0.1)),
        ]
        for item in lights {
            let material = MeshLambertMaterial()
            material.color.copy(item.0)
            material.emissive = Color(0xffffff)
            material.emissiveIntensity = 10
            let light = Mesh(geometry, material)
            light.position.copy(item.1)
            light.scale.copy(item.2)
            add(light)
        }
    }

    public override func dispose() {
        var geometries = Set<ObjectIdentifier>()
        var materials = Set<ObjectIdentifier>()
        var geometryStore: [ObjectIdentifier: BufferGeometry] = [:]
        var materialStore: [ObjectIdentifier: Material] = [:]
        traverse { object in
            guard let mesh = object as? Mesh else { return }
            let geometryID = ObjectIdentifier(mesh.geometry)
            if geometries.insert(geometryID).inserted {
                geometryStore[geometryID] = mesh.geometry
            }
            let materialID = ObjectIdentifier(mesh.material)
            if materials.insert(materialID).inserted {
                materialStore[materialID] = mesh.material
            }
        }
        for geometry in geometryStore.values {
            geometry.dispose()
        }
        for material in materialStore.values {
            material.dispose()
        }
    }
}
