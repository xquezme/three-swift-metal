import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMath
import ThreeObjects

/// A reusable set of keyframe tracks that represents an animation.
///
/// ```js
/// const track = new THREE.VectorKeyframeTrack( '.position', [ 0, 1 ], [ 0, 0, 0, 1, 2, 3 ] );
/// const clip = new THREE.AnimationClip( 'Action', 1, [ track ] );
/// ```
///
/// ```swift
/// let track = VectorKeyframeTrack(".position", [0, 1], [0, 0, 0, 1, 2, 3])
/// let clip = AnimationClip("Action", 1, [track])
/// ```
@MainActor
public final class AnimationClip {
    /// The clip name.
    public var name: String

    /// The keyframe tracks of this clip.
    public var tracks: [KeyframeTrack]

    /// The clip duration in seconds.
    public var duration: CGFloat

    /// How the clip blends with other active animations.
    public var blendMode: AnimationBlendMode

    /// The UUID of the clip.
    public var uuid: String

    /// Custom data stored with the clip.
    public var userData: [String: Any]

    /// Creates a new animation clip.
    public init(
        _ name: String = "",
        _ duration: CGFloat = -1,
        _ tracks: [KeyframeTrack] = [],
        _ blendMode: AnimationBlendMode = NormalAnimationBlendMode,
    ) {
        self.name = name
        self.tracks = tracks
        self.duration = duration
        self.blendMode = blendMode
        self.uuid = MathUtils.generateUUID()
        self.userData = [:]

        if self.duration < 0 {
            resetDuration()
        }
    }

    /// Creates an animation clip from serialized JSON.
    public static func parse(_ json: [String: Any]) throws -> AnimationClip {
        let jsonTracks = json["tracks"] as? [[String: Any]] ?? []
        let rawFPS = clipFloat(json["fps"]) ?? 1
        let fps = rawFPS == 0 ? 1 : rawFPS
        let frameTime = 1 / fps

        var tracks: [KeyframeTrack] = []
        for jsonTrack in jsonTracks {
            let track = try parseKeyframeTrack(jsonTrack)
            track.scale(frameTime)
            tracks.append(track)
        }

        let name = json["name"] as? String ?? ""
        let duration = clipFloat(json["duration"]) ?? -1
        let blendMode =
            clipInt(json["blendMode"]).flatMap(AnimationBlendMode.init(rawValue:))
            ?? NormalAnimationBlendMode
        let clip = AnimationClip(name, duration, tracks, blendMode)
        if let uuid = json["uuid"] as? String {
            clip.uuid = uuid
        }
        if let userDataString = json["userData"] as? String {
            clip.userData = parseUserData(userDataString)
        } else if let userData = json["userData"] as? [String: Any] {
            clip.userData = userData
        }
        return clip
    }

    /// Serializes the given animation clip into JSON.
    public static func toJSON(_ clip: AnimationClip) -> [String: Any] {
        let json: [String: Any] = [
            "name": clip.name,
            "duration": clip.duration,
            "tracks": clip.tracks.map { KeyframeTrack.toJSON($0) },
            "uuid": clip.uuid,
            "blendMode": clip.blendMode.rawValue,
            "userData": encodeUserData(clip.userData),
        ]
        return json
    }

    /// Creates a clip from a sequence of morph targets.
    public static func CreateFromMorphTargetSequence(
        _ name: String,
        _ morphTargetSequence: [any GeometryAttribute],
        _ fps: CGFloat,
        _ noLoop: Bool = false,
    ) -> AnimationClip {
        let numMorphTargets = morphTargetSequence.count
        var tracks: [KeyframeTrack] = []

        for index in 0..<numMorphTargets {
            var times: [CGFloat] = [
                CGFloat((index + numMorphTargets - 1) % numMorphTargets),
                CGFloat(index),
                CGFloat((index + 1) % numMorphTargets),
            ]
            var values: [CGFloat] = [0, 1, 0]

            let order = AnimationUtils.getKeyframeOrder(times)
            times = AnimationUtils.sortedArray(times, 1, order)
            values = AnimationUtils.sortedArray(values, 1, order)

            if !noLoop && times[0] == 0 {
                times.append(CGFloat(numMorphTargets))
                values.append(values[0])
            }

            let track = NumberKeyframeTrack(
                ".morphTargetInfluences[\(morphTargetSequence[index].name)]",
                times,
                values,
            )
            track.scale(1 / fps)
            tracks.append(track)
        }

        return AnimationClip(name, -1, tracks)
    }

    /// Returns a clip by name from a clip array or an animated object.
    public static func findByName(_ clips: [AnimationClip], _ name: String) -> AnimationClip? {
        clips.first { $0.name == name }
    }

    /// Returns a clip by name from an object's `animations` list.
    public static func findByName(_ object: Object3D, _ name: String) -> AnimationClip? {
        let clips = object.animations.compactMap { $0 as? AnimationClip }
        return clips.first { $0.name == name }
    }

    /// Creates clips from morph target sequences grouped by name prefix.
    public static func CreateClipsFromMorphTargetSequences(
        _ morphTargets: [any GeometryAttribute],
        _ fps: CGFloat,
        _ noLoop: Bool = false,
    ) -> [AnimationClip] {
        var animationToMorphTargets: [String: [any GeometryAttribute]] = [:]
        var order: [String] = []

        let pattern = #"^([\w-]*?)([\d]+)$"#
        let regex = try? NSRegularExpression(pattern: pattern)

        for morphTarget in morphTargets {
            let name = morphTarget.name
            let range = NSRange(name.startIndex..., in: name)
            guard let match = regex?.firstMatch(in: name, range: range),
                match.numberOfRanges > 1,
                let prefixRange = Range(match.range(at: 1), in: name)
            else { continue }
            let prefix = String(name[prefixRange])
            if animationToMorphTargets[prefix] == nil {
                order.append(prefix)
                animationToMorphTargets[prefix] = []
            }
            animationToMorphTargets[prefix]?.append(morphTarget)
        }

        return order.map { prefix in
            CreateFromMorphTargetSequence(
                prefix,
                animationToMorphTargets[prefix] ?? [],
                fps,
                noLoop,
            )
        }
    }

    /// Sets the clip duration to the duration of its longest track.
    @discardableResult
    public func resetDuration() -> Self {
        var duration: CGFloat = 0
        for track in tracks {
            if let last = track.times.last {
                duration = max(duration, last)
            }
        }
        self.duration = duration
        return self
    }

    /// Trims all tracks to the clip duration.
    @discardableResult
    public func trim() -> Self {
        for track in tracks {
            track.trim(0, duration)
        }
        return self
    }

    /// Returns `true` when all tracks are valid.
    public func validate() -> Bool {
        var valid = true
        for track in tracks {
            valid = valid && track.validate()
        }
        return valid
    }

    /// Optimizes every track by removing redundant keyframes.
    @discardableResult
    public func optimize() -> Self {
        for track in tracks {
            track.optimize()
        }
        return self
    }

    /// Returns a new clip with copied values from this instance.
    public func clone() -> AnimationClip {
        let tracks = self.tracks.map { $0.clone() }
        let clip = AnimationClip(name, duration, tracks, blendMode)
        clip.userData = parseUserData(encodeUserData(userData))
        return clip
    }

    /// Serializes this clip into JSON.
    public func toJSON() -> [String: Any] {
        AnimationClip.toJSON(self)
    }
}

private func clipFloat(_ value: Any?) -> CGFloat? {
    if let value = value as? CGFloat { return value }
    if let value = value as? Double { return CGFloat(value) }
    if let value = value as? Int { return CGFloat(value) }
    if let value = value as? NSNumber { return value.doubleValue }
    return nil
}

private func clipInt(_ value: Any?) -> Int? {
    if let value = value as? Int { return value }
    if let value = value as? NSNumber { return value.intValue }
    return nil
}

private func clipFloats(_ value: Any?) -> [CGFloat]? {
    if let values = value as? [CGFloat] { return values }
    if let values = value as? [Double] { return values.map { CGFloat($0) } }
    if let values = value as? [Int] { return values.map { CGFloat($0) } }
    if let values = value as? [NSNumber] { return values.map { CGFloat($0.doubleValue) } }
    if let values = value as? [Any] {
        var result: [CGFloat] = []
        for element in values {
            guard let converted = clipFloat(element) else { return nil }
            result.append(converted)
        }
        return result
    }
    return nil
}

private func clipBools(_ value: Any?) -> [Bool]? {
    if let values = value as? [Bool] { return values }
    if let values = value as? [Any] {
        var result: [Bool] = []
        for element in values {
            if let bool = element as? Bool {
                result.append(bool)
            } else if let number = clipFloat(element) {
                result.append(number != 0)
            } else {
                return nil
            }
        }
        return result
    }
    return nil
}

private func clipStrings(_ value: Any?) -> [String]? {
    if let values = value as? [String] { return values }
    if let values = value as? [Any] {
        return values.compactMap { $0 as? String }
    }
    return nil
}

@MainActor
private func parseKeyframeTrack(_ json: [String: Any]) throws -> KeyframeTrack {
    guard let typeString = json["type"] as? String else {
        throw AnimationError("THREE.KeyframeTrack: track type undefined, can not parse")
    }

    var times = clipFloats(json["times"])
    var floatValues = clipFloats(json["values"])
    var boolValues = clipBools(json["values"])
    let stringValues = clipStrings(json["values"])
    if times == nil {
        var flatTimes: [CGFloat] = []
        var flatValues: [CGFloat] = []
        let keys = json["keys"] as? [[String: Any]] ?? []
        AnimationUtils.flattenJSON(keys, &flatTimes, &flatValues, "value")
        times = flatTimes
        floatValues = flatValues
    }

    let name = json["name"] as? String ?? ""
    let interpolation = clipInt(json["interpolation"]).flatMap(InterpolationMode.init(rawValue:))
    let timesValue = times ?? []

    let lowerType = typeString.lowercased()
    let track: KeyframeTrack
    switch lowerType {
    case "scalar", "double", "float", "number", "integer":
        track = NumberKeyframeTrack(name, timesValue, floatValues ?? [], interpolation)
    case "vector", "vector2", "vector3", "vector4":
        track = VectorKeyframeTrack(name, timesValue, floatValues ?? [], interpolation)
    case "color":
        track = ColorKeyframeTrack(name, timesValue, floatValues ?? [], interpolation)
    case "quaternion":
        track = QuaternionKeyframeTrack(name, timesValue, floatValues ?? [], interpolation)
    case "bool", "boolean":
        if boolValues == nil, let floats = floatValues {
            boolValues = floats.map { $0 != 0 }
        }
        track = BooleanKeyframeTrack(name, timesValue, boolValues ?? [])
    case "string":
        track = StringKeyframeTrack(name, timesValue, stringValues ?? [])
    default:
        throw AnimationError("THREE.KeyframeTrack: Unsupported typeName: \(typeString)")
    }

    if let settings = json["settings"] as? [String: Any],
        let inTangents = clipFloats(settings["inTangents"]),
        let outTangents = clipFloats(settings["outTangents"])
    {
        track.settings = KeyframeTrackSettings(inTangents: inTangents, outTangents: outTangents)
    }

    return track
}

private func encodeUserData(_ userData: [String: Any]) -> String {
    guard JSONSerialization.isValidJSONObject(userData),
        let data = try? JSONSerialization.data(withJSONObject: userData),
        let string = String(data: data, encoding: .utf8)
    else {
        return "{}"
    }
    return string
}

private func parseUserData(_ string: String) -> [String: Any] {
    guard let data = string.data(using: .utf8),
        let object = try? JSONSerialization.jsonObject(with: data),
        let dictionary = object as? [String: Any]
    else {
        return [:]
    }
    return dictionary
}
