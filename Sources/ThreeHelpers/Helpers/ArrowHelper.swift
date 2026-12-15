import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeObjects

/// A 3D arrow object for visualizing directions.
///
/// ```js
/// const dir = new THREE.Vector3( 1, 2, 0 );
///
/// // normalize the direction vector (convert to vector of length 1)
/// dir.normalize();
///
/// const origin = new THREE.Vector3( 0, 0, 0 );
/// const length = 1;
/// const hex = 0xffff00;
///
/// const arrowHelper = new THREE.ArrowHelper( dir, origin, length, hex );
/// scene.add( arrowHelper );
/// ```
///
/// ```swift
/// var dir = Vector3(1, 2, 0)
///
/// // normalize the direction vector (convert to vector of length 1)
/// dir.normalize()
///
/// let origin = Vector3(0, 0, 0)
/// let length: CGFloat = 1
/// let hex = 0xffff00
///
/// let arrowHelper = ArrowHelper(dir, origin, length, hex)
/// scene.add(arrowHelper)
/// ```
@MainActor
@ThreeFlag("isArrowHelper")
open class ArrowHelper: Object3D {
    private static var sharedLineGeometry: BufferGeometry?
    private static var sharedConeGeometry: BufferGeometry?

    /// The line part of the arrow helper.
    public var line: Line

    /// The cone part of the arrow helper.
    public var cone: Mesh

    public required init() {
        let geometries = Self.geometries()
        line = Line(
            geometries.line,
            LineBasicMaterial(parameters: .init(toneMapped: false, color: 0xffff00)),
        )
        cone = Mesh(
            geometries.cone,
            MeshBasicMaterial(parameters: .init(toneMapped: false, color: 0xffff00)),
        )
        super.init()
        type = "ArrowHelper"
        line.matrixAutoUpdate = false
        add(line)
        cone.matrixAutoUpdate = false
        add(cone)
        setDirection(Vector3(0, 0, 1))
        setLength(1)
    }

    /// Creates an arrow helper with the given direction, origin, length, color, and head dimensions.
    public convenience init(
        _ dir: Vector3,
        _ origin: Vector3 = Vector3(0, 0, 0),
        _ length: CGFloat = 1,
        _ color: any MaterialColorConvertible = Color(0xffff00),
        _ headLength: CGFloat? = nil,
        _ headWidth: CGFloat? = nil,
    ) {
        self.init()
        position.copy(origin)
        setColor(color)
        setDirection(dir)
        setLength(length, headLength, headWidth)
    }

    private static func geometries() -> (line: BufferGeometry, cone: BufferGeometry) {
        if let sharedLineGeometry, let sharedConeGeometry {
            return (sharedLineGeometry, sharedConeGeometry)
        }
        let lineGeometry = BufferGeometry()
        lineGeometry.setAttribute(
            "position",
            Float32BufferAttribute([0, 0, 0, 0, 1, 0], 3),
        )
        let coneGeometry = ConeGeometry(0.5, 1, 5, 1)
        coneGeometry.translate(0, -0.5, 0)
        sharedLineGeometry = lineGeometry
        sharedConeGeometry = coneGeometry
        return (lineGeometry, coneGeometry)
    }

    /// Sets the direction of the helper from a normalized direction vector.
    public func setDirection(_ dir: Vector3) {
        if dir.y > 0.99999 {
            quaternion = Quaternion(0, 0, 0, 1)
        } else if dir.y < -0.99999 {
            quaternion = Quaternion(1, 0, 0, 0)
        } else {
            var axis = Vector3(dir.z, 0, -dir.x)
            axis.normalize()
            let radians = acos(dir.y)
            var rotation = Quaternion()
            rotation.setFromAxisAngle(axis, radians)
            quaternion = rotation
        }
    }

    /// Sets the length of the helper and its head dimensions.
    public func setLength(
        _ length: CGFloat,
        _ headLength: CGFloat? = nil,
        _ headWidth: CGFloat? = nil,
    ) {
        let resolvedHeadLength = headLength ?? length * 0.2
        let resolvedHeadWidth = headWidth ?? resolvedHeadLength * 0.2
        line.scale.set(1, max(0.0001, length - resolvedHeadLength), 1)
        line.updateMatrix()
        cone.scale.set(resolvedHeadWidth, resolvedHeadLength, resolvedHeadWidth)
        cone.position.y = length
        cone.updateMatrix()
    }

    /// Sets the color of the helper.
    public func setColor(_ color: any MaterialColorConvertible) {
        let resolved = color.materialColor
        if let material = line.material as? LineBasicMaterial {
            material.color.set(resolved)
        }
        if let material = cone.material as? MeshBasicMaterial {
            material.color.set(resolved)
        }
    }

    @discardableResult
    open override func copy(_ source: Object3D, recursive: Bool = true) -> Self {
        super.copy(source, recursive: false)
        if let source = source as? ArrowHelper {
            line.copy(source.line)
            cone.copy(source.cone)
        }
        return self
    }

    /// Frees the GPU-related resources allocated by this instance.
    open override func dispose() {
        super.dispose()
        line.geometry.dispose()
        line.material.dispose()
        cone.geometry.dispose()
        cone.material.dispose()
    }
}
