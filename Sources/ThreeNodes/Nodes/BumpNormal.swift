import Foundation

/// Builds a screen-space bump normal from a world-space height field.
///
/// ```js
/// const normal = bumpNormal( height );
/// ```
///
/// ```swift
/// let normal = bumpNormal(height)
/// ```
@MainActor
public func bumpNormal(_ height: Node) -> Node {
    let dpdx = positionView().dFdx()
    let dpdy = positionView().dFdy()
    let normal = normalView()
    let r1 = dpdy.cross(normal)
    let r2 = normal.cross(dpdx)
    let det = dpdx.dot(r1)
    let grad = det.sign().mul(height.dFdx().mul(r1).add(height.dFdy().mul(r2)))
    return det.abs().mul(normal).sub(grad).normalize()
}
