import ThreeMacros

/// A group of uniforms that the renderer processes as a single uniform block.
///
/// ```js
/// const group = new THREE.UniformsGroup();
/// group.add( new THREE.Uniform( 1.0 ) );
/// group.setName( 'values' );
/// ```
///
/// ```swift
/// let group = UniformsGroup()
/// group.add(Uniform(1.0))
/// group.setName("values")
/// ```
@MainActor
@ThreeFlag("isUniformsGroup")
public final class UniformsGroup: EventDispatcher {
    /// The ID of the uniforms group.
    public let id: Int

    /// The name of the uniforms group.
    public var name: String = ""

    /// The buffer usage of the uniforms group.
    public var usage: Usage = StaticDrawUsage

    /// An array holding the uniforms.
    public var uniforms: [Uniform] = []

    public override init() {
        id = IDCounters.uniformsGroup.next()
        super.init()
    }

    /// Adds the given uniform to this uniforms group.
    @discardableResult
    public func add(_ uniform: Uniform) -> Self {
        uniforms.append(uniform)
        return self
    }

    /// Removes the given uniform from this uniforms group.
    @discardableResult
    public func remove(_ uniform: Uniform) -> Self {
        if let index = uniforms.firstIndex(where: { $0 === uniform }) {
            uniforms.remove(at: index)
        }
        return self
    }

    /// Sets the name of this uniforms group.
    @discardableResult
    public func setName(_ name: String) -> Self {
        self.name = name
        return self
    }

    /// Sets the usage of this uniforms group.
    @discardableResult
    public func setUsage(_ value: Usage) -> Self {
        usage = value
        return self
    }

    /// Dispatches a `dispose` event for GPU resources associated with this group.
    public func dispose() {
        dispatchEvent("dispose")
    }

    /// Copies the values of the given uniforms group to this instance.
    @discardableResult
    public func copy(_ source: UniformsGroup) -> Self {
        name = source.name
        usage = source.usage
        uniforms = source.uniforms.map { $0.clone() }
        return self
    }

    /// Returns a new uniforms group with copied values from this instance.
    public func clone() -> UniformsGroup {
        let copy = UniformsGroup()
        return copy.copy(self)
    }
}
