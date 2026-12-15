import CoreGraphics
import Foundation
import Observation

@MainActor
@Observable
public final class GalleryControls {
    public var orbitYaw: CGFloat = 0
    public var orbitPitch: CGFloat = 0
    public var zoom: CGFloat = 1
    public var timeScale: CGFloat = 1
    public var isPaused = false
    public var exposure: CGFloat = 1
    public var autoRotate = true
    public var metalness: CGFloat = 1.0
    public var roughness: CGFloat = 0.0
    public var spotIntensity: CGFloat = 100
    public var spotDistance: CGFloat = 0
    public var spotAngle: CGFloat = CGFloat.pi / 6
    public var spotPenumbra: CGFloat = 1
    public var spotDecay: CGFloat = 2
    public var spotFocus: CGFloat = 1
    public var spotShadowIntensity: CGFloat = 1
    public var spotUseMap = true
    public var bloomThreshold: CGFloat = 0.0
    public var bloomStrength: CGFloat = 1.0
    public var bloomRadius: CGFloat = 0.5
    public var showFrameMetrics = false
    public var frameMetricsText = ""
    public var captureActive = false
    public var rayTracingAvailable = false
    public var statusMessage = ""

    public init() {}

    public func resetCamera() {
        orbitYaw = 0
        orbitPitch = 0
        zoom = 1
    }
}
