import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects

/// A scene that contains a basic room setup for image-based lighting.
///
/// ```js
/// const environment = new RoomEnvironment();
/// const pmremGenerator = new THREE.PMREMGenerator( renderer );
/// const envMap = pmremGenerator.fromScene( environment ).texture;
/// scene.environment = envMap;
/// ```
///
/// ```swift
/// let environment = RoomEnvironment()
/// let environmentMap = pmremGenerator.fromScene(environment).texture
/// scene.environment = environmentMap
/// ```
@MainActor
public final class RoomEnvironment: Scene {
    public required init() {
        super.init()
        name = "RoomEnvironment"
        position.y = -3.5

        let geometry = BoxGeometry()
        geometry.deleteAttribute("uv")

        let roomMaterial = MeshStandardMaterial()
        roomMaterial.side = BackSide
        let boxMaterial = MeshStandardMaterial()

        let mainLight = PointLight(0xffffff, 900, 28, 2)
        mainLight.position.set(0.418, 16.199, 0.300)
        add(mainLight)

        let room = Mesh(geometry, roomMaterial)
        room.position.set(-0.757, 13.219, 0.717)
        room.scale.set(31.713, 28.305, 28.591)
        add(room)

        let boxes = InstancedMesh(geometry, boxMaterial, 6)
        let transform = Object3D()
        let boxTransforms: [(Vector3, CGFloat, Vector3)] = [
            (Vector3(-10.906, 2.009, 1.846), -0.195, Vector3(2.328, 7.905, 4.651)),
            (Vector3(-5.607, -0.754, -0.758), 0.994, Vector3(1.970, 1.534, 3.955)),
            (Vector3(6.167, 0.857, 7.803), 0.561, Vector3(3.927, 6.285, 3.687)),
            (Vector3(-2.017, 0.018, 6.124), 0.333, Vector3(2.002, 4.566, 2.064)),
            (Vector3(2.291, -0.756, -2.621), -0.286, Vector3(1.546, 1.552, 1.496)),
            (Vector3(-2.193, -0.369, -5.547), 0.516, Vector3(3.875, 3.487, 2.986)),
        ]
        for (index, item) in boxTransforms.enumerated() {
            transform.position.copy(item.0)
            transform.rotation.set(0, item.1, 0)
            transform.scale.copy(item.2)
            transform.updateMatrix()
            boxes.setMatrixAt(index, transform.matrix)
        }
        add(boxes)

        let lights: [(Vector3, Vector3, CGFloat)] = [
            (Vector3(-16.116, 14.37, 8.208), Vector3(0.1, 2.428, 2.739), 50),
            (Vector3(-16.109, 18.021, -8.207), Vector3(0.1, 2.425, 2.751), 50),
            (Vector3(14.904, 12.198, -1.832), Vector3(0.15, 4.265, 6.331), 17),
            (Vector3(-0.462, 8.89, 14.520), Vector3(4.38, 5.441, 0.088), 43),
            (Vector3(3.235, 11.486, -12.541), Vector3(2.5, 2.0, 0.1), 20),
            (Vector3(0.0, 20.0, 0.0), Vector3(1.0, 0.1, 1.0), 100),
        ]
        for item in lights {
            let light = Mesh(geometry, createAreaLightMaterial(item.2))
            light.position.copy(item.0)
            light.scale.copy(item.1)
            add(light)
        }
    }

    /// Frees internal resources when the environment is no longer required.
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

    private func createAreaLightMaterial(_ intensity: CGFloat) -> MeshLambertMaterial {
        let material = MeshLambertMaterial()
        material.color = Color(0x000000)
        material.emissive = Color(0xffffff)
        material.emissiveIntensity = intensity
        return material
    }
}
