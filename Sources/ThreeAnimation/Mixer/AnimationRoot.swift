import ThreeCore

/// A root object whose animations can be played by an `AnimationMixer`.
///
/// `Object3D` and `AnimationObjectGroup` both conform to this protocol.
@MainActor
public protocol AnimationRoot: AnyObject {
    /// The UUID used to key animation bindings.
    var uuid: String { get }
}

extension Object3D: AnimationRoot {}
