import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWLDrawConditionalLineMaterial)
@MainActor
public final class TSWLDrawConditionalLineMaterial: NSObject {
    let material = LDrawConditionalLineMaterial()
    public override init() { super.init() }
    @objc(initWithColor:opacity:) public init(color: TSWColor, opacity: CGFloat) {
        material.color = color.value
        material.opacity = opacity
        super.init()
    }
    @objc public var isLDrawConditionalLineMaterial: Bool { material.isLDrawConditionalLineMaterial }
    @objc public var type: String { material.type }
    @objc public var color: TSWColor {
        get { TSWColor(value: material.color) }
        set { material.color = newValue.value }
    }
    @objc public var opacity: CGFloat {
        get { material.opacity }
        set { material.opacity = newValue }
    }
    @objc public var vertexShader: String { material.vertexShader }
    @objc public var fragmentShader: String { material.fragmentShader }
}
