import CoreGraphics
import Foundation
import ThreeAnimation
import ThreeCore
import ThreeMacros
import ThreeMath
import ThreeObjects

/// Utilities for cloning and retargeting skinned meshes and skeletons.
///
/// ```js
/// import * as SkeletonUtils from 'three/addons/utils/SkeletonUtils.js';
/// const clone = SkeletonUtils.clone( skinnedMesh );
/// ```
///
/// ```swift
/// let clone = SkeletonUtils.clone(skinnedMesh)
/// ```
@MainActor
public enum SkeletonUtils {
    /// Options for skeleton retargeting.
    @ThreeMemberwiseInit
    public struct RetargetOptions {
        /// Whether to use the first frame position for the hip bone.
        @ThreeInit(default: false)
        public var useFirstFramePosition: Bool
        /// The clip sampling rate.
        @ThreeInit(default: nil)
        public var fps: CGFloat?
        /// The mapping from target bone names to source bone names.
        @ThreeInit(default: [:])
        public var names: [String: String]
        /// A custom mapping from target bone to source bone name.
        @ThreeInit(default: nil)
        public var getBoneName: ((Bone) -> String)?
        /// An optional start and end trim time in seconds.
        @ThreeInit(default: nil)
        public var trim: [CGFloat]?
        /// Whether to preserve target bone matrices.
        @ThreeInit(default: true)
        public var preserveBoneMatrix: Bool
        /// Whether to preserve target bone positions.
        @ThreeInit(default: true)
        public var preserveBonePositions: Bool
        /// Whether to use the target matrix directly.
        @ThreeInit(default: false)
        public var useTargetMatrix: Bool
        /// The name of the source hip bone.
        @ThreeInit(default: "hip")
        public var hip: String
        /// Per-axis hip position influence.
        @ThreeInit(default: Vector3(1, 1, 1))
        public var hipInfluence: Vector3
        /// The global retarget scale.
        @ThreeInit(default: 1)
        public var scale: CGFloat
        /// Local offsets applied to named target bones.
        @ThreeInit(default: [:])
        public var localOffsets: [String: Matrix4]
        /// An additional hip position offset.
        @ThreeInit(default: nil)
        public var hipPosition: Vector3?
    }

    @MainActor
    private enum Reference {
        case object(Object3D)
        case skeleton(Skeleton)

        var isObject: Bool {
            if case .object = self { return true }
            return false
        }

        var object: Object3D? {
            if case .object(let object) = self { return object }
            return nil
        }

        var skeleton: Skeleton? {
            switch self {
            case .skeleton(let skeleton): return skeleton
            case .object(let object): return (object as? SkinnedMesh)?.skeleton
            }
        }

        var bones: [Bone] {
            skeleton?.bones ?? []
        }
    }

    /// Retargets the skeleton from the source object to the target object.
    public static func retarget(
        _ target: Object3D,
        _ source: Object3D,
        options: RetargetOptions = RetargetOptions(),
    ) {
        retargetReferences(.object(target), .object(source), options: options)
    }

    /// Retargets a skeleton from a source skeleton.
    public static func retarget(
        _ target: Object3D,
        _ source: Skeleton,
        options: RetargetOptions = RetargetOptions(),
    ) {
        retargetReferences(.object(target), .skeleton(source), options: options)
    }

    /// Retargets a skeleton from a source object.
    public static func retarget(
        _ target: Skeleton,
        _ source: Object3D,
        options: RetargetOptions = RetargetOptions(),
    ) {
        retargetReferences(.skeleton(target), .object(source), options: options)
    }

    /// Retargets one skeleton to another.
    public static func retarget(
        _ target: Skeleton,
        _ source: Skeleton,
        options: RetargetOptions = RetargetOptions(),
    ) {
        retargetReferences(.skeleton(target), .skeleton(source), options: options)
    }

    private static func boneName(_ bone: Bone, _ options: RetargetOptions) -> String? {
        if let getter = options.getBoneName {
            return getter(bone)
        }
        return options.names[bone.name]
    }

    private static func bone(named name: String?, in bones: [Bone]) -> Bone? {
        guard let name else { return nil }
        return bones.first { $0.name == name }
    }

    private static func retargetReferences(
        _ target: Reference,
        _ source: Reference,
        options: RetargetOptions,
    ) {
        var options = options
        var quat = Quaternion()
        var scale = Vector3()
        var relativeMatrix = Matrix4()
        var globalMatrix = Matrix4()
        let sourceBones = source.bones
        let bones = target.bones
        let targetObject = target.object

        if targetObject != nil {
            target.skeleton?.pose()
        } else {
            options.useTargetMatrix = true
            options.preserveBoneMatrix = false
        }

        var bonesPosition: [Vector3] = []
        if options.preserveBonePositions {
            bonesPosition = bones.map { $0.position.clone() }
        }

        if options.preserveBoneMatrix, let targetObject {
            targetObject.updateMatrixWorld()
            targetObject.matrixWorld.identity()
            for child in targetObject.children {
                child.updateMatrixWorld(true)
            }
        }

        for bone in bones {
            let name = boneName(bone, options)
            let boneTo = Self.bone(named: name, in: sourceBones)
            globalMatrix.copy(bone.matrixWorld)

            if let boneTo {
                boneTo.updateMatrixWorld()
                if options.useTargetMatrix {
                    relativeMatrix.copy(boneTo.matrixWorld)
                } else if let targetObject {
                    relativeMatrix.copy(targetObject.matrixWorld)
                    relativeMatrix.invert()
                    relativeMatrix.multiply(boneTo.matrixWorld)
                } else {
                    relativeMatrix.copy(boneTo.matrixWorld)
                }
                scale.setFromMatrixScale(relativeMatrix)
                relativeMatrix.scale(
                    scale.set(
                        scale.x == 0 ? 0 : 1 / scale.x,
                        scale.y == 0 ? 0 : 1 / scale.y,
                        scale.z == 0 ? 0 : 1 / scale.z,
                    )
                )
                globalMatrix.makeRotationFromQuaternion(quat.setFromRotationMatrix(relativeMatrix))
                if targetObject != nil, let offset = options.localOffsets[bone.name] {
                    globalMatrix.multiply(offset)
                }
                globalMatrix.copyPosition(relativeMatrix)
            }

            if name == options.hip {
                globalMatrix.elements[12] *= options.scale * options.hipInfluence.x
                globalMatrix.elements[13] *= options.scale * options.hipInfluence.y
                globalMatrix.elements[14] *= options.scale * options.hipInfluence.z
                if let hipPosition = options.hipPosition {
                    globalMatrix.elements[12] += hipPosition.x * options.scale
                    globalMatrix.elements[13] += hipPosition.y * options.scale
                    globalMatrix.elements[14] += hipPosition.z * options.scale
                }
            }

            if let parent = bone.parent {
                bone.matrix.copy(parent.matrixWorld)
                bone.matrix.invert()
                bone.matrix.multiply(globalMatrix)
            } else {
                bone.matrix.copy(globalMatrix)
            }
            var position = Vector3()
            var quaternion = Quaternion()
            var localScale = Vector3()
            bone.matrix.decompose(&position, &quaternion, &localScale)
            bone.position.copy(position)
            bone.quaternion.copy(quaternion)
            bone.scale.copy(localScale)
            bone.updateMatrixWorld()
        }

        if options.preserveBonePositions {
            for (index, bone) in bones.enumerated() {
                let name = boneName(bone, options) ?? bone.name
                if name != options.hip, index < bonesPosition.count {
                    bone.position.copy(bonesPosition[index])
                }
            }
        }

        if options.preserveBoneMatrix, let targetObject {
            targetObject.updateMatrixWorld(true)
        }
    }

    /// Retargets an animation clip from a source object to a target object.
    public static func retargetClip(
        _ target: Object3D,
        _ source: Object3D,
        _ clip: AnimationClip,
        options: RetargetOptions = RetargetOptions(),
    ) -> AnimationClip {
        retargetClipReferences(.object(target), .object(source), clip, options: options)
    }

    /// Retargets an animation clip from a source skeleton to a target object.
    public static func retargetClip(
        _ target: Object3D,
        _ source: Skeleton,
        _ clip: AnimationClip,
        options: RetargetOptions = RetargetOptions(),
    ) -> AnimationClip {
        retargetClipReferences(.object(target), .skeleton(source), clip, options: options)
    }

    private static func retargetClipReferences(
        _ targetRef: Reference,
        _ sourceRefIn: Reference,
        _ clip: AnimationClip,
        options inputOptions: RetargetOptions,
    ) -> AnimationClip {
        var options = inputOptions
        let maxFrames = clip.tracks.map { $0.times.count }.max() ?? 1
        if options.fps == nil, clip.duration != 0 {
            options.fps = CGFloat(maxFrames) / clip.duration
        }
        let fps = options.fps ?? 30

        let sourceRoot: Object3D
        let sourceRef: Reference
        if let sourceObject = sourceRefIn.object {
            sourceRoot = sourceObject
            sourceRef = .object(sourceObject)
        } else if case .skeleton(let skeleton) = sourceRefIn {
            let helper = SkinnedMesh()
            helper.skeleton = skeleton
            sourceRoot = helper
            sourceRef = .object(helper)
        } else {
            fatalError("Unsupported skeleton source")
        }

        let numFrames = Int((clip.duration * (fps / 1000) * 1000).rounded())
        let delta = numFrames > 1 ? clip.duration / CGFloat(numFrames - 1) : 0
        var convertedTracks: [KeyframeTrack] = []
        let mixer = AnimationMixer(sourceRoot)
        let bones = targetRef.bones
        let sourceBones = sourceRef.bones
        struct BoneData {
            let bone: Bone
            var posTimes: [CGFloat] = []
            var posValues: [CGFloat] = []
            var quatTimes: [CGFloat] = []
            var quatValues: [CGFloat] = []
        }
        var boneDatas = [BoneData?](repeating: nil, count: bones.count)
        var positionOffset = Vector3()

        let action = mixer.clipAction(clip)
        action.play()

        var start = 0
        var end = numFrames
        if let trim = options.trim, trim.count >= 2 {
            start = Int((trim[0] * fps).rounded())
            end = min(Int((trim[1] * fps).rounded()), numFrames) - start
            mixer.update(trim[0])
        } else {
            mixer.update(0)
        }
        sourceRoot.updateMatrixWorld()

        if end > 0 {
            for frame in 0..<end {
                let time = CGFloat(frame) * delta
                retargetReferences(targetRef, sourceRef, options: options)
                for j in 0..<bones.count {
                    let bone = bones[j]
                    let name = boneName(bone, options) ?? bone.name
                    guard let boneTo = Self.bone(named: name, in: sourceBones) else { continue }
                    _ = boneTo
                    if boneDatas[j] == nil {
                        boneDatas[j] = BoneData(bone: bone)
                    }
                    if name == options.hip {
                        if boneDatas[j]!.posTimes.isEmpty {
                            boneDatas[j]!.posTimes = [CGFloat](repeating: 0, count: end)
                            boneDatas[j]!.posValues = [CGFloat](repeating: 0, count: end * 3)
                        }
                        if options.useFirstFramePosition {
                            if frame == 0 {
                                positionOffset.copy(bone.position)
                            }
                            bone.position.sub(positionOffset)
                        }
                        boneDatas[j]!.posTimes[frame] = time
                        boneDatas[j]!.posValues[frame * 3] = bone.position.x
                        boneDatas[j]!.posValues[frame * 3 + 1] = bone.position.y
                        boneDatas[j]!.posValues[frame * 3 + 2] = bone.position.z
                    }
                    if boneDatas[j]!.quatTimes.isEmpty {
                        boneDatas[j]!.quatTimes = [CGFloat](repeating: 0, count: end)
                        boneDatas[j]!.quatValues = [CGFloat](repeating: 0, count: end * 4)
                    }
                    boneDatas[j]!.quatTimes[frame] = time
                    boneDatas[j]!.quatValues[frame * 4] = bone.quaternion.x
                    boneDatas[j]!.quatValues[frame * 4 + 1] = bone.quaternion.y
                    boneDatas[j]!.quatValues[frame * 4 + 2] = bone.quaternion.z
                    boneDatas[j]!.quatValues[frame * 4 + 3] = bone.quaternion.w
                }
                if frame == end - 2 {
                    mixer.update(delta - 0.0000001)
                } else {
                    mixer.update(delta)
                }
                sourceRoot.updateMatrixWorld()
            }
        }

        for data in boneDatas {
            guard let data else { continue }
            if !data.posTimes.isEmpty {
                convertedTracks.append(
                    VectorKeyframeTrack(
                        ".bones[" + data.bone.name + "].position",
                        data.posTimes,
                        data.posValues,
                    )
                )
            }
            convertedTracks.append(
                QuaternionKeyframeTrack(
                    ".bones[" + data.bone.name + "].quaternion",
                    data.quatTimes,
                    data.quatValues,
                )
            )
        }
        mixer.uncacheAction(clip)
        return AnimationClip(clip.name, -1, convertedTracks)
    }

    /// Clones a 3D object and rebinds cloned skinned meshes to cloned bones.
    public static func clone(_ source: Object3D) -> Object3D {
        var sourceLookup: [ObjectIdentifier: Object3D] = [:]
        var cloneLookup: [ObjectIdentifier: Object3D] = [:]
        let clone = source.clone()
        if let sourceObject = source as? SkinnedMesh, let cloneObject = clone as? SkinnedMesh {
            sourceLookup[ObjectIdentifier(cloneObject)] = sourceObject
            cloneLookup[ObjectIdentifier(sourceObject)] = cloneObject
        }
        func parallelTraverse(_ a: Object3D, _ b: Object3D) {
            sourceLookup[ObjectIdentifier(b)] = a
            cloneLookup[ObjectIdentifier(a)] = b
            for index in 0..<a.children.count where index < b.children.count {
                parallelTraverse(a.children[index], b.children[index])
            }
        }
        parallelTraverse(source, clone)
        clone.traverse { node in
            guard let clonedMesh = node as? SkinnedMesh,
                let sourceMesh = sourceLookup[ObjectIdentifier(clonedMesh)] as? SkinnedMesh
            else { return }
            let sourceBones = sourceMesh.skeleton.bones
            clonedMesh.skeleton = sourceMesh.skeleton.clone()
            clonedMesh.bindMatrix.copy(sourceMesh.bindMatrix)
            clonedMesh.skeleton.bones = sourceBones.map { bone in
                (cloneLookup[ObjectIdentifier(bone)] as? Bone) ?? bone
            }
            clonedMesh.bind(clonedMesh.skeleton, clonedMesh.bindMatrix)
        }
        return clone
    }
}
