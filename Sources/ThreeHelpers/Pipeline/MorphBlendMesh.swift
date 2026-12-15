import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects

/// An animated mesh that can play several morph target animations at once.
///
/// ```js
/// const mesh = new MorphBlendMesh( geometry, material );
/// mesh.createAnimation( 'walk', 0, 20, 30 );
/// mesh.playAnimation( 'walk' );
/// ```
///
/// ```swift
/// let mesh = MorphBlendMesh(geometry, material)
/// mesh.createAnimation("walk", start: 0, end: 20, fps: 30)
/// mesh.playAnimation("walk")
/// ```
@MainActor
public final class MorphBlendMesh: Mesh {
    /// The state of one morph animation.
    public final class Animation {
        /// The start frame index.
        public var start: Int
        /// The end frame index.
        public var end: Int
        /// The number of frames.
        public var length: Int
        /// The playback rate in frames per second.
        public var fps: CGFloat
        /// The duration in seconds.
        public var duration: CGFloat
        /// The previously displayed frame.
        public var lastFrame: Int
        /// The current frame.
        public var currentFrame: Int
        /// Whether the animation is active.
        public var active: Bool
        /// The current playback time in seconds.
        public var time: CGFloat
        /// The playback direction, either `1` or `-1`.
        public var direction: CGFloat
        /// The animation weight.
        public var weight: CGFloat
        /// Whether the animation is playing backward.
        public var directionBackwards: Bool
        /// Whether the animation loops back and forth.
        public var mirroredLoop: Bool

        init(start: Int, end: Int, fps: CGFloat) {
            self.start = start
            self.end = end
            length = end - start + 1
            self.fps = fps
            duration = CGFloat(end - start) / fps
            lastFrame = 0
            currentFrame = 0
            active = false
            time = 0
            direction = 1
            weight = 1
            directionBackwards = false
            mirroredLoop = false
        }
    }

    /// A dictionary of animations keyed by name.
    public var animationsMap: [String: Animation] = [:]

    /// A list of animations in creation order.
    public var animationsList: [Animation] = []

    /// The name of the first animation created by ``autoCreateAnimations(fps:)``.
    public var firstAnimation: String?

    public required init() {
        super.init()
        type = "MorphBlendMesh"
        setupDefaultAnimation()
    }

    public convenience init(_ geometry: BufferGeometry, _ material: Material = MeshBasicMaterial()) {
        self.init()
        self.geometry = geometry
        self.material = material
        self.materialArray = nil
        updateMorphTargets()
        animationsMap = [:]
        animationsList = []
        firstAnimation = nil
        setupDefaultAnimation()
    }

    private func setupDefaultAnimation() {
        let numFrames = morphTargetDictionary?.count ?? 0
        createAnimation("__default", start: 0, end: numFrames - 1, fps: CGFloat(numFrames))
        setAnimationWeight("__default", weight: 1)
    }

    /// Creates a new animation with the given name, frame range, and frame rate.
    public func createAnimation(_ name: String, start: Int, end: Int, fps: CGFloat) {
        let animation = Animation(start: start, end: end, fps: fps)
        animationsMap[name] = animation
        animationsList.append(animation)
    }

    /// Creates animations automatically from the morph target names.
    public func autoCreateAnimations(_ fps: CGFloat) {
        let pattern = try? NSRegularExpression(pattern: "([a-z]+)_?(\\d+)", options: [.caseInsensitive])
        var first: String?
        var frameRanges: [String: (start: Int, end: Int)] = [:]
        let entries = (morphTargetDictionary ?? [:]).sorted { $0.value < $1.value }
        for (index, entry) in entries.enumerated() {
            let key = entry.key
            let ns = key as NSString
            guard let match = pattern?.firstMatch(in: key, range: NSRange(location: 0, length: ns.length)),
                match.numberOfRanges > 1
            else {
                continue
            }
            let name = ns.substring(with: match.range(at: 1))
            var range = frameRanges[name] ?? (start: Int.max, end: Int.min)
            if index < range.start { range.start = index }
            if index > range.end { range.end = index }
            frameRanges[name] = range
            if first == nil { first = name }
        }
        for (name, range) in frameRanges {
            createAnimation(name, start: range.start, end: range.end, fps: fps)
        }
        firstAnimation = first
    }

    /// Sets the playback direction to forward.
    public func setAnimationDirectionForward(_ name: String) {
        guard let animation = animationsMap[name] else { return }
        animation.direction = 1
        animation.directionBackwards = false
    }

    /// Sets the playback direction to backward.
    public func setAnimationDirectionBackward(_ name: String) {
        guard let animation = animationsMap[name] else { return }
        animation.direction = -1
        animation.directionBackwards = true
    }

    /// Sets the frame rate of the animation.
    public func setAnimationFPS(_ name: String, _ fps: CGFloat) {
        guard let animation = animationsMap[name] else { return }
        animation.fps = fps
        animation.duration = CGFloat(animation.end - animation.start) / fps
    }

    /// Sets the duration of the animation in seconds.
    public func setAnimationDuration(_ name: String, _ duration: CGFloat) {
        guard let animation = animationsMap[name] else { return }
        animation.duration = duration
        animation.fps = CGFloat(animation.end - animation.start) / duration
    }

    /// Sets the weight of the animation.
    public func setAnimationWeight(_ name: String, weight: CGFloat) {
        animationsMap[name]?.weight = weight
    }

    /// Sets the playback time of the animation in seconds.
    public func setAnimationTime(_ name: String, _ time: CGFloat) {
        animationsMap[name]?.time = time
    }

    /// Returns the playback time of the animation in seconds.
    public func getAnimationTime(_ name: String) -> CGFloat {
        animationsMap[name]?.time ?? 0
    }

    /// Returns the duration of the animation in seconds, or `-1` when missing.
    public func getAnimationDuration(_ name: String) -> CGFloat {
        animationsMap[name]?.duration ?? -1
    }

    /// Plays the animation from time zero.
    public func playAnimation(_ name: String) {
        guard let animation = animationsMap[name] else {
            ThreeCore.warn("THREE.MorphBlendMesh: animation[\(name)] undefined in .playAnimation()")
            return
        }
        animation.time = 0
        animation.active = true
    }

    /// Stops the animation.
    public func stopAnimation(_ name: String) {
        animationsMap[name]?.active = false
    }

    /// Updates all active animations by the given delta time in seconds.
    public func update(_ delta: CGFloat) {
        guard var influences = morphTargetInfluences else { return }
        for animation in animationsList where animation.active {
            let frameTime = animation.duration / CGFloat(animation.length)
            animation.time += animation.direction * delta
            if animation.mirroredLoop {
                if animation.time > animation.duration || animation.time < 0 {
                    animation.direction *= -1
                    if animation.time > animation.duration {
                        animation.time = animation.duration
                        animation.directionBackwards = true
                    }
                    if animation.time < 0 {
                        animation.time = 0
                        animation.directionBackwards = false
                    }
                }
            } else if animation.duration != 0 {
                animation.time = animation.time.truncatingRemainder(dividingBy: animation.duration)
                if animation.time < 0 {
                    animation.time += animation.duration
                }
            }
            let frame =
                frameTime != 0
                ? MathUtils.clamp(floor(animation.time / frameTime), 0, CGFloat(animation.length - 1)) : 0
            let keyframe = animation.start + Int(frame)
            let weight = animation.weight
            if keyframe != animation.currentFrame {
                if animation.lastFrame >= 0 && animation.lastFrame < influences.count {
                    influences[animation.lastFrame] = 0
                }
                if animation.currentFrame >= 0 && animation.currentFrame < influences.count {
                    influences[animation.currentFrame] = weight
                }
                if keyframe >= 0 && keyframe < influences.count {
                    influences[keyframe] = 0
                }
                animation.lastFrame = animation.currentFrame
                animation.currentFrame = keyframe
            }
            var mix = frameTime != 0 ? (animation.time.truncatingRemainder(dividingBy: frameTime)) / frameTime : 0
            if animation.directionBackwards {
                mix = 1 - mix
            }
            if animation.currentFrame != animation.lastFrame {
                if animation.currentFrame >= 0 && animation.currentFrame < influences.count {
                    influences[animation.currentFrame] = mix * weight
                }
                if animation.lastFrame >= 0 && animation.lastFrame < influences.count {
                    influences[animation.lastFrame] = (1 - mix) * weight
                }
            } else if animation.currentFrame >= 0 && animation.currentFrame < influences.count {
                influences[animation.currentFrame] = weight
            }
        }
        morphTargetInfluences = influences
    }
}
