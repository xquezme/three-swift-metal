import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWTexture)
@MainActor
public class TSWTexture: NSObject {
    let texture: Texture
    public override init() {
        texture = Texture()
        super.init()
    }
    init(texture: Texture) {
        self.texture = texture
        super.init()
    }
    @objc public var uuid: String { texture.uuid }
    @objc public var name: String {
        get { texture.name }
        set { texture.name = newValue }
    }
    @objc public var width: Int { texture.width }
    @objc public var height: Int { texture.height }
    @objc public var depth: Int { texture.depth }
    @objc public var flipY: Bool {
        get { texture.flipY }
        set { texture.flipY = newValue }
    }
    @objc public var generateMipmaps: Bool {
        get { texture.generateMipmaps }
        set { texture.generateMipmaps = newValue }
    }
    @objc public var premultiplyAlpha: Bool {
        get { texture.premultiplyAlpha }
        set { texture.premultiplyAlpha = newValue }
    }
    @objc public var anisotropy: Int {
        get { texture.anisotropy }
        set { texture.anisotropy = newValue }
    }
    @objc public var offsetX: CGFloat {
        get { texture.offset.x }
        set { texture.offset.x = newValue }
    }
    @objc public var offsetY: CGFloat {
        get { texture.offset.y }
        set { texture.offset.y = newValue }
    }
    @objc public var repeatX: CGFloat {
        get { texture.repeat.x }
        set { texture.repeat.x = newValue }
    }
    @objc public var repeatY: CGFloat {
        get { texture.repeat.y }
        set { texture.repeat.y = newValue }
    }
    @objc public var rotation: CGFloat {
        get { texture.rotation }
        set { texture.rotation = newValue }
    }
    @objc public var wrapS: Int {
        get { texture.wrapS.rawValue }
        set { texture.wrapS = TextureWrapping(rawValue: newValue) ?? ClampToEdgeWrapping }
    }
    @objc public var wrapT: Int {
        get { texture.wrapT.rawValue }
        set { texture.wrapT = TextureWrapping(rawValue: newValue) ?? ClampToEdgeWrapping }
    }
    @objc public var magFilter: Int {
        get { texture.magFilter.rawValue }
        set { texture.magFilter = TextureFilter(rawValue: newValue) ?? LinearFilter }
    }
    @objc public var minFilter: Int {
        get { texture.minFilter.rawValue }
        set { texture.minFilter = TextureFilter(rawValue: newValue) ?? LinearMipmapLinearFilter }
    }
    @objc public func markNeedsUpdate() { texture.needsUpdate = true }
    @objc public func dispose() { texture.dispose() }
}

@objc(TSWDataTexture)
@MainActor
public final class TSWDataTexture: TSWTexture {
    override init(texture: Texture) {
        super.init(texture: texture)
    }

    @objc(initWithWidth:height:)
    public init(width: Int, height: Int) {
        let data = TypedArray([CGFloat](repeating: 0, count: max(1, width * height * 4)), kind: .uint8)
        super.init(texture: DataTexture(data, width, height))
    }
    public override init() {
        super.init(texture: DataTexture())
    }
}

@objc(TSWDepthTexture)
@MainActor
public final class TSWDepthTexture: TSWTexture {
    @objc(initWithWidth:height:)
    public init(width: Int, height: Int) {
        super.init(texture: DepthTexture(width, height))
    }
    public override init() {
        super.init(texture: DepthTexture())
    }
}

@objc(TSWData3DTexture)
@MainActor
public final class TSWData3DTexture: TSWTexture {
    @objc(initWithWidth:height:depth:)
    public init(width: Int, height: Int, depth: Int) {
        let data = TypedArray([CGFloat](repeating: 0, count: max(1, width * height * depth * 4)), kind: .uint8)
        super.init(texture: Data3DTexture(data, width, height, depth))
    }
    public override init() {
        super.init(texture: Data3DTexture())
    }
}

@objc(TSWCanvas)
@MainActor
public final class TSWCanvas: NSObject {
    let canvas: CGContextCanvas
    init(canvas: CGContextCanvas) {
        self.canvas = canvas
        super.init()
    }
    public convenience init(width: Int, height: Int) {
        self.init(canvas: CGContextCanvas(width: width, height: height))
    }
    @objc public var width: Int { canvas.width }
    @objc public var height: Int { canvas.height }
    @objc public func clear() { canvas.clear() }
    @objc(fillRed:green:blue:alpha:)
    public func fill(red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat) {
        canvas.withContext { context in
            context.setFillColor(
                CGColor(red: CGFloat(red), green: CGFloat(green), blue: CGFloat(blue), alpha: CGFloat(alpha))
            )
            context.fill(CGRect(x: 0, y: 0, width: canvas.width, height: canvas.height))
        }
    }
}

@objc(TSWCanvasTexture)
@MainActor
public final class TSWCanvasTexture: TSWTexture {
    @objc(initWithCanvas:)
    public init(canvas: TSWCanvas) {
        super.init(texture: CanvasTexture(canvas.canvas))
    }
}

@objc(TSWFlakesTexture)
@MainActor
public final class TSWFlakesTexture: NSObject {
    let flakes: FlakesTexture
    public init(width: Int, height: Int) {
        flakes = FlakesTexture(width: width, height: height)
        super.init()
    }
    public override convenience init() {
        self.init(width: 512, height: 512)
    }
    @objc public var canvas: TSWCanvas {
        TSWCanvas(canvas: flakes.canvas)
    }
}
