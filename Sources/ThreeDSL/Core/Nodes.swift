import CoreGraphics
import ThreeCore
import ThreeMath
import ThreeObjects

@MainActor
extension Object3D {
    /// Sets the local position and returns the object for chaining.
    ///
    /// Layer: `ThreeDSL`.
    @discardableResult
    public func position(x: CGFloat, y: CGFloat, z: CGFloat) -> Self {
        position = Vector3(x, y, z)
        return self
    }

    /// Sets the local position from a vector and returns the object for chaining.
    ///
    /// Layer: `ThreeDSL`.
    @discardableResult
    public func position(_ position: Vector3) -> Self {
        self.position = position
        return self
    }

    /// Sets the local Euler rotation in radians and returns the object for chaining.
    ///
    /// Layer: `ThreeDSL`.
    @discardableResult
    public func rotation(x: CGFloat, y: CGFloat, z: CGFloat) -> Self {
        rotation = Euler(x, y, z)
        return self
    }

    /// Sets the local Euler rotation and returns the object for chaining.
    ///
    /// Layer: `ThreeDSL`.
    @discardableResult
    public func rotation(_ rotation: Euler) -> Self {
        self.rotation = rotation
        return self
    }

    /// Sets a uniform local scale and returns the object for chaining.
    ///
    /// Layer: `ThreeDSL`.
    @discardableResult
    public func scale(_ scale: CGFloat) -> Self {
        self.scale = Vector3(scale, scale, scale)
        return self
    }

    /// Sets the local scale from a vector and returns the object for chaining.
    ///
    /// Layer: `ThreeDSL`.
    @discardableResult
    public func scale(_ scale: Vector3) -> Self {
        self.scale = scale
        return self
    }

    /// Sets the local scale components and returns the object for chaining.
    ///
    /// Layer: `ThreeDSL`.
    @discardableResult
    public func scale(x: CGFloat, y: CGFloat, z: CGFloat) -> Self {
        scale = Vector3(x, y, z)
        return self
    }

    /// Sets the object name and returns the object for chaining.
    ///
    /// Layer: `ThreeDSL`.
    @discardableResult
    public func name(_ name: String) -> Self {
        self.name = name
        return self
    }

    /// Sets whether the object is rendered and returns the object for chaining.
    ///
    /// Layer: `ThreeDSL`.
    @discardableResult
    public func visible(_ visible: Bool) -> Self {
        self.visible = visible
        return self
    }

    /// Sets whether the object casts shadows and returns the object for chaining.
    ///
    /// Layer: `ThreeDSL`.
    @discardableResult
    public func castShadow(_ castShadow: Bool = true) -> Self {
        self.castShadow = castShadow
        return self
    }

    /// Sets whether the object receives shadows and returns the object for chaining.
    ///
    /// Layer: `ThreeDSL`.
    @discardableResult
    public func receiveShadow(_ receiveShadow: Bool = true) -> Self {
        self.receiveShadow = receiveShadow
        return self
    }

    /// Sets the rendering order override and returns the object for chaining.
    ///
    /// Layer: `ThreeDSL`.
    @discardableResult
    public func renderOrder(_ renderOrder: Int) -> Self {
        self.renderOrder = renderOrder
        return self
    }

    /// Merges values into `userData` and returns the object for chaining.
    ///
    /// Layer: `ThreeDSL`.
    @discardableResult
    public func userData(_ values: [String: Any]) -> Self {
        userData.merge(values) { _, new in new }
        return self
    }

    /// Sets one entry in `userData` and returns the object for chaining.
    ///
    /// Layer: `ThreeDSL`.
    @discardableResult
    public func userData(_ key: String, _ value: Any) -> Self {
        userData[key] = value
        return self
    }

    /// Adds each child to this object and returns the object for chaining.
    ///
    /// Layer: `ThreeDSL`.
    @discardableResult
    public func add(_ children: [Object3D]) -> Self {
        for child in children {
            add(child)
        }
        return self
    }

    /// Creates a perspective camera with the given projection parameters.
    ///
    /// Layer: `ThreeDSL`.
    public static func perspectiveCamera(
        fov: CGFloat = 50,
        aspect: CGFloat = 1,
        near: CGFloat = 0.1,
        far: CGFloat = 2000,
    ) -> PerspectiveCamera {
        PerspectiveCamera(fov, aspect, near, far)
    }

    /// Creates an orthographic camera with the given frustum planes.
    ///
    /// Layer: `ThreeDSL`.
    public static func orthographicCamera(
        left: CGFloat = -1,
        right: CGFloat = 1,
        top: CGFloat = 1,
        bottom: CGFloat = -1,
        near: CGFloat = 0.1,
        far: CGFloat = 2000,
    ) -> OrthographicCamera {
        OrthographicCamera(left, right, top, bottom, near, far)
    }
}
