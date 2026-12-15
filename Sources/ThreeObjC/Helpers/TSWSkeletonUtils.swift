import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWSkeletonRetargetOptions)
@MainActor
public final class TSWSkeletonRetargetOptions: NSObject {
    var value: SkeletonUtils.RetargetOptions

    public override init() {
        value = SkeletonUtils.RetargetOptions()
        super.init()
    }

    @objc public var useFirstFramePosition: Bool {
        get { value.useFirstFramePosition }
        set { value.useFirstFramePosition = newValue }
    }

    @objc public var fps: CGFloat {
        get { value.fps ?? 0 }
        set { value.fps = newValue > 0 ? newValue : nil }
    }

    @objc public var names: [String: String] {
        get { value.names }
        set { value.names = newValue }
    }

    @objc public var preserveBoneMatrix: Bool {
        get { value.preserveBoneMatrix }
        set { value.preserveBoneMatrix = newValue }
    }

    @objc public var preserveBonePositions: Bool {
        get { value.preserveBonePositions }
        set { value.preserveBonePositions = newValue }
    }

    @objc public var useTargetMatrix: Bool {
        get { value.useTargetMatrix }
        set { value.useTargetMatrix = newValue }
    }

    @objc public var hip: String {
        get { value.hip }
        set { value.hip = newValue }
    }

    @objc public var hipInfluence: TSWVector3 {
        get { TSWVector3(value: value.hipInfluence) }
        set { value.hipInfluence = newValue.value }
    }

    @objc public var scale: CGFloat {
        get { value.scale }
        set { value.scale = newValue }
    }

    @objc public var hipPosition: TSWVector3? {
        get { value.hipPosition.map { TSWVector3(value: $0) } }
        set { value.hipPosition = newValue?.value }
    }

    @objc public var trim: [CGFloat] {
        get { value.trim ?? [] }
        set { value.trim = newValue.count >= 2 ? newValue : nil }
    }

    @objc public var localOffsets: [String: TSWMatrix4] {
        get { value.localOffsets.mapValues { TSWMatrix4(value: $0) } }
        set { value.localOffsets = newValue.mapValues(\.value) }
    }
}

@objc(TSWSkeletonUtils)
@MainActor
public final class TSWSkeletonUtils: NSObject {
    @objc(retargetSkeleton:sourceSkeleton:options:)
    public static func retarget(
        _ target: TSWSkeleton,
        sourceSkeleton source: TSWSkeleton,
        options: TSWSkeletonRetargetOptions?,
    ) {
        SkeletonUtils.retarget(
            target.skeleton,
            source.skeleton,
            options: options?.value ?? SkeletonUtils.RetargetOptions(),
        )
    }

    @objc(retargetObject:sourceObject:options:)
    public static func retarget(
        _ target: TSWObject3D,
        sourceObject source: TSWObject3D,
        options: TSWSkeletonRetargetOptions?,
    ) {
        SkeletonUtils.retarget(
            target.object,
            source.object,
            options: options?.value ?? SkeletonUtils.RetargetOptions(),
        )
    }

    @objc(retargetSkeleton:sourceObject:options:)
    public static func retarget(
        _ target: TSWSkeleton,
        sourceObject source: TSWObject3D,
        options: TSWSkeletonRetargetOptions?,
    ) {
        SkeletonUtils.retarget(
            target.skeleton,
            source.object,
            options: options?.value ?? SkeletonUtils.RetargetOptions(),
        )
    }

    @objc(retargetObject:sourceSkeleton:options:)
    public static func retarget(
        _ target: TSWObject3D,
        sourceSkeleton source: TSWSkeleton,
        options: TSWSkeletonRetargetOptions?,
    ) {
        SkeletonUtils.retarget(
            target.object,
            source.skeleton,
            options: options?.value ?? SkeletonUtils.RetargetOptions(),
        )
    }

    @objc(retargetClip:sourceObject:clip:options:)
    public static func retargetClip(
        _ target: TSWObject3D,
        sourceObject source: TSWObject3D,
        clip: TSWAnimationClip,
        options: TSWSkeletonRetargetOptions?,
    ) -> TSWAnimationClip {
        TSWAnimationClip(
            clip: SkeletonUtils.retargetClip(
                target.object,
                source.object,
                clip.clip,
                options: options?.value ?? SkeletonUtils.RetargetOptions(),
            )
        )
    }

    @objc(retargetClip:sourceSkeleton:clip:options:)
    public static func retargetClip(
        _ target: TSWObject3D,
        sourceSkeleton source: TSWSkeleton,
        clip: TSWAnimationClip,
        options: TSWSkeletonRetargetOptions?,
    ) -> TSWAnimationClip {
        TSWAnimationClip(
            clip: SkeletonUtils.retargetClip(
                target.object,
                source.skeleton,
                clip.clip,
                options: options?.value ?? SkeletonUtils.RetargetOptions(),
            )
        )
    }

    @objc(cloneObject:)
    public static func clone(_ source: TSWObject3D) -> TSWObject3D {
        let clone = SkeletonUtils.clone(source.object)
        if let skinned = clone as? SkinnedMesh {
            return TSWSkinnedMesh(object: skinned)
        }
        return TSWObject3D(object: clone)
    }
}
