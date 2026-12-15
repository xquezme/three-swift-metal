import CoreGraphics
import Foundation
import ThreeCore
import ThreeCurves
import ThreeGeometries
import ThreeMacros

/// Generates text geometry from a typeface.
///
/// ```js
/// const geometry = new TextGeometry( 'Hello three.js!', { font, size: 80, depth: 5, curveSegments: 12 } );
/// ```
///
/// ```swift
/// let geometry = TextGeometry("Hello three.js!", options: .init(font: font, size: 80, depth: 5, curveSegments: 12))
/// ```
@MainActor
public final class TextGeometry: ExtrudeGeometry {
    @ThreeMemberwiseInit
    public struct Options {
        @ThreeInit(default: nil)
        public var font: Font?
        @ThreeInit(default: 100)
        public var size: CGFloat
        @ThreeInit(default: 50)
        public var depth: CGFloat
        @ThreeInit(default: 12)
        public var curveSegments: CGFloat
        @ThreeInit(default: 1)
        public var steps: CGFloat
        @ThreeInit(default: false)
        public var bevelEnabled: Bool
        @ThreeInit(default: 10)
        public var bevelThickness: CGFloat
        @ThreeInit(default: 8)
        public var bevelSize: CGFloat
        @ThreeInit(default: 0)
        public var bevelOffset: CGFloat
        @ThreeInit(default: 3)
        public var bevelSegments: CGFloat
        @ThreeInit(default: "ltr")
        public var direction: String
    }

    public init(_ text: String, options: Options = Options()) {
        if let font = options.font {
            let shapes = font.generateShapes(text, size: options.size, direction: options.direction)
            super.init(
                shapes,
                ExtrudeGeometry.Options(
                    curveSegments: options.curveSegments,
                    steps: options.steps,
                    depth: options.depth,
                    bevelEnabled: options.bevelEnabled,
                    bevelThickness: options.bevelThickness,
                    bevelSize: options.bevelSize,
                    bevelOffset: options.bevelOffset,
                    bevelSegments: options.bevelSegments,
                ),
            )
        } else {
            super.init(nil, ExtrudeGeometry.Options())
        }
        type = "TextGeometry"
    }
}
