import Foundation
import ThreeMacros

@ThreeMemberwiseInit
public struct SnapshotTolerance: Sendable, Equatable {
    @ThreeInit(default: 2)
    public var maxChannelDelta: UInt8
    @ThreeInit(default: 0.005)
    public var maxMismatchedPixelFraction: Double
    @ThreeInit(default: 0.002)
    public var maxMeanAbsoluteError: Double
}
