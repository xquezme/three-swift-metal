import Foundation
import QuartzCore
import ThreeCore
import ThreeMath
import ThreeObjects

#if os(macOS)
    import AppKit
#elseif os(iOS)
    import UIKit
#endif

/// A 3D object rendered as a native view with Core Animation transformations.
///
/// ```js
/// const element = new CSS3DObject( div );
/// ```
///
/// ```swift
/// let element = CSS3DObject(element: view)
/// ```
@MainActor
open class CSS3DObject: Object3D {
    /// Whether this object is a CSS3D object.
    public let isCSS3DObject = true
    /// The platform view rendered for this object.
    public var element: AnyObject

    /// Creates a CSS3D object wrapping an optional platform view.
    public init(element: AnyObject? = nil) {
        self.element = element ?? CSS2DRenderer.makeDefaultElement()
        super.init()
    }

    /// Creates an empty CSS3D object.
    public required init() {
        self.element = CSS2DRenderer.makeDefaultElement()
        super.init()
    }

    /// Copies properties from another CSS3D object.
    @discardableResult
    public override func copy(_ source: Object3D, recursive: Bool = true) -> Self {
        super.copy(source, recursive: recursive)
        if let source = source as? CSS3DObject {
            element = source.element
        }
        return self
    }
}

/// A CSS3D object rendered as a billboard sprite.
@MainActor
public final class CSS3DSprite: CSS3DObject {
    /// Whether this object is a CSS3D sprite.
    public let isCSS3DSprite = true
    /// The sprite's 2D rotation in radians.
    public var rotation2D: CGFloat = 0

    /// Creates a CSS3D sprite with an optional platform view.
    public override init(element: AnyObject? = nil) {
        super.init(element: element)
    }

    /// Creates an empty CSS3D sprite.
    public required init() {
        super.init()
    }

    /// Copies properties from another CSS3D object.
    @discardableResult
    public override func copy(_ source: Object3D, recursive: Bool = true) -> Self {
        super.copy(source, recursive: recursive)
        if let source = source as? CSS3DSprite {
            rotation2D = source.rotation2D
        }
        return self
    }
}

/// Renders ``CSS3DObject`` and ``CSS3DSprite`` views with a native view hierarchy
/// driven by camera projection and Core Animation 3D transforms.
///
/// ```js
/// const renderer = new CSS3DRenderer();
/// renderer.setSize( window.innerWidth, window.innerHeight );
/// renderer.render( scene, camera );
/// ```
///
/// ```swift
/// let renderer = CSS3DRenderer()
/// renderer.setSize(width: 512, height: 512)
/// renderer.render(scene, camera)
/// ```
@MainActor
public final class CSS3DRenderer {
    /// The root platform view hosting the projected elements.
    public let domElement: AnyObject
    private var width: CGFloat = 0
    private var height: CGFloat = 0
    private var widthHalf: CGFloat = 0
    private var heightHalf: CGFloat = 0
    private let cameraElement: AnyObject
    private var cachedTransforms: [ObjectIdentifier: CATransform3D] = [:]
    private var matrix = Matrix4()
    private var matrix2 = Matrix4()
    private var position = Vector3()
    private var quaternion = Quaternion()
    private var scale = Vector3()

    /// Creates a CSS3D renderer with an optional host view.
    public init(element: AnyObject? = nil) {
        self.domElement = element ?? CSS2DRenderer.makeContainerView()
        self.cameraElement = CSS2DRenderer.makeDefaultElement()
        Self.prepare(domElement)
        Self.prepare(cameraElement)
        CSS2DRenderer.setHidden(cameraElement, true)
        setSize(width: 0, height: 0)
        Self.attach(cameraElement, to: domElement)
    }

    /// Returns the current renderer size.
    public func getSize() -> (width: CGFloat, height: CGFloat) {
        (width, height)
    }

    /// Resizes the renderer host and camera views.
    public func setSize(width: CGFloat, height: CGFloat) {
        self.width = width
        self.height = height
        widthHalf = width / 2
        heightHalf = height / 2
        CSS2DRenderer.setFrameSize(domElement, width: CGFloat(width), height: CGFloat(height))
        CSS2DRenderer.setFrameSize(cameraElement, width: CGFloat(width), height: CGFloat(height))
    }

    /// Renders every visible CSS3D object with camera projection and world transforms.
    public func render(_ scene: Object3D, _ camera: Camera) {
        if scene.matrixWorldAutoUpdate { scene.updateMatrixWorld() }
        if camera.parent == nil && camera.matrixWorldAutoUpdate { camera.updateMatrixWorld() }

        let cameraTransform = projectCamera(camera)
        Self.setSublayerTransform(cameraElement, cameraTransform)
        renderObject(scene, scene: scene, camera: camera)
    }

    private func projectCamera(_ camera: Camera) -> CATransform3D {
        let fov = camera.projectionMatrix.elements[5] * heightHalf
        var viewProjection = Matrix4()
        viewProjection.multiplyMatrices(camera.projectionMatrix, camera.matrixWorldInverse)
        var viewport = Matrix4()
        viewport.makeScale(widthHalf, -heightHalf, 1)
        viewport.setPosition(widthHalf, heightHalf, 0)
        var projected = Matrix4()
        projected.multiplyMatrices(viewport, viewProjection)
        let transformsToPixels = Self.layerTransform(from: projected)
        var result = transformsToPixels
        if fov != 0 && (camera is PerspectiveCamera) {
            result.m34 = CGFloat(-1 / fov)
        }
        return result
    }

    private func hideObject(_ object: Object3D) {
        if let cssObject = object as? CSS3DObject {
            CSS2DRenderer.setHidden(cssObject.element, true)
        }
        for child in object.children { hideObject(child) }
    }

    private func renderObject(_ object: Object3D, scene: Object3D, camera: Camera) {
        if !object.visible {
            hideObject(object)
            return
        }
        if let cssObject = object as? CSS3DObject {
            let visible = cssObject.layers.test(camera.layers)
            CSS2DRenderer.setHidden(cssObject.element, !visible)
            if visible {
                cssObject.onBeforeRender?(self, scene, camera, nil, nil, nil)
                var objectMatrix: Matrix4
                if let sprite = cssObject as? CSS3DSprite {
                    matrix.copy(camera.matrixWorldInverse)
                    matrix.transpose()
                    if sprite.rotation2D != 0 {
                        matrix2.makeRotationZ(sprite.rotation2D)
                        matrix.multiply(matrix2)
                    }
                    object.matrixWorld.decompose(&position, &quaternion, &scale)
                    matrix.setPosition(position)
                    matrix.scale(scale)
                    matrix.elements[3] = 0
                    matrix.elements[7] = 0
                    matrix.elements[11] = 0
                    matrix.elements[15] = 1
                    objectMatrix = matrix
                } else {
                    objectMatrix = cssObject.matrixWorld
                }
                let transform = Self.layerTransform(from: objectMatrix)
                let id = ObjectIdentifier(cssObject)
                if let cached = cachedTransforms[id], Self.equal(cached, transform) {
                    // Keep the existing transform.
                } else {
                    Self.setTransform(cssObject.element, transform)
                    cachedTransforms[id] = transform
                }
                Self.attach(cssObject.element, to: cameraElement)
                cssObject.onAfterRender?(self, scene, camera, nil, nil, nil)
            }
        }
        for child in object.children {
            renderObject(child, scene: scene, camera: camera)
        }
    }

    // MARK: - Platform helpers

    static func layerTransform(from matrix: Matrix4) -> CATransform3D {
        let e = matrix.elements
        return CATransform3D(
            m11: CGFloat(e[0]),
            m12: CGFloat(e[1]),
            m13: CGFloat(e[2]),
            m14: CGFloat(e[3]),
            m21: CGFloat(e[4]),
            m22: CGFloat(e[5]),
            m23: CGFloat(e[6]),
            m24: CGFloat(e[7]),
            m31: CGFloat(e[8]),
            m32: CGFloat(e[9]),
            m33: CGFloat(e[10]),
            m34: CGFloat(e[11]),
            m41: CGFloat(e[12]),
            m42: CGFloat(e[13]),
            m43: CGFloat(e[14]),
            m44: CGFloat(e[15]),
        )
    }

    private static func equal(_ lhs: CATransform3D, _ rhs: CATransform3D) -> Bool {
        CATransform3DEqualToTransform(lhs, rhs)
    }

    private static func prepare(_ view: AnyObject) {
        #if os(macOS)
            if let view = view as? NSView {
                view.wantsLayer = true
                view.layer?.masksToBounds = true
                view.layer?.isDoubleSided = true
            }
        #elseif os(iOS)
            if let view = view as? UIView {
                view.layer.masksToBounds = true
                view.layer.isDoubleSided = true
            }
        #endif
    }

    private static func attach(_ child: AnyObject, to parent: AnyObject) {
        #if os(macOS)
            guard let childView = child as? NSView, let parentView = parent as? NSView else { return }
            if childView.superview !== parentView {
                parentView.addSubview(childView)
            }
        #elseif os(iOS)
            guard let childView = child as? UIView, let parentView = parent as? UIView else { return }
            if childView.superview !== parentView {
                parentView.addSubview(childView)
            }
        #endif
    }

    private static func setSublayerTransform(_ view: AnyObject, _ transform: CATransform3D) {
        #if os(macOS)
            if let view = view as? NSView {
                view.wantsLayer = true
                view.layer?.sublayerTransform = transform
            }
        #elseif os(iOS)
            if let view = view as? UIView { view.layer.sublayerTransform = transform }
        #endif
    }

    private static func setTransform(_ element: AnyObject, _ transform: CATransform3D) {
        #if os(macOS)
            if let view = element as? NSView {
                view.wantsLayer = true
                view.layer?.anchorPoint = CGPoint(x: 0.5, y: 0.5)
                view.layer?.transform = transform
            }
        #elseif os(iOS)
            if let view = element as? UIView {
                view.layer.anchorPoint = CGPoint(x: 0.5, y: 0.5)
                view.layer.transform = transform
            }
        #endif
    }
}
