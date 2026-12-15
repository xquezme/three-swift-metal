import CoreGraphics
import Foundation
import ThreeAnimation
import ThreeCore
import ThreeMath
import ThreeObjects

extension GLTFParser {
    func loadAnimations() throws -> [AnimationClip] {
        let defs = json["animations"] as? [[String: Any]] ?? []
        var clips: [AnimationClip] = []
        clips.reserveCapacity(defs.count)
        for (index, def) in defs.enumerated() {
            clips.append(try loadAnimation(def, index: index))
        }
        return clips
    }

    private func loadAnimation(_ def: [String: Any], index: Int) throws -> AnimationClip {
        let rawName = JSONSupport.string(def["name"])
        let name = (rawName?.isEmpty == false ? rawName : nil) ?? "animation_\(index)"
        let samplers = def["samplers"] as? [[String: Any]] ?? []
        let channels = def["channels"] as? [[String: Any]] ?? []
        var tracks: [KeyframeTrack] = []

        for channel in channels {
            guard let samplerIndex = JSONSupport.int(channel["sampler"]),
                samplerIndex >= 0,
                samplerIndex < samplers.count
            else {
                throw GLTFError.invalidData("Animation \(index) channel references an invalid sampler.")
            }
            let sampler = samplers[samplerIndex]
            guard let target = channel["target"] as? [String: Any] else {
                throw GLTFError.invalidData("Animation \(index) channel is missing a target.")
            }
            guard let nodeIndex = JSONSupport.int(target["node"]) else {
                continue
            }
            guard let path = JSONSupport.string(target["path"]) else {
                throw GLTFError.invalidData("Animation \(index) channel is missing a target path.")
            }

            let propertyName: String
            let kind: GLTFCubicSplineTrack.ValueKind
            switch path {
            case "translation":
                propertyName = "position"
                kind = .vector
            case "rotation":
                propertyName = "quaternion"
                kind = .quaternion
            case "scale":
                propertyName = "scale"
                kind = .vector
            case "weights":
                continue
            default:
                continue
            }

            guard let inputIndex = JSONSupport.int(sampler["input"]),
                let outputIndex = JSONSupport.int(sampler["output"])
            else {
                throw GLTFError.invalidData("Animation \(index) sampler is missing input or output accessors.")
            }
            let inputAccessor = try accessor(inputIndex)
            let outputAccessor = try accessor(outputIndex)
            guard inputAccessor.typeName == "SCALAR", inputAccessor.itemSize == 1 else {
                throw GLTFError.invalidData("Animation \(index) sampler input must be a SCALAR accessor.")
            }
            let times = inputAccessor.values
            guard !times.isEmpty else {
                throw GLTFError.invalidData("Animation \(index) sampler input has no keyframes.")
            }
            let expectedItemSize = kind == .vector ? 3 : 4
            guard outputAccessor.itemSize == expectedItemSize else {
                throw GLTFError.invalidData(
                    "Animation \(index) \(path) output accessor must have item size \(expectedItemSize)."
                )
            }

            let node = try loadNode(nodeIndex)
            node.updateMatrix()
            let targetName = node.name.isEmpty ? node.uuid : node.name
            let trackName = targetName + "." + propertyName
            let values = outputAccessor.values
            let interpolation = JSONSupport.string(sampler["interpolation"]) ?? "LINEAR"

            switch interpolation {
            case "CUBICSPLINE":
                guard values.count == times.count * expectedItemSize * 3 else {
                    throw GLTFError.invalidData(
                        "Animation \(index) CUBICSPLINE output has \(values.count) values for \(times.count) keyframes."
                    )
                }
                tracks.append(GLTFCubicSplineTrack(trackName, times, values, kind: kind))
            case "STEP":
                guard values.count == times.count * expectedItemSize else {
                    throw GLTFError.invalidData(
                        "Animation \(index) output has \(values.count) values for \(times.count) keyframes."
                    )
                }
                switch kind {
                case .quaternion:
                    tracks.append(QuaternionKeyframeTrack(trackName, times, values, .discrete))
                case .vector:
                    tracks.append(VectorKeyframeTrack(trackName, times, values, .discrete))
                case .number:
                    tracks.append(NumberKeyframeTrack(trackName, times, values, .discrete))
                }
            default:
                guard values.count == times.count * expectedItemSize else {
                    throw GLTFError.invalidData(
                        "Animation \(index) output has \(values.count) values for \(times.count) keyframes."
                    )
                }
                switch kind {
                case .quaternion:
                    tracks.append(QuaternionKeyframeTrack(trackName, times, values))
                case .vector:
                    tracks.append(VectorKeyframeTrack(trackName, times, values))
                case .number:
                    tracks.append(NumberKeyframeTrack(trackName, times, values))
                }
            }
        }

        let clip = AnimationClip(name, -1, tracks)
        assignExtras(to: &clip.userData, from: def)
        return clip
    }
}

final class GLTFCubicSplineTrack: KeyframeTrack {
    enum ValueKind: Sendable {
        case number
        case vector
        case quaternion
    }

    private let kind: ValueKind
    private let cubicValues: [CGFloat]

    init(_ name: String, _ times: [CGFloat], _ values: [CGFloat], kind: ValueKind) {
        self.kind = kind
        self.cubicValues = values
        super.init(name, times, values, nil)
    }

    required init() {
        kind = .vector
        cubicValues = []
        super.init()
    }

    override var ValueTypeName: String {
        switch kind {
        case .number: return "number"
        case .vector: return "vector"
        case .quaternion: return "quaternion"
        }
    }

    override var isCubicSplineTrack: Bool { true }

    override func createInterpolant(_ result: [CGFloat]? = nil) -> any Interpolant {
        let componentSize = max(1, getValueSize() / 3)
        return GLTFCubicSplineInterpolant(
            parameterPositions: times,
            sampleValues: cubicValues,
            sampleSize: componentSize,
            resultBuffer: result,
            normalizeResult: kind == .quaternion,
        )
    }

    override func clone() -> Self {
        let copy = GLTFCubicSplineTrack(name, times, cubicValues, kind: kind)
        copy.settings = settings
        return copy as! Self
    }
}

struct GLTFCubicSplineInterpolant: Interpolant {
    var parameterPositions: [CGFloat]
    var _cachedIndex: Int
    var resultBuffer: [CGFloat]
    var sampleValues: [CGFloat]
    var valueSize: Int
    var settings: InterpolantSettings?
    let normalizeResult: Bool

    init(
        parameterPositions: [CGFloat],
        sampleValues: [CGFloat],
        sampleSize: Int,
        resultBuffer: [CGFloat]?,
        normalizeResult: Bool,
    ) {
        self.parameterPositions = parameterPositions
        self._cachedIndex = 0
        self.resultBuffer = resultBuffer ?? [CGFloat](repeating: 0, count: sampleSize)
        self.sampleValues = sampleValues
        self.valueSize = sampleSize
        self.settings = nil
        self.normalizeResult = normalizeResult
    }

    mutating func copySampleValue_(_ index: Int) -> [CGFloat] {
        let stride = valueSize
        let offset = index * stride * 3 + stride
        if resultBuffer.count < stride {
            resultBuffer.append(contentsOf: repeatElement(0, count: stride - resultBuffer.count))
        }
        for i in 0..<stride {
            resultBuffer[i] = sampleValues[offset + i]
        }
        return resultBuffer
    }

    mutating func interpolate_(_ i1: Int, _ t0: CGFloat, _ t: CGFloat, _ t1: CGFloat) -> [CGFloat] {
        let stride = valueSize
        let stride2 = stride * 2
        let stride3 = stride * 3
        let td = t1 - t0
        let p = (t - t0) / td
        let pp = p * p
        let ppp = pp * p
        let offset1 = i1 * stride3
        let offset0 = offset1 - stride3
        let s2 = -2 * ppp + 3 * pp
        let s3 = ppp - pp
        let s0 = 1 - s2
        let s1 = s3 - pp + p

        if resultBuffer.count < stride {
            resultBuffer.append(contentsOf: repeatElement(0, count: stride - resultBuffer.count))
        }

        for i in 0..<stride {
            let p0 = sampleValues[offset0 + i + stride]
            let m0 = sampleValues[offset0 + i + stride2] * td
            let p1 = sampleValues[offset1 + i + stride]
            let m1 = sampleValues[offset1 + i] * td
            resultBuffer[i] = s0 * p0 + s1 * m0 + s2 * p1 + s3 * m1
        }

        if normalizeResult {
            var quaternion = Quaternion()
            quaternion.fromArray(resultBuffer)
            quaternion.normalize()
            let normalized = quaternion.toArray()
            for i in 0..<stride {
                resultBuffer[i] = normalized[i]
            }
        }
        return resultBuffer
    }
}
