import CoreGraphics
import Foundation
import QuartzCore
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects
import ThreeTextures

#if os(macOS)
    import AppKit
#elseif os(iOS)
    import UIKit
#endif

@MainActor
final class HTMLViewTexture: Texture {
    let dom: AnyObject

    init(dom: AnyObject) {
        self.dom = dom
        super.init()
        configure()
    }

    required init() {
        self.dom = HTMLPlaceholderView()
        super.init()
        configure()
    }

    private func configure() {
        anisotropy = 16
        colorSpace = SRGBColorSpace
        minFilter = LinearFilter
        magFilter = LinearFilter
        generateMipmaps = false
        image = Self.snapshot(dom)
        needsUpdate = true
    }

    func update() {
        image = Self.snapshot(dom)
        needsUpdate = true
    }

    func dispatch(_ event: Event) {
        guard let x = event.details["x"] as? CGFloat, let y = event.details["y"] as? CGFloat else { return }
        Self.forward(event.type, x: x, y: y, to: dom)
    }

    static func snapshot(_ view: AnyObject) -> ImageSource {
        #if os(macOS)
            if let view = view as? NSView {
                let width = max(1, Int(view.bounds.width.rounded()))
                let height = max(1, Int(view.bounds.height.rounded()))
                if let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds) {
                    view.cacheDisplay(in: view.bounds, to: rep)
                    if let image = rep.cgImage {
                        return .cgImage(image)
                    }
                }
                return fallback(width: width, height: height)
            }
        #elseif os(iOS)
            if let view = view as? UIView {
                let size = view.bounds.size
                let width = max(1, Int(size.width.rounded()))
                let height = max(1, Int(size.height.rounded()))
                let renderer = UIGraphicsImageRenderer(size: CGSize(width: width, height: height))
                let rendered = renderer.image { _ in
                    view.drawHierarchy(in: view.bounds, afterScreenUpdates: false)
                }
                if let image = rendered.cgImage {
                    return .cgImage(image)
                }
                return fallback(width: width, height: height)
            }
        #endif
        return fallback(width: 1, height: 1)
    }

    private static func fallback(width: Int, height: Int) -> ImageSource {
        let context = CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: width * 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue,
        )
        if let image = context?.makeImage() {
            return .cgImage(image)
        }
        return .data(Data(repeating: 0, count: width * height * 4), width: width, height: height)
    }

    static func forward(_ type: String, x: CGFloat, y: CGFloat, to element: AnyObject) {
        #if os(macOS)
            guard let view = element as? NSView else { return }
            let point = NSPoint(x: CGFloat(x), y: view.isFlipped ? CGFloat(y) : view.bounds.height - CGFloat(y))
            guard let target = view.hitTest(point) else { return }
            if type == "click", let button = target as? NSButton {
                button.performClick(nil)
                return
            }
            let eventType: NSEvent.EventType =
                type == "mousedown" ? .leftMouseDown : type == "mouseup" ? .leftMouseUp : .mouseMoved
            if let event = NSEvent.mouseEvent(
                with: eventType,
                location: point,
                modifierFlags: [],
                timestamp: ProcessInfo.processInfo.systemUptime,
                windowNumber: view.window?.windowNumber ?? 0,
                context: nil,
                eventNumber: 0,
                clickCount: 1,
                pressure: 1,
            ) {
                switch eventType {
                case .leftMouseDown: target.mouseDown(with: event)
                case .leftMouseUp: target.mouseUp(with: event)
                default: target.mouseMoved(with: event)
                }
            }
        #elseif os(iOS)
            guard let view = element as? UIView else { return }
            let point = CGPoint(x: CGFloat(x), y: CGFloat(y))
            guard let target = view.hitTest(point, with: nil) else { return }
            if type == "click", let control = target as? UIControl {
                control.sendActions(for: .touchUpInside)
            }
        #else
            _ = type
            _ = x
            _ = y
            _ = element
        #endif
    }

    override func dispose() {
        super.dispose()
    }
}

/// Renders a native platform view onto a textured plane mesh.
///
/// Native Swift equivalent: the DOM element is an `NSView` on macOS or a `UIView`
/// on iOS, captured into a `CGImage` texture and forwarded pointer events.
///
/// ```js
/// const mesh = new HTMLMesh( domElement );
/// scene.add( mesh );
/// ```
///
/// ```swift
/// let mesh = HTMLMesh(dom: view)
/// scene.add(mesh)
/// ```
@MainActor
public final class HTMLMesh: Mesh {
    private var htmlTexture: HTMLViewTexture
    private var listeners: [EventListener] = []
    private var dom: AnyObject

    /// Creates an HTML mesh displaying the given platform view.
    public init(dom: AnyObject) {
        self.dom = dom
        let texture = HTMLViewTexture(dom: dom)
        self.htmlTexture = texture
        let size = texture.image?.size ?? ImageDimensions(width: 1, height: 1, depth: 0)
        let geometry = PlaneGeometry(CGFloat(size.width) * 0.001, CGFloat(size.height) * 0.001)
        let material = MeshBasicMaterial()
        material.map = texture
        material.toneMapped = false
        material.transparent = true
        super.init()
        self.geometry = geometry
        self.material = material
        type = "HTMLMesh"
        bindEvents()
    }

    /// Creates an empty HTML mesh.
    public required init() {
        let placeholder = HTMLPlaceholderView()
        self.dom = placeholder
        let texture = HTMLViewTexture(dom: placeholder)
        self.htmlTexture = texture
        super.init()
        geometry = PlaneGeometry(0.001, 0.001)
        let material = MeshBasicMaterial()
        material.map = texture
        material.toneMapped = false
        material.transparent = true
        material.color = Color(0xffffff)
        self.material = material
        type = "HTMLMesh"
    }

    private func bindEvents() {
        for type in ["mousedown", "mousemove", "mouseup", "click"] {
            let listener = addEventListener(type) { [weak self] event in
                self?.htmlTexture.dispatch(event)
            }
            listeners.append(listener)
        }
    }

    /// Re-captures the platform view into the texture.
    public func update() {
        let image = HTMLViewTexture.snapshot(dom)
        htmlTexture.image = image
        htmlTexture.needsUpdate = true
        if let plane = geometry as? PlaneGeometry {
            plane.parameters.width = CGFloat(image.size.width) * 0.001
            plane.parameters.height = CGFloat(image.size.height) * 0.001
        }
    }

    /// Releases geometry, material, texture, and event listeners.
    public override func dispose() {
        super.dispose()
        let types = ["mousedown", "mousemove", "mouseup", "click"]
        for (index, type) in types.enumerated() where index < listeners.count {
            removeEventListener(type, listeners[index])
        }
        listeners.removeAll()
        geometry.dispose()
        material.dispose()
        htmlTexture.dispose()
    }
}

@MainActor
private final class HTMLPlaceholderView {}
