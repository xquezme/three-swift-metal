import AVFoundation
import CoreGraphics
import CoreVideo
import Foundation
import Metal
import ThreeSwift

// MARK: - ThreeTextures

@objc(TSWImageDimensions)
@MainActor
public final class TSWImageDimensions: NSObject {
    var value: ImageDimensions

    public override init() {
        value = ImageDimensions()
        super.init()
    }

    @objc(initWithWidth:height:depth:)
    public init(width: Int, height: Int, depth: Int) {
        value = ImageDimensions(width: width, height: height, depth: depth)
        super.init()
    }

    init(value: ImageDimensions) {
        self.value = value
        super.init()
    }

    @objc public var width: Int {
        get { value.width }
        set { value.width = newValue }
    }

    @objc public var height: Int {
        get { value.height }
        set { value.height = newValue }
    }

    @objc public var depth: Int {
        get { value.depth }
        set { value.depth = newValue }
    }
}

@objc(TSWCanvas2D)
@MainActor
public final class TSWCanvas2D: NSObject {
    var value: any Canvas2D

    public override init() {
        value = CGContextCanvas()
        super.init()
    }

    @objc(initWithCGContextCanvas:)
    public init(canvas: TSWCGContextCanvas) {
        value = canvas.canvas
        super.init()
    }

    init(value: any Canvas2D) {
        self.value = value
        super.init()
    }

    @objc public var width: Int { value.width }
    @objc public var height: Int { value.height }
    @objc public var cgImage: CGImage? { value.cgImage }
}

@objc(TSWCGContextCanvas)
@MainActor
public final class TSWCGContextCanvas: NSObject {
    let canvas: CGContextCanvas

    public override init() {
        canvas = CGContextCanvas()
        super.init()
    }

    @objc(initWithWidth:height:)
    public init(width: Int, height: Int) {
        canvas = CGContextCanvas(width: width, height: height)
        super.init()
    }

    init(canvas: CGContextCanvas) {
        self.canvas = canvas
        super.init()
    }

    @objc public var width: Int { canvas.width }
    @objc public var height: Int { canvas.height }
    @objc public var cgImage: CGImage? { canvas.cgImage }
    @objc public func clear() { canvas.clear() }
    @objc public func withContext(_ body: (CGContext) -> Void) {
        canvas.withContext { context in body(context) }
    }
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

@objc(TSWImageSource)
@MainActor
public final class TSWImageSource: NSObject {
    var value: ImageSource

    public override init() {
        value = .dimensions(ImageDimensions())
        super.init()
    }

    init(value: ImageSource) {
        self.value = value
        super.init()
    }

    @objc(cgImage:)
    public static func cgImageSource(_ image: CGImage) -> TSWImageSource {
        TSWImageSource(value: .cgImage(image))
    }

    @objc(pixelBuffer:)
    public static func pixelBufferSource(_ buffer: CVPixelBuffer) -> TSWImageSource {
        TSWImageSource(value: .pixelBuffer(buffer))
    }

    @objc(data:width:height:depth:)
    public static func dataSource(_ data: Data, width: Int, height: Int, depth: Int) -> TSWImageSource {
        TSWImageSource(value: .data(data, width: width, height: height, depth: depth))
    }

    @objc(dimensions:)
    public static func dimensionsSource(_ dimensions: TSWImageDimensions) -> TSWImageSource {
        TSWImageSource(value: .dimensions(dimensions.value))
    }

    @objc(canvas:)
    public static func canvasSource(_ canvas: TSWCGContextCanvas) -> TSWImageSource {
        TSWImageSource(value: .canvas(canvas.canvas))
    }

    @objc(video:)
    public static func videoSource(_ source: TSWVideoFrameSource) -> TSWImageSource {
        TSWImageSource(value: .video(source.source))
    }

    @objc(images:)
    public static func imagesSource(_ images: [TSWImageSource]) -> TSWImageSource {
        TSWImageSource(value: .images(images.map(\.value)))
    }

    @objc public var size: TSWImageDimensions { TSWImageDimensions(value: value.size) }
    @objc public var cgImage: CGImage? {
        if case .cgImage(let image) = value { return image }
        return nil
    }
    @objc public var pixelBuffer: CVPixelBuffer? {
        if case .pixelBuffer(let buffer) = value { return buffer }
        return nil
    }
    @objc public var data: Data? {
        if case .data(let data, _, _, _) = value { return data }
        return nil
    }
    @objc public var canvas: TSWCanvas2D? {
        if case .canvas(let canvas) = value { return TSWCanvas2D(value: canvas) }
        return nil
    }
    @objc public var video: TSWVideoFrameSource? {
        if case .video(let source) = value { return TSWVideoFrameSource(source: source) }
        return nil
    }
    @objc public var images: [TSWImageSource] {
        if case .images(let images) = value { return images.map(TSWImageSource.init(value:)) }
        if case .compressedCube(let textures) = value {
            return textures.map { TSWImageSource(value: .dimensions($0.image?.size ?? ImageDimensions())) }
        }
        return []
    }
}

@objc(TSWImageUtils)
@MainActor
public final class TSWImageUtils: NSObject {
    @objc(getDataURL:type:)
    public static func getDataURL(_ image: TSWImageSource, type: String) -> String? {
        ImageUtils.getDataURL(image.value, type: type)
    }

    @objc(getDataURLForCGImage:type:)
    public static func getDataURL(cgImage: CGImage, type: String) -> String? {
        ImageUtils.getDataURL(cgImage, type: type)
    }

    @objc(sRGBToLinear:)
    public static func sRGBToLinear(_ image: TSWImageSource) -> TSWImageSource {
        TSWImageSource(value: ImageUtils.sRGBToLinear(image.value))
    }
}

@objc(TSWTextureSource)
@MainActor
public class TSWTextureSource: NSObject {
    var value: TextureSource

    public override init() {
        value = TextureSource()
        super.init()
    }

    @objc(initWithData:)
    public init(data: TSWImageSource?) {
        value = TextureSource(data?.value)
        super.init()
    }

    init(value: TextureSource) {
        self.value = value
        super.init()
    }

    @objc public var id: Int { value.id }
    @objc public var uuid: String {
        get { value.uuid }
        set { value.uuid = newValue }
    }
    @objc public var data: TSWImageSource? {
        get { value.data.map(TSWImageSource.init(value:)) }
        set { value.data = newValue?.value }
    }
    @objc public var dataReady: Bool {
        get { value.dataReady }
        set { value.dataReady = newValue }
    }
    @objc public var version: Int { value.version }
    @objc public var needsUpdate: Bool {
        get { value.needsUpdate }
        set { value.needsUpdate = newValue }
    }
    @objc(getSize:)
    @discardableResult
    public func getSize(_ target: TSWVector3) -> TSWVector3 {
        var out = Vector3()
        value.getSize(&out)
        target.value = out
        return target
    }
}

@objc(TSWSource)
@MainActor
public final class TSWSource: TSWTextureSource {
}

@objc(TSWTextureUtilsError)
@MainActor
public final class TSWTextureUtilsError: NSObject {
    private let value: TextureUtilsError?
    private let message: String

    public override init() {
        value = nil
        message = "THREE.TextureUtils: error"
        super.init()
    }

    init(value: TextureUtilsError) {
        self.value = value
        message = ""
        super.init()
    }

    @objc(initWithUnknownTextureType:)
    public init(unknownTextureType: Int) {
        value = .unknownTextureType(TextureDataType(rawValue: unknownTextureType) ?? UnsignedByteType)
        message = ""
        super.init()
    }

    @objc(initWithFormat:)
    public init(format: Int) {
        value = .unableToDetermineByteLength(TextureFormat(rawValue: format) ?? RGBAFormat)
        message = ""
        super.init()
    }

    @objc(initWithMessage:)
    public init(message: String) {
        value = nil
        self.message = message
        super.init()
    }

    @objc public var errorDescription: String {
        guard let value else { return message }
        switch value {
        case .unknownTextureType(let type):
            return "THREE.TextureUtils: unknown texture type \(type.rawValue)"
        case .unableToDetermineByteLength(let format):
            return "THREE.TextureUtils: unable to determine byte length for format \(format.rawValue)"
        }
    }

    @objc public var localizedDescription: String { errorDescription }

    @objc public var nsError: NSError {
        NSError(domain: "ThreeSwift", code: 1, userInfo: [NSLocalizedDescriptionKey: errorDescription])
    }
}

@objc(TSWCompressedArrayTexture)
@MainActor
public final class TSWCompressedArrayTexture: TSWTexture {
    private var compressedArray: CompressedArrayTexture { texture as! CompressedArrayTexture }

    public override init() {
        super.init(texture: CompressedArrayTexture())
    }

    @objc(initWithMipmaps:width:height:depth:format:type:)
    public init(
        mipmaps: [TSWTextureMipmap],
        width: Int,
        height: Int,
        depth: Int,
        format: Int,
        type: Int,
    ) {
        super.init(
            texture: CompressedArrayTexture(
                mipmaps.map(\.value),
                width,
                height,
                depth,
                TextureFormat(rawValue: format) ?? RGBAFormat,
                TextureDataType(rawValue: type) ?? UnsignedByteType,
            )
        )
    }

    @objc(initWithWidth:height:depth:format:type:)
    public convenience init(width: Int, height: Int, depth: Int, format: Int, type: Int) {
        self.init(mipmaps: [], width: width, height: height, depth: depth, format: format, type: type)
    }

    @objc public var wrapR: Int {
        get { compressedArray.wrapR.rawValue }
        set { compressedArray.wrapR = TextureWrapping(rawValue: newValue) ?? ClampToEdgeWrapping }
    }

    @objc public var layerUpdates: [Int] {
        get { compressedArray.layerUpdates.sorted() }
        set { compressedArray.layerUpdates = Set(newValue) }
    }

    @objc(addLayerUpdate:)
    public func addLayerUpdate(_ layerIndex: Int) {
        compressedArray.addLayerUpdate(layerIndex)
    }

    @objc public func clearLayerUpdates() {
        compressedArray.clearLayerUpdates()
    }
}

@objc(TSWCompressedCubeTexture)
@MainActor
public final class TSWCompressedCubeTexture: TSWTexture {
    private var compressedCube: CompressedCubeTexture { texture as! CompressedCubeTexture }

    public override init() {
        super.init(texture: CompressedCubeTexture())
    }

    @objc(initWithImages:format:type:)
    public init(images: [TSWTexture], format: Int, type: Int) {
        let faces = images.compactMap { $0.texture as? CompressedTexture }
        super.init(
            texture: CompressedCubeTexture(
                faces,
                TextureFormat(rawValue: format) ?? RGBAFormat,
                TextureDataType(rawValue: type) ?? UnsignedByteType,
            )
        )
    }

    @objc public var isCubeTexture: Bool { compressedCube.isCubeTexture }
    @objc public var faces: [TSWTexture] {
        get { compressedCube.faces.map { TSWTexture(texture: $0) } }
        set { compressedCube.faces = newValue.compactMap { $0.texture as? CompressedTexture } }
    }
}

@objc(TSWCubeDepthTexture)
@MainActor
public final class TSWCubeDepthTexture: TSWTexture {
    private var cubeDepth: CubeDepthTexture { texture as! CubeDepthTexture }

    public override init() {
        super.init(texture: CubeDepthTexture())
    }

    @objc(initWithSize:)
    public init(size: Int) {
        super.init(texture: CubeDepthTexture(size))
    }

    @objc(initWithSize:type:mapping:wrapS:wrapT:magFilter:minFilter:anisotropy:format:)
    public init(
        size: Int,
        type: Int,
        mapping: Int,
        wrapS: Int,
        wrapT: Int,
        magFilter: Int,
        minFilter: Int,
        anisotropy: Int,
        format: Int,
    ) {
        super.init(
            texture: CubeDepthTexture(
                size,
                TextureDataType(rawValue: type) ?? UnsignedIntType,
                TextureMapping(rawValue: mapping) ?? CubeReflectionMapping,
                TextureWrapping(rawValue: wrapS) ?? ClampToEdgeWrapping,
                TextureWrapping(rawValue: wrapT) ?? ClampToEdgeWrapping,
                TextureFilter(rawValue: magFilter) ?? NearestFilter,
                TextureFilter(rawValue: minFilter) ?? NearestFilter,
                anisotropy,
                TextureFormat(rawValue: format) ?? DepthFormat,
            )
        )
    }

    @objc public var isCubeTexture: Bool { cubeDepth.isCubeTexture }
    @objc public var images: [TSWImageSource] {
        get { cubeDepth.images.map(TSWImageSource.init(value:)) }
        set { cubeDepth.images = newValue.map(\.value) }
    }
}

@objc(TSWDepthCompareFunction)
@MainActor
public final class TSWDepthCompareFunction: NSObject {
    @objc public static let never: Int = DepthCompareFunction.never.rawValue
    @objc public static let less: Int = DepthCompareFunction.less.rawValue
    @objc public static let equal: Int = DepthCompareFunction.equal.rawValue
    @objc public static let lessEqual: Int = DepthCompareFunction.lessEqual.rawValue
    @objc public static let greater: Int = DepthCompareFunction.greater.rawValue
    @objc public static let notEqual: Int = DepthCompareFunction.notEqual.rawValue
    @objc public static let greaterEqual: Int = DepthCompareFunction.greaterEqual.rawValue
    @objc public static let always: Int = DepthCompareFunction.always.rawValue
}

@objc(TSWExternalTexture)
@MainActor
public final class TSWExternalTexture: TSWTexture {
    private var external: ExternalTexture { texture as! ExternalTexture }

    public override init() {
        super.init(texture: ExternalTexture())
    }

    @objc(initWithSourceTexture:)
    public init(sourceTexture: (any MTLTexture)?) {
        super.init(texture: ExternalTexture(sourceTexture))
    }

    @objc public var sourceTexture: (any MTLTexture)? {
        get { external.sourceTexture }
        set { external.sourceTexture = newValue }
    }
}

@objc(TSWFramebufferTexture)
@MainActor
public final class TSWFramebufferTexture: TSWTexture {
    public override init() {
        super.init(texture: FramebufferTexture())
    }

    @objc(initWithWidth:height:)
    public init(width: Int, height: Int) {
        super.init(texture: FramebufferTexture(width, height))
    }
}

@objc(TSWHTMLTexture)
@MainActor
public final class TSWHTMLTexture: TSWTexture {
    public override init() {
        super.init(texture: HTMLTexture())
    }

    @objc(initWithElement:)
    public init(element: TSWCanvas2D?) {
        super.init(texture: HTMLTexture(element?.value))
    }

    @objc(initWithElement:mapping:wrapS:wrapT:magFilter:minFilter:format:type:anisotropy:)
    public init(
        element: TSWCanvas2D?,
        mapping: Int,
        wrapS: Int,
        wrapT: Int,
        magFilter: Int,
        minFilter: Int,
        format: Int,
        type: Int,
        anisotropy: Int,
    ) {
        super.init(
            texture: HTMLTexture(
                element?.value,
                TextureMapping(rawValue: mapping) ?? UVMapping,
                TextureWrapping(rawValue: wrapS) ?? ClampToEdgeWrapping,
                TextureWrapping(rawValue: wrapT) ?? ClampToEdgeWrapping,
                TextureFilter(rawValue: magFilter) ?? LinearFilter,
                TextureFilter(rawValue: minFilter) ?? LinearMipmapLinearFilter,
                TextureFormat(rawValue: format) ?? RGBAFormat,
                TextureDataType(rawValue: type) ?? UnsignedByteType,
                anisotropy,
            )
        )
    }
}

@objc(TSWVideoFrameSource)
@MainActor
public final class TSWVideoFrameSource: NSObject {
    let source: VideoFrameSource

    public override init() {
        source = VideoFrameSource()
        super.init()
    }

    @objc(initWithOutput:)
    public init(output: AVPlayerItemVideoOutput?) {
        source = VideoFrameSource(output)
        super.init()
    }

    init(source: VideoFrameSource) {
        self.source = source
        super.init()
    }

    @objc public var output: AVPlayerItemVideoOutput? { source.output }
    @objc public var pixelBuffer: CVPixelBuffer? {
        get { source.pixelBuffer }
        set { source.pixelBuffer = newValue }
    }
    @objc public var width: Int { source.width }
    @objc public var height: Int { source.height }
    @objc(setFrame:)
    public func setFrame(_ pixelBuffer: CVPixelBuffer?) {
        source.setFrame(pixelBuffer)
    }
    @objc(hasNewPixelBufferForItemTime:)
    public func hasNewPixelBuffer(forItemTime itemTime: CMTime) -> Bool {
        source.hasNewPixelBuffer(forItemTime: itemTime)
    }
    @objc(copyPixelBufferForItemTime:)
    public func copyPixelBuffer(forItemTime itemTime: CMTime) -> CVPixelBuffer? {
        source.copyPixelBuffer(forItemTime: itemTime)
    }
    @objc(updateAtItemTime:)
    @discardableResult
    public func update(at itemTime: CMTime) -> Bool {
        source.update(at: itemTime)
    }
}

@objc(TSWVideoFrameTexture)
@MainActor
public final class TSWVideoFrameTexture: TSWTexture {
    private var videoFrame: VideoFrameTexture { texture as! VideoFrameTexture }

    public override init() {
        super.init(texture: VideoFrameTexture())
    }

    @objc(initWithFormat:type:anisotropy:)
    public init(format: Int, type: Int, anisotropy: Int) {
        super.init(
            texture: VideoFrameTexture(
                UVMapping,
                ClampToEdgeWrapping,
                ClampToEdgeWrapping,
                LinearFilter,
                LinearFilter,
                TextureFormat(rawValue: format) ?? RGBAFormat,
                TextureDataType(rawValue: type) ?? UnsignedByteType,
                anisotropy,
            )
        )
    }

    @objc(setFrame:)
    public func setFrame(_ frame: CVPixelBuffer) {
        videoFrame.setFrame(frame)
    }

    @objc public func update() {
        videoFrame.update()
    }
}

// MARK: - ThreeControls

@objc(TSWControlsPointerType)
@MainActor
public final class TSWControlsPointerType: NSObject {
    @objc public static let mouse: String = ControlsPointerType.mouse.rawValue
    @objc public static let pen: String = ControlsPointerType.pen.rawValue
    @objc public static let touch: String = ControlsPointerType.touch.rawValue
}

@objc(TSWControlsWheelDeltaMode)
@MainActor
public final class TSWControlsWheelDeltaMode: NSObject {
    @objc public static let pixel: Int = ControlsWheelDeltaMode.pixel.rawValue
    @objc public static let line: Int = ControlsWheelDeltaMode.line.rawValue
    @objc public static let page: Int = ControlsWheelDeltaMode.page.rawValue
}

@objc(TSWControlsMouseAction)
@MainActor
public final class TSWControlsMouseAction: NSObject {
    @objc public static let rotate: Int = ControlsMouseAction.rotate.rawValue
    @objc public static let dolly: Int = ControlsMouseAction.dolly.rawValue
    @objc public static let pan: Int = ControlsMouseAction.pan.rawValue
}

@objc(TSWControlsTouchAction)
@MainActor
public final class TSWControlsTouchAction: NSObject {
    @objc public static let rotate: Int = ControlsTouchAction.rotate.rawValue
    @objc public static let pan: Int = ControlsTouchAction.pan.rawValue
    @objc public static let dollyPan: Int = ControlsTouchAction.dollyPan.rawValue
    @objc public static let dollyRotate: Int = ControlsTouchAction.dollyRotate.rawValue
}

@objc(TSWControlsRect)
@MainActor
public final class TSWControlsRect: NSObject {
    var value: ControlsRect

    public override init() {
        value = ControlsRect()
        super.init()
    }

    @objc(initWithLeft:top:width:height:)
    public init(left: CGFloat, top: CGFloat, width: CGFloat, height: CGFloat) {
        value = ControlsRect(left: left, top: top, width: width, height: height)
        super.init()
    }

    init(value: ControlsRect) {
        self.value = value
        super.init()
    }

    @objc public var left: CGFloat {
        get { value.origin.x }
        set { value.origin.x = newValue }
    }
    @objc public var top: CGFloat {
        get { value.origin.y }
        set { value.origin.y = newValue }
    }
    @objc public var width: CGFloat {
        get { value.size.width }
        set { value.size.width = newValue }
    }
    @objc public var height: CGFloat {
        get { value.size.height }
        set { value.size.height = newValue }
    }
    @objc public var right: CGFloat { value.maxX }
    @objc public var bottom: CGFloat { value.maxY }
}

@objc(TSWControlsPointerEvent)
@MainActor
public final class TSWControlsPointerEvent: NSObject {
    var value: ControlsPointerEvent

    public override init() {
        value = ControlsPointerEvent()
        super.init()
    }

    @objc(
        initWithPointerId:
        pointerType:
        clientX:
        clientY:
        pageX:
        pageY:
        button:
        buttons:
        ctrlKey:
        metaKey:
        shiftKey:
        altKey:
        movementX:
        movementY:
    )
    public init(
        pointerId: Int,
        pointerType: String,
        clientX: CGFloat,
        clientY: CGFloat,
        pageX: NSNumber?,
        pageY: NSNumber?,
        button: Int,
        buttons: Int,
        ctrlKey: Bool,
        metaKey: Bool,
        shiftKey: Bool,
        altKey: Bool,
        movementX: CGFloat,
        movementY: CGFloat,
    ) {
        value = ControlsPointerEvent(
            pointerId: pointerId,
            pointerType: ControlsPointerType(rawValue: pointerType) ?? .mouse,
            clientX: clientX,
            clientY: clientY,
            pageX: pageX.map { CGFloat($0.doubleValue) },
            pageY: pageY.map { CGFloat($0.doubleValue) },
            button: button,
            buttons: buttons,
            ctrlKey: ctrlKey,
            metaKey: metaKey,
            shiftKey: shiftKey,
            altKey: altKey,
            movementX: movementX,
            movementY: movementY,
        )
        super.init()
    }

    init(value: ControlsPointerEvent) {
        self.value = value
        super.init()
    }

    @objc public var pointerId: Int {
        get { value.pointerId }
        set { value.pointerId = newValue }
    }
    @objc public var pointerType: String {
        get { value.pointerType.rawValue }
        set { value.pointerType = ControlsPointerType(rawValue: newValue) ?? .mouse }
    }
    @objc public var clientX: CGFloat {
        get { value.clientX }
        set { value.clientX = newValue }
    }
    @objc public var clientY: CGFloat {
        get { value.clientY }
        set { value.clientY = newValue }
    }
    @objc public var pageX: CGFloat {
        get { value.pageX }
        set { value.pageX = newValue }
    }
    @objc public var pageY: CGFloat {
        get { value.pageY }
        set { value.pageY = newValue }
    }
    @objc public var button: Int {
        get { value.button }
        set { value.button = newValue }
    }
    @objc public var buttons: Int {
        get { value.buttons }
        set { value.buttons = newValue }
    }
    @objc public var ctrlKey: Bool {
        get { value.ctrlKey }
        set { value.ctrlKey = newValue }
    }
    @objc public var metaKey: Bool {
        get { value.metaKey }
        set { value.metaKey = newValue }
    }
    @objc public var shiftKey: Bool {
        get { value.shiftKey }
        set { value.shiftKey = newValue }
    }
    @objc public var altKey: Bool {
        get { value.altKey }
        set { value.altKey = newValue }
    }
    @objc public var movementX: CGFloat {
        get { value.movementX }
        set { value.movementX = newValue }
    }
    @objc public var movementY: CGFloat {
        get { value.movementY }
        set { value.movementY = newValue }
    }
}

@objc(TSWControlsWheelEvent)
@MainActor
public final class TSWControlsWheelEvent: NSObject {
    var value: ControlsWheelEvent

    public override init() {
        value = ControlsWheelEvent()
        super.init()
    }

    @objc(initWithClientX:clientY:deltaX:deltaY:deltaMode:ctrlKey:metaKey:shiftKey:altKey:)
    public init(
        clientX: CGFloat,
        clientY: CGFloat,
        deltaX: CGFloat,
        deltaY: CGFloat,
        deltaMode: Int,
        ctrlKey: Bool,
        metaKey: Bool,
        shiftKey: Bool,
        altKey: Bool,
    ) {
        value = ControlsWheelEvent(
            clientX: clientX,
            clientY: clientY,
            deltaX: deltaX,
            deltaY: deltaY,
            deltaMode: ControlsWheelDeltaMode(rawValue: deltaMode) ?? .pixel,
            ctrlKey: ctrlKey,
            metaKey: metaKey,
            shiftKey: shiftKey,
            altKey: altKey,
        )
        super.init()
    }

    init(value: ControlsWheelEvent) {
        self.value = value
        super.init()
    }

    @objc public var clientX: CGFloat {
        get { value.clientX }
        set { value.clientX = newValue }
    }
    @objc public var clientY: CGFloat {
        get { value.clientY }
        set { value.clientY = newValue }
    }
    @objc public var deltaX: CGFloat {
        get { value.deltaX }
        set { value.deltaX = newValue }
    }
    @objc public var deltaY: CGFloat {
        get { value.deltaY }
        set { value.deltaY = newValue }
    }
    @objc public var deltaMode: Int {
        get { value.deltaMode.rawValue }
        set { value.deltaMode = ControlsWheelDeltaMode(rawValue: newValue) ?? .pixel }
    }
    @objc public var ctrlKey: Bool {
        get { value.ctrlKey }
        set { value.ctrlKey = newValue }
    }
    @objc public var metaKey: Bool {
        get { value.metaKey }
        set { value.metaKey = newValue }
    }
    @objc public var shiftKey: Bool {
        get { value.shiftKey }
        set { value.shiftKey = newValue }
    }
    @objc public var altKey: Bool {
        get { value.altKey }
        set { value.altKey = newValue }
    }
}

@objc(TSWControlsKeyEvent)
@MainActor
public final class TSWControlsKeyEvent: NSObject {
    var value: ControlsKeyEvent

    public override init() {
        value = ControlsKeyEvent()
        super.init()
    }

    @objc(initWithKey:code:ctrlKey:metaKey:shiftKey:altKey:)
    public init(
        key: String,
        code: String,
        ctrlKey: Bool,
        metaKey: Bool,
        shiftKey: Bool,
        altKey: Bool,
    ) {
        value = ControlsKeyEvent(
            key: key,
            code: code,
            ctrlKey: ctrlKey,
            metaKey: metaKey,
            shiftKey: shiftKey,
            altKey: altKey,
        )
        super.init()
    }

    init(value: ControlsKeyEvent) {
        self.value = value
        super.init()
    }

    @objc public var key: String {
        get { value.key }
        set { value.key = newValue }
    }
    @objc public var code: String {
        get { value.code }
        set { value.code = newValue }
    }
    @objc public var ctrlKey: Bool {
        get { value.ctrlKey }
        set { value.ctrlKey = newValue }
    }
    @objc public var metaKey: Bool {
        get { value.metaKey }
        set { value.metaKey = newValue }
    }
    @objc public var shiftKey: Bool {
        get { value.shiftKey }
        set { value.shiftKey = newValue }
    }
    @objc public var altKey: Bool {
        get { value.altKey }
        set { value.altKey = newValue }
    }
}

@objc(TSWArcballMouseAction)
@MainActor
public final class TSWArcballMouseAction: NSObject {
    var value: ArcballMouseAction

    public override init() {
        value = ArcballMouseAction(operation: "PAN", mouse: "0")
        super.init()
    }

    @objc(initWithOperation:mouse:key:)
    public init(operation: String, mouse: String, key: String?) {
        value = ArcballMouseAction(operation: operation, mouse: mouse, key: key)
        super.init()
    }

    init(value: ArcballMouseAction) {
        self.value = value
        super.init()
    }

    @objc public var operation: String {
        get { value.operation }
        set { value.operation = newValue }
    }
    @objc public var mouse: String {
        get { value.mouse }
        set { value.mouse = newValue }
    }
    @objc public var key: String? {
        get { value.key }
        set { value.key = newValue }
    }
}
