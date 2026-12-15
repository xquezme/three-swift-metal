@attached(member, names: arbitrary)
public macro ThreeFlag(_ name: String) = #externalMacro(module: "ThreeMacrosPlugin", type: "ThreeFlagMacro")

/// Generates a memberwise initializer from stored properties.
///
/// ```js
/// // Swift-only macro; Three.js has no direct equivalent.
/// ```
///
/// ```swift
/// @ThreeMemberwiseInit
/// public struct MaterialOptions {
///     public var opacity: CGFloat = 1
/// }
/// ```
@attached(member, names: named(init))
public macro ThreeMemberwiseInit(optionalsDefaultNil: Bool = false, access: String? = nil) =
    #externalMacro(module: "ThreeMacrosPlugin", type: "ThreeMemberwiseInitMacro")

/// Configures one stored property for `@ThreeMemberwiseInit`.
///
/// ```js
/// // Swift-only macro; Three.js has no direct equivalent.
/// ```
///
/// ```swift
/// @ThreeInit(type: "any MaterialColorConvertible", default: Color(0xffffff), transform: "materialColor")
/// public var color: Color = Color(0xffffff)
/// ```
@attached(peer)
public macro ThreeInit(
    skip: Bool = false,
    name: String? = nil,
    label: String? = nil,
    type: String? = nil,
    default: Any? = nil,
    transform: String? = nil,
) = #externalMacro(module: "ThreeMacrosPlugin", type: "ThreeInitMacro")

/// Generates the default required initializer for a class whose stored properties have defaults.
///
/// ```js
/// // Swift-only macro; Three.js has no direct equivalent.
/// ```
///
/// ```swift
/// @ThreeDefaultInit("MeshBasicMaterial")
/// open class MeshBasicMaterial: Material {}
/// ```
@attached(member, names: named(init))
public macro ThreeDefaultInit(_ typeName: String) =
    #externalMacro(module: "ThreeMacrosPlugin", type: "ThreeDefaultInitMacro")
