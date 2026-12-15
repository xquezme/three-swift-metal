import ThreeMath

/// A color value accepted by material parameter initializers.
///
/// Color parameters accept a `Color`, a hexadecimal integer, or a CSS color
/// string, matching the values accepted by `Color#set`.
///
/// ```js
/// const material = new THREE.MeshBasicMaterial( { color: 0x00ff00 } );
/// ```
///
/// ```swift
/// let material = MeshBasicMaterial(parameters: .init(color: 0x00ff00))
/// ```
public protocol MaterialColorConvertible: Sendable {
    /// The resolved color value.
    var materialColor: Color { get }
}

extension Color: MaterialColorConvertible {
    /// The color value.
    public var materialColor: Color { self }
}

extension Int: MaterialColorConvertible {
    /// The color value.
    public var materialColor: Color { Color(self) }
}

extension String: MaterialColorConvertible {
    /// The color value.
    public var materialColor: Color { Color(self) }
}
