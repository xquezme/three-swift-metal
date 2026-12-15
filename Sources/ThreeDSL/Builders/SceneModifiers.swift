import ThreeObjects
import ThreeTextures

@MainActor
extension Scene {
    /// Sets the scene background and returns the scene for chaining.
    ///
    /// Layer: `ThreeDSL`.
    @discardableResult
    public func background(_ background: (any SceneBackground)?) -> Self {
        self.background = background
        return self
    }

    /// Sets the scene environment map and returns the scene for chaining.
    ///
    /// Layer: `ThreeDSL`.
    @discardableResult
    public func environment(_ environment: Texture?) -> Self {
        self.environment = environment
        return self
    }

    /// Sets the scene fog and returns the scene for chaining.
    ///
    /// Layer: `ThreeDSL`.
    @discardableResult
    public func fog(_ fog: (any SceneFog)?) -> Self {
        self.fog = fog
        return self
    }
}
