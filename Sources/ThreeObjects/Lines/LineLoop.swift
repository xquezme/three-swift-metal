import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials

/// A continuous line that connects the last vertex back to the first.
///
/// ```js
/// const geometry = new THREE.BufferGeometry().setFromPoints( points );
/// const material = new THREE.LineBasicMaterial( { color: 0x0000ff } );
/// const loop = new THREE.LineLoop( geometry, material );
/// ```
///
/// ```swift
/// let geometry = BufferGeometry().setFromPoints(points)
/// let material = LineBasicMaterial(parameters: .init(color: 0x0000ff))
/// let loop = LineLoop(geometry, material)
/// ```
@MainActor
@ThreeFlag("isLineLoop")
open class LineLoop: Line {
    public required init() {
        super.init()
        type = "LineLoop"
    }
}
