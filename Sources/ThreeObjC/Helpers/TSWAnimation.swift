import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWKeyframeTrack)
@MainActor
public class TSWKeyframeTrack: NSObject {
    let track: KeyframeTrack
    init(track: KeyframeTrack) {
        self.track = track
        super.init()
    }
    @objc public var name: String {
        get { track.name }
        set { track.name = newValue }
    }
    @objc public var times: [CGFloat] { track.times }
    @objc public var valueTypeName: String { track.valueTypeName }
}

@objc(TSWNumberKeyframeTrack)
@MainActor
public final class TSWNumberKeyframeTrack: TSWKeyframeTrack {
    @objc public init(name: String, times: [CGFloat], values: [CGFloat]) {
        super.init(track: NumberKeyframeTrack(name, times, values))
    }
}

@objc(TSWVectorKeyframeTrack)
@MainActor
public final class TSWVectorKeyframeTrack: TSWKeyframeTrack {
    @objc public init(name: String, times: [CGFloat], values: [CGFloat]) {
        super.init(track: VectorKeyframeTrack(name, times, values))
    }
}

@objc(TSWQuaternionKeyframeTrack)
@MainActor
public final class TSWQuaternionKeyframeTrack: TSWKeyframeTrack {
    @objc public init(name: String, times: [CGFloat], values: [CGFloat]) {
        super.init(track: QuaternionKeyframeTrack(name, times, values))
    }
}

@objc(TSWColorKeyframeTrack)
@MainActor
public final class TSWColorKeyframeTrack: TSWKeyframeTrack {
    @objc public init(name: String, times: [CGFloat], values: [CGFloat]) {
        super.init(track: ColorKeyframeTrack(name, times, values))
    }
}

@objc(TSWBooleanKeyframeTrack)
@MainActor
public final class TSWBooleanKeyframeTrack: TSWKeyframeTrack {
    @objc public init(name: String, times: [CGFloat], values: [Bool]) {
        super.init(track: BooleanKeyframeTrack(name, times, values))
    }
}

@objc(TSWStringKeyframeTrack)
@MainActor
public final class TSWStringKeyframeTrack: TSWKeyframeTrack {
    @objc public init(name: String, times: [CGFloat], values: [String]) {
        super.init(track: StringKeyframeTrack(name, times, values))
    }
}

@objc(TSWAnimationClip)
@MainActor
public final class TSWAnimationClip: NSObject {
    let clip: AnimationClip
    @objc(initWithName:duration:)
    public init(name: String, duration: CGFloat) {
        clip = AnimationClip(name, duration)
        super.init()
    }
    @objc public override convenience init() {
        self.init(name: "", duration: -1)
    }
    init(clip: AnimationClip) {
        self.clip = clip
        super.init()
    }
    @objc public var name: String {
        get { clip.name }
        set { clip.name = newValue }
    }
    @objc public var duration: CGFloat {
        get { clip.duration }
        set { clip.duration = newValue }
    }
    @objc public var trackCount: Int { clip.tracks.count }
    @objc(addTrack:) public func addTrack(_ track: TSWKeyframeTrack) { clip.tracks.append(track.track) }
    @objc public func resetDuration() { clip.resetDuration() }
    @objc public func trim() { clip.trim() }
    @objc public func validate() -> Bool { clip.validate() }
    @objc public func optimize() { clip.optimize() }
    @objc public func clone() -> TSWAnimationClip { TSWAnimationClip(clip: clip.clone()) }
}

@objc(TSWAnimationAction)
@MainActor
public final class TSWAnimationAction: NSObject {
    let action: AnimationAction
    init(action: AnimationAction) {
        self.action = action
        super.init()
    }
    @objc public var time: CGFloat {
        get { action.time }
        set { action.time = newValue }
    }
    @objc public var timeScale: CGFloat {
        get { action.timeScale }
        set { action.timeScale = newValue }
    }
    @objc public var weight: CGFloat {
        get { action.weight }
        set { action.weight = newValue }
    }
    @objc public var repetitions: CGFloat {
        get { action.repetitions }
        set { action.repetitions = newValue }
    }
    @objc public var paused: Bool {
        get { action.paused }
        set { action.paused = newValue }
    }
    @objc public var enabled: Bool {
        get { action.enabled }
        set { action.enabled = newValue }
    }
    @objc public var clampWhenFinished: Bool {
        get { action.clampWhenFinished }
        set { action.clampWhenFinished = newValue }
    }
    @objc public func play() { action.play() }
    @objc public func stop() { action.stop() }
    @objc public func reset() { action.reset() }
    @objc public func isRunning() -> Bool { action.isRunning() }
    @objc public func isScheduled() -> Bool { action.isScheduled() }
    @objc(fadeInDuration:) public func fadeIn(_ duration: CGFloat) { action.fadeIn(duration) }
    @objc(fadeOutDuration:) public func fadeOut(_ duration: CGFloat) { action.fadeOut(duration) }
    @objc public func stopFading() { action.stopFading() }
    @objc public func getEffectiveWeight() -> CGFloat { action.getEffectiveWeight() }
    @objc public func getEffectiveTimeScale() -> CGFloat { action.getEffectiveTimeScale() }
    @objc public func getClip() -> TSWAnimationClip { TSWAnimationClip(clip: action.getClip()) }
}

@objc(TSWAnimationMixer)
@MainActor
public final class TSWAnimationMixer: NSObject {
    let mixer: AnimationMixer
    @objc(initWithRoot:)
    public init(root: TSWObject3D) {
        mixer = AnimationMixer(root.object)
        super.init()
    }
    @objc public var time: CGFloat {
        get { mixer.time }
        set { mixer.time = newValue }
    }
    @objc public var timeScale: CGFloat {
        get { mixer.timeScale }
        set { mixer.timeScale = newValue }
    }
    @objc(clipActionWithClip:) public func clipAction(with clip: TSWAnimationClip) -> TSWAnimationAction {
        TSWAnimationAction(action: mixer.clipAction(clip.clip))
    }
    @objc(clipActionWithClip:root:) public func clipAction(
        with clip: TSWAnimationClip,
        root: TSWObject3D,
    ) -> TSWAnimationAction {
        TSWAnimationAction(action: mixer.clipAction(clip.clip, root.object))
    }
    @objc(clipActionWithName:) public func clipAction(withName name: String) -> TSWAnimationAction? {
        mixer.clipAction(name).map(TSWAnimationAction.init(action:))
    }
    @objc(existingActionWithClip:) public func existingAction(with clip: TSWAnimationClip) -> TSWAnimationAction? {
        mixer.existingAction(clip.clip).map(TSWAnimationAction.init(action:))
    }
    @objc public func update(_ deltaTime: CGFloat) { mixer.update(deltaTime) }
    @objc(setMixerTime:) public func setMixerTime(_ time: CGFloat) { mixer.setTime(time) }
    @objc public func stopAllAction() { mixer.stopAllAction() }
    @objc public func uncacheClip(_ clip: TSWAnimationClip) { mixer.uncacheClip(clip.clip) }
}

@objc(TSWCCDIKBoneLink)
@MainActor
public final class TSWCCDIKBoneLink: NSObject {
    var value: CCDIKSolver.BoneLink

    public override init() {
        value = CCDIKSolver.BoneLink(index: 0)
        super.init()
    }

    init(value: CCDIKSolver.BoneLink) {
        self.value = value
        super.init()
    }

    @objc(initWithIndex:)
    public init(index: Int) {
        value = CCDIKSolver.BoneLink(index: index)
        super.init()
    }

    @objc public convenience init(index: Int, enabled: Bool) {
        self.init(index: index)
        value.enabled = enabled
    }

    @objc public var index: Int {
        get { value.index }
        set { value.index = newValue }
    }

    @objc public var enabled: Bool {
        get { value.enabled }
        set { value.enabled = newValue }
    }

    @objc public var limitation: TSWVector3? {
        get { value.limitation.map { TSWVector3(value: $0) } }
        set { value.limitation = newValue?.value }
    }

    @objc public var rotationMin: TSWVector3? {
        get { value.rotationMin.map { TSWVector3(value: $0) } }
        set { value.rotationMin = newValue?.value }
    }

    @objc public var rotationMax: TSWVector3? {
        get { value.rotationMax.map { TSWVector3(value: $0) } }
        set { value.rotationMax = newValue?.value }
    }
}

@objc(TSWCCDIKIK)
@MainActor
public final class TSWCCDIKIK: NSObject {
    var value: CCDIKSolver.IK

    public override init() {
        value = CCDIKSolver.IK(target: 0, effector: 0, links: [])
        super.init()
    }

    init(value: CCDIKSolver.IK) {
        self.value = value
        super.init()
    }

    @objc(initWithTarget:effector:links:)
    public init(target: Int, effector: Int, links: [TSWCCDIKBoneLink]) {
        value = CCDIKSolver.IK(
            target: target,
            effector: effector,
            links: links.map(\.value),
        )
        super.init()
    }

    @objc public var target: Int {
        get { value.target }
        set { value.target = newValue }
    }

    @objc public var effector: Int {
        get { value.effector }
        set { value.effector = newValue }
    }

    @objc public var links: [TSWCCDIKBoneLink] {
        get { value.links.map { TSWCCDIKBoneLink(value: $0) } }
        set { value.links = newValue.map(\.value) }
    }

    @objc public var iteration: Int {
        get { value.iteration }
        set { value.iteration = newValue }
    }

    @objc public var minAngle: NSNumber? {
        get { value.minAngle.map { NSNumber(value: $0) } }
        set { value.minAngle = newValue.map { CGFloat($0.doubleValue) } }
    }

    @objc public var maxAngle: NSNumber? {
        get { value.maxAngle.map { NSNumber(value: $0) } }
        set { value.maxAngle = newValue.map { CGFloat($0.doubleValue) } }
    }

    @objc public var blendFactor: NSNumber? {
        get { value.blendFactor.map { NSNumber(value: $0) } }
        set { value.blendFactor = newValue.map { CGFloat($0.doubleValue) } }
    }
}

@objc(TSWCCDIKSolver)
@MainActor
public final class TSWCCDIKSolver: NSObject {
    var solver: CCDIKSolver

    @objc(initWithMesh:iks:)
    public init(mesh: TSWSkinnedMesh, iks: [TSWCCDIKIK]) {
        solver = CCDIKSolver(mesh.skinned, iks.map(\.value))
        super.init()
    }

    @objc(initWithMesh:)
    public convenience init(mesh: TSWSkinnedMesh) {
        self.init(mesh: mesh, iks: [])
    }

    @objc public var mesh: TSWSkinnedMesh {
        get { TSWSkinnedMesh(object: solver.mesh) }
        set { solver.mesh = newValue.skinned }
    }

    @objc public var iks: [TSWCCDIKIK] {
        get { solver.iks.map { TSWCCDIKIK(value: $0) } }
        set {
            solver = CCDIKSolver(solver.mesh, newValue.map(\.value))
        }
    }

    @objc public func update() {
        solver.update()
    }

    @objc(updateWithGlobalBlendFactor:)
    public func update(globalBlendFactor: CGFloat) {
        solver.update(globalBlendFactor: globalBlendFactor)
    }

    @objc(updateOne:overrideBlend:)
    public func updateOne(_ ik: TSWCCDIKIK, overrideBlend: CGFloat) {
        solver.updateOne(ik.value, overrideBlend: overrideBlend)
    }

    @objc(createHelperWithSphereSize:)
    public func createHelper(_ sphereSize: CGFloat) -> TSWCCDIKHelper {
        TSWCCDIKHelper(object: solver.createHelper(sphereSize))
    }
}

@objc(TSWCCDIKHelper)
@MainActor
public final class TSWCCDIKHelper: TSWObject3D {
    private var helper: CCDIKHelper { object as! CCDIKHelper }

    init(object: CCDIKHelper) {
        super.init(object: object)
    }

    @objc public var root: TSWSkinnedMesh {
        get { TSWSkinnedMesh(object: helper.root) }
        set { helper.root = newValue.skinned }
    }

    @objc public func dispose() {
        helper.dispose()
    }
}
