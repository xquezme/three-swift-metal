import CoreGraphics
import Foundation
import ThreeAudio
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeObjects

/// Displays the directional cone of a positional audio source.
///
/// Add the helper as a child of the positional audio object.
///
/// ```js
/// const helper = new PositionalAudioHelper( positionalAudio );
/// positionalAudio.add( helper );
/// ```
///
/// ```swift
/// let helper = PositionalAudioHelper(positionalAudio)
/// positionalAudio.add(helper)
/// ```
@MainActor
@ThreeFlag("isPositionalAudioHelper")
public final class PositionalAudioHelper: Line {
    /// The audio object to visualize.
    public let audio: PositionalAudio
    /// The range of the directional cone.
    public var range: CGFloat
    /// The number of divisions in the inner cone.
    public var divisionsInnerAngle: Int
    /// The number of divisions in each outer cone section.
    public var divisionsOuterAngle: Int

    /// Creates an empty helper for subclass initialization.
    public required init() {
        audio = PositionalAudio(AudioListener())
        range = 1
        divisionsInnerAngle = 16
        divisionsOuterAngle = 2
        let geometry = BufferGeometry()
        geometry.setAttribute("position", BufferAttribute(TypedArray.float32([]), 3))
        let materialInnerAngle = LineBasicMaterial(parameters: .init(color: 0x00ff00))
        let materialOuterAngle = LineBasicMaterial(parameters: .init(color: 0xffff00))
        super.init()
        self.geometry = geometry
        self.material = materialOuterAngle
        self.materialArray = [materialOuterAngle, materialInnerAngle]
        type = "PositionalAudioHelper"
    }

    /// Creates a positional audio helper.
    public init(
        _ audio: PositionalAudio,
        range: CGFloat = 1,
        divisionsInnerAngle: Int = 16,
        divisionsOuterAngle: Int = 2,
    ) {
        self.audio = audio
        self.range = range
        self.divisionsInnerAngle = divisionsInnerAngle
        self.divisionsOuterAngle = divisionsOuterAngle
        let geometry = BufferGeometry()
        let divisions = divisionsInnerAngle + divisionsOuterAngle * 2
        let positions = [CGFloat](repeating: 0, count: (divisions * 3 + 3) * 3)
        geometry.setAttribute("position", BufferAttribute(TypedArray.float32(positions), 3))
        let materialInnerAngle = LineBasicMaterial(parameters: .init(color: 0x00ff00))
        let materialOuterAngle = LineBasicMaterial(parameters: .init(color: 0xffff00))
        super.init()
        self.geometry = geometry
        self.material = materialOuterAngle
        self.materialArray = [materialOuterAngle, materialInnerAngle]
        type = "PositionalAudioHelper"
        update()
    }

    /// Updates the helper geometry from the audio cone angles.
    public func update() {
        let range = self.range
        let divisionsInnerAngle = self.divisionsInnerAngle
        let divisionsOuterAngle = self.divisionsOuterAngle
        let coneInnerAngle = MathUtils.degToRad(audio.coneInnerAngle)
        let coneOuterAngle = MathUtils.degToRad(audio.coneOuterAngle)
        let halfConeInnerAngle = coneInnerAngle / 2
        let halfConeOuterAngle = coneOuterAngle / 2
        var start = 0
        var count = 0
        let geometry = self.geometry
        let positionAttribute = geometry.attributes["position"] as! BufferAttribute
        geometry.clearGroups()

        func generateSegment(_ from: CGFloat, _ to: CGFloat, _ divisions: Int, _ materialIndex: Int) {
            let step = (to - from) / CGFloat(divisions)
            positionAttribute.setXYZ(start, 0, 0, 0)
            count += 1
            var angle = from
            while angle < to {
                let stride = start + count
                let nextAngle = min(angle + step, to)
                positionAttribute.setXYZ(stride, sin(angle) * range, 0, cos(angle) * range)
                positionAttribute.setXYZ(stride + 1, sin(nextAngle) * range, 0, cos(nextAngle) * range)
                positionAttribute.setXYZ(stride + 2, 0, 0, 0)
                count += 3
                angle += step
            }
            geometry.addGroup(start, count, materialIndex)
            start += count
            count = 0
        }

        generateSegment(-halfConeOuterAngle, -halfConeInnerAngle, divisionsOuterAngle, 0)
        generateSegment(-halfConeInnerAngle, halfConeInnerAngle, divisionsInnerAngle, 1)
        generateSegment(halfConeInnerAngle, halfConeOuterAngle, divisionsOuterAngle, 0)
        positionAttribute.needsUpdate = true
        if coneInnerAngle == coneOuterAngle {
            materialArray?[0].visible = false
        }
    }

    /// Releases the geometry and materials.
    public override func dispose() {
        geometry.dispose()
        materialArray?[0].dispose()
        materialArray?[1].dispose()
    }
}
