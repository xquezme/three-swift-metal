import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects

/// An Oculus-style hand pointer model with a pinch-driven pointer cone and cursor.
///
/// ```js
/// const pointer = new OculusHandPointerModel( hand, controller );
/// ```
///
/// ```swift
/// let pointer = OculusHandPointerModel(hand: hand, controller: controller)
/// ```
@MainActor
public final class OculusHandPointerModel: Object3D {
    public static let pinchMax: CGFloat = 0.05
    public static let pinchThreshold: CGFloat = 0.02
    public static let pinchMin: CGFloat = 0.01
    public static let pointerAdvanceMax: CGFloat = 0.02
    public static let pointerOpacityMax: CGFloat = 1
    public static let pointerOpacityMin: CGFloat = 0.4
    public static let pointerFrontRadius: CGFloat = 0.002
    public static let pointerRearRadius: CGFloat = 0.01
    public static let pointerRearRadiusMin: CGFloat = 0.003
    public static let pointerLength: CGFloat = 0.035
    public static let pointerSegments = 16
    public static let pointerRings = 12
    public static let pointerHemisphereAngle: CGFloat = 110
    public static let cursorRadius: CGFloat = 0.02
    public static let cursorMaxDistance: CGFloat = 1.5

    /// The hand controller space.
    public let hand: WebXRControllerSpace
    /// The target-ray controller space.
    public let controller: WebXRControllerSpace
    /// Whether the hand is pinched.
    public var pinched: Bool = false
    /// Whether an object is attached.
    public var attached: Bool = false
    /// The pointer geometry.
    public var pointerGeometry: BufferGeometry?
    /// The pointer cone mesh.
    public var pointerMesh: Mesh?
    /// The pointer container.
    public var pointerObject: Object3D?
    /// The cursor sphere mesh.
    public var cursorObject: Mesh?
    /// The internal raycaster.
    public var raycaster: Raycaster?
    /// The input source driving the hand.
    public var xrInputSource: WebXRInputSource?

    private static let yAxis = Vector3(0, 1, 0)
    private static let zAxis = Vector3(0, 0, 1)

    /// Creates a hand pointer model.
    public init(hand: WebXRControllerSpace, controller: WebXRControllerSpace) {
        self.hand = hand
        self.controller = controller
        super.init()
        createPointer()
    }

    /// Creates an empty pointer model.
    public required init() {
        self.hand = WebXRControllerSpace()
        self.controller = WebXRControllerSpace()
        super.init()
    }

    /// Creates the pointer geometry, cone, cursor, and raycaster.
    public func createPointer() {
        let vertexCount = (Self.pointerRings + 1) * Self.pointerSegments + 2
        let geometry = BufferGeometry()
        geometry.setAttribute(
            "position",
            BufferAttribute(TypedArray([CGFloat](repeating: 0, count: vertexCount * 3), kind: .float32), 3),
        )
        pointerGeometry = geometry
        updatePointerVertices(Self.pointerRearRadius)
        var indices: [Int] = []
        for i in 0..<Self.pointerRings {
            for j in 0..<(Self.pointerSegments - 1) {
                indices.append(i * Self.pointerSegments + j)
                indices.append(i * Self.pointerSegments + j + 1)
                indices.append((i + 1) * Self.pointerSegments + j)
                indices.append(i * Self.pointerSegments + j + 1)
                indices.append((i + 1) * Self.pointerSegments + j + 1)
                indices.append((i + 1) * Self.pointerSegments + j)
            }
            indices.append((i + 1) * Self.pointerSegments - 1)
            indices.append(i * Self.pointerSegments)
            indices.append((i + 2) * Self.pointerSegments - 1)
            indices.append(i * Self.pointerSegments)
            indices.append((i + 1) * Self.pointerSegments)
            indices.append((i + 2) * Self.pointerSegments - 1)
        }
        let frontCenterIndex = Self.pointerSegments * (1 + Self.pointerRings)
        let rearCenterIndex = Self.pointerSegments * (1 + Self.pointerRings) + 1
        for i in 0..<(Self.pointerSegments - 1) {
            indices.append(frontCenterIndex)
            indices.append(i + 1)
            indices.append(i)
            indices.append(rearCenterIndex)
            indices.append(i + Self.pointerSegments * Self.pointerRings)
            indices.append(i + Self.pointerSegments * Self.pointerRings + 1)
        }
        indices.append(frontCenterIndex)
        indices.append(0)
        indices.append(Self.pointerSegments - 1)
        indices.append(rearCenterIndex)
        indices.append(Self.pointerSegments * (Self.pointerRings + 1) - 1)
        indices.append(Self.pointerSegments * Self.pointerRings)
        geometry.setIndex(indices)
        let material = MeshBasicMaterial()
        material.transparent = true
        material.opacity = Self.pointerOpacityMin
        let cone = Mesh(geometry, material)
        cone.position.set(0, 0, -Self.pointerRearRadius)
        pointerMesh = cone
        let container = Object3D()
        container.add(cone)
        pointerObject = container
        let cursorMaterial = MeshBasicMaterial()
        cursorMaterial.transparent = true
        cursorMaterial.opacity = Self.pointerOpacityMin
        let cursor = Mesh(SphereGeometry(Self.cursorRadius, 10, 10), cursorMaterial)
        cursorObject = cursor
        container.add(cursor)
        add(container)
        container.visible = false
        raycaster = Raycaster()
    }

    private func drawVerticesRing(_ vertices: inout [CGFloat], _ base: Vector3, _ ringIndex: Int) {
        var segment = base
        let angle = (CGFloat.pi * 2) / CGFloat(Self.pointerSegments)
        for i in 0..<Self.pointerSegments {
            segment.applyAxisAngle(Self.zAxis, angle)
            let vid = ringIndex * Self.pointerSegments + i
            vertices[3 * vid] = segment.x
            vertices[3 * vid + 1] = segment.y
            vertices[3 * vid + 2] = segment.z
        }
    }

    private func updatePointerVertices(_ rearRadius: CGFloat) {
        guard let geometry = pointerGeometry else { return }
        let vertexCount = (Self.pointerRings + 1) * Self.pointerSegments + 2
        var vertices = [CGFloat](repeating: 0, count: vertexCount * 3)
        let frontBase = Vector3(
            Self.pointerFrontRadius,
            0,
            -(Self.pointerLength - rearRadius),
        )
        drawVerticesRing(&vertices, frontBase, 0)
        let hemi = CGFloat.pi * Self.pointerHemisphereAngle / 180
        var rearBase = Vector3(sin(hemi) * rearRadius, cos(hemi) * rearRadius, 0)
        for i in 0..<Self.pointerRings {
            drawVerticesRing(&vertices, rearBase, i + 1)
            rearBase.applyAxisAngle(Self.yAxis, hemi / CGFloat(Self.pointerRings * -2))
        }
        let frontCenterIndex = Self.pointerSegments * (1 + Self.pointerRings)
        let rearCenterIndex = frontCenterIndex + 1
        vertices[frontCenterIndex * 3] = 0
        vertices[frontCenterIndex * 3 + 1] = 0
        vertices[frontCenterIndex * 3 + 2] = -(Self.pointerLength - rearRadius)
        vertices[rearCenterIndex * 3] = 0
        vertices[rearCenterIndex * 3 + 1] = 0
        vertices[rearCenterIndex * 3 + 2] = rearRadius
        geometry.setAttribute("position", BufferAttribute(TypedArray(vertices, kind: .float32), 3))
    }

    private func updatePointer() {
        guard let pointerObject, let pointerMesh, let cursorObject, let pointerGeometry else { return }
        pointerObject.visible = controller.visible
        guard let indexTip = hand.joints["index-finger-tip"],
            let thumbTip = hand.joints["thumb-tip"]
        else {
            pointerObject.visible = false
            return
        }
        let distance = indexTip.position.distanceTo(thumbTip.position)
        var position = indexTip.position.clone()
        position.add(thumbTip.position)
        position.multiplyScalar(0.5)
        pointerObject.position.copy(position)
        pointerObject.quaternion.copy(controller.quaternion)
        pinched = distance <= Self.pinchThreshold
        let pinchScale = (distance - Self.pinchMin) / (Self.pinchMax - Self.pinchMin)
        let focusScale = (distance - Self.pinchMin) / (Self.pinchThreshold - Self.pinchMin)
        let coneMaterial = pointerMesh.material as? MeshBasicMaterial
        let cursorMaterial = cursorObject.material as? MeshBasicMaterial
        if pinchScale > 1 {
            updatePointerVertices(Self.pointerRearRadius)
            pointerMesh.position.set(0, 0, -Self.pointerRearRadius)
            coneMaterial?.opacity = Self.pointerOpacityMin
        } else if pinchScale > 0 {
            let rearRadius =
                (Self.pointerRearRadius - Self.pointerRearRadiusMin) * pinchScale + Self.pointerRearRadiusMin
            updatePointerVertices(rearRadius)
            if focusScale < 1 {
                pointerMesh.position.set(0, 0, -rearRadius - (1 - focusScale) * Self.pointerAdvanceMax)
                coneMaterial?.opacity =
                    Self.pointerOpacityMin + (1 - focusScale) * (Self.pointerOpacityMax - Self.pointerOpacityMin)
            } else {
                pointerMesh.position.set(0, 0, -rearRadius)
                coneMaterial?.opacity = Self.pointerOpacityMin
            }
        } else {
            updatePointerVertices(Self.pointerRearRadiusMin)
            pointerMesh.position.set(0, 0, -Self.pointerRearRadiusMin - Self.pointerAdvanceMax)
            coneMaterial?.opacity = Self.pointerOpacityMax
        }
        cursorMaterial?.opacity = coneMaterial?.opacity ?? 0
        _ = pointerGeometry
    }

    private func updateRaycaster() {
        guard let raycaster, let pointerObject else { return }
        let pointerMatrix = pointerObject.matrixWorld
        var tempMatrix = Matrix4()
        tempMatrix.extractRotation(pointerMatrix)
        var ray = raycaster.ray
        ray.origin.setFromMatrixPosition(pointerMatrix)
        var direction = Vector3(0, 0, -1)
        direction.applyMatrix4(tempMatrix)
        ray.direction = direction
        raycaster.ray = ray
    }

    /// Updates matrices, pointer scale, opacity, and the raycaster.
    public override func updateMatrixWorld(_ force: Bool = false) {
        super.updateMatrixWorld(force)
        if pointerGeometry != nil {
            updatePointer()
            updateRaycaster()
        }
    }

    /// Returns whether the hand is currently pinched.
    public func isPinched() -> Bool { pinched }

    /// Sets whether an object is attached to the pointer.
    public func setAttached(_ attached: Bool) { self.attached = attached }

    /// Returns whether an object is attached to the pointer.
    public func isAttached() -> Bool { attached }

    /// Intersects the pointer ray with an object.
    public func intersectObject(_ object: Object3D, recursive: Bool = true) -> [Raycaster.Intersection] {
        raycaster?.intersectObject(object, recursive: recursive) ?? []
    }

    /// Intersects the pointer ray with objects.
    public func intersectObjects(_ objects: [Object3D], recursive: Bool = true) -> [Raycaster.Intersection] {
        raycaster?.intersectObjects(objects, recursive: recursive) ?? []
    }

    /// Updates the cursor to the nearest intersection, or the maximum cursor distance.
    public func checkIntersections(_ objects: [Object3D], recursive: Bool = false) {
        guard let raycaster, !attached else { return }
        let intersections = raycaster.intersectObjects(objects, recursive: recursive)
        let distance = intersections.first?.distance ?? Self.cursorMaxDistance
        setCursor(distance)
    }

    /// Sets the cursor position along the pointer direction.
    public func setCursor(_ distance: CGFloat) {
        guard pointerGeometry != nil, !attached else { return }
        var direction = Vector3(0, 0, -1)
        direction.multiplyScalar(distance)
        cursorObject?.position.copy(direction)
    }

    /// Releases the pointer resources.
    public override func dispose() {
        visible = false
        xrInputSource = nil
        pointerGeometry?.dispose()
        if let material = pointerMesh?.material { material.dispose() }
        clear()
        pointerGeometry = nil
        pointerMesh = nil
        pointerObject = nil
        cursorObject = nil
        raycaster = nil
    }
}
