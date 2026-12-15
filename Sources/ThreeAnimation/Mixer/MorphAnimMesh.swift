import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeObjects

/// A mesh with a simple animation playback interface for morph animations.
///
/// ```js
/// const mesh = new MorphAnimMesh( geometry, material );
/// mesh.playAnimation( 'run', 24 );
/// ```
///
/// ```swift
/// let mesh = MorphAnimMesh(geometry, material)
/// try mesh.playAnimation("run", fps: 24)
/// ```
@MainActor
@ThreeFlag("isMorphAnimMesh")
public final class MorphAnimMesh: Mesh {
    /// The internal animation mixer.
    public lazy var mixer: AnimationMixer = AnimationMixer(self)

    /// The current active animation action, or `nil`.
    public var activeAction: AnimationAction?

    public required init() {
        super.init()
        type = "MorphAnimMesh"
    }

    /// Creates a morph animation mesh.
    public convenience init(
        _ geometry: BufferGeometry = BufferGeometry(),
        _ material: Material = MeshBasicMaterial(),
    ) {
        self.init()
        self.geometry = geometry
        self.material = material
        updateMorphTargets()
    }

    /// Sets the animation playback direction to forward.
    public func setDirectionForward() {
        mixer.timeScale = 1.0
    }

    /// Sets the animation playback direction to backward.
    public func setDirectionBackward() {
        mixer.timeScale = -1.0
    }

    /// Plays the named clip from the mesh animation list.
    public func playAnimation(_ label: String, fps: CGFloat) throws {
        if let activeAction {
            activeAction.stop()
            self.activeAction = nil
        }
        guard let clip = AnimationClip.findByName(self, label) else {
            throw AnimationError("THREE.MorphAnimMesh: animations[\(label)] undefined in .playAnimation()")
        }
        let action = mixer.clipAction(clip)
        action.timeScale =
            clip.duration > 0
            ? (CGFloat(clip.tracks.count) * fps) / clip.duration
            : 0
        activeAction = action.play()
    }

    /// Advances the internal mixer.
    public func updateAnimation(_ delta: CGFloat) {
        mixer.update(delta)
    }

    /// Copies the mesh and creates a fresh mixer for the copy.
    @discardableResult
    public override func copy(_ source: Object3D, recursive: Bool = true) -> Self {
        super.copy(source, recursive: recursive)
        mixer = AnimationMixer(self)
        activeAction = nil
        return self
    }
}
