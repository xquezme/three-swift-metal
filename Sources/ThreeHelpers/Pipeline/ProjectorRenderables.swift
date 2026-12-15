import CoreGraphics
import Foundation
import ThreeCore
import ThreeMaterials
import ThreeMath
import ThreeObjects

/// A projected object entry used by the legacy projector.
///
/// ```js
/// const renderable = new RenderableObject();
/// ```
///
/// ```swift
/// let renderable = RenderableObject()
/// ```
@MainActor
public final class RenderableObject {
    public var id: Int = 0
    public var object: Object3D?
    public var projection: String = ""
    public var z: CGFloat = 0
    public var renderOrder: Int = 0

    public init() {}
}

/// A projected triangle face.
@MainActor
public final class RenderableFace {
    public var id: Int = 0
    public var v1 = RenderableVertex()
    public var v2 = RenderableVertex()
    public var v3 = RenderableVertex()
    public var color = Color()
    public var color2 = Color()
    public var color3 = Color()
    public var vertexNormalsModel = [Vector3(), Vector3(), Vector3()]
    public var vertexNormalsLength: Int = 0
    public var normalModel = Vector3()
    public var material: Material?
    public var uvs = [Vector2(), Vector2(), Vector2()]
    public var z: CGFloat = 0
    public var renderOrder: Int = 0

    public init() {}
}

/// A projected vertex position with world and screen coordinates.
@MainActor
public final class RenderableVertex {
    public var position = Vector3()
    public var positionWorld = Vector3()
    public var positionScreen = Vector4()
    public var visible: Bool = true

    public init() {}

    /// Copies world and screen positions from another vertex.
    public func copy(_ vertex: RenderableVertex) {
        positionWorld.copy(vertex.positionWorld)
        positionScreen.copy(vertex.positionScreen)
    }
}

/// A projected line segment.
@MainActor
public final class RenderableLine {
    public var id: Int = 0
    public var v1 = RenderableVertex()
    public var v2 = RenderableVertex()
    public var vertexColors = [Color(), Color()]
    public var material: Material?
    public var z: CGFloat = 0
    public var renderOrder: Int = 0

    public init() {}
}

/// A projected sprite entry.
@MainActor
public final class RenderableSprite {
    public var id: Int = 0
    public var object: Object3D?
    public var x: CGFloat = 0
    public var y: CGFloat = 0
    public var z: CGFloat = 0
    public var rotation: CGFloat = 0
    public var scale = Vector2()
    public var material: Material?
    public var renderOrder: Int = 0

    public init() {}
}
