import CoreGraphics
import Foundation
import ThreeAnimation
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeObjects

/// Visualizes the motion path of an animated object from position keyframes.
///
/// ```js
/// const helper = new AnimationPathHelper( model, clip, object );
/// scene.add( helper );
/// ```
///
/// ```swift
/// let helper = AnimationPathHelper(root: model, clip: clip, object: object)
/// scene.add(helper)
/// ```
@MainActor
public final class AnimationPathHelper: Object3D {
    @ThreeMemberwiseInit
    public struct Options {
        @ThreeInit(default: Color(0x00ff00))
        public var color: Color
        @ThreeInit(default: Color(0xff0000))
        public var markerColor: Color
        @ThreeInit(default: 100)
        public var divisions: Int
        @ThreeInit(default: true)
        public var showMarkers: Bool
        @ThreeInit(default: 5)
        public var markerSize: CGFloat
    }

    public let isAnimationPathHelper = true
    public let root: Object3D
    public let clip: AnimationClip
    public let object: Object3D
    public var divisions: Int
    public private(set) var line: Line!
    public private(set) var points: Points?
    private var track: KeyframeTrack?
    private var lineMaterial = LineBasicMaterial()
    private var pointsMaterial = PointsMaterial()

    public required init() {
        fatalError("Use init(root:clip:object:options:)")
    }

    public init(root: Object3D, clip: AnimationClip, object: Object3D, options: Options = Options()) {
        self.root = root
        self.clip = clip
        self.object = object
        self.divisions = options.divisions
        super.init()
        type = "AnimationPathHelper"
        track = findTrack(for: object)
        guard track != nil else {
            warn("AnimationPathHelper: No position track found for object \(object.name)")
            return
        }
        lineMaterial.color.copy(options.color)
        lineMaterial.toneMapped = false
        line = Line(BufferGeometry(), lineMaterial)
        add(line)
        if options.showMarkers {
            pointsMaterial.color.copy(options.markerColor)
            pointsMaterial.size = options.markerSize
            pointsMaterial.sizeAttenuation = false
            pointsMaterial.toneMapped = false
            let markers = Points(BufferGeometry(), pointsMaterial)
            points = markers
            add(markers)
        }
        matrixAutoUpdate = false
        updateGeometry()
    }

    private func findTrack(for object: Object3D) -> KeyframeTrack? {
        let targetName = "\(object.uuid).position"
        for track in clip.tracks where track.name == targetName && track.getValueSize() == 3 {
            return track
        }
        return nil
    }

    private func sampleTrack() -> [CGFloat] {
        guard let track else { return [] }
        var interpolant = track.createInterpolant()
        var positions: [CGFloat] = []
        positions.reserveCapacity((divisions + 1) * 3)
        for index in 0...divisions {
            let t = CGFloat(index) / CGFloat(max(1, divisions)) * clip.duration
            let result = interpolant.evaluate(t)
            positions.append(result.count > 0 ? result[0] : 0)
            positions.append(result.count > 1 ? result[1] : 0)
            positions.append(result.count > 2 ? result[2] : 0)
        }
        return positions
    }

    private func updateGeometry() {
        guard let track else { return }
        line.geometry.setAttribute("position", Float32BufferAttribute(sampleTrack(), 3))
        line.geometry.computeBoundingSphere()
        if let points {
            var interpolant = track.createInterpolant()
            var markers: [CGFloat] = []
            for time in track.times {
                let result = interpolant.evaluate(time)
                markers.append(result.count > 0 ? result[0] : 0)
                markers.append(result.count > 1 ? result[1] : 0)
                markers.append(result.count > 2 ? result[2] : 0)
            }
            points.geometry.setAttribute("position", Float32BufferAttribute(markers, 3))
            points.geometry.computeBoundingSphere()
        }
    }

    public override func updateMatrixWorld(_ force: Bool = false) {
        if let parent = object.parent {
            parent.updateWorldMatrix(true, false)
            matrix.copy(parent.matrixWorld)
        } else {
            matrix.identity()
        }
        matrixWorld.copy(matrix)
        for child in children {
            child.updateMatrixWorld(force)
        }
    }

    public func setColor(_ color: Color) {
        lineMaterial.color.copy(color)
    }

    public func setMarkerColor(_ color: Color) {
        pointsMaterial.color.copy(color)
    }

    public override func dispose() {
        line?.geometry.dispose()
        lineMaterial.dispose()
        points?.geometry.dispose()
        pointsMaterial.dispose()
    }
}
