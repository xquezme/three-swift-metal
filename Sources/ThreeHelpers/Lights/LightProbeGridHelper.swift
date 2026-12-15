import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects

/// Visualizes light probe cells as instanced spheres.
///
/// ```js
/// const helper = new LightProbeGridHelper( grid );
/// ```
///
/// ```swift
/// let helper = LightProbeGridHelper(probes: grid)
/// ```
@MainActor
public final class LightProbeGridHelper: InstancedMesh {
    public var probes: LightProbeGrid?
    private var instanceUVW = InstancedBufferAttribute()

    public required init() {
        super.init()
        configure(SphereGeometry(0.12, 16, 16), MeshBasicMaterial(), count: 1)
        type = "LightProbeGridHelper"
    }

    public init(probes: LightProbeGrid, sphereSize: CGFloat = 0.12) {
        super.init()
        configure(SphereGeometry(sphereSize, 16, 16), MeshBasicMaterial(), count: 1)
        self.probes = probes
        type = "LightProbeGridHelper"
        update()
    }

    private func configure(_ geometry: BufferGeometry, _ material: Material, count: Int) {
        self.geometry = geometry
        self.material = material
        self.count = count
        instanceMatrix = InstancedBufferAttribute(
            TypedArray(kind: .float32, length: count * 16),
            16,
        )
    }

    public func update() {
        guard let probes else { return }
        let rx = max(1, Int(probes.resolution.x))
        let ry = max(1, Int(probes.resolution.y))
        let rz = max(1, Int(probes.resolution.z))
        let count = rx * ry * rz
        self.count = count
        if instanceMatrix.count != count {
            instanceMatrix = InstancedBufferAttribute(
                TypedArray(kind: .float32, length: count * 16),
                16,
            )
        }
        var uvw: [CGFloat] = []
        uvw.reserveCapacity(count * 3)
        var index = 0
        for iz in 0..<rz {
            for iy in 0..<ry {
                for ix in 0..<rx {
                    uvw.append((CGFloat(ix) + 0.5) / CGFloat(rx))
                    uvw.append((CGFloat(iy) + 0.5) / CGFloat(ry))
                    uvw.append((CGFloat(iz) + 0.5) / CGFloat(rz))
                    let position = probes.getProbePosition(ix, iy, iz)
                    var matrix = Matrix4()
                    matrix.makeTranslation(position.x, position.y, position.z)
                    setMatrixAt(index, matrix)
                    index += 1
                }
            }
        }
        instanceMatrix.needsUpdate = true
        instanceUVW = InstancedBufferAttribute(TypedArray(uvw, kind: .float32), 3)
        geometry.setAttribute("instanceUVW", instanceUVW)
    }

    public override func dispose() {
        super.dispose()
        geometry.dispose()
        material.dispose()
    }
}
