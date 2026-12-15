import CoreGraphics
import Foundation
import ThreeAnimation
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeTextures

/// Interpolation settings collected from animation channels.
@ThreeMemberwiseInit
public struct ColladaInterpolationInfo: Sendable, Equatable {
    /// The interpolation type name.
    @ThreeInit(default: "LINEAR")
    public var type: String

    /// Whether all channels use the same interpolation.
    @ThreeInit(default: true)
    public var uniform: Bool
}

/// One animation channel component with its times and values.
@ThreeMemberwiseInit
public struct ColladaAnimationComponent: Sendable, Equatable {
    /// The keyframe times.
    @ThreeInit(default: [])
    public var times: [CGFloat]

    /// The output values.
    @ThreeInit(default: [])
    public var values: [CGFloat]

    /// The number of output values per keyframe.
    @ThreeInit(default: 0)
    public var stride: Int

    /// Whether the channel uses array syntax.
    @ThreeInit(default: false)
    public var arraySyntax: Bool

    /// The selected array indices.
    @ThreeInit(default: nil)
    public var indices: [Int]?

    /// The interpolation names.
    @ThreeInit(default: nil)
    public var interpolation: [String]?

    /// The input tangent values.
    @ThreeInit(default: nil)
    public var inTangent: [CGFloat]?

    /// The output tangent values.
    @ThreeInit(default: nil)
    public var outTangent: [CGFloat]?

    /// The input tangent stride.
    @ThreeInit(default: 0)
    public var inTangentStride: Int

    /// The output tangent stride.
    @ThreeInit(default: 0)
    public var outTangentStride: Int
}

/// A matrix animation keyframe with optional matrix elements.
@ThreeMemberwiseInit
public struct ColladaMatrixKeyframe: Sendable, Equatable {
    /// The keyframe time.
    public var time: CGFloat

    /// The matrix elements with missing entries.
    public var value: [CGFloat?]
}

/// A skin joint with its inverse bind matrix.
@ThreeMemberwiseInit
public struct ColladaSkinJoint: Sendable, Equatable {
    /// The joint name.
    public var name: String

    /// The inverse bind matrix.
    public var boneInverse: Matrix4
}

/// Built skin data used by the controller and geometry builder.
@ThreeMemberwiseInit
public struct ColladaSkinBuild: Sendable, Equatable {
    /// The joints in controller order.
    public var joints: [ColladaSkinJoint]

    /// The skin index source.
    public var indices: ColladaParserSource

    /// The skin weight source.
    public var weights: ColladaParserSource

    /// The bind shape matrix.
    public var bindMatrix: Matrix4
}

/// Built controller data.
@ThreeMemberwiseInit
public struct ColladaControllerBuild: Sendable, Equatable {
    /// The geometry identifier.
    public var id: String?

    /// The built skin data, when present.
    public var skin: ColladaSkinBuild?
}
@ThreeMemberwiseInit

/// A built geometry for one primitive type.
@MainActor
public struct ColladaGeometryBuild {
    /// The buffer geometry.
    public var data: BufferGeometry

    /// The primitive type name.
    public var type: String

    /// The material symbols in primitive order.
    public var materialKeys: [String]
}

/// A transform list entry used by kinematics.
@ThreeMemberwiseInit
public struct ColladaTransformEntry: Sendable, Equatable {
    /// The transform side identifier.
    public var sid: String?

    /// The transform type name.
    public var type: String

    /// The matrix or vector value.
    public var obj: ColladaKinematicsTransformValue?

    /// The rotation angle in radians.
    @ThreeInit(default: nil)
    public var angle: CGFloat?
}

/// A bone entry collected while building a skeleton.
@ThreeMemberwiseInit
public struct ColladaBoneBuild: Sendable {
    /// The bone object.
    public var bone: Bone

    /// The inverse bind matrix.
    public var boneInverse: Matrix4

    /// Whether the bone is already sorted.
    @ThreeInit(default: false)
    public var processed: Bool
}

private struct ColladaJointBinding {
    var object: Object3D
    var transforms: [ColladaTransformEntry]
    var joint: ColladaKinematicsJoint
    var position: CGFloat
}

/// Runtime kinematics state for a composed Collada document.
@MainActor
public final class ColladaKinematics {
    /// The model joints keyed by joint index.
    public var joints: [String: ColladaKinematicsJoint]?

    private var jointMap: [String: ColladaJointBinding] = [:]

    /// Creates an empty kinematics state.
    public init() {
        joints = nil
    }

    fileprivate init(
        joints: [String: ColladaKinematicsJoint]?,
        jointMap: [String: ColladaJointBinding],
    ) {
        self.joints = joints
        self.jointMap = jointMap
    }

    /// Returns the current value of a joint.
    public func getJointValue(_ jointIndex: String) -> CGFloat? {
        guard let jointData = jointMap[jointIndex] else {
            warn("THREE.ColladaLoader: Joint \(jointIndex) doesn't exist.")
            return nil
        }
        return jointData.position
    }

    /// Sets the value of a joint and updates its scene object.
    public func setJointValue(_ jointIndex: String, _ value: CGFloat) {
        guard var jointData = jointMap[jointIndex] else {
            warn("THREE.ColladaLoader: Joint \(jointIndex) does not exist.")
            return
        }

        let joint = jointData.joint

        if value > joint.limits.max || value < joint.limits.min {
            warn(
                "THREE.ColladaLoader: Joint \(jointIndex) value \(value) outside of limits "
                    + "(min: \(joint.limits.min), max: \(joint.limits.max))."
            )
            return
        } else if joint.static {
            warn("THREE.ColladaLoader: Joint \(jointIndex) is static.")
            return
        }

        var matrix = Matrix4()
        matrix.identity()
        var temp = Matrix4()

        for transform in jointData.transforms {
            if let sid = transform.sid, !sid.isEmpty, sid.contains(jointIndex) {
                switch joint.type {
                case "revolute":
                    matrix.multiply(temp.makeRotationAxis(joint.axis, MathUtils.degToRad(value)))
                case "prismatic":
                    matrix.multiply(
                        temp.makeTranslation(
                            joint.axis.x * value,
                            joint.axis.y * value,
                            joint.axis.z * value,
                        )
                    )
                default:
                    warn("THREE.ColladaLoader: Unknown joint type: \(joint.type)")
                }
            } else {
                switch transform.type {
                case "matrix":
                    if case .matrix(let value)? = transform.obj {
                        matrix.multiply(value)
                    }
                case "translate":
                    if case .vector(let value)? = transform.obj {
                        matrix.multiply(temp.makeTranslation(value.x, value.y, value.z))
                    }
                case "scale":
                    if case .vector(let value)? = transform.obj {
                        matrix.scale(value)
                    }
                case "rotate":
                    if case .vector(let axis)? = transform.obj {
                        matrix.multiply(temp.makeRotationAxis(axis, transform.angle ?? 0))
                    }
                default:
                    break
                }
            }
        }

        jointData.object.matrix.copy(matrix)
        var position = Vector3()
        var quaternion = Quaternion()
        var scale = Vector3(1, 1, 1)
        jointData.object.matrix.decompose(&position, &quaternion, &scale)
        jointData.object.position = position
        jointData.object.quaternion = quaternion
        jointData.object.scale = scale
        jointData.position = value
        jointMap[jointIndex] = jointData
    }
}

private struct ColladaFloatArray {
    var array: [CGFloat] = []
    var stride: Int = 0
}

private struct ColladaRotationInfo {
    var sid: String
    var axis: Vector3
    var defaultAngle: CGFloat
}

/// Converts parsed Collada library data into ThreeSwift scene objects.
///
/// ```js
/// const composer = new ColladaComposer( library, collada, textureLoader, tgaLoader );
/// const { scene, animations, kinematics } = composer.compose();
/// ```
///
/// ```swift
/// let composer = ColladaComposer(
///     library: library,
///     collada: collada,
///     textureLoader: textureLoader,
///     tgaLoader: tgaLoader
/// )
/// let result = composer.compose()
/// ```
@MainActor
public final class ColladaComposer {
    /// The parsed Collada library.
    public var library: ColladaLibrary

    /// The root Collada XML element.
    public var collada: XMLNode

    /// The texture loader used for image textures.
    public var textureLoader: TextureLoader?

    /// The TGA loader used for TGA textures.
    public var tgaLoader: TGALoader?

    /// A reusable color value for vertex color conversion.
    public var tempColor: Color = Color()

    /// The composed animation clips.
    public var animations: [AnimationClip] = []

    /// The composed kinematics state.
    public var kinematics: ColladaKinematics

    /// A reusable position vector for matrix decomposition.
    public var position: Vector3 = Vector3()

    /// A reusable scale vector for matrix decomposition.
    public var scale: Vector3 = Vector3(1, 1, 1)

    /// A reusable quaternion for matrix decomposition.
    public var quaternion: Quaternion = Quaternion()

    /// A reusable matrix for decomposition and kinematics.
    public var matrix: Matrix4 = Matrix4()

    /// Deferred animation channels for nodes with pivot transforms.
    public var deferredPivotAnimations: [String: [String: [String: ColladaAnimationComponent]]] = [:]

    /// Transform hierarchy nodes keyed by node identifier and transform SID.
    public var transformNodes: [String: [String: Object3D]] = [:]

    private var fallbackMaterialStorage: MeshBasicMaterial?
    private var animationBuilds: [String: [KeyframeTrack]] = [:]
    private var animationClipBuilds: [String: AnimationClip] = [:]
    private var controllerBuilds: [String: ColladaControllerBuild] = [:]
    private var imageBuilds: [String: String] = [:]
    private var effectBuilds: [String: ColladaEffect] = [:]
    private var materialBuilds: [String: Material] = [:]
    private var cameraBuilds: [String: Camera] = [:]
    private var lightBuilds: [String: Light] = [:]
    private var geometryBuilds: [String: [String: ColladaGeometryBuild]] = [:]
    private var geometryBuildOrders: [String: [String]] = [:]
    private var kinematicsModelBuilds: [String: ColladaKinematicsModel] = [:]
    private var kinematicsSceneBuilds: [String: ColladaKinematicsScene] = [:]
    private var nodeBuilds: [String: Object3D] = [:]
    private var visualSceneBuilds: [String: Group] = [:]

    /// Creates a composer for the given parsed library and root element.
    public init(
        library: ColladaLibrary,
        collada: XMLNode,
        textureLoader: TextureLoader? = nil,
        tgaLoader: TGALoader? = nil,
    ) {
        self.library = library
        self.collada = collada
        self.textureLoader = textureLoader
        self.tgaLoader = tgaLoader
        self.kinematics = ColladaKinematics()
    }

    /// Creates a composer with unlabeled arguments.
    public convenience init(
        _ library: ColladaLibrary,
        _ collada: XMLNode,
        _ textureLoader: TextureLoader? = nil,
        _ tgaLoader: TGALoader? = nil,
    ) {
        self.init(
            library: library,
            collada: collada,
            textureLoader: textureLoader,
            tgaLoader: tgaLoader,
        )
    }

    /// Builds the scene, animation clips, and kinematics.
    ///
    /// ```js
    /// const { scene, animations, kinematics } = composer.compose();
    /// ```
    ///
    /// ```swift
    /// let result = composer.compose()
    /// ```
    public func compose() -> ColladaResult {
        for id in library.animations.keys.sorted() {
            _ = getAnimation(id)
        }
        for id in library.clips.keys.sorted() {
            _ = getAnimationClip(id)
        }
        for id in library.controllers.keys.sorted() {
            _ = getController(id)
        }
        for id in library.images.keys.sorted() {
            _ = getImage(id)
        }
        for id in library.effects.keys.sorted() {
            _ = getEffect(id)
        }
        for id in library.materials.keys.sorted() {
            _ = getMaterial(id)
        }
        for id in library.cameras.keys.sorted() {
            _ = getCamera(id)
        }
        for id in library.lights.keys.sorted() {
            _ = getLight(id)
        }
        for id in library.geometries.keys.sorted() {
            _ = getGeometry(id)
        }
        for id in library.visualScenes.keys.sorted() {
            _ = getVisualScene(id)
        }

        setupAnimations()
        setupKinematics()

        let sceneElement = getElementsByTagName(collada, "scene").first
        let scene = parseScene(sceneElement)
        scene.animations = animations.map { $0 as Any }

        let librarySummary: [String: Any] = [
            "animations": Array(library.animations.keys).sorted(),
            "controllers": Array(library.controllers.keys).sorted(),
            "effects": Array(library.effects.keys).sorted(),
            "geometries": Array(library.geometries.keys).sorted(),
            "images": Array(library.images.keys).sorted(),
            "materials": Array(library.materials.keys).sorted(),
            "visualScenes": Array(library.visualScenes.keys).sorted(),
        ]

        return ColladaResult(
            scene: scene,
            animations: animations,
            kinematics: makeKinematicsDictionary(),
            library: librarySummary,
        )
    }

    /// Builds every library entry with the given builder.
    @discardableResult
    public func buildLibrary<Value>(
        _ data: [String: Value],
        _ builder: (Value) -> Any,
    ) -> [String: Any] {
        var result: [String: Any] = [:]
        for name in data.keys.sorted() {
            if let object = data[name] {
                result[name] = builder(object)
            }
        }
        return result
    }

    /// Returns the built value for the given data.
    public func getBuild<Value, Result>(
        _ data: Value?,
        _ builder: (Value) -> Result,
    ) -> Result? {
        guard let data else { return nil }
        return builder(data)
    }

    /// Returns whether the dictionary is empty.
    public func isEmpty<Value>(_ object: [String: Value]) -> Bool {
        object.isEmpty
    }

    /// Builds animation tracks from parsed animation data.
    public func buildAnimation(_ data: ColladaAnimation) -> [KeyframeTrack] {
        var tracks: [KeyframeTrack] = []
        let aggregated = aggregateAnimationChannels(
            data.channels,
            data.samplers,
            data.sources,
        )

        for nodeId in aggregated.keys.sorted() {
            guard let nodeData = library.nodes[nodeId] else { continue }
            guard let nodeChannels = aggregated[nodeId] else { continue }

            if hasPivotTransforms(nodeData) {
                collectDeferredPivotAnimation(nodeId, nodeChannels)
            } else {
                guard let object3D = getNode(nodeId) else { continue }
                var rotationTrackBuilt = false

                for sid in nodeChannels.keys.sorted() {
                    guard let channelData = nodeChannels[sid] else { continue }
                    let transformType = nodeData.transforms[sid]
                    let transformInfo = nodeData.transformData[sid]

                    switch transformType {
                    case "matrix":
                        buildMatrixTracks(object3D, channelData, nodeData, &tracks)
                    case "translate":
                        buildTranslateTrack(object3D, channelData, transformInfo, &tracks)
                    case "rotate":
                        if !rotationTrackBuilt {
                            buildRotateTrack(
                                object3D,
                                sid,
                                channelData,
                                transformInfo,
                                nodeData,
                                &tracks,
                            )
                            rotationTrackBuilt = true
                        }
                    case "scale":
                        buildScaleTrack(object3D, channelData, transformInfo, &tracks)
                    default:
                        break
                    }
                }
            }
        }

        return tracks
    }

    /// Collects animation channels for a node that uses pivot transforms.
    public func collectDeferredPivotAnimation(
        _ nodeId: String,
        _ nodeChannels: [String: [String: ColladaAnimationComponent]],
    ) {
        var nodeChannelsMerged = deferredPivotAnimations[nodeId] ?? [:]
        for sid in nodeChannels.keys {
            guard let channels = nodeChannels[sid] else { continue }
            var sidChannels = nodeChannelsMerged[sid] ?? [:]
            for (member, component) in channels {
                sidChannels[member] = component
            }
            nodeChannelsMerged[sid] = sidChannels
        }
        deferredPivotAnimations[nodeId] = nodeChannelsMerged
    }

    /// Returns whether a node has pivot transforms.
    public func hasPivotTransforms(_ nodeData: ColladaParserNode) -> Bool {
        let pivotSids = [
            "rotatePivot", "rotatePivotInverse", "rotatePivotTranslation",
            "scalePivot", "scalePivotInverse", "scalePivotTranslation",
        ]
        for sid in pivotSids where nodeData.transforms[sid] != nil {
            return true
        }
        return false
    }

    /// Returns the built tracks for an animation identifier.
    public func getAnimation(_ id: String) -> [KeyframeTrack] {
        if let built = animationBuilds[id] {
            return built
        }
        guard let data = library.animations[id] else {
            return []
        }
        let built = buildAnimation(data)
        animationBuilds[id] = built
        return built
    }

    /// Groups animation channels by node, transform SID, and member.
    public func aggregateAnimationChannels(
        _ channels: [String: ColladaAnimationChannel],
        _ samplers: [String: ColladaAnimationSampler],
        _ sources: [String: ColladaParserSource],
    ) -> [String: [String: [String: ColladaAnimationComponent]]] {
        var aggregated: [String: [String: [String: ColladaAnimationComponent]]] = [:]

        for target in channels.keys.sorted() {
            guard let channel = channels[target] else { continue }
            guard let sampler = samplers[channel.sampler] else { continue }
            guard let inputId = sampler.inputs["INPUT"],
                let outputId = sampler.inputs["OUTPUT"],
                let inputSource = sources[inputId],
                let outputSource = sources[outputId]
            else {
                continue
            }

            let interpolationSource = sampler.inputs["INTERPOLATION"].flatMap { sources[$0] }
            let inTangentSource = sampler.inputs["IN_TANGENT"].flatMap { sources[$0] }
            let outTangentSource = sampler.inputs["OUT_TANGENT"].flatMap { sources[$0] }

            let nodeId = channel.id
            let sid = channel.sid
            let member = channel.member ?? "default"

            let component = ColladaAnimationComponent(
                times: inputSource.array,
                values: outputSource.array,
                stride: outputSource.stride,
                arraySyntax: channel.arraySyntax,
                indices: channel.indices,
                interpolation: interpolationSource?.names,
                inTangent: inTangentSource?.array,
                outTangent: outTangentSource?.array,
                inTangentStride: inTangentSource?.stride ?? 0,
                outTangentStride: outTangentSource?.stride ?? 0,
            )

            var nodeChannels = aggregated[nodeId] ?? [:]
            var sidChannels = nodeChannels[sid] ?? [:]
            sidChannels[member] = component
            nodeChannels[sid] = sidChannels
            aggregated[nodeId] = nodeChannels
        }

        return aggregated
    }

    /// Builds position, quaternion, and scale tracks from matrix channels.
    public func buildMatrixTracks(
        _ object3D: Object3D,
        _ channelData: [String: ColladaAnimationComponent],
        _ nodeData: ColladaParserNode,
        _ tracks: inout [KeyframeTrack],
    ) {
        var defaultMatrix = nodeData.matrix.clone()
        defaultMatrix.transpose()
        var data: [CGFloat: [Int: CGFloat]] = [:]

        for member in channelData.keys.sorted() {
            guard let component = channelData[member] else { continue }
            let times = component.times
            let values = component.values
            let stride = component.stride
            guard stride > 0 else { continue }

            for i in 0..<times.count {
                let time = times[i]
                let valueOffset = i * stride
                var entry = data[time] ?? [:]

                if component.arraySyntax {
                    guard let indices = component.indices,
                        indices.count >= 2,
                        valueOffset < values.count
                    else {
                        data[time] = entry
                        continue
                    }
                    let value = values[valueOffset]
                    let index = indices[0] + 4 * indices[1]
                    entry[index] = value
                } else {
                    for j in 0..<stride {
                        let valueIndex = valueOffset + j
                        if valueIndex < values.count {
                            entry[j] = values[valueIndex]
                        }
                    }
                }

                data[time] = entry
            }
        }

        let keyframes = prepareAnimationData(data, defaultMatrix)
        createKeyframeTracks(object3D.uuid, keyframes, &tracks)
    }

    /// Builds a position track from translate channels.
    public func buildTranslateTrack(
        _ object3D: Object3D,
        _ channelData: [String: ColladaAnimationComponent],
        _ transformInfo: ColladaTransformData?,
        _ tracks: inout [KeyframeTrack],
    ) {
        if let data = channelData["default"], data.stride == 3 {
            if data.times.isEmpty { return }
            let track = VectorKeyframeTrack(
                object3D.uuid + ".position",
                data.times,
                data.values,
            )
            let interpolationInfo = getInterpolationInfo(channelData)
            applyInterpolation(track, interpolationInfo, channelData)
            tracks.append(track)
            return
        }

        let times = getTimesForAllAxes(channelData)
        if times.isEmpty { return }

        var values: [CGFloat] = []
        let interpolationInfo = getInterpolationInfo(channelData)
        let defaultX = transformInfo?.x ?? 0
        let defaultY = transformInfo?.y ?? 0
        let defaultZ = transformInfo?.z ?? 0

        for time in times {
            let x = getValueAtTime(channelData["X"], time, defaultX)
            let y = getValueAtTime(channelData["Y"], time, defaultY)
            let z = getValueAtTime(channelData["Z"], time, defaultZ)
            values.append(x)
            values.append(y)
            values.append(z)
        }

        let track = VectorKeyframeTrack(object3D.uuid + ".position", times, values)
        applyInterpolation(track, interpolationInfo)
        tracks.append(track)
    }

    /// Builds a quaternion track from rotate channels.
    public func buildRotateTrack(
        _ object3D: Object3D,
        _ sid: String,
        _ channelData: [String: ColladaAnimationComponent],
        _ transformInfo: ColladaTransformData?,
        _ nodeData: ColladaParserNode,
        _ tracks: inout [KeyframeTrack],
    ) {
        guard let angleData = channelData["ANGLE"] ?? channelData["default"] else {
            return
        }
        let times = angleData.times
        if times.isEmpty { return }

        var rotations: [ColladaRotationInfo] = []
        for transformSid in nodeData.transformOrder where nodeData.transforms[transformSid] == "rotate" {
            guard let info = nodeData.transformData[transformSid] else { continue }
            let axisArray = info.axis ?? []
            let axis = Vector3(
                arrayComponent(axisArray, 0),
                arrayComponent(axisArray, 1),
                arrayComponent(axisArray, 2),
            )
            rotations.append(
                ColladaRotationInfo(
                    sid: transformSid,
                    axis: axis,
                    defaultAngle: info.angle ?? 0,
                )
            )
        }

        var quaternion = Quaternion()
        var prevQuaternion = Quaternion()
        var tempQuat = Quaternion()
        var values: [CGFloat] = []
        let interpolationInfo = getInterpolationInfo(channelData)

        for i in 0..<times.count {
            let time = times[i]
            quaternion.identity()

            for rotation in rotations {
                let angleDegrees: CGFloat
                if rotation.sid == sid {
                    angleDegrees = getValueAtTime(angleData, time, rotation.defaultAngle)
                } else {
                    angleDegrees = rotation.defaultAngle
                }
                let angleRadians = MathUtils.degToRad(angleDegrees)
                tempQuat.setFromAxisAngle(rotation.axis, angleRadians)
                quaternion.multiply(tempQuat)
            }

            if i > 0 && prevQuaternion.dot(quaternion) < 0 {
                quaternion.x = -quaternion.x
                quaternion.y = -quaternion.y
                quaternion.z = -quaternion.z
                quaternion.w = -quaternion.w
            }

            prevQuaternion.copy(quaternion)
            values.append(quaternion.x)
            values.append(quaternion.y)
            values.append(quaternion.z)
            values.append(quaternion.w)
        }

        let track = QuaternionKeyframeTrack(
            object3D.uuid + ".quaternion",
            times,
            values,
        )
        applyInterpolation(track, interpolationInfo)
        tracks.append(track)
    }

    /// Builds a scale track from scale channels.
    public func buildScaleTrack(
        _ object3D: Object3D,
        _ channelData: [String: ColladaAnimationComponent],
        _ transformInfo: ColladaTransformData?,
        _ tracks: inout [KeyframeTrack],
    ) {
        if let data = channelData["default"], data.stride == 3 {
            if data.times.isEmpty { return }
            let track = VectorKeyframeTrack(
                object3D.uuid + ".scale",
                data.times,
                data.values,
            )
            let interpolationInfo = getInterpolationInfo(channelData)
            applyInterpolation(track, interpolationInfo, channelData)
            tracks.append(track)
            return
        }

        let times = getTimesForAllAxes(channelData)
        if times.isEmpty { return }

        var values: [CGFloat] = []
        let interpolationInfo = getInterpolationInfo(channelData)
        let defaultX = transformInfo?.x ?? 0
        let defaultY = transformInfo?.y ?? 0
        let defaultZ = transformInfo?.z ?? 0

        for time in times {
            let x = getValueAtTime(channelData["X"], time, defaultX)
            let y = getValueAtTime(channelData["Y"], time, defaultY)
            let z = getValueAtTime(channelData["Z"], time, defaultZ)
            values.append(x)
            values.append(y)
            values.append(z)
        }

        let track = VectorKeyframeTrack(object3D.uuid + ".scale", times, values)
        applyInterpolation(track, interpolationInfo)
        tracks.append(track)
    }

    /// Collects and sorts the keyframe times of all channel components.
    public func getTimesForAllAxes(
        _ channelData: [String: ColladaAnimationComponent]
    ) -> [CGFloat] {
        var times: [CGFloat] = []
        for key in ["X", "Y", "Z", "ANGLE", "default"] {
            if let data = channelData[key] {
                times.append(contentsOf: data.times)
            }
        }
        return Array(Set(times)).sorted()
    }

    /// Returns an interpolated component value at the given time.
    public func getValueAtTime(
        _ componentData: ColladaAnimationComponent?,
        _ time: CGFloat,
        _ defaultValue: CGFloat,
    ) -> CGFloat {
        guard let componentData else { return defaultValue }

        let times = componentData.times
        let values = componentData.values
        let interpolation = componentData.interpolation

        for i in 0..<times.count {
            if times[i] == time {
                return i < values.count ? values[i] : defaultValue
            }

            if times[i] > time {
                if i == 0 {
                    return values.isEmpty ? defaultValue : values[0]
                }

                let i0 = i - 1
                let i1 = i
                let t0 = times[i0]
                let t1 = times[i1]
                guard i0 < values.count, i1 < values.count else { continue }
                let v0 = values[i0]
                let v1 = values[i1]

                let interp: String
                if let interpolation, i0 < interpolation.count {
                    interp = interpolation[i0]
                } else {
                    interp = "LINEAR"
                }

                if interp == "STEP" {
                    return v0
                } else if interp == "BEZIER",
                    componentData.inTangent != nil,
                    componentData.outTangent != nil
                {
                    return evaluateBezierComponent(componentData, i0, i1, t0, t1, time)
                } else {
                    let t = (time - t0) / (t1 - t0)
                    return v0 + t * (v1 - v0)
                }
            }
        }

        return values.last ?? defaultValue
    }

    /// Evaluates a cubic Bezier component between two keyframes.
    public func evaluateBezierComponent(
        _ componentData: ColladaAnimationComponent,
        _ i0: Int,
        _ i1: Int,
        _ t0: CGFloat,
        _ t1: CGFloat,
        _ time: CGFloat,
    ) -> CGFloat {
        let values = componentData.values
        guard let inTangent = componentData.inTangent,
            let outTangent = componentData.outTangent,
            i0 < values.count,
            i1 < values.count
        else {
            return 0
        }

        let tangentStride =
            componentData.inTangentStride == 0
            ? 1
            : componentData.inTangentStride

        let v0 = values[i0]
        let v1 = values[i1]

        let c0x: CGFloat
        let c0y: CGFloat
        let c1x: CGFloat
        let c1y: CGFloat

        if tangentStride == 2 {
            let outIndex = i0 * 2
            let inIndex = i1 * 2
            c0x = outIndex < outTangent.count ? outTangent[outIndex] : t0
            c0y = outIndex + 1 < outTangent.count ? outTangent[outIndex + 1] : v0
            c1x = inIndex < inTangent.count ? inTangent[inIndex] : t1
            c1y = inIndex + 1 < inTangent.count ? inTangent[inIndex + 1] : v1
        } else {
            c0x = t0 + (t1 - t0) / 3
            c0y = i0 < outTangent.count ? outTangent[i0] : v0
            c1x = t1 - (t1 - t0) / 3
            c1y = i1 < inTangent.count ? inTangent[i1] : v1
        }

        var s = (time - t0) / (t1 - t0)

        for _ in 0..<8 {
            let s2 = s * s
            let s3 = s2 * s
            let oneMinusS = 1 - s
            let oneMinusS2 = oneMinusS * oneMinusS
            let oneMinusS3 = oneMinusS2 * oneMinusS

            let bx =
                oneMinusS3 * t0
                + 3 * oneMinusS2 * s * c0x
                + 3 * oneMinusS * s2 * c1x
                + s3 * t1
            let dbx =
                3 * oneMinusS2 * (c0x - t0)
                + 6 * oneMinusS * s * (c1x - c0x)
                + 3 * s2 * (t1 - c1x)

            if abs(dbx) < 1e-10 { break }

            let error = bx - time
            if abs(error) < 1e-10 { break }

            s = s - error / dbx
            s = max(0, min(1, s))
        }

        let s2 = s * s
        let s3 = s2 * s
        let oneMinusS = 1 - s
        let oneMinusS2 = oneMinusS * oneMinusS
        let oneMinusS3 = oneMinusS2 * oneMinusS

        return oneMinusS3 * v0
            + 3 * oneMinusS2 * s * c0y
            + 3 * oneMinusS * s2 * c1y
            + s3 * v1
    }

    /// Returns the interpolation type and uniformity of the channel data.
    public func getInterpolationInfo(
        _ channelData: [String: ColladaAnimationComponent]
    ) -> ColladaInterpolationInfo {
        let components = ["X", "Y", "Z", "ANGLE", "default"]
        var interpolationType: String?
        var isUniform = true

        for comp in components {
            guard let data = channelData[comp],
                let interpArray = data.interpolation
            else {
                continue
            }

            for interp in interpArray {
                if interpolationType == nil {
                    interpolationType = interp
                } else if interp != interpolationType {
                    isUniform = false
                }
            }
        }

        return ColladaInterpolationInfo(
            type: interpolationType ?? "LINEAR",
            uniform: isUniform,
        )
    }

    /// Applies discrete or Bezier interpolation settings to a track.
    public func applyInterpolation(
        _ track: KeyframeTrack,
        _ interpolationInfo: ColladaInterpolationInfo,
        _ channelData: [String: ColladaAnimationComponent]? = nil,
    ) {
        if interpolationInfo.type == "STEP" && interpolationInfo.uniform {
            track.setInterpolation(InterpolateDiscrete)
        } else if interpolationInfo.type == "BEZIER",
            interpolationInfo.uniform,
            let channelData,
            let data = channelData["default"],
            let inTangent = data.inTangent,
            let outTangent = data.outTangent
        {
            track.setInterpolation(InterpolateBezier)
            track.settings = KeyframeTrackSettings(
                inTangents: inTangent,
                outTangents: outTangent,
            )
        }
    }

    /// Converts matrix animation data into sorted, filled keyframes.
    public func prepareAnimationData(
        _ data: [CGFloat: [Int: CGFloat]],
        _ defaultMatrix: Matrix4,
    ) -> [ColladaMatrixKeyframe] {
        var keyframes: [ColladaMatrixKeyframe] = []
        let matrixElements = defaultMatrix.elements

        for time in data.keys.sorted() {
            let entry = data[time] ?? [:]
            var values = [CGFloat?](repeating: nil, count: 16)
            for (index, value) in entry where index >= 0 && index < 16 {
                values[index] = value
            }
            keyframes.append(ColladaMatrixKeyframe(time: time, value: values))
        }

        for property in 0..<16 {
            transformAnimationData(
                &keyframes,
                property,
                matrixElements[property],
            )
        }

        return keyframes
    }

    /// Creates tracks from a matrix keyframe animation.
    @discardableResult
    public func createKeyframeTracks(
        _ animationName: String,
        _ keyframes: [ColladaMatrixKeyframe],
        _ tracks: inout [KeyframeTrack],
    ) -> [KeyframeTrack] {
        var times: [CGFloat] = []
        var positionData: [CGFloat] = []
        var quaternionData: [CGFloat] = []
        var scaleData: [CGFloat] = []

        for keyframe in keyframes {
            var values = [CGFloat](repeating: 0, count: 16)
            for i in 0..<min(16, keyframe.value.count) {
                values[i] = keyframe.value[i] ?? 0
            }

            var localMatrix = matrix
            localMatrix.fromArray(values)
            localMatrix.transpose()
            var localPosition = position
            var localQuaternion = quaternion
            var localScale = scale
            localMatrix.decompose(&localPosition, &localQuaternion, &localScale)
            matrix = localMatrix
            position = localPosition
            quaternion = localQuaternion
            scale = localScale

            times.append(keyframe.time)
            positionData.append(localPosition.x)
            positionData.append(localPosition.y)
            positionData.append(localPosition.z)
            quaternionData.append(localQuaternion.x)
            quaternionData.append(localQuaternion.y)
            quaternionData.append(localQuaternion.z)
            quaternionData.append(localQuaternion.w)
            scaleData.append(localScale.x)
            scaleData.append(localScale.y)
            scaleData.append(localScale.z)
        }

        if !positionData.isEmpty {
            tracks.append(
                VectorKeyframeTrack(animationName + ".position", times, positionData)
            )
        }
        if !quaternionData.isEmpty {
            tracks.append(
                QuaternionKeyframeTrack(animationName + ".quaternion", times, quaternionData)
            )
        }
        if !scaleData.isEmpty {
            tracks.append(
                VectorKeyframeTrack(animationName + ".scale", times, scaleData)
            )
        }

        return tracks
    }

    /// Fills missing matrix elements for all keyframes.
    public func transformAnimationData(
        _ keyframes: inout [ColladaMatrixKeyframe],
        _ property: Int,
        _ defaultValue: CGFloat,
    ) {
        var empty = true

        for i in keyframes.indices {
            if ensureKeyframeValue(&keyframes[i], property) {
                empty = false
            } else {
                keyframes[i].value[property] = nil
            }
        }

        if empty {
            for i in keyframes.indices {
                ensureKeyframeValue(&keyframes[i], property)
                keyframes[i].value[property] = defaultValue
            }
        } else {
            createMissingKeyframes(&keyframes, property)
        }
    }

    /// Interpolates missing keyframe values between neighboring keyframes.
    public func createMissingKeyframes(
        _ keyframes: inout [ColladaMatrixKeyframe],
        _ property: Int,
    ) {
        for i in keyframes.indices {
            let isMissing: Bool
            if property < keyframes[i].value.count {
                isMissing = keyframes[i].value[property] == nil
            } else {
                isMissing = true
            }

            guard isMissing else { continue }

            let prev = getPrev(keyframes, i, property)
            let next = getNext(keyframes, i, property)

            if prev == nil {
                if let next {
                    ensureKeyframeValue(&keyframes[i], property)
                    keyframes[i].value[property] = next.value[property]
                }
                continue
            }

            if next == nil {
                if let prev {
                    ensureKeyframeValue(&keyframes[i], property)
                    keyframes[i].value[property] = prev.value[property]
                }
                continue
            }

            if let prev, let next {
                interpolate(&keyframes[i], prev, next, property)
            }
        }
    }

    /// Returns the previous keyframe with a value for the property.
    public func getPrev(
        _ keyframes: [ColladaMatrixKeyframe],
        _ i: Int,
        _ property: Int,
    ) -> ColladaMatrixKeyframe? {
        var index = i
        while index >= 0 {
            if index < keyframes.count {
                let keyframe = keyframes[index]
                if property < keyframe.value.count,
                    keyframe.value[property] != nil
                {
                    return keyframe
                }
            }
            index -= 1
        }
        return nil
    }

    /// Returns the next keyframe with a value for the property.
    public func getNext(
        _ keyframes: [ColladaMatrixKeyframe],
        _ i: Int,
        _ property: Int,
    ) -> ColladaMatrixKeyframe? {
        var index = i
        while index < keyframes.count {
            let keyframe = keyframes[index]
            if property < keyframe.value.count,
                keyframe.value[property] != nil
            {
                return keyframe
            }
            index += 1
        }
        return nil
    }

    /// Linearly interpolates one missing property value.
    public func interpolate(
        _ key: inout ColladaMatrixKeyframe,
        _ prev: ColladaMatrixKeyframe,
        _ next: ColladaMatrixKeyframe,
        _ property: Int,
    ) {
        let deltaTime = next.time - prev.time

        if deltaTime == 0 {
            ensureKeyframeValue(&key, property)
            if property < prev.value.count {
                key.value[property] = prev.value[property]
            }
            return
        }

        let prevValue: CGFloat
        let nextValue: CGFloat
        if property < prev.value.count, let value = prev.value[property] {
            prevValue = value
        } else {
            prevValue = 0
        }
        if property < next.value.count, let value = next.value[property] {
            nextValue = value
        } else {
            nextValue = 0
        }

        ensureKeyframeValue(&key, property)
        key.value[property] =
            ((key.time - prev.time) * (nextValue - prevValue) / deltaTime)
            + prevValue
    }

    /// Builds an animation clip from clip data.
    public func buildAnimationClip(_ data: ColladaAnimationClip) -> AnimationClip {
        var tracks: [KeyframeTrack] = []
        let name = data.name
        let difference = data.end - data.start
        let duration: CGFloat = (difference != 0 && !difference.isNaN) ? difference : -1

        for animationId in data.animations {
            let animationTracks = getAnimation(animationId)
            tracks.append(contentsOf: animationTracks)
        }

        return AnimationClip(name, duration, tracks)
    }

    /// Returns the built animation clip for an identifier.
    public func getAnimationClip(_ id: String) -> AnimationClip {
        if let built = animationClipBuilds[id] {
            return built
        }
        guard let data = library.clips[id] else {
            return AnimationClip("", -1, [])
        }
        let built = buildAnimationClip(data)
        animationClipBuilds[id] = built
        return built
    }

    /// Builds controller data and binds skin sources to its geometry.
    public func buildController(_ data: ColladaController) -> ColladaControllerBuild {
        var build = ColladaControllerBuild(id: data.id, skin: nil)

        if let skin = data.skin {
            let skinBuild = buildSkin(skin)
            build.skin = skinBuild

            if let geometryId = data.id,
                var geometry = library.geometries[geometryId]
            {
                geometry.sources["skinIndices"] = skinBuild.indices
                geometry.sources["skinWeights"] = skinBuild.weights
                library.geometries[geometryId] = geometry
            }
        }

        return build
    }

    /// Builds skin indices, weights, joints, and the bind matrix.
    public func buildSkin(_ data: ColladaSkin) -> ColladaSkinBuild {
        let boneLimit = 4

        var joints: [ColladaSkinJoint] = []
        var indicesArray: [CGFloat] = []
        var weightsArray: [CGFloat] = []

        let sources = data.sources
        let vertexWeights = data.vertexWeights
        let vcount = vertexWeights?.vcount ?? []
        let v = vertexWeights?.v ?? []
        let jointOffset = vertexWeights?.inputs["JOINT"]?.offset ?? 0
        let weightOffset = vertexWeights?.inputs["WEIGHT"]?.offset ?? 0

        let jointInputId = data.joints?.inputs["JOINT"] ?? ""
        let inverseInputId = data.joints?.inputs["INV_BIND_MATRIX"] ?? ""
        let jointSource = sources[jointInputId]
        let inverseSource = sources[inverseInputId]

        let weightId = vertexWeights?.inputs["WEIGHT"]?.id ?? ""
        let weights = sources[weightId]?.array ?? []

        var stride = 0

        for jointCount in vcount {
            var vertexSkinData: [(index: Int, weight: CGFloat)] = []

            for _ in 0..<jointCount {
                let jointPosition = stride + jointOffset
                let weightPosition = stride + weightOffset
                let skinIndex = jointPosition < v.count ? v[jointPosition] : 0
                let weightIndex = weightPosition < v.count ? v[weightPosition] : 0
                let skinWeight = weightIndex < weights.count ? weights[weightIndex] : 0
                vertexSkinData.append((index: skinIndex, weight: skinWeight))
                stride += 2
            }

            vertexSkinData.sort { $0.weight > $1.weight }

            for j in 0..<boneLimit {
                if j < vertexSkinData.count {
                    let entry = vertexSkinData[j]
                    indicesArray.append(CGFloat(entry.index))
                    weightsArray.append(entry.weight)
                } else {
                    indicesArray.append(0)
                    weightsArray.append(0)
                }
            }
        }

        var indices = ColladaParserSource()
        indices.array = indicesArray
        indices.stride = boneLimit

        var weightsSource = ColladaParserSource()
        weightsSource.array = weightsArray
        weightsSource.stride = boneLimit

        let bindMatrix: Matrix4
        if let bindShapeMatrix = data.bindShapeMatrix {
            bindMatrix = matrixFromColladaArray(bindShapeMatrix)
        } else {
            var identity = Matrix4()
            identity.identity()
            bindMatrix = identity
        }

        if let jointSource, let inverseSource {
            for i in 0..<jointSource.names.count {
                let name = jointSource.names[i]
                let offset = i * max(inverseSource.stride, 1)
                let boneInverse = matrixFromColladaArray(
                    inverseSource.array,
                    offset: offset,
                )
                joints.append(
                    ColladaSkinJoint(
                        name: name,
                        boneInverse: boneInverse,
                    )
                )
            }
        }

        return ColladaSkinBuild(
            joints: joints,
            indices: indices,
            weights: weightsSource,
            bindMatrix: bindMatrix,
        )
    }

    /// Returns the built controller for an identifier.
    public func getController(_ id: String) -> ColladaControllerBuild? {
        if let built = controllerBuilds[id] {
            return built
        }
        guard let data = library.controllers[id] else {
            return nil
        }
        let built = buildController(data)
        controllerBuilds[id] = built
        return built
    }

    /// Builds the image path for image data.
    public func buildImage(_ data: ColladaImage) -> String {
        data.initFrom
    }

    /// Returns the image path for an identifier.
    public func getImage(_ id: String) -> String? {
        if let built = imageBuilds[id] {
            return built
        }
        guard let data = library.images[id] else {
            warn("THREE.ColladaLoader: Couldn't find image with ID:", id)
            return nil
        }
        let built = buildImage(data)
        imageBuilds[id] = built
        return built
    }

    /// Returns effect data unchanged.
    public func buildEffect(_ data: ColladaEffect) -> ColladaEffect {
        data
    }

    /// Returns the effect for an identifier.
    public func getEffect(_ id: String?) -> ColladaEffect? {
        guard let id else { return nil }
        if let built = effectBuilds[id] {
            return built
        }
        guard let data = library.effects[id] else {
            return nil
        }
        let built = buildEffect(data)
        effectBuilds[id] = built
        return built
    }

    /// Returns the texture loader that matches an image extension.
    public func getTextureLoader(_ image: String) -> Loader? {
        var fileExtension = ""
        if let dot = image.lastIndex(of: ".") {
            let start = image.index(after: dot)
            fileExtension = String(image[start...]).lowercased()
        }

        switch fileExtension {
        case "tga":
            return tgaLoader
        default:
            return textureLoader
        }
    }

    /// Builds a material from parsed material and effect data.
    public func buildMaterial(_ data: ColladaMaterial) -> Material {
        let effect = getEffect(data.url)
        let technique = effect?.profile?.technique

        let material: Material
        switch technique?.type ?? "" {
        case "phong", "blinn":
            material = MeshPhongMaterial()
        case "lambert":
            material = MeshLambertMaterial()
        default:
            material = MeshBasicMaterial()
        }

        material.name = data.name ?? ""

        func getTexture(
            _ textureObject: ColladaEffectTexture,
            _ colorSpace: ColorSpace? = nil,
        ) -> Texture? {
            var imagePath: String?

            if let profile = effect?.profile {
                if let sampler = profile.samplers[textureObject.id] {
                    if let source = sampler.source,
                        let surface = profile.surfaces[source]
                    {
                        imagePath = getImage(surface.initFrom ?? "")
                    }
                } else {
                    warn(
                        "THREE.ColladaLoader: Undefined sampler. " + "Access image directly (see #12530)."
                    )
                    imagePath = getImage(textureObject.id)
                }
            }

            guard let imagePath else {
                warn("THREE.ColladaLoader: Couldn't create texture with ID:", textureObject.id)
                return nil
            }

            guard let loader = getTextureLoader(imagePath) else {
                warn("THREE.ColladaLoader: Loader for texture \(imagePath) not found.")
                return nil
            }

            let texture: Texture
            if let tgaLoader = loader as? TGALoader {
                texture = tgaLoader.load(imagePath)
            } else if let textureLoader = loader as? TextureLoader {
                texture = textureLoader.load(imagePath)
            } else {
                warn("THREE.ColladaLoader: Loader for texture \(imagePath) not found.")
                return nil
            }

            let extra = textureObject.extra
            let textureTechnique = extra.technique
            let hasTechnique =
                textureTechnique.repeatU != nil || textureTechnique.repeatV != nil || textureTechnique.offsetU != nil
                || textureTechnique.offsetV != nil || textureTechnique.wrapU != nil || textureTechnique.wrapV != nil

            if hasTechnique {
                texture.wrapS =
                    (textureTechnique.wrapU ?? 0) != 0
                    ? RepeatWrapping
                    : ClampToEdgeWrapping
                texture.wrapT =
                    (textureTechnique.wrapV ?? 0) != 0
                    ? RepeatWrapping
                    : ClampToEdgeWrapping
                texture.offset.set(
                    textureTechnique.offsetU ?? 0,
                    textureTechnique.offsetV ?? 0,
                )
                let repeatU = textureTechnique.repeatU ?? 0
                let repeatV = textureTechnique.repeatV ?? 0
                texture.repeat.set(
                    repeatU != 0 ? repeatU : 1,
                    repeatV != 0 ? repeatV : 1,
                )
            } else {
                texture.wrapS = RepeatWrapping
                texture.wrapT = RepeatWrapping
            }

            if let colorSpace {
                texture.colorSpace = colorSpace
            }

            return texture
        }

        let parameters = technique?.parameters

        if let diffuse = parameters?.diffuse {
            if let colorArray = diffuse.color, colorArray.count >= 3 {
                var color = getMaterialColor(material)
                color.fromArray(colorArray)
                setMaterialColor(material, color)
            }
            if let texture = diffuse.texture {
                setMaterialMap(material, getTexture(texture, SRGBColorSpace))
            }
        }

        if let specular = parameters?.specular {
            if let colorArray = specular.color, colorArray.count >= 3 {
                var color = getMaterialSpecular(material) ?? Color()
                color.fromArray(colorArray)
                setMaterialSpecular(material, color)
            }
            if let texture = specular.texture {
                setMaterialSpecularMap(material, getTexture(texture))
            }
        }

        if let bump = parameters?.bump {
            if let texture = bump.texture {
                setMaterialNormalMap(material, getTexture(texture))
            }
        }

        if let ambient = parameters?.ambient {
            if let texture = ambient.texture {
                setMaterialLightMap(material, getTexture(texture, SRGBColorSpace))
            }
        }

        if let shininess = parameters?.shininess,
            let value = shininess.float,
            value != 0
        {
            setMaterialShininess(material, value)
        }

        if let emission = parameters?.emission {
            if let colorArray = emission.color, colorArray.count >= 3 {
                var color = getMaterialEmissive(material) ?? Color()
                color.fromArray(colorArray)
                setMaterialEmissive(material, color)
            }
            if let texture = emission.texture {
                setMaterialEmissiveMap(material, getTexture(texture, SRGBColorSpace))
            }
        }

        var color = getMaterialColor(material)
        ColorManagement.colorSpaceToWorking(&color, SRGBColorSpace)
        setMaterialColor(material, color)

        if let specularColor = getMaterialSpecular(material) {
            var converted = specularColor
            ColorManagement.colorSpaceToWorking(&converted, SRGBColorSpace)
            setMaterialSpecular(material, converted)
        }

        if let emissiveColor = getMaterialEmissive(material) {
            var converted = emissiveColor
            ColorManagement.colorSpaceToWorking(&converted, SRGBColorSpace)
            setMaterialEmissive(material, converted)
        }

        var transparent = parameters?.transparent
        var transparency = parameters?.transparency

        if transparency == nil && transparent != nil {
            var value = ColladaParserEffectParameter()
            value.float = 1
            transparency = value
        }

        if transparent == nil && transparency != nil {
            var value = ColladaEffectTransparent()
            value.opaque = "A_ONE"
            value.data.color = [1, 1, 1, 1]
            transparent = value
        }

        if let transparent, let transparency {
            if transparent.data.texture != nil {
                material.transparent = true
            } else {
                let colorArray = transparent.data.color ?? [1, 1, 1, 1]
                let c0 = colorArray.count > 0 ? colorArray[0] : 1
                let c3 = colorArray.count > 3 ? colorArray[3] : 1
                let factor = transparency.float ?? 1

                switch transparent.opaque {
                case "A_ONE":
                    material.opacity = c3 * factor
                case "RGB_ZERO":
                    material.opacity = 1 - (c0 * factor)
                case "A_ZERO":
                    material.opacity = 1 - (c3 * factor)
                case "RGB_ONE":
                    material.opacity = c0 * factor
                default:
                    warn(
                        "THREE.ColladaLoader: Invalid opaque type " + "\"\(transparent.opaque)\" of transparent tag."
                    )
                }

                if material.opacity < 1 {
                    material.transparent = true
                }
            }
        }

        if let extraTechnique = technique?.extra?.technique {
            if let doubleSided = extraTechnique.doubleSided {
                material.side = doubleSided == 1 ? DoubleSide : FrontSide
            }
            if let bumpTexture = extraTechnique.bump?.texture {
                var parameterTexture = ColladaEffectParameterTexture()
                if case .texture(let value)? = bumpTexture.extra {
                    parameterTexture = value
                }
                var texture = ColladaEffectTexture()
                texture.id = bumpTexture.id
                texture.extra = parameterTexture
                setMaterialNormalMap(material, getTexture(texture))
                setMaterialNormalScale(material, Vector2(1, 1))
            }
        }

        return material
    }

    /// Returns the built material for an identifier.
    public func getMaterial(_ id: String?) -> Material? {
        guard let id else { return nil }
        if let built = materialBuilds[id] {
            return built
        }
        guard let data = library.materials[id] else {
            return nil
        }
        let built = buildMaterial(data)
        materialBuilds[id] = built
        return built
    }

    /// Builds a camera from parsed camera data.
    public func buildCamera(_ data: ColladaCamera) -> Camera {
        let optics = data.optics
        let parameters = optics?.parameters
        let camera: Camera

        switch optics?.technique ?? "" {
        case "perspective":
            camera = PerspectiveCamera(
                parameters?.yfov ?? 50,
                parameters?.aspectRatio ?? 1,
                parameters?.znear ?? 0.1,
                parameters?.zfar ?? 2000,
            )
        case "orthographic":
            let aspectRatio = parameters?.aspectRatio ?? 1
            var xmag = parameters?.xmag
            var ymag = parameters?.ymag

            if xmag == nil {
                xmag = (ymag ?? 1) * aspectRatio
            }
            if ymag == nil {
                ymag = (xmag ?? 1) / aspectRatio
            }

            let halfXmag = (xmag ?? 1) * 0.5
            let halfYmag = (ymag ?? 1) * 0.5
            camera = OrthographicCamera(
                -halfXmag,
                halfXmag,
                halfYmag,
                -halfYmag,
                parameters?.znear ?? 0.1,
                parameters?.zfar ?? 2000,
            )
        default:
            camera = PerspectiveCamera()
        }

        camera.name = data.name ?? ""
        return camera
    }

    /// Returns the built camera for an identifier.
    public func getCamera(_ id: String) -> Camera? {
        if let built = cameraBuilds[id] {
            return built
        }
        guard let data = library.cameras[id] else {
            warn("THREE.ColladaLoader: Couldn't find camera with ID:", id)
            return nil
        }
        let built = buildCamera(data)
        cameraBuilds[id] = built
        return built
    }

    /// Builds a light from parsed light data.
    public func buildLight(_ data: ColladaLight) -> Light {
        let light: Light

        switch data.technique ?? "" {
        case "directional":
            light = DirectionalLight()
        case "point":
            light = PointLight()
        case "spot":
            light = SpotLight()
        case "ambient":
            light = AmbientLight()
        default:
            light = PointLight()
        }

        if let color = data.parameters?.color {
            light.color.copy(color)
        }
        if let distance = data.parameters?.distance, distance != 0 {
            if let pointLight = light as? PointLight {
                pointLight.distance = distance
            } else if let spotLight = light as? SpotLight {
                spotLight.distance = distance
            }
        }
        if let falloffAngle = data.parameters?.falloffAngle, falloffAngle != 0 {
            if let spotLight = light as? SpotLight {
                spotLight.angle = MathUtils.degToRad(falloffAngle)
            }
        }

        return light
    }

    /// Returns the built light for an identifier.
    public func getLight(_ id: String) -> Light? {
        if let built = lightBuilds[id] {
            return built
        }
        guard let data = library.lights[id] else {
            warn("THREE.ColladaLoader: Couldn't find light with ID:", id)
            return nil
        }
        let built = buildLight(data)
        lightBuilds[id] = built
        return built
    }

    /// Groups primitives by their type.
    public func groupPrimitives(
        _ primitives: [ColladaGeometryPrimitive]
    ) -> [String: [ColladaGeometryPrimitive]] {
        groupPrimitivesOrdered(primitives).groups
    }

    /// Returns whether the primitive list needs missing UV coordinates filled.
    public func checkUVCoordinates(
        _ primitives: [ColladaGeometryPrimitive]
    ) -> Bool {
        var count = 0
        for primitive in primitives where primitive.hasUV {
            count += 1
        }
        return count > 0 && count < primitives.count
    }

    /// Builds geometry data for every primitive type in a geometry.
    public func buildGeometry(
        _ data: ColladaGeometry
    ) -> [String: ColladaGeometryBuild] {
        buildGeometryInternal(data).builds
    }

    /// Builds a geometry for one primitive type.
    public func buildGeometryType(
        _ primitives: [ColladaGeometryPrimitive],
        _ sources: [String: ColladaParserSource],
        _ vertices: [String: String],
        _ uvsNeedsFix: Bool = false,
    ) -> ColladaGeometryBuild {
        var position = ColladaFloatArray()
        var normal = ColladaFloatArray()
        var uv = ColladaFloatArray()
        var uv1 = ColladaFloatArray()
        var color = ColladaFloatArray()

        var skinIndex = ColladaFloatArray()
        skinIndex.stride = 4
        var skinWeight = ColladaFloatArray()
        skinWeight.stride = 4

        let geometry = BufferGeometry()
        var materialKeys: [String] = []
        var start = 0

        for p in 0..<primitives.count {
            let primitive = primitives[p]
            let inputs = primitive.inputs

            var count = 0

            switch primitive.type {
            case "lines", "linestrips":
                count = primitive.count * 2
            case "triangles":
                count = primitive.count * 3
            case "polygons", "polylist":
                let vcount = primitive.vcount ?? []
                for g in 0..<primitive.count {
                    guard g < vcount.count else { break }
                    let vc = vcount[g]
                    switch vc {
                    case 3:
                        count += 3
                    case 4:
                        count += 6
                    default:
                        count += (vc - 2) * 3
                    }
                }
            default:
                warn("THREE.ColladaLoader: Unknown primitive type:", primitive.type)
            }

            geometry.addGroup(start, count, p)
            start += count

            if let material = primitive.material, !material.isEmpty {
                materialKeys.append(material)
            }

            let positionSource = sources[vertices["POSITION"] ?? ""]
            let positionOffset = inputs["VERTEX"]?.offset ?? 0

            for name in inputs.keys.sorted() {
                guard let input = inputs[name] else { continue }

                switch name {
                case "VERTEX":
                    for key in vertices.keys.sorted() {
                        let id = vertices[key] ?? ""
                        switch key {
                        case "POSITION":
                            guard let source = sources[id] else { break }
                            let prevLength = position.array.count
                            buildGeometryData(
                                primitive,
                                source,
                                input.offset,
                                &position.array,
                                false,
                                positionSource: positionSource,
                                positionOffset: positionOffset,
                            )
                            position.stride = source.stride

                            if let skinIndices = sources["skinIndices"],
                                let skinWeights = sources["skinWeights"]
                            {
                                buildGeometryData(
                                    primitive,
                                    skinIndices,
                                    input.offset,
                                    &skinIndex.array,
                                )
                                buildGeometryData(
                                    primitive,
                                    skinWeights,
                                    input.offset,
                                    &skinWeight.array,
                                )
                            }

                            if !primitive.hasUV && uvsNeedsFix && position.stride > 0 {
                                let newCount = (position.array.count - prevLength) / position.stride
                                if newCount > 0 {
                                    for _ in 0..<newCount {
                                        uv.array.append(0)
                                        uv.array.append(0)
                                    }
                                }
                            }
                        case "NORMAL":
                            guard let source = sources[id] else { break }
                            buildGeometryData(
                                primitive,
                                source,
                                input.offset,
                                &normal.array,
                            )
                            normal.stride = source.stride
                        case "COLOR":
                            guard let source = sources[id] else { break }
                            buildGeometryData(
                                primitive,
                                source,
                                input.offset,
                                &color.array,
                                true,
                            )
                            color.stride = source.stride
                        case "TEXCOORD":
                            guard let source = sources[id] else { break }
                            buildGeometryData(
                                primitive,
                                source,
                                input.offset,
                                &uv.array,
                            )
                            uv.stride = source.stride
                        case "TEXCOORD1":
                            guard let source = sources[id] else { break }
                            buildGeometryData(
                                primitive,
                                source,
                                input.offset,
                                &uv1.array,
                            )
                            uv.stride = source.stride
                        default:
                            warn(
                                "THREE.ColladaLoader: Semantic \"\(key)\" " + "not handled in geometry build process."
                            )
                        }
                    }
                case "NORMAL":
                    guard let source = sources[input.id] else { break }
                    buildGeometryData(
                        primitive,
                        source,
                        input.offset,
                        &normal.array,
                    )
                    normal.stride = source.stride
                case "COLOR":
                    guard let source = sources[input.id] else { break }
                    buildGeometryData(
                        primitive,
                        source,
                        input.offset,
                        &color.array,
                        true,
                    )
                    color.stride = source.stride
                case "TEXCOORD":
                    guard let source = sources[input.id] else { break }
                    buildGeometryData(
                        primitive,
                        source,
                        input.offset,
                        &uv.array,
                    )
                    uv.stride = source.stride
                case "TEXCOORD1":
                    guard let source = sources[input.id] else { break }
                    buildGeometryData(
                        primitive,
                        source,
                        input.offset,
                        &uv1.array,
                    )
                    uv1.stride = source.stride
                default:
                    break
                }
            }
        }

        if !position.array.isEmpty {
            geometry.setAttribute(
                "position",
                Float32BufferAttribute(position.array, position.stride),
            )
        }
        if !normal.array.isEmpty {
            geometry.setAttribute(
                "normal",
                Float32BufferAttribute(normal.array, normal.stride),
            )
        }
        if !color.array.isEmpty {
            geometry.setAttribute(
                "color",
                Float32BufferAttribute(color.array, color.stride),
            )
        }
        if !uv.array.isEmpty {
            geometry.setAttribute(
                "uv",
                Float32BufferAttribute(uv.array, uv.stride),
            )
        }
        if !uv1.array.isEmpty {
            geometry.setAttribute(
                "uv1",
                Float32BufferAttribute(uv1.array, uv1.stride),
            )
        }

        if !skinIndex.array.isEmpty {
            geometry.setAttribute(
                "skinIndex",
                Float32BufferAttribute(skinIndex.array, skinIndex.stride),
            )
        }
        if !skinWeight.array.isEmpty {
            geometry.setAttribute(
                "skinWeight",
                Float32BufferAttribute(skinWeight.array, skinWeight.stride),
            )
        }

        return ColladaGeometryBuild(
            data: geometry,
            type: primitives.first?.type ?? "",
            materialKeys: materialKeys,
        )
    }

    /// Appends source values for the primitive to the target array.
    public func buildGeometryData(
        _ primitive: ColladaGeometryPrimitive,
        _ source: ColladaParserSource,
        _ offset: Int,
        _ array: inout [CGFloat],
        _ isColor: Bool = false,
        positionSource: ColladaParserSource? = nil,
        positionOffset: Int = 0,
    ) {
        let indices = primitive.p ?? []
        let stride = primitive.stride
        let vcount = primitive.vcount
        let sourceArray = source.array
        let sourceStride = source.stride

        guard stride > 0, sourceStride > 0 else { return }

        var result = array

        func pushVector(_ i: Int) {
            let indexPosition = i + offset
            guard indexPosition >= 0, indexPosition < indices.count else {
                return
            }
            let sourceIndex = indices[indexPosition]
            let start = sourceIndex * sourceStride
            guard start >= 0 else { return }

            for index in start..<(start + sourceStride) {
                if index < sourceArray.count {
                    result.append(sourceArray[index])
                } else {
                    result.append(0)
                }
            }

            if isColor && result.count >= sourceStride && sourceStride >= 3 {
                let startIndex = result.count - sourceStride
                tempColor.setRGB(
                    result[startIndex],
                    result[startIndex + 1],
                    result[startIndex + 2],
                    SRGBColorSpace,
                )
                result[startIndex] = tempColor.r
                result[startIndex + 1] = tempColor.g
                result[startIndex + 2] = tempColor.b
            }
        }

        if let vcount {
            var index = 0

            for count in vcount {
                if count == 4 {
                    let a = index + stride * 0
                    let b = index + stride * 1
                    let c = index + stride * 2
                    let d = index + stride * 3

                    pushVector(a)
                    pushVector(b)
                    pushVector(d)
                    pushVector(b)
                    pushVector(c)
                    pushVector(d)
                } else if count == 3 {
                    let a = index + stride * 0
                    let b = index + stride * 1
                    let c = index + stride * 2

                    pushVector(a)
                    pushVector(b)
                    pushVector(c)
                } else if count > 4 {
                    var vertices: [Vector3] = []

                    for k in 0..<count {
                        let a = index + stride * k + positionOffset
                        guard a >= 0, a < indices.count,
                            let positionSource
                        else {
                            vertices.append(Vector3())
                            continue
                        }

                        let positionIndex = indices[a] * positionSource.stride
                        let x =
                            positionIndex < positionSource.array.count
                            ? positionSource.array[positionIndex]
                            : 0
                        let y =
                            positionIndex + 1 < positionSource.array.count
                            ? positionSource.array[positionIndex + 1]
                            : 0
                        let z =
                            positionIndex + 2 < positionSource.array.count
                            ? positionSource.array[positionIndex + 2]
                            : 0

                        vertices.append(Vector3(x, y, z))
                    }

                    if vertices.count >= 3 {
                        var normal = Vector3()
                        var triangle = Triangle()
                        triangle.a = vertices[0]
                        triangle.b = vertices[1]
                        triangle.c = vertices[2]
                        triangle.getNormal(&normal)

                        var vertices2D: [Vector2] = []

                        if abs(normal.x) > abs(normal.y) && abs(normal.x) > abs(normal.z) {
                            for vertex in vertices {
                                vertices2D.append(Vector2(vertex.y, vertex.z))
                            }
                        } else if abs(normal.y) > abs(normal.z) {
                            for vertex in vertices {
                                vertices2D.append(Vector2(vertex.x, vertex.z))
                            }
                        } else {
                            for vertex in vertices {
                                vertices2D.append(Vector2(vertex.x, vertex.y))
                            }
                        }

                        let isClockWise = ShapeUtils.isClockWise(vertices2D)

                        if isClockWise {
                            vertices2D.reverse()
                        }

                        let faces = ShapeUtils.triangulateShape(vertices2D, [])

                        for face in faces {
                            guard face.count >= 3 else { continue }
                            let i0: Int
                            let i1: Int
                            let i2: Int

                            if !isClockWise {
                                i0 = face[0]
                                i1 = face[1]
                                i2 = face[2]
                            } else {
                                i0 = count - 1 - face[0]
                                i1 = count - 1 - face[2]
                                i2 = count - 1 - face[1]
                            }

                            let a = index + stride * i0
                            let b = index + stride * i1
                            let c = index + stride * i2

                            pushVector(a)
                            pushVector(b)
                            pushVector(c)
                        }
                    }
                }

                index += stride * count
            }
        } else {
            var i = 0
            while i < indices.count {
                pushVector(i)
                i += stride
            }
        }

        array = result
    }

    /// Returns the built geometries for an identifier.
    public func getGeometry(_ id: String) -> [String: ColladaGeometryBuild] {
        if let built = geometryBuilds[id] {
            return built
        }
        guard let data = library.geometries[id] else {
            return [:]
        }
        let built = buildGeometryInternal(data)
        geometryBuilds[id] = built.builds
        geometryBuildOrders[id] = built.order
        return built.builds
    }

    /// Returns kinematics model data unchanged.
    public func buildKinematicsModel(
        _ data: ColladaKinematicsModel
    ) -> ColladaKinematicsModel {
        data
    }

    /// Returns the kinematics model for an identifier.
    public func getKinematicsModel(
        _ id: String
    ) -> ColladaKinematicsModel? {
        if let built = kinematicsModelBuilds[id] {
            return built
        }
        guard let data = library.kinematicsModels[id] else {
            return nil
        }
        let built = buildKinematicsModel(data)
        kinematicsModelBuilds[id] = built
        return built
    }

    /// Returns kinematics scene data unchanged.
    public func buildKinematicsScene(
        _ data: ColladaKinematicsScene
    ) -> ColladaKinematicsScene {
        data
    }

    /// Returns the kinematics scene for an identifier.
    public func getKinematicsScene(
        _ id: String
    ) -> ColladaKinematicsScene? {
        if let built = kinematicsSceneBuilds[id] {
            return built
        }
        guard let data = library.kinematicsScenes[id] else {
            return nil
        }
        let built = buildKinematicsScene(data)
        kinematicsSceneBuilds[id] = built
        return built
    }

    /// Creates kinematics bindings between the model joints and visual scene.
    public func setupKinematics() {
        let kinematicsModelId = library.kinematicsModels.keys.sorted().first
        let kinematicsSceneId = library.kinematicsScenes.keys.sorted().first
        let visualSceneId = library.visualScenes.keys.sorted().first

        guard let kinematicsModelId,
            let kinematicsSceneId,
            let kinematicsModel = getKinematicsModel(kinematicsModelId),
            let kinematicsScene = getKinematicsScene(kinematicsSceneId)
        else {
            return
        }

        let visualScene = visualSceneId.map { getVisualScene($0) }
        let bindJointAxis = kinematicsScene.bindJointAxis
        var jointMap: [String: ColladaJointBinding] = [:]

        func connect(_ jointIndex: String, _ visualElement: XMLNode) {
            guard let joint = kinematicsModel.joints[jointIndex],
                let visualElementName = attributeValue(visualElement, "name")
            else {
                return
            }

            let transforms = buildTransformList(visualElement)
            visualScene?.traverse { object in
                if object.name == visualElementName {
                    jointMap[jointIndex] = ColladaJointBinding(
                        object: object,
                        transforms: transforms,
                        joint: joint,
                        position: joint.zeroPosition,
                    )
                }
            }
        }

        for axis in bindJointAxis {
            guard
                let targetElement = firstElement(
                    collada,
                    attribute: "sid",
                    value: axis.target,
                )
            else {
                continue
            }
            guard let parentVisualElement = targetElement.parent else {
                continue
            }
            connect(axis.jointIndex ?? "", parentVisualElement)
        }

        kinematics = ColladaKinematics(
            joints: kinematicsModel.joints,
            jointMap: jointMap,
        )
    }

    /// Builds kinematics transform entries from a visual scene node element.
    public func buildTransformList(_ node: XMLNode) -> [ColladaTransformEntry] {
        var transforms: [ColladaTransformEntry] = []

        let nodeId = attributeValue(node, "id") ?? ""
        let xml = firstElement(collada, attribute: "id", value: nodeId) ?? node

        for child in elementChildren(xml) {
            let name = child.name ?? ""
            let sid = attributeValue(child, "sid")
            let text = child.stringValue ?? ""

            switch name {
            case "matrix":
                let array = parseFloats(text)
                let matrix = matrixFromColladaArray(array)
                transforms.append(
                    ColladaTransformEntry(
                        sid: sid,
                        type: name,
                        obj: .matrix(matrix),
                    )
                )
            case "translate", "scale":
                let array = parseFloats(text)
                var vector = Vector3()
                if array.count >= 3 {
                    vector.fromArray(array)
                }
                transforms.append(
                    ColladaTransformEntry(
                        sid: sid,
                        type: name,
                        obj: .vector(vector),
                    )
                )
            case "rotate":
                let array = parseFloats(text)
                var vector = Vector3()
                if array.count >= 3 {
                    vector.fromArray(array)
                }
                let angle = MathUtils.degToRad(array.count > 3 ? array[3] : 0)
                transforms.append(
                    ColladaTransformEntry(
                        sid: sid,
                        type: name,
                        obj: .vector(vector),
                        angle: angle,
                    )
                )
            default:
                break
            }
        }

        return transforms
    }

    /// Builds a skeleton from skeleton root identifiers and skin joints.
    public func buildSkeleton(
        _ skeletons: [String],
        _ joints: [ColladaSkinJoint],
    ) -> Skeleton {
        var boneData: [ColladaBoneBuild] = []

        for skeleton in skeletons {
            if hasNode(skeleton) {
                if let root = getNode(skeleton) {
                    buildBoneHierarchy(root, joints, &boneData)
                }
            } else if hasVisualScene(skeleton) {
                if let visualScene = library.visualScenes[skeleton] {
                    for child in visualScene.children where child.type == "JOINT" {
                        if let id = child.id, let root = getNode(id) {
                            buildBoneHierarchy(root, joints, &boneData)
                        }
                    }
                }
            } else {
                error(
                    "THREE.ColladaLoader: Unable to find root bone of skeleton with ID:",
                    skeleton,
                )
            }
        }

        var sortedBoneData = [ColladaBoneBuild?](
            repeating: nil,
            count: joints.count,
        )

        for i in 0..<joints.count {
            let jointName = joints[i].name
            for j in 0..<boneData.count where boneData[j].bone.name == jointName {
                sortedBoneData[i] = boneData[j]
                boneData[j].processed = true
                break
            }
        }

        for i in 0..<boneData.count where !boneData[i].processed {
            sortedBoneData.append(boneData[i])
            boneData[i].processed = true
        }

        var bones: [Bone] = []
        var boneInverses: [Matrix4] = []

        for data in sortedBoneData {
            guard let data else { continue }
            bones.append(data.bone)
            boneInverses.append(data.boneInverse)
        }

        return Skeleton(bones, boneInverses)
    }

    /// Collects bone objects from a root object hierarchy.
    public func buildBoneHierarchy(
        _ root: Object3D,
        _ joints: [ColladaSkinJoint],
        _ boneData: inout [ColladaBoneBuild],
    ) {
        var collected = boneData

        root.traverse { object in
            guard let bone = object as? Bone else { return }

            var boneInverse: Matrix4?
            for joint in joints where joint.name == object.name {
                boneInverse = joint.boneInverse
                break
            }

            let inverse = boneInverse ?? Matrix4()
            collected.append(
                ColladaBoneBuild(
                    bone: bone,
                    boneInverse: inverse,
                    processed: false,
                )
            )
        }

        boneData = collected
    }

    /// Builds scene objects for a parsed node.
    public func buildNode(_ data: ColladaParserNode) -> Object3D {
        var objects: [Object3D] = []

        let matrix = data.matrix
        let nodes = data.nodes
        let type = data.type
        let instanceCameras = data.instanceCameras
        let instanceControllers = data.instanceControllers
        let instanceLights = data.instanceLights
        let instanceGeometries = data.instanceGeometries
        let instanceNodes = data.instanceNodes

        for nodeId in nodes {
            if let object = getNode(nodeId) {
                objects.append(object)
            }
        }

        for instanceCameraId in instanceCameras {
            if let instanceCamera = getCamera(instanceCameraId) {
                objects.append(instanceCamera.clone())
            }
        }

        for instance in instanceControllers {
            guard let controller = getController(instance.id) else { continue }
            let geometryId = controller.id ?? ""
            let (geometries, order) = getGeometryWithOrder(geometryId)
            let newObjects = buildObjects(
                geometries,
                instance.materials,
                order: order,
            )

            let skeletons = instance.skeletons
            let joints = controller.skin?.joints ?? []
            let skeleton = buildSkeleton(skeletons, joints)

            for object in newObjects {
                if let skinnedMesh = object as? SkinnedMesh {
                    skinnedMesh.bind(skeleton, controller.skin?.bindMatrix)
                    skinnedMesh.normalizeSkinWeights()
                }
                objects.append(object)
            }
        }

        for instanceLightId in instanceLights {
            if let instanceLight = getLight(instanceLightId) {
                objects.append(instanceLight.clone())
            }
        }

        for instance in instanceGeometries {
            let (geometries, order) = getGeometryWithOrder(instance.id)
            let newObjects = buildObjects(
                geometries,
                instance.materials,
                order: order,
            )
            objects.append(contentsOf: newObjects)
        }

        for nodeId in instanceNodes {
            if let node = getNode(nodeId) {
                objects.append(node.clone())
            }
        }

        let object: Object3D

        if nodes.isEmpty && objects.count == 1 {
            object = objects[0]
        } else {
            object = (type == "JOINT") ? Bone() : Group()
            for child in objects {
                object.add(child)
            }
        }

        object.name = (type == "JOINT") ? (data.sid ?? data.name) : data.name

        if type != "JOINT" && hasPivotTransforms(data) {
            return wrapWithTransformHierarchy(object, data)
        }

        object.matrix.copy(matrix)
        var position = Vector3()
        var quaternion = Quaternion()
        var scale = Vector3(1, 1, 1)
        object.matrix.decompose(&position, &quaternion, &scale)
        object.position = position
        object.quaternion = quaternion
        object.scale = scale

        return object
    }

    /// Wraps content in a hierarchy of transform nodes.
    public func wrapWithTransformHierarchy(
        _ contentObject: Object3D,
        _ nodeData: ColladaParserNode,
    ) -> Object3D {
        let nodeId = nodeData.id ?? ""
        transformNodes[nodeId] = [:]

        let transformOrder = nodeData.transformOrder
        let transformData = nodeData.transformData

        let rootNode = Group()
        rootNode.name = nodeData.name

        var currentParent: Object3D = rootNode

        for sid in transformOrder {
            guard let info = transformData[sid] else { continue }

            let transformNode = Group()
            transformNode.name = nodeData.name + "_" + sid

            switch info.type {
            case "translate":
                transformNode.position.set(
                    info.x ?? 0,
                    info.y ?? 0,
                    info.z ?? 0,
                )
            case "rotate":
                let axisArray = info.axis ?? []
                let axis = Vector3(
                    arrayComponent(axisArray, 0),
                    arrayComponent(axisArray, 1),
                    arrayComponent(axisArray, 2),
                )
                let angle = MathUtils.degToRad(info.angle ?? 0)
                var quaternion = transformNode.quaternion
                quaternion.setFromAxisAngle(axis, angle)
                transformNode.quaternion = quaternion
                transformNode.userData["rotationAxis"] = axis
            case "scale":
                transformNode.scale.set(
                    info.x ?? 0,
                    info.y ?? 0,
                    info.z ?? 0,
                )
            case "matrix":
                var matrix = matrixFromColladaArray(info.array ?? [])
                var position = Vector3()
                var quaternion = Quaternion()
                var scale = Vector3(1, 1, 1)
                matrix.decompose(&position, &quaternion, &scale)
                transformNode.position = position
                transformNode.quaternion = quaternion
                transformNode.scale = scale
            default:
                break
            }

            transformNodes[nodeId]?[sid] = transformNode

            currentParent.add(transformNode)
            currentParent = transformNode
        }

        currentParent.add(contentObject)
        return rootNode
    }

    /// Resolves material identifiers for the given symbols.
    public func resolveMaterialBinding(
        _ keys: [String],
        _ instanceMaterials: [String: String],
    ) -> [Material] {
        var materials: [Material] = []

        for key in keys {
            guard let id = instanceMaterials[key] else {
                warn(
                    "THREE.ColladaLoader: Material with key \(key) not found. " + "Apply fallback material."
                )
                materials.append(fallbackMaterial)
                continue
            }

            if let material = getMaterial(id) {
                materials.append(material)
            } else {
                warn(
                    "THREE.ColladaLoader: Material with key \(key) not found. " + "Apply fallback material."
                )
                materials.append(fallbackMaterial)
            }
        }

        return materials
    }

    /// The fallback material used for missing material bindings.
    public var fallbackMaterial: MeshBasicMaterial {
        if let fallbackMaterialStorage {
            return fallbackMaterialStorage
        }
        let material = MeshBasicMaterial(
            parameters: .init(
                name: Loader.DEFAULT_MATERIAL_NAME,
                color: 0xff00ff,
            )
        )
        fallbackMaterialStorage = material
        return material
    }

    /// Builds scene objects from built geometry data.
    public func buildObjects(
        _ geometries: [String: ColladaGeometryBuild],
        _ instanceMaterials: [String: String],
    ) -> [Object3D] {
        buildObjects(
            geometries,
            instanceMaterials,
            order: geometries.keys.sorted(),
        )
    }

    /// Returns whether a node identifier exists in the library.
    public func hasNode(_ id: String) -> Bool {
        library.nodes[id] != nil
    }

    /// Returns the built scene object for a node identifier.
    public func getNode(_ id: String) -> Object3D? {
        if let built = nodeBuilds[id] {
            return built
        }
        guard let data = library.nodes[id] else {
            return nil
        }
        let built = buildNode(data)
        nodeBuilds[id] = built
        return built
    }

    /// Builds a visual scene group.
    public func buildVisualScene(_ data: ColladaVisualScene) -> Group {
        let group = Group()
        group.name = data.name ?? ""

        for child in data.children {
            guard let id = child.id, let node = getNode(id) else { continue }
            group.add(node)
        }

        return group
    }

    /// Returns whether a visual scene identifier exists in the library.
    public func hasVisualScene(_ id: String) -> Bool {
        library.visualScenes[id] != nil
    }

    /// Returns the built visual scene for an identifier.
    public func getVisualScene(_ id: String) -> Group {
        if let built = visualSceneBuilds[id] {
            return built
        }
        guard let data = library.visualScenes[id] else {
            return Group()
        }
        let built = buildVisualScene(data)
        visualSceneBuilds[id] = built
        return built
    }

    /// Builds the scene group selected by the `scene` element.
    public func parseScene(_ xml: XMLNode?) -> Group {
        guard let xml else { return Group() }
        guard let instance = getElementsByTagName(xml, "instance_visual_scene").first else {
            return Group()
        }
        let url = attributeValue(instance, "url") ?? ""
        return getVisualScene(parseId(url))
    }

    /// Removes the leading identifier prefix from a reference.
    public func parseId(_ text: String) -> String {
        if text.isEmpty { return "" }
        return String(text.dropFirst())
    }

    /// Creates the default clip or library clips from animation data.
    public func setupAnimations() {
        let clips = library.clips

        if isEmpty(clips) {
            if !isEmpty(library.animations) {
                var tracks: [KeyframeTrack] = []
                for id in library.animations.keys.sorted() {
                    tracks.append(contentsOf: getAnimation(id))
                }
                buildDeferredPivotAnimationTracks(&tracks)
                animations.append(AnimationClip("default", -1, tracks))
            }
        } else {
            for id in clips.keys.sorted() {
                animations.append(getAnimationClip(id))
            }
        }
    }

    /// Appends tracks for deferred pivot animation channels.
    public func buildDeferredPivotAnimationTracks(
        _ tracks: inout [KeyframeTrack]
    ) {
        for nodeId in deferredPivotAnimations.keys.sorted() {
            guard let nodeData = library.nodes[nodeId] else { continue }
            guard let mergedChannels = deferredPivotAnimations[nodeId] else { continue }
            buildTransformHierarchyTracks(
                nodeId,
                mergedChannels,
                nodeData,
                &tracks,
            )
        }
    }

    /// Builds tracks that target transform hierarchy nodes.
    public func buildTransformHierarchyTracks(
        _ nodeId: String,
        _ nodeChannels: [String: [String: ColladaAnimationComponent]],
        _ nodeData: ColladaParserNode,
        _ tracks: inout [KeyframeTrack],
    ) {
        guard let transformNodesForNode = transformNodes[nodeId] else {
            warn(
                "THREE.ColladaLoader: Transform hierarchy not found for node:",
                nodeId,
            )
            return
        }

        for sid in nodeChannels.keys.sorted() {
            guard let transformNode = transformNodesForNode[sid] else { continue }
            guard let channelData = nodeChannels[sid] else { continue }
            let transformType = nodeData.transforms[sid]
            let transformInfo = nodeData.transformData[sid]

            switch transformType {
            case "translate":
                buildHierarchyTranslateTrack(
                    transformNode,
                    channelData,
                    transformInfo,
                    &tracks,
                )
            case "rotate":
                buildHierarchyRotateTrack(
                    transformNode,
                    channelData,
                    transformInfo,
                    &tracks,
                )
            case "scale":
                buildHierarchyScaleTrack(
                    transformNode,
                    channelData,
                    transformInfo,
                    &tracks,
                )
            default:
                break
            }
        }
    }

    /// Builds a position track for a transform hierarchy node.
    public func buildHierarchyTranslateTrack(
        _ transformNode: Object3D,
        _ channelData: [String: ColladaAnimationComponent],
        _ transformInfo: ColladaTransformData?,
        _ tracks: inout [KeyframeTrack],
    ) {
        if let data = channelData["default"], data.stride == 3 {
            if data.times.isEmpty { return }
            let track = VectorKeyframeTrack(
                transformNode.uuid + ".position",
                data.times,
                data.values,
            )
            let interpolationInfo = getInterpolationInfo(channelData)
            applyInterpolation(track, interpolationInfo, channelData)
            tracks.append(track)
            return
        }

        let times = getTimesForAllAxes(channelData)
        if times.isEmpty { return }

        var values: [CGFloat] = []
        let interpolationInfo = getInterpolationInfo(channelData)
        let defaultX = transformInfo?.x ?? 0
        let defaultY = transformInfo?.y ?? 0
        let defaultZ = transformInfo?.z ?? 0

        for time in times {
            let x = getValueAtTime(channelData["X"], time, defaultX)
            let y = getValueAtTime(channelData["Y"], time, defaultY)
            let z = getValueAtTime(channelData["Z"], time, defaultZ)
            values.append(x)
            values.append(y)
            values.append(z)
        }

        let track = VectorKeyframeTrack(
            transformNode.uuid + ".position",
            times,
            values,
        )
        applyInterpolation(track, interpolationInfo)
        tracks.append(track)
    }

    /// Builds a quaternion track for a transform hierarchy node.
    public func buildHierarchyRotateTrack(
        _ transformNode: Object3D,
        _ channelData: [String: ColladaAnimationComponent],
        _ transformInfo: ColladaTransformData?,
        _ tracks: inout [KeyframeTrack],
    ) {
        guard let angleData = channelData["ANGLE"] ?? channelData["default"] else {
            return
        }
        let times = angleData.times
        if times.isEmpty { return }

        let axisArray = transformInfo?.axis ?? []
        let defaultAxis = Vector3(
            arrayComponent(axisArray, 0),
            arrayComponent(axisArray, 1),
            arrayComponent(axisArray, 2),
        )
        let axis = (transformNode.userData["rotationAxis"] as? Vector3) ?? defaultAxis

        var quaternion = Quaternion()
        var prevQuaternion = Quaternion()
        var values: [CGFloat] = []
        let interpolationInfo = getInterpolationInfo(channelData)

        for i in 0..<times.count {
            let time = times[i]
            let angleDegrees = getValueAtTime(
                angleData,
                time,
                transformInfo?.angle ?? 0,
            )
            let angleRadians = MathUtils.degToRad(angleDegrees)

            quaternion.setFromAxisAngle(axis, angleRadians)

            if i > 0 && prevQuaternion.dot(quaternion) < 0 {
                quaternion.x = -quaternion.x
                quaternion.y = -quaternion.y
                quaternion.z = -quaternion.z
                quaternion.w = -quaternion.w
            }

            prevQuaternion.copy(quaternion)
            values.append(quaternion.x)
            values.append(quaternion.y)
            values.append(quaternion.z)
            values.append(quaternion.w)
        }

        let track = QuaternionKeyframeTrack(
            transformNode.uuid + ".quaternion",
            times,
            values,
        )
        applyInterpolation(track, interpolationInfo)
        tracks.append(track)
    }

    /// Builds a scale track for a transform hierarchy node.
    public func buildHierarchyScaleTrack(
        _ transformNode: Object3D,
        _ channelData: [String: ColladaAnimationComponent],
        _ transformInfo: ColladaTransformData?,
        _ tracks: inout [KeyframeTrack],
    ) {
        if let data = channelData["default"], data.stride == 3 {
            if data.times.isEmpty { return }
            let track = VectorKeyframeTrack(
                transformNode.uuid + ".scale",
                data.times,
                data.values,
            )
            let interpolationInfo = getInterpolationInfo(channelData)
            applyInterpolation(track, interpolationInfo, channelData)
            tracks.append(track)
            return
        }

        let times = getTimesForAllAxes(channelData)
        if times.isEmpty { return }

        var values: [CGFloat] = []
        let interpolationInfo = getInterpolationInfo(channelData)
        let defaultX = transformInfo?.x ?? 0
        let defaultY = transformInfo?.y ?? 0
        let defaultZ = transformInfo?.z ?? 0

        for time in times {
            let x = getValueAtTime(channelData["X"], time, defaultX)
            let y = getValueAtTime(channelData["Y"], time, defaultY)
            let z = getValueAtTime(channelData["Z"], time, defaultZ)
            values.append(x)
            values.append(y)
            values.append(z)
        }

        let track = VectorKeyframeTrack(
            transformNode.uuid + ".scale",
            times,
            values,
        )
        applyInterpolation(track, interpolationInfo)
        tracks.append(track)
    }

    /// Returns the kinematics data as a property dictionary.
    public func makeKinematicsDictionary() -> [String: Any] {
        let kinematicsState = kinematics
        var result: [String: Any] = [:]
        if let joints = kinematicsState.joints {
            result["joints"] = joints
        }
        result["getJointValue"] = { (jointIndex: String) -> CGFloat? in
            kinematicsState.getJointValue(jointIndex)
        }
        result["setJointValue"] = { (jointIndex: String, value: CGFloat) in
            kinematicsState.setJointValue(jointIndex, value)
        }
        return result
    }

    private func groupPrimitivesOrdered(
        _ primitives: [ColladaGeometryPrimitive]
    ) -> (groups: [String: [ColladaGeometryPrimitive]], order: [String]) {
        var groups: [String: [ColladaGeometryPrimitive]] = [:]
        var order: [String] = []

        for primitive in primitives {
            if groups[primitive.type] == nil {
                groups[primitive.type] = []
                order.append(primitive.type)
            }
            groups[primitive.type]?.append(primitive)
        }

        return (groups, order)
    }

    private func buildGeometryInternal(
        _ data: ColladaGeometry
    ) -> (builds: [String: ColladaGeometryBuild], order: [String]) {
        let sources = data.sources
        let vertices = data.vertices
        let primitives = data.primitives

        if primitives.isEmpty {
            return ([:], [])
        }

        let grouped = groupPrimitivesOrdered(primitives)
        var builds: [String: ColladaGeometryBuild] = [:]
        var order: [String] = []

        for type in grouped.order {
            guard let primitiveType = grouped.groups[type] else { continue }
            let uvsNeedsFix = checkUVCoordinates(primitiveType)
            builds[type] = buildGeometryType(
                primitiveType,
                sources,
                vertices,
                uvsNeedsFix,
            )
            order.append(type)
        }

        return (builds, order)
    }

    private func getGeometryWithOrder(
        _ id: String
    ) -> (builds: [String: ColladaGeometryBuild], order: [String]) {
        let builds = getGeometry(id)
        return (builds, geometryBuildOrders[id] ?? builds.keys.sorted())
    }

    private func buildObjects(
        _ geometries: [String: ColladaGeometryBuild],
        _ instanceMaterials: [String: String],
        order: [String],
    ) -> [Object3D] {
        var objects: [Object3D] = []

        for type in order {
            guard let geometry = geometries[type] else { continue }
            var materials = resolveMaterialBinding(
                geometry.materialKeys,
                instanceMaterials,
            )

            if materials.isEmpty {
                if type == "lines" || type == "linestrips" {
                    materials.append(LineBasicMaterial())
                } else {
                    materials.append(MeshPhongMaterial())
                }
            }

            if type == "lines" || type == "linestrips" {
                for i in 0..<materials.count {
                    let material = materials[i]
                    let isPhong = material is MeshPhongMaterial
                    let isLambert = material is MeshLambertMaterial
                    guard isPhong || isLambert else { continue }

                    let lineMaterial = LineBasicMaterial()
                    lineMaterial.color.copy(getMaterialColor(material))
                    lineMaterial.opacity = material.opacity
                    lineMaterial.transparent = material.transparent
                    materials[i] = lineMaterial
                }
            }

            let skinning = geometry.data.attributes["skinIndex"] != nil
            let singleMaterial: Material? = materials.count == 1 ? materials[0] : nil
            let object: Object3D?

            switch type {
            case "lines":
                if let singleMaterial {
                    object = LineSegments(geometry.data, singleMaterial)
                } else {
                    object = LineSegments(geometry.data, materials)
                }
            case "linestrips":
                if let singleMaterial {
                    object = Line(geometry.data, singleMaterial)
                } else {
                    object = Line(geometry.data, materials)
                }
            case "triangles", "polygons", "polylist":
                if skinning {
                    if let singleMaterial {
                        object = SkinnedMesh(geometry.data, singleMaterial)
                    } else {
                        object = SkinnedMesh(geometry.data, materials)
                    }
                } else {
                    if let singleMaterial {
                        object = Mesh(geometry.data, singleMaterial)
                    } else {
                        object = Mesh(geometry.data, materials)
                    }
                }
            default:
                object = nil
            }

            if let object {
                objects.append(object)
            }
        }

        return objects
    }

    @discardableResult
    private func ensureKeyframeValue(
        _ keyframe: inout ColladaMatrixKeyframe,
        _ property: Int,
    ) -> Bool {
        if keyframe.value.count <= property {
            keyframe.value.append(
                contentsOf: [CGFloat?](
                    repeating: nil,
                    count: property - keyframe.value.count + 1,
                )
            )
            return false
        }
        return keyframe.value[property] != nil
    }

    private func matrixFromColladaArray(
        _ array: [CGFloat],
        offset: Int = 0,
    ) -> Matrix4 {
        var matrix = Matrix4()
        if array.count >= offset + 16 {
            let values = Array(array[offset..<(offset + 16)])
            matrix.fromArray(values)
            matrix.transpose()
        }
        return matrix
    }

    private func arrayComponent(_ array: [CGFloat], _ index: Int) -> CGFloat {
        index < array.count ? array[index] : 0
    }

    private func attributeValue(_ xml: XMLNode, _ name: String) -> String? {
        (xml as? XMLElement)?.attribute(forName: name)?.stringValue
    }

    private func elementChildren(_ xml: XMLNode) -> [XMLNode] {
        (xml.children ?? []).filter { $0.kind == .element }
    }

    private func firstElement(
        _ xml: XMLNode,
        attribute name: String,
        value: String,
    ) -> XMLNode? {
        guard !value.isEmpty else { return nil }
        for child in elementChildren(xml) {
            if attributeValue(child, name) == value {
                return child
            }
            if let found = firstElement(child, attribute: name, value: value) {
                return found
            }
        }
        return nil
    }

    private func getMaterialColor(_ material: Material) -> Color {
        switch material {
        case let material as MeshPhongMaterial:
            return material.color
        case let material as MeshLambertMaterial:
            return material.color
        case let material as MeshBasicMaterial:
            return material.color
        default:
            return Color()
        }
    }

    private func setMaterialColor(_ material: Material, _ color: Color) {
        switch material {
        case let material as MeshPhongMaterial:
            material.color = color
        case let material as MeshLambertMaterial:
            material.color = color
        case let material as MeshBasicMaterial:
            material.color = color
        default:
            break
        }
    }

    private func getMaterialSpecular(_ material: Material) -> Color? {
        (material as? MeshPhongMaterial)?.specular
    }

    private func setMaterialSpecular(_ material: Material, _ color: Color) {
        if let material = material as? MeshPhongMaterial {
            material.specular = color
        }
    }

    private func getMaterialEmissive(_ material: Material) -> Color? {
        if let material = material as? MeshPhongMaterial {
            return material.emissive
        }
        if let material = material as? MeshLambertMaterial {
            return material.emissive
        }
        return nil
    }

    private func setMaterialEmissive(_ material: Material, _ color: Color) {
        if let material = material as? MeshPhongMaterial {
            material.emissive = color
        } else if let material = material as? MeshLambertMaterial {
            material.emissive = color
        }
    }

    private func setMaterialMap(_ material: Material, _ texture: Texture?) {
        switch material {
        case let material as MeshPhongMaterial:
            material.map = texture
        case let material as MeshLambertMaterial:
            material.map = texture
        case let material as MeshBasicMaterial:
            material.map = texture
        default:
            break
        }
    }

    private func setMaterialLightMap(_ material: Material, _ texture: Texture?) {
        switch material {
        case let material as MeshPhongMaterial:
            material.lightMap = texture
        case let material as MeshLambertMaterial:
            material.lightMap = texture
        case let material as MeshBasicMaterial:
            material.lightMap = texture
        default:
            break
        }
    }

    private func setMaterialSpecularMap(_ material: Material, _ texture: Texture?) {
        switch material {
        case let material as MeshPhongMaterial:
            material.specularMap = texture
        case let material as MeshLambertMaterial:
            material.specularMap = texture
        case let material as MeshBasicMaterial:
            material.specularMap = texture
        default:
            break
        }
    }

    private func setMaterialNormalMap(_ material: Material, _ texture: Texture?) {
        if let material = material as? MeshPhongMaterial {
            material.normalMap = texture
        } else if let material = material as? MeshLambertMaterial {
            material.normalMap = texture
        }
    }

    private func setMaterialNormalScale(_ material: Material, _ scale: Vector2) {
        if let material = material as? MeshPhongMaterial {
            material.normalScale = scale
        } else if let material = material as? MeshLambertMaterial {
            material.normalScale = scale
        }
    }

    private func setMaterialEmissiveMap(_ material: Material, _ texture: Texture?) {
        if let material = material as? MeshPhongMaterial {
            material.emissiveMap = texture
        } else if let material = material as? MeshLambertMaterial {
            material.emissiveMap = texture
        }
    }

    private func setMaterialShininess(_ material: Material, _ value: CGFloat) {
        if let material = material as? MeshPhongMaterial {
            material.shininess = value
        }
    }
}
