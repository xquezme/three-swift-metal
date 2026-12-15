import Foundation

/// A snapshot of frame timing statistics collected by a render host.
public struct MetalFrameMetrics: Sendable, Equatable {
    /// The number of recorded frames.
    public let frameCount: Int
    /// The average interval between frames in seconds, or zero when fewer than two frames exist.
    public let averageFrameTime: TimeInterval
    /// The shortest recorded frame interval in seconds.
    public let minimumFrameTime: TimeInterval
    /// The longest recorded frame interval in seconds.
    public let maximumFrameTime: TimeInterval
    /// The estimated frames per second from the average interval, or zero when unavailable.
    public var framesPerSecond: Double {
        averageFrameTime > 0 ? 1.0 / averageFrameTime : 0
    }
}

/// An actor that accumulates frame timestamps and publishes frame timing snapshots.
///
/// The render host records timestamps from the main actor and awaits snapshots from anywhere
/// without sharing mutable timing state across isolation domains.
public actor MetalFrameMetricsRecorder {
    private var timestamps: [TimeInterval] = []
    private let capacity: Int

    /// Creates a recorder retaining up to `capacity` recent frame timestamps.
    public init(capacity: Int = 240) {
        self.capacity = max(2, capacity)
    }

    /// Records a frame timestamp in seconds.
    public func record(_ timestamp: TimeInterval) {
        timestamps.append(timestamp)
        if timestamps.count > capacity {
            timestamps.removeFirst(timestamps.count - capacity)
        }
    }

    /// Returns timing statistics for the retained frame timestamps.
    public func snapshot() -> MetalFrameMetrics {
        guard timestamps.count >= 2 else {
            return MetalFrameMetrics(
                frameCount: timestamps.count,
                averageFrameTime: 0,
                minimumFrameTime: 0,
                maximumFrameTime: 0,
            )
        }
        var minimum = TimeInterval.greatestFiniteMagnitude
        var maximum = TimeInterval.zero
        var total = TimeInterval.zero
        for index in 1..<timestamps.count {
            let delta = max(0, timestamps[index] - timestamps[index - 1])
            minimum = min(minimum, delta)
            maximum = max(maximum, delta)
            total += delta
        }
        let intervals = timestamps.count - 1
        return MetalFrameMetrics(
            frameCount: timestamps.count,
            averageFrameTime: intervals > 0 ? total / Double(intervals) : 0,
            minimumFrameTime: minimum.isFinite ? minimum : 0,
            maximumFrameTime: maximum,
        )
    }

    /// Discards all recorded timestamps.
    public func reset() {
        timestamps.removeAll()
    }
}
