import Foundation
import ThreeCore
import ThreeMath
import ThreeObjects

#if os(macOS)
    import AppKit
#elseif os(iOS)
    import UIKit
#endif

/// An object rendered as a native platform view by ``CSS2DRenderer``.
///
/// On macOS the element is an `NSView`; on iOS it is a `UIView`. Other
/// platforms keep the model state without a view-backed element.
///
/// ```js
/// const label = new CSS2DObject( element );
/// ```
///
/// ```swift
/// let label = CSS2DObject(element: labelView)
/// ```
@MainActor
open class CSS2DObject: Object3D {
    /// Whether this object is a CSS2D object.
    public let isCSS2DObject = true

    /// The platform view rendered for this object, or a model object on platforms without AppKit or UIKit.
    public var element: AnyObject

    /// The anchor point and rotation pivot, expressed in `0...1` normalized view coordinates.
    public var center: Vector2

    /// The counterclockwise rotation in radians.
    public var rotation2D: CGFloat = 0

    /// Creates a CSS2D object wrapping an optional platform view.
    public init(element: AnyObject? = nil) {
        self.element = element ?? CSS2DRenderer.makeDefaultElement()
        self.center = Vector2(0.5, 0.5)
        super.init()
    }

    /// Creates an empty CSS2D object.
    public required init() {
        self.element = CSS2DRenderer.makeDefaultElement()
        self.center = Vector2(0.5, 0.5)
        super.init()
    }

    /// Copies properties from another CSS2D object.
    @discardableResult
    public override func copy(_ source: Object3D, recursive: Bool = true) -> Self {
        super.copy(source, recursive: recursive)
        if let source = source as? CSS2DObject {
            element = source.element
            center = source.center.clone()
            rotation2D = source.rotation2D
        }
        return self
    }
}

/// Renders ``CSS2DObject`` views by projecting world positions to screen space.
///
/// ```js
/// const labelRenderer = new CSS2DRenderer();
/// labelRenderer.setSize( window.innerWidth, window.innerHeight );
/// labelRenderer.render( scene, camera );
/// ```
///
/// ```swift
/// let labelRenderer = CSS2DRenderer()
/// labelRenderer.setSize(width: 512, height: 512)
/// labelRenderer.render(scene, camera)
/// ```
@MainActor
public final class CSS2DRenderer {
    /// The root platform view that hosts projected elements.
    public let domElement: AnyObject
    /// Whether elements receive ordering based on render order and camera distance.
    public var sortObjects = true
    private var width: CGFloat = 0
    private var height: CGFloat = 0
    private var widthHalf: CGFloat = 0
    private var heightHalf: CGFloat = 0
    private var distances: [ObjectIdentifier: CGFloat] = [:]
    private var viewMatrix = Matrix4()
    private var viewProjectionMatrix = Matrix4()
    private var vector = Vector3()
    private var a = Vector3()
    private var b = Vector3()

    /// Creates a CSS2D renderer with an optional host view.
    public init(element: AnyObject? = nil) {
        self.domElement = element ?? Self.makeContainerView()
        setSize(width: 0, height: 0)
    }

    /// Returns the current renderer size.
    public func getSize() -> (width: CGFloat, height: CGFloat) {
        (width, height)
    }

    /// Resizes the renderer and its host view.
    public func setSize(width: CGFloat, height: CGFloat) {
        self.width = width
        self.height = height
        widthHalf = width / 2
        heightHalf = height / 2
        Self.setFrameSize(domElement, width: CGFloat(width), height: CGFloat(height))
    }

    /// Projects and places all CSS2D objects in the scene graph.
    public func render(_ scene: Object3D, _ camera: Camera) {
        if scene.matrixWorldAutoUpdate { scene.updateMatrixWorld() }
        if camera.parent == nil && camera.matrixWorldAutoUpdate { camera.updateMatrixWorld() }
        viewMatrix.copy(camera.matrixWorldInverse)
        viewProjectionMatrix.multiplyMatrices(camera.projectionMatrix, viewMatrix)
        renderObject(scene, scene: scene, camera: camera)
        if sortObjects { sortZ(scene) }
    }

    private func hideObject(_ object: Object3D) {
        if let cssObject = object as? CSS2DObject {
            Self.setHidden(cssObject.element, true)
        }
        for child in object.children { hideObject(child) }
    }

    private func renderObject(_ object: Object3D, scene: Object3D, camera: Camera) {
        if !object.visible {
            hideObject(object)
            return
        }
        if let cssObject = object as? CSS2DObject {
            vector.setFromMatrixPosition(cssObject.matrixWorld)
            vector.applyMatrix4(viewProjectionMatrix)
            let visible = vector.z >= -1 && vector.z <= 1 && cssObject.layers.test(camera.layers)
            Self.setHidden(cssObject.element, !visible)
            if visible {
                cssObject.onBeforeRender?(self, scene, camera, nil, nil, nil)
                let cx = cssObject.center.x
                let cy = cssObject.center.y
                let angle = -cssObject.rotation2D
                let tx = vector.x * widthHalf + widthHalf
                let ty = -vector.y * heightHalf + heightHalf
                Self.place(
                    cssObject.element,
                    centerX: cx,
                    centerY: cy,
                    tx: tx,
                    ty: ty,
                    angle: angle,
                    host: domElement,
                )
                cssObject.onAfterRender?(self, scene, camera, nil, nil, nil)
            }
            distances[ObjectIdentifier(cssObject)] = distanceSquared(camera, cssObject)
        }
        for child in object.children {
            renderObject(child, scene: scene, camera: camera)
        }
    }

    private func distanceSquared(_ object1: Object3D, _ object2: Object3D) -> CGFloat {
        a.setFromMatrixPosition(object1.matrixWorld)
        b.setFromMatrixPosition(object2.matrixWorld)
        return a.distanceToSquared(b)
    }

    private func visibleCSSObjects(_ scene: Object3D) -> [CSS2DObject] {
        var result: [CSS2DObject] = []
        scene.traverseVisible { object in
            if let cssObject = object as? CSS2DObject { result.append(cssObject) }
        }
        return result
    }

    private func sortZ(_ scene: Object3D) {
        let sorted = visibleCSSObjects(scene).sorted { lhs, rhs in
            if lhs.renderOrder != rhs.renderOrder {
                return lhs.renderOrder > rhs.renderOrder
            }
            let left = distances[ObjectIdentifier(lhs)] ?? 0
            let right = distances[ObjectIdentifier(rhs)] ?? 0
            return left < right
        }
        let count = sorted.count
        for (index, object) in sorted.enumerated() {
            Self.setZIndex(object.element, CGFloat(count - index))
        }
    }

    // MARK: - Platform view helpers

    static func makeDefaultElement() -> AnyObject {
        #if os(macOS)
            return NSView(frame: .zero)
        #elseif os(iOS)
            let view = UIView(frame: .zero)
            view.isUserInteractionEnabled = false
            return view
        #else
            return CSS2DPlaceholder()
        #endif
    }

    static func makeContainerView() -> AnyObject {
        #if os(macOS)
            return CSS2DContainerView(frame: .zero)
        #elseif os(iOS)
            return UIView(frame: .zero)
        #else
            return CSS2DPlaceholder()
        #endif
    }

    static func setFrameSize(_ element: AnyObject, width: CGFloat, height: CGFloat) {
        #if os(macOS)
            if let view = element as? NSView { view.frame.size = CGSize(width: width, height: height) }
        #elseif os(iOS)
            if let view = element as? UIView { view.frame.size = CGSize(width: width, height: height) }
        #endif
    }

    static func setHidden(_ element: AnyObject, _ hidden: Bool) {
        #if os(macOS)
            if let view = element as? NSView { view.isHidden = hidden }
        #elseif os(iOS)
            if let view = element as? UIView { view.isHidden = hidden }
        #endif
    }

    static func place(
        _ element: AnyObject,
        centerX: CGFloat,
        centerY: CGFloat,
        tx: CGFloat,
        ty: CGFloat,
        angle: CGFloat,
        host: AnyObject,
    ) {
        #if os(macOS)
            guard let view = element as? NSView else { return }
            let size = view.frame.size
            let originX = CGFloat(tx - centerX * CGFloat(size.width))
            let originY = CGFloat(ty - centerY * CGFloat(size.height))
            view.frame.origin = CGPoint(x: originX, y: originY)
            view.wantsLayer = true
            if let layer = view.layer {
                layer.setAffineTransform(CGAffineTransform(rotationAngle: CGFloat(angle)))
            }
            if let hostView = host as? NSView, view.superview !== hostView {
                hostView.addSubview(view)
            }
        #elseif os(iOS)
            guard let view = element as? UIView else { return }
            let size = view.bounds.size
            let originX = CGFloat(tx - centerX * CGFloat(size.width))
            let originY = CGFloat(ty - centerY * CGFloat(size.height))
            view.frame.origin = CGPoint(x: originX, y: originY)
            view.transform = CGAffineTransform(rotationAngle: CGFloat(angle))
            if let hostView = host as? UIView, view.superview !== hostView {
                hostView.addSubview(view)
            }
        #else
            _ = element
            _ = host
        #endif
    }

    static func setZIndex(_ element: AnyObject, _ z: CGFloat) {
        #if os(macOS)
            if let view = element as? NSView {
                view.wantsLayer = true
                view.layer?.zPosition = CGFloat(z)
            }
        #elseif os(iOS)
            if let view = element as? UIView {
                view.layer.zPosition = CGFloat(z)
            }
        #endif
    }
}

#if os(macOS)
    private final class CSS2DContainerView: NSView {
        override var isFlipped: Bool { true }
    }
#endif

private final class CSS2DPlaceholder {}
