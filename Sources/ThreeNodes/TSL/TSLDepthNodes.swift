import Foundation

// MARK: - Orthographic depth conversion

/// Converts a view-space Z value to an orthographic depth value.
@MainActor
public func viewZToOrthographicDepth(_ viewZ: Node, _ near: Node, _ far: Node) -> Node {
    viewZ.add(near).div(near.sub(far))
}

/// Converts an orthographic depth value to a view-space Z value.
@MainActor
public func orthographicDepthToViewZ(_ depth: Node, _ near: Node, _ far: Node, reversed: Bool = false) -> Node {
    if reversed {
        return far.sub(near).mul(depth).sub(far)
    }
    return near.sub(far).mul(depth).sub(near)
}

/// Converts a view-space Z value to a reversed orthographic depth value.
@MainActor
public func viewZToReversedOrthographicDepth(_ viewZ: Node, _ near: Node, _ far: Node) -> Node {
    viewZ.add(far).div(far.sub(near))
}

// MARK: - Perspective depth conversion

/// Converts a view-space Z value to a perspective depth value.
@MainActor
public func viewZToPerspectiveDepth(_ viewZ: Node, _ near: Node, _ far: Node) -> Node {
    near.add(viewZ).mul(far).div(far.sub(near).mul(viewZ))
}

/// Converts a perspective depth value to a view-space Z value.
@MainActor
public func perspectiveDepthToViewZ(_ depth: Node, _ near: Node, _ far: Node, reversed: Bool = false) -> Node {
    if reversed {
        return near.mul(far).div(near.sub(far).mul(depth).sub(near))
    }
    return near.mul(far).div(far.sub(near).mul(depth).sub(far))
}

/// Converts a view-space Z value to a reversed perspective depth value.
@MainActor
public func viewZToReversedPerspectiveDepth(_ viewZ: Node, _ near: Node, _ far: Node) -> Node {
    near.mul(viewZ.add(far)).div(viewZ.mul(near.sub(far)))
}

// MARK: - Logarithmic depth conversion

/// Converts a view-space Z value to a logarithmic depth value.
@MainActor
public func viewZToLogarithmicDepth(_ viewZ: Node, _ near: Node, _ far: Node) -> Node {
    let clampedNear = max(near, TSL.EPSILON)
    let numerator = log2(viewZ.mul(-1).div(clampedNear))
    let denominator = log2(far.div(clampedNear))
    return numerator.div(denominator)
}

/// Converts a logarithmic depth value to a view-space Z value.
@MainActor
public func logarithmicDepthToViewZ(_ depth: Node, _ near: Node, _ far: Node) -> Node {
    let exponent = depth.mul(log(far.div(near)))
    return float(2.718281828459045).pow(exponent).mul(near).mul(-1)
}
