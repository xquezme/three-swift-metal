/// A layers object assigns an object to one or more of 32 layers numbered
/// `0` to `31`, stored as a bit mask.
///
/// ```js
/// const layers = new THREE.Layers();
/// layers.set( 1 );
/// layers.enable( 2 );
/// ```
///
/// ```swift
/// var layers = Layers()
/// layers.set(1)
/// layers.enable(2)
/// ```
public struct Layers: Sendable, Equatable, Hashable {
    /// The bit mask storing which of the 32 layers this object belongs to.
    public var mask: UInt32

    public init() {
        mask = 1
    }

    private static func bit(_ layer: Int) -> UInt32 {
        UInt32(1) << UInt32(layer & 31)
    }

    /// Sets membership to the given layer and removes membership of all others.
    public mutating func set(_ layer: Int) {
        mask = Self.bit(layer)
    }

    /// Adds membership of the given layer.
    public mutating func enable(_ layer: Int) {
        mask |= Self.bit(layer)
    }

    /// Adds membership to all layers.
    public mutating func enableAll() {
        mask = UInt32.max
    }

    /// Toggles membership of the given layer.
    public mutating func toggle(_ layer: Int) {
        mask ^= Self.bit(layer)
    }

    /// Removes membership of the given layer.
    public mutating func disable(_ layer: Int) {
        mask &= ~Self.bit(layer)
    }

    /// Removes membership from all layers.
    public mutating func disableAll() {
        mask = 0
    }

    /// Returns `true` if this and the given layers have at least one layer in common.
    public func test(_ layers: Layers) -> Bool {
        (mask & layers.mask) != 0
    }

    /// Returns `true` if the given layer is enabled.
    public func isEnabled(_ layer: Int) -> Bool {
        (mask & Self.bit(layer)) != 0
    }
}
