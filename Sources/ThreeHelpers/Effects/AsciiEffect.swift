import CoreGraphics
import Foundation
import ThreeCore
import ThreeMath
import ThreeObjects
import ThreeRenderMetal

/// Renders a scene into a character-cell ASCII frame.
///
/// ```js
/// const effect = new AsciiEffect( renderer, ' .:-=+*#%@' );
/// effect.render( scene, camera );
/// ```
///
/// ```swift
/// let effect = AsciiEffect(renderer: renderer)
/// effect.render(scene: scene, camera: camera)
/// let frame = effect.lastFrame
/// ```
@MainActor
public final class AsciiEffect {
    /// ASCII rendering options.
    public struct Options: Sendable {
        public var resolution: CGFloat = 0.15
        public var scale: CGFloat = 1
        public var color: Bool = false
        public var alpha: Bool = false
        public var block: Bool = false
        public var invert: Bool = false
        public var strResolution: String = "low"
        public init() {}
    }

    public let renderer: MetalRenderer
    public let charSet: String
    public let options: Options
    public private(set) var lastFrame: String = ""
    public private(set) var width: Int = 0
    public private(set) var height: Int = 0
    private var target: MetalRenderTarget?

    public init(renderer: MetalRenderer, charSet: String = " .:-=+*#%@", options: Options = Options()) {
        self.renderer = renderer
        self.charSet = charSet.isEmpty ? " " : charSet
        self.options = options
    }

    /// Resizes the renderer and target frame.
    public func setSize(_ width: Int, _ height: Int) {
        self.width = max(1, width)
        self.height = max(1, height)
        renderer.setSize(width: self.width, height: self.height)
        target = try? MetalRenderTarget(width: self.width, height: self.height)
    }

    /// Renders the scene and converts the frame into ASCII characters.
    public func render(scene: Scene, camera: Camera) {
        if target == nil {
            setSize(width > 0 ? width : 64, height > 0 ? height : 64)
        }
        guard let target else { return }
        let previousTarget = renderer.renderTarget
        renderer.setRenderTarget(target)
        renderer.render(scene, camera)
        renderer.setRenderTarget(previousTarget)
        guard let readback = try? renderer.readRenderTargetPixels(target) else { return }
        let pixels = readback.pixels
        let columns = max(
            1,
            Int((CGFloat(readback.width) * options.resolution / max(options.scale, 0.001)).rounded()),
        )
        let rows = max(
            1,
            Int((CGFloat(readback.height) * options.resolution * 0.5 / max(options.scale, 0.001)).rounded()),
        )
        let characters = Array(charSet)
        var output = ""
        output.reserveCapacity(columns * rows + rows)
        let cellWidth = CGFloat(readback.width) / CGFloat(columns)
        let cellHeight = CGFloat(readback.height) / CGFloat(rows)
        for row in 0..<rows {
            for column in 0..<columns {
                let x = min(readback.width - 1, max(0, Int((CGFloat(column) + 0.5) * cellWidth)))
                let y = min(readback.height - 1, max(0, Int((CGFloat(row) + 0.5) * cellHeight)))
                let index = (y * readback.width + x) * 4
                if index + 2 < pixels.count {
                    let luminance =
                        (0.2126 * CGFloat(pixels[index]) + 0.7152 * CGFloat(pixels[index + 1]) + 0.0722
                            * CGFloat(pixels[index + 2])) / 255
                    let normalized = options.invert ? 1 - luminance : luminance
                    let charIndex = min(characters.count - 1, max(0, Int(normalized * CGFloat(characters.count - 1))))
                    output.append(characters[charIndex])
                }
            }
            output.append("\n")
        }
        lastFrame = output
    }

    /// Releases the internal render target.
    public func dispose() {
        target?.texture.dispose()
        target = nil
        lastFrame = ""
    }
}
