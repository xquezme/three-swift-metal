import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeTextures

public enum GroundedSkyboxError: Error, Equatable, Sendable {
    case invalidDimensions
}

/// A ground-projected skybox.
///
/// ```js
/// const skybox = new GroundedSkybox( envMap, 15, 100 );
/// skybox.position.y = 15;
/// ```
///
/// ```swift
/// let skybox = try GroundedSkybox(map: environmentMap, height: 15, radius: 100)
/// skybox.position.y = 15
/// ```
@MainActor
public final class GroundedSkybox: Mesh {
    public let height: CGFloat
    public let radius: CGFloat
    public let resolution: Int

    public init(map: Texture, height: CGFloat, radius: CGFloat, resolution: Int = 128) throws {
        guard height > 0, radius > 0, resolution > 0 else {
            throw GroundedSkyboxError.invalidDimensions
        }
        self.height = height
        self.radius = radius
        self.resolution = resolution
        let sphere = SphereGeometry(CGFloat(radius), CGFloat(2 * resolution), CGFloat(resolution))
        sphere.scale(1, 1, -1)
        if let position = sphere.getAttribute("position") as? BufferAttribute {
            var temporary = Vector3()
            for index in 0..<position.count {
                temporary.set(
                    position.getX(index),
                    position.getY(index),
                    position.getZ(index),
                )
                if temporary.y < 0 {
                    let y1 = -height * 3 / 2
                    let f: CGFloat =
                        temporary.y < y1
                        ? -height / temporary.y
                        : 1 - temporary.y * temporary.y / (3 * y1 * y1)
                    temporary.multiplyScalar(f)
                    position.setXYZ(index, temporary.x, temporary.y, temporary.z)
                }
            }
            position.needsUpdate = true
        }
        let skyMaterial = MeshBasicMaterial()
        skyMaterial.map = map
        skyMaterial.depthWrite = false
        super.init()
        geometry = sphere
        material = skyMaterial
        type = "GroundedSkybox"
    }

    public required init() {
        fatalError("Use init(map:height:radius:resolution:)")
    }
}
