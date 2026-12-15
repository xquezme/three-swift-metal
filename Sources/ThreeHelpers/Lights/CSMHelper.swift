import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects

/// Visual helper that displays cascade frustums for a `CSM` instance.
///
/// ```js
/// const helper = new CSMHelper( csm );
/// scene.add( helper );
/// ```
///
/// ```swift
/// let helper = CSMHelper(csm: csm)
/// scene.add(helper)
/// ```
@MainActor
public final class CSMHelper: Group {
    public var csm: CSM?
    public var displayFrustum = true
    public var displayPlanes = true
    public var displayShadowBounds = true
    public var frustumLines: LineSegments
    public var cascadeLines: [LineSegments] = []
    public var cascadePlanes: [Mesh] = []
    public var shadowLines: [LineSegments] = []
    private var frustumGeometry: BufferGeometry
    private var frustumMaterial = LineBasicMaterial()
    private var disposed = false

    public required init() {
        frustumGeometry = BufferGeometry()
        frustumLines = LineSegments()
        super.init()
        type = "CSMHelper"
    }

    public init(csm: CSM) {
        self.csm = csm
        frustumGeometry = BufferGeometry()
        frustumLines = LineSegments()
        super.init()
        type = "CSMHelper"
        let indices: [Int32] = [0, 1, 1, 2, 2, 3, 3, 0, 4, 5, 5, 6, 6, 7, 7, 4, 0, 4, 1, 5, 2, 6, 3, 7]
        frustumGeometry.setIndex(Int32BufferAttribute(indices, 1))
        frustumGeometry.setAttribute("position", Float32BufferAttribute([CGFloat](repeating: 0, count: 24), 3))
        frustumLines.geometry = frustumGeometry
        frustumLines.material = frustumMaterial
        frustumLines.frustumCulled = false
        add(frustumLines)
        update()
    }

    /// Updates child visibility from the display flags.
    public func updateVisibility() {
        frustumLines.visible = displayFrustum
        for line in cascadeLines { line.visible = displayFrustum }
        for plane in cascadePlanes { plane.visible = displayPlanes }
        for line in shadowLines { line.visible = displayShadowBounds }
    }

    /// Updates the displayed cascade frustum geometry from the CSM state.
    public func update() {
        guard !disposed else { return }
        let frustums = csm?.frustums ?? []
        let cascadeCount = max(1, frustums.count)
        var positions = [CGFloat](repeating: 0, count: 24)
        if let first = frustums.first {
            for i in 0..<4 {
                let near = first.vertices.near[i]
                let far = first.vertices.far[i]
                positions[i * 3] = near.x
                positions[i * 3 + 1] = near.y
                positions[i * 3 + 2] = near.z
                positions[(i + 4) * 3] = far.x
                positions[(i + 4) * 3 + 1] = far.y
                positions[(i + 4) * 3 + 2] = far.z
            }
        }
        frustumGeometry.setAttribute("position", Float32BufferAttribute(positions, 3))
        frustumGeometry.computeBoundingSphere()
        while cascadeLines.count < cascadeCount {
            let line = LineSegments()
            line.geometry = frustumGeometry
            line.material = frustumMaterial
            line.frustumCulled = false
            cascadeLines.append(line)
            add(line)
        }
        while cascadePlanes.count < cascadeCount {
            let plane = Mesh(PlaneGeometry(), MeshBasicMaterial())
            let planeMaterial = MeshBasicMaterial()
            planeMaterial.side = DoubleSide
            planeMaterial.transparent = true
            planeMaterial.opacity = 0.12
            plane.material = planeMaterial
            cascadePlanes.append(plane)
            add(plane)
        }
        while shadowLines.count < cascadeCount {
            let line = LineSegments()
            line.geometry = BufferGeometry()
            line.material = LineBasicMaterial()
            line.frustumCulled = false
            shadowLines.append(line)
            add(line)
        }
        updateVisibility()
    }

    /// Releases helper geometry, materials, and child objects.
    public override func dispose() {
        guard !disposed else { return }
        disposed = true
        super.dispose()
        frustumGeometry.dispose()
        frustumMaterial.dispose()
        for line in shadowLines {
            line.geometry.dispose()
            line.material.dispose()
            remove(line)
        }
        for plane in cascadePlanes {
            plane.geometry.dispose()
            plane.material.dispose()
            remove(plane)
        }
        for line in cascadeLines { remove(line) }
        cascadeLines.removeAll()
        cascadePlanes.removeAll()
        shadowLines.removeAll()
    }
}
