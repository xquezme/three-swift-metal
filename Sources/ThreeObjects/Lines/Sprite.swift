import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath

/// A plane that always faces the camera, usually with a partially transparent texture.
///
/// ```js
/// const material = new THREE.SpriteMaterial( { map: texture } );
/// const sprite = new THREE.Sprite( material );
/// scene.add( sprite );
/// ```
///
/// ```swift
/// let material = SpriteMaterial(parameters: .init(map: texture))
/// let sprite = Sprite(material)
/// scene.add(sprite)
/// ```
@MainActor
@ThreeFlag("isSprite")
open class Sprite: Object3D {
    private static var sharedGeometry: BufferGeometry?

    /// The sprite geometry.
    public var geometry: BufferGeometry

    /// The sprite material.
    public var material: SpriteMaterial = SpriteMaterial()

    /// The anchor point of the sprite, and the point around which it rotates.
    public var center: Vector2 = Vector2(0.5, 0.5)

    /// The number of instances of this sprite.
    public var count: Int = 1

    public required init() {
        geometry = Self.makeSharedGeometry()
        super.init()
        type = "Sprite"
    }

    /// Creates a sprite with the given material.
    public convenience init(_ material: SpriteMaterial) {
        self.init()
        self.material = material
    }

    private static func makeSharedGeometry() -> BufferGeometry {
        if let sharedGeometry {
            return sharedGeometry
        }
        let geometry = BufferGeometry()
        let float32Array = TypedArray(
            [
                -0.5, -0.5, 0, 0, 0,
                0.5, -0.5, 0, 1, 0,
                0.5, 0.5, 0, 1, 1,
                -0.5, 0.5, 0, 0, 1,
            ],
            kind: .float32,
        )
        let interleavedBuffer = InterleavedBuffer(float32Array, 5)
        geometry.setIndex([0, 1, 2, 0, 2, 3])
        geometry.setAttribute(
            "position",
            InterleavedBufferAttribute(interleavedBuffer, 3, 0, false),
        )
        geometry.setAttribute(
            "uv",
            InterleavedBufferAttribute(interleavedBuffer, 2, 3, false),
        )
        sharedGeometry = geometry
        return geometry
    }

    open override func intersectsFrustum(_ frustum: Any) -> Bool {
        if let frustum = frustum as? Frustum {
            return frustum.intersectsSprite(self)
        }
        if let frustumArray = frustum as? FrustumArray {
            return frustumArray.intersectsSprite(self)
        }
        return super.intersectsFrustum(frustum)
    }

    open override func raycast(
        _ raycaster: Raycaster,
        _ intersects: inout [Raycaster.Intersection],
    ) -> Bool {
        guard let camera = raycaster.camera else { return true }

        var worldScale = Vector3()
        worldScale.setFromMatrixScale(matrixWorld)

        let viewWorldMatrix = camera.matrixWorld

        var modelViewMatrix = Matrix4()
        modelViewMatrix.multiplyMatrices(camera.matrixWorldInverse, matrixWorld)
        self.modelViewMatrix = modelViewMatrix

        var mvPosition = Vector3()
        mvPosition.setFromMatrixPosition(modelViewMatrix)

        if camera.isPerspectiveCamera && !material.sizeAttenuation {
            worldScale.multiplyScalar(-mvPosition.z)
        }

        let rotation = material.rotation
        var sinValue: CGFloat?
        var cosValue: CGFloat?
        if rotation != 0 {
            sinValue = sin(rotation)
            cosValue = cos(rotation)
        }

        let center = self.center

        func transformVertex(_ position: Vector3) -> Vector3 {
            var aligned = Vector2(position.x - center.x, position.y - center.y)
            aligned.x += 0.5
            aligned.y += 0.5
            aligned.x *= worldScale.x
            aligned.y *= worldScale.y

            var rotated = Vector2()
            if let sinValue, let cosValue {
                rotated.x = cosValue * aligned.x - sinValue * aligned.y
                rotated.y = sinValue * aligned.x + cosValue * aligned.y
            } else {
                rotated = aligned
            }

            var vertex = mvPosition
            vertex.x += rotated.x
            vertex.y += rotated.y
            vertex.applyMatrix4(viewWorldMatrix)
            return vertex
        }

        let vA = transformVertex(Vector3(-0.5, -0.5, 0))
        let vB = transformVertex(Vector3(0.5, -0.5, 0))
        let vC = transformVertex(Vector3(0.5, 0.5, 0))
        let uvA = Vector2(0, 0)
        let uvB = Vector2(1, 0)
        let uvC = Vector2(1, 1)

        var intersectPoint = Vector3()
        var hit = raycaster.ray.intersectTriangle(vA, vB, vC, false, &intersectPoint)

        let finalA = vA
        var finalB = vB
        let finalC = vC
        let finalUVA = uvA
        var finalUVB = uvB
        let finalUVC = uvC

        if hit == nil {
            let vB2 = transformVertex(Vector3(-0.5, 0.5, 0))
            finalB = vB2
            finalUVB = Vector2(0, 1)
            hit = raycaster.ray.intersectTriangle(vA, vC, vB2, false, &intersectPoint)
            if hit == nil { return true }
        }

        let distance = raycaster.ray.origin.distanceTo(intersectPoint)
        if distance < raycaster.near || distance > raycaster.far { return true }

        var barycoord = Vector3()
        Triangle.getBarycoord(intersectPoint, finalA, finalB, finalC, &barycoord)
        var uv = Vector2()
        uv.x = finalUVA.x * barycoord.x + finalUVB.x * barycoord.y + finalUVC.x * barycoord.z
        uv.y = finalUVA.y * barycoord.x + finalUVB.y * barycoord.y + finalUVC.y * barycoord.z

        var intersection = Raycaster.Intersection(
            distance: distance,
            point: intersectPoint,
            object: self,
        )
        intersection.uv = uv
        intersects.append(intersection)
        return true
    }

    @discardableResult
    open override func copy(_ source: Object3D, recursive: Bool = true) -> Self {
        super.copy(source, recursive: recursive)
        if let source = source as? Sprite {
            center.copy(source.center)
            material = source.material
            geometry = source.geometry
            count = source.count
        }
        return self
    }

    open override func toJSON() -> [String: Any] {
        var meta: [String: Any] = [:]
        return addingObjectJSONMetadata(toJSON(&meta))
    }

    open override func toJSON(_ meta: inout [String: Any]) -> [String: Any] {
        var data = super.toJSON(&meta)
        if var object = data["object"] as? [String: Any] {
            object["center"] = center.toArray()
            data["object"] = object
        }
        return data
    }
}

extension Sprite: @MainActor SpriteFrustumSource {}
