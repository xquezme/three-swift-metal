import CoreGraphics
import ThreeMath

/// A buffered scene graph property that supports weighted accumulation.
///
/// ```js
/// const mixer = new THREE.PropertyMixer( binding, 'vector', 3 );
/// ```
///
/// ```swift
/// let mixer = PropertyMixer(binding, "vector", 3)
/// ```
@MainActor
public final class PropertyMixer {
    /// The property binding.
    public let binding: any PropertyBindingTarget

    /// The number of values per keyframe.
    public let valueSize: Int

    /// The working buffer.
    public var buffer: [CGFloat]

    /// Accumulated weight of the binding.
    public var cumulativeWeight: CGFloat = 0

    /// Accumulated additive weight of the binding.
    public var cumulativeWeightAdditive: CGFloat = 0

    /// Number of active keyframe tracks using this mixer.
    public var useCount: Int = 0

    /// Number of keyframe tracks referencing this mixer.
    public var referenceCount: Int = 0

    /// The keyframe track type name used for mixing.
    public let ValueTypeName: String

    var _cacheIndex: Int?

    private enum MixMode {
        case lerp
        case quaternion
        case select
    }

    private enum IdentityMode {
        case numeric
        case quaternion
        case other
    }

    private let mixMode: MixMode
    private let identityMode: IdentityMode
    private let originalIndex = 3
    private let addIndex = 4
    private let workIndex: Int

    /// Creates a new property mixer.
    public init(_ binding: any PropertyBindingTarget, _ typeName: String, _ valueSize: Int) {
        self.binding = binding
        self.valueSize = valueSize
        self.ValueTypeName = typeName

        switch typeName {
        case "quaternion":
            mixMode = .quaternion
            identityMode = .quaternion
            workIndex = 5
            buffer = Array(repeating: 0, count: valueSize * 6)
        case "string", "bool":
            mixMode = .select
            identityMode = .other
            workIndex = 0
            buffer = Array(repeating: 0, count: valueSize * 5)
        default:
            mixMode = .lerp
            identityMode = .numeric
            workIndex = 0
            buffer = Array(repeating: 0, count: valueSize * 5)
        }
    }

    /// Creates a new property mixer with labeled arguments.
    public convenience init(
        binding: any PropertyBindingTarget,
        typeName: String,
        valueSize: Int,
    ) {
        self.init(binding, typeName, valueSize)
    }

    /// Copies incoming interpolated values into the incoming region of the buffer.
    func setIncoming(_ values: [CGFloat]) {
        if buffer.count < valueSize {
            buffer.ensureSize(valueSize)
        }
        for index in 0..<valueSize {
            if index < values.count {
                buffer[index] = values[index]
            } else {
                buffer[index] = 0
            }
        }
    }

    /// Accumulates incoming values into an accumulation region.
    public func accumulate(_ accuIndex: Int, _ weight: CGFloat) {
        var buffer = self.buffer
        let stride = valueSize
        let offset = accuIndex * stride + stride

        var currentWeight = cumulativeWeight
        if currentWeight == 0 {
            for index in 0..<stride {
                buffer[offset + index] = buffer[index]
            }
            currentWeight = weight
        } else {
            currentWeight += weight
            let mix = weight / currentWeight
            mixBufferRegion(&buffer, offset, 0, mix, stride)
        }

        cumulativeWeight = currentWeight
        self.buffer = buffer
    }

    /// Accumulates incoming values into the additive region.
    public func accumulateAdditive(_ weight: CGFloat) {
        var buffer = self.buffer
        let stride = valueSize
        let offset = stride * addIndex

        if cumulativeWeightAdditive == 0 {
            setIdentity(&buffer)
        }

        mixBufferRegionAdditive(&buffer, offset, 0, weight, stride)
        cumulativeWeightAdditive += weight
        self.buffer = buffer
    }

    /// Applies the accumulated state to the bound property when the accumulators differ.
    public func apply(_ accuIndex: Int) {
        var buffer = self.buffer
        let stride = valueSize
        let offset = accuIndex * stride + stride
        let weight = cumulativeWeight
        let weightAdditive = cumulativeWeightAdditive
        let binding = self.binding

        cumulativeWeight = 0
        cumulativeWeightAdditive = 0

        if weight < 1 {
            let originalValueOffset = stride * originalIndex
            mixBufferRegion(&buffer, offset, originalValueOffset, 1 - weight, stride)
        }

        if weightAdditive > 0 {
            mixBufferRegionAdditive(&buffer, offset, addIndex * stride, 1, stride)
        }

        var changed = false
        for index in stride..<(stride + stride) where buffer[index] != buffer[index + stride] {
            changed = true
            break
        }

        if changed {
            binding.setValue(buffer, offset)
        }

        self.buffer = buffer
    }

    /// Stores the original property state into the buffer.
    public func saveOriginalState() {
        var buffer = self.buffer
        let stride = valueSize
        let originalValueOffset = stride * originalIndex
        binding.getValue(&buffer, originalValueOffset)

        for index in stride..<originalValueOffset {
            buffer[index] = buffer[originalValueOffset + (index % stride)]
        }

        setIdentity(&buffer)
        cumulativeWeight = 0
        cumulativeWeightAdditive = 0
        self.buffer = buffer
    }

    /// Restores the original property state.
    public func restoreOriginalState() {
        let originalValueOffset = valueSize * originalIndex
        binding.setValue(buffer, originalValueOffset)
    }

    private func mixBufferRegion(
        _ buffer: inout [CGFloat],
        _ dstOffset: Int,
        _ srcOffset: Int,
        _ t: CGFloat,
        _ stride: Int,
    ) {
        switch mixMode {
        case .lerp:
            let s = 1 - t
            for index in 0..<stride {
                let target = dstOffset + index
                buffer[target] = buffer[target] * s + buffer[srcOffset + index] * t
            }
        case .quaternion:
            let source = buffer
            Quaternion.slerpFlat(&buffer, dstOffset, source, dstOffset, source, srcOffset, t)
        case .select:
            if t >= 0.5 {
                for index in 0..<stride {
                    buffer[dstOffset + index] = buffer[srcOffset + index]
                }
            }
        }
    }

    private func mixBufferRegionAdditive(
        _ buffer: inout [CGFloat],
        _ dstOffset: Int,
        _ srcOffset: Int,
        _ t: CGFloat,
        _ stride: Int,
    ) {
        switch mixMode {
        case .lerp:
            for index in 0..<stride {
                let target = dstOffset + index
                buffer[target] += buffer[srcOffset + index] * t
            }
        case .quaternion:
            let workOffset = workIndex * stride
            let source = buffer
            var destination = buffer
            Quaternion.multiplyQuaternionsFlat(
                &destination,
                workOffset,
                source,
                dstOffset,
                source,
                srcOffset,
            )
            var result = destination
            Quaternion.slerpFlat(
                &result,
                dstOffset,
                destination,
                dstOffset,
                destination,
                workOffset,
                t,
            )
            buffer = result
        case .select:
            if t >= 0.5 {
                for index in 0..<stride {
                    buffer[dstOffset + index] = buffer[srcOffset + index]
                }
            }
        }
    }

    private func setIdentity(_ buffer: inout [CGFloat]) {
        let stride = valueSize
        switch identityMode {
        case .numeric:
            let start = addIndex * stride
            for index in start..<(start + stride) {
                buffer[index] = 0
            }
        case .quaternion:
            let start = addIndex * stride
            for index in start..<(start + stride) {
                buffer[index] = 0
            }
            if stride > 3 {
                buffer[start + 3] = 1
            }
        case .other:
            let start = originalIndex * stride
            let target = addIndex * stride
            for index in 0..<stride {
                buffer[target + index] = buffer[start + index]
            }
        }
    }
}
