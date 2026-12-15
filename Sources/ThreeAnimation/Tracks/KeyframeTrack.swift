import CoreGraphics
import ThreeMath

enum KeyframeTrackStorage {
    case floats([CGFloat])
    case bools([Bool])
    case strings([String])
}

/// A timed sequence of keyframes that animates a property of an object.
///
/// ```js
/// const track = new THREE.KeyframeTrack( '.rotation[x]', [ 0, 1 ], [ 0, 360 ] );
/// ```
///
/// ```swift
/// let track = KeyframeTrack(".rotation[x]", [0, 1], [0, 360])
/// ```
@MainActor
open class KeyframeTrack {
    /// The track name, an object path understood by `PropertyBinding`.
    public var name: String

    /// The keyframe times in seconds.
    public var times: [CGFloat]

    /// The keyframe values.
    public var settings: KeyframeTrackSettings?

    /// The value type name, matching Three.js `ValueTypeName`.
    open var ValueTypeName: String {
        ""
    }

    /// Swift-style accessor for `ValueTypeName`.
    public var valueTypeName: String {
        ValueTypeName
    }

    /// Whether this track stores GLTF cubic spline values with tangents.
    open var isCubicSplineTrack: Bool { false }

    /// The default interpolation mode of this track.
    public class var DefaultInterpolation: InterpolationMode {
        .linear
    }

    /// Instance accessor for the default interpolation mode.
    public var defaultInterpolation: InterpolationMode {
        Self.DefaultInterpolation
    }

    /// Instance accessor for `DefaultInterpolation`.
    public var DefaultInterpolation: InterpolationMode {
        Self.DefaultInterpolation
    }

    /// Interpolation modes supported by this track type.
    open class var supportedInterpolations: [InterpolationMode] {
        [.discrete, .linear, .smooth, .bezier]
    }

    var _values: KeyframeTrackStorage

    private var interpolationMode: InterpolationMode?

    /// Creates a keyframe track with numeric values.
    public init(
        _ name: String,
        _ times: [CGFloat],
        _ values: [CGFloat],
        _ interpolation: InterpolationMode? = nil,
    ) {
        precondition(!times.isEmpty, "THREE.KeyframeTrack: no keyframes in track named \(name)")
        self.name = name
        self.times = times
        self._values = .floats(values)
        self.settings = nil
        self.interpolationMode = nil
        setInterpolation(interpolation ?? Self.DefaultInterpolation)
    }

    init(
        name: String,
        times: [CGFloat],
        storage: KeyframeTrackStorage,
        interpolation: InterpolationMode?,
    ) {
        precondition(!times.isEmpty, "THREE.KeyframeTrack: no keyframes in track named \(name)")
        self.name = name
        self.times = times
        self._values = storage
        self.settings = nil
        self.interpolationMode = nil
        setInterpolation(interpolation ?? Self.DefaultInterpolation)
    }

    public required init() {
        self.name = ""
        self.times = []
        self._values = .floats([])
        self.settings = nil
        self.interpolationMode = nil
    }

    /// Serializes the given track into a JSON-compatible dictionary.
    public static func toJSON(_ track: KeyframeTrack) -> [String: Any] {
        track.toJSON()
    }

    /// Serializes this track into a JSON-compatible dictionary.
    public func toJSON() -> [String: Any] {
        var json: [String: Any] = [
            "name": name,
            "times": times,
            "values": jsonValues,
        ]

        let interpolation = getInterpolation()
        if interpolation != Self.DefaultInterpolation {
            json["interpolation"] = interpolation.rawValue
        }

        if AnimationUtils.hasTangents(settings) {
            json["settings"] = [
                "inTangents": settings?.inTangents ?? [],
                "outTangents": settings?.outTangents ?? [],
            ]
        }

        json["type"] = ValueTypeName
        return json
    }

    private var jsonValues: Any {
        switch _values {
        case .floats(let values):
            return values
        case .bools(let values):
            return values
        case .strings(let values):
            return values
        }
    }

    /// Creates a discrete interpolant for this track.
    open func createInterpolant(_ result: [CGFloat]? = nil) -> any Interpolant {
        let values = numericValues
        let stride = getValueSize()
        switch getInterpolation() {
        case .discrete:
            return DiscreteInterpolant(times, values, stride, result)
        case .linear:
            return makeLinearInterpolant(times, values, stride, result)
        case .smooth:
            return CubicInterpolant(times, values, stride, result)
        case .bezier:
            let settings = self.settings
            return BezierInterpolant(
                times,
                values,
                stride,
                result,
                inTangents: settings?.inTangents,
                outTangents: settings?.outTangents,
            )
        }
    }

    func makeLinearInterpolant(
        _ times: [CGFloat],
        _ values: [CGFloat],
        _ stride: Int,
        _ result: [CGFloat]?,
    ) -> any Interpolant {
        LinearInterpolant(times, values, stride, result)
    }

    var numericValues: [CGFloat] {
        switch _values {
        case .floats(let values):
            return values
        case .bools(let values):
            return values.map { $0 ? 1 : 0 }
        case .strings(let values):
            return Array(repeating: 0, count: values.count)
        }
    }

    var floatValuesSnapshot: [CGFloat]? {
        if case .floats(let values) = _values { return values }
        return nil
    }

    func replaceFloatValues(_ values: [CGFloat]) {
        _values = .floats(values)
    }

    /// Defines the interpolation mode for this track.
    @discardableResult
    public func setInterpolation(_ interpolation: InterpolationMode) -> Self {
        if Self.supportedInterpolations.contains(interpolation) {
            interpolationMode = interpolation
        } else if interpolationMode == nil {
            interpolationMode = Self.DefaultInterpolation
        }
        return self
    }

    /// Returns the current interpolation mode.
    public func getInterpolation() -> InterpolationMode {
        interpolationMode ?? Self.DefaultInterpolation
    }

    /// Returns the number of values per keyframe.
    public func getValueSize() -> Int {
        guard !times.isEmpty else { return 0 }
        return valueCount / times.count
    }

    private var valueCount: Int {
        switch _values {
        case .floats(let values):
            return values.count
        case .bools(let values):
            return values.count
        case .strings(let values):
            return values.count
        }
    }

    /// Moves all keyframes by the given time offset.
    @discardableResult
    public func shift(_ timeOffset: CGFloat) -> Self {
        guard timeOffset != 0 else { return self }
        for index in times.indices {
            times[index] += timeOffset
        }
        if let settings {
            var inTangents = settings.inTangents
            var outTangents = settings.outTangents
            if var tangents = inTangents {
                var index = 0
                while index < tangents.count {
                    tangents[index] += timeOffset
                    index += 2
                }
                inTangents = tangents
            }
            if var tangents = outTangents {
                var index = 0
                while index < tangents.count {
                    tangents[index] += timeOffset
                    index += 2
                }
                outTangents = tangents
            }
            self.settings = KeyframeTrackSettings(inTangents: inTangents, outTangents: outTangents)
        }
        return self
    }

    /// Scales all keyframe times by the given factor.
    @discardableResult
    public func scale(_ timeScale: CGFloat) -> Self {
        guard timeScale != 1 else { return self }
        for index in times.indices {
            times[index] *= timeScale
        }
        if let settings {
            var inTangents = settings.inTangents
            var outTangents = settings.outTangents
            if var tangents = inTangents {
                var index = 0
                while index < tangents.count {
                    tangents[index] *= timeScale
                    index += 2
                }
                inTangents = tangents
            }
            if var tangents = outTangents {
                var index = 0
                while index < tangents.count {
                    tangents[index] *= timeScale
                    index += 2
                }
                outTangents = tangents
            }
            self.settings = KeyframeTrackSettings(inTangents: inTangents, outTangents: outTangents)
        }
        return self
    }

    /// Removes keyframes outside the given time range.
    @discardableResult
    public func trim(_ startTime: CGFloat, _ endTime: CGFloat) -> Self {
        let nKeys = times.count
        guard nKeys > 0 else { return self }

        var from = 0
        var to = nKeys - 1

        while from != nKeys && times[from] < startTime {
            from += 1
        }
        while to != -1 && times[to] > endTime {
            to -= 1
        }
        to += 1

        guard from != 0 || to != nKeys else { return self }

        if from >= to {
            to = max(to, 1)
            from = to - 1
        }

        let stride = getValueSize()
        let newTimes = Array(times[from..<to])
        switch _values {
        case .floats(let values):
            _values = .floats(Array(values[(from * stride)..<(to * stride)]))
        case .bools(let values):
            _values = .bools(Array(values[(from * stride)..<(to * stride)]))
        case .strings(let values):
            _values = .strings(Array(values[(from * stride)..<(to * stride)]))
        }
        times = newTimes
        return self
    }

    /// Returns `true` when the keyframe values and times are valid.
    public func validate() -> Bool {
        var valid = true

        let size = getValueSize()
        if CGFloat(size) - CGFloat(size).rounded(.down) != 0 {
            valid = false
        }

        let nKeys = times.count
        if nKeys == 0 {
            valid = false
        }

        var previousTime: CGFloat?
        for index in 0..<nKeys {
            let currentTime = times[index]
            if currentTime.isNaN {
                valid = false
                break
            }
            if let previousTime, previousTime > currentTime {
                valid = false
                break
            }
            previousTime = currentTime
        }

        if case .floats(let values) = _values {
            for value in values where value.isNaN {
                valid = false
                break
            }
        }

        return valid
    }

    /// Removes redundant sequential keyframes.
    @discardableResult
    public func optimize() -> Self {
        let stride = getValueSize()
        let smooth = getInterpolation() == .smooth
        switch _values {
        case .floats(let values):
            let result = optimizedArrays(times, values, stride: stride, smooth: smooth)
            times = result.0
            _values = .floats(result.1)
        case .bools(let values):
            let result = optimizedArrays(times, values, stride: stride, smooth: smooth)
            times = result.0
            _values = .bools(result.1)
        case .strings(let values):
            let result = optimizedArrays(times, values, stride: stride, smooth: smooth)
            times = result.0
            _values = .strings(result.1)
        }
        return self
    }

    /// Returns a new track with copied values from this instance.
    open func clone() -> Self {
        let copy = type(of: self).init()
        copy.name = name
        copy.times = times
        copy._values = _values
        if let settings {
            copy.settings = KeyframeTrackSettings(
                inTangents: settings.inTangents,
                outTangents: settings.outTangents,
            )
        }
        copy.interpolationMode = interpolationMode
        return copy
    }

    func sliceFrames(_ startFrame: CGFloat, _ endFrame: CGFloat, _ fps: CGFloat) -> Bool {
        let stride = getValueSize()
        var newTimes: [CGFloat] = []
        var selectedIndices: [Int] = []

        for index in times.indices {
            let frame = times[index] * fps
            if frame < startFrame || frame >= endFrame {
                continue
            }
            newTimes.append(times[index])
            selectedIndices.append(index)
        }

        guard !newTimes.isEmpty else { return false }

        switch _values {
        case .floats(let values):
            var newValues: [CGFloat] = []
            for index in selectedIndices {
                newValues.append(contentsOf: values[(index * stride)..<((index + 1) * stride)])
            }
            _values = .floats(newValues)
        case .bools(let values):
            var newValues: [Bool] = []
            for index in selectedIndices {
                newValues.append(contentsOf: values[(index * stride)..<((index + 1) * stride)])
            }
            _values = .bools(newValues)
        case .strings(let values):
            var newValues: [String] = []
            for index in selectedIndices {
                newValues.append(contentsOf: values[(index * stride)..<((index + 1) * stride)])
            }
            _values = .strings(newValues)
        }
        times = newTimes
        return true
    }
}

private func optimizedArrays<T: Equatable>(
    _ inputTimes: [CGFloat],
    _ inputValues: [T],
    stride: Int,
    smooth: Bool,
) -> ([CGFloat], [T]) {
    let lastIndex = inputTimes.count - 1
    guard lastIndex > 0 else { return (inputTimes, inputValues) }

    var times = inputTimes
    var values = inputValues
    var writeIndex = 1

    if lastIndex > 1 {
        for index in 1..<lastIndex {
            var keep = false
            let time = times[index]
            let timeNext = times[index + 1]

            if time != timeNext && (index != 1 || time != times[0]) {
                if !smooth {
                    let offset = index * stride
                    let offsetP = offset - stride
                    let offsetN = offset + stride
                    for component in 0..<stride {
                        let value = values[offset + component]
                        if value != values[offsetP + component] || value != values[offsetN + component] {
                            keep = true
                            break
                        }
                    }
                } else {
                    keep = true
                }
            }

            if keep {
                if index != writeIndex {
                    times[writeIndex] = times[index]
                    let readOffset = index * stride
                    let writeOffset = writeIndex * stride
                    for component in 0..<stride {
                        values[writeOffset + component] = values[readOffset + component]
                    }
                }
                writeIndex += 1
            }
        }
    }

    times[writeIndex] = times[lastIndex]
    let readOffset = lastIndex * stride
    let writeOffset = writeIndex * stride
    for component in 0..<stride {
        values[writeOffset + component] = values[readOffset + component]
    }
    writeIndex += 1

    if writeIndex != times.count {
        return (
            Array(times[0..<writeIndex]),
            Array(values[0..<(writeIndex * stride)]),
        )
    }
    return (times, values)
}
