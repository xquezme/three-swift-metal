import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeObjects

/// Selects objects in a scene using a screen-space selection box.
///
/// ```js
/// const selectionBox = new SelectionBox( camera, scene );
/// const selectedObjects = selectionBox.select( startPoint, endPoint );
/// ```
///
/// ```swift
/// let selectionBox = SelectionBox(camera, scene)
/// let selectedObjects = selectionBox.select(startPoint, endPoint)
/// ```
@MainActor
public final class SelectionBox {
    /// The camera the scene is rendered with.
    public var camera: Camera

    /// The scene to search for selected objects.
    public var scene: Scene

    /// The start point of the selection in normalized device coordinates.
    public var startPoint: Vector3

    /// The end point of the selection in normalized device coordinates.
    public var endPoint: Vector3

    /// The selected objects.
    public var collection: [Object3D] = []

    /// The selected instance IDs keyed by instanced mesh UUID.
    public var instances: [String: [Int]] = [:]

    /// The selected batch IDs keyed by batched mesh UUID.
    public var batches: [String: [Int]] = [:]

    /// How far the perspective selection frustum extends.
    public var deep: CGFloat

    private var frustum = Frustum()

    /// Creates a selection box for the given camera and scene.
    public init(_ camera: Camera, _ scene: Scene, deep: CGFloat = .greatestFiniteMagnitude) {
        self.camera = camera
        self.scene = scene
        self.deep = deep
        startPoint = Vector3()
        endPoint = Vector3()
    }

    /// Selects objects within the box between the start and end points.
    public func select(_ startPoint: Vector3? = nil, _ endPoint: Vector3? = nil) -> [Object3D] {
        self.startPoint = startPoint ?? self.startPoint
        self.endPoint = endPoint ?? self.endPoint
        collection = []
        updateFrustum(self.startPoint, self.endPoint)
        searchChildInFrustum(frustum, scene)
        return collection
    }

    private func updateFrustum(_ startPoint: Vector3, _ endPoint: Vector3) {
        let start = startPoint
        var end = endPoint
        if start.x == end.x {
            end.x += CGFloat.ulpOfOne
        }
        if start.y == end.y {
            end.y += CGFloat.ulpOfOne
        }

        if let camera = camera as? PerspectiveCamera {
            camera.updateProjectionMatrix()
            camera.updateMatrixWorld()
        } else if let camera = camera as? OrthographicCamera {
            camera.updateProjectionMatrix()
            camera.updateMatrixWorld()
        } else {
            camera.updateMatrixWorld()
            ThreeCore.error("THREE.SelectionBox: Unsupported camera type.")
            return
        }

        if camera is PerspectiveCamera {
            var tmpPoint = start
            tmpPoint.x = min(start.x, end.x)
            tmpPoint.y = max(start.y, end.y)
            end.x = max(start.x, end.x)
            end.y = min(start.y, end.y)

            var vecNear = Vector3()
            var vecTopLeft = tmpPoint.clone()
            var vecTopRight = Vector3(end.x, tmpPoint.y, 0)
            var vecDownRight = end.clone()
            var vecDownLeft = Vector3(tmpPoint.x, end.y, 0)
            vecNear.setFromMatrixPosition(camera.matrixWorld)
            vecTopLeft.unproject(camera)
            vecTopRight.unproject(camera)
            vecDownRight.unproject(camera)
            vecDownLeft.unproject(camera)

            var temp1 = Vector3()
            var temp2 = Vector3()
            var temp3 = Vector3()
            temp1.subVectors(vecTopLeft, vecNear)
            temp2.subVectors(vecTopRight, vecNear)
            temp3.subVectors(vecDownRight, vecNear)
            temp1.normalize()
            temp2.normalize()
            temp3.normalize()
            temp1.multiplyScalar(deep)
            temp2.multiplyScalar(deep)
            temp3.multiplyScalar(deep)
            temp1.add(vecNear)
            temp2.add(vecNear)
            temp3.add(vecNear)

            frustum.planes[0].setFromCoplanarPoints(vecNear, vecTopLeft, vecTopRight)
            frustum.planes[1].setFromCoplanarPoints(vecNear, vecTopRight, vecDownRight)
            frustum.planes[2].setFromCoplanarPoints(vecDownRight, vecDownLeft, vecNear)
            frustum.planes[3].setFromCoplanarPoints(vecDownLeft, vecTopLeft, vecNear)
            frustum.planes[4].setFromCoplanarPoints(vecTopRight, vecDownRight, vecDownLeft)
            frustum.planes[5].setFromCoplanarPoints(temp3, temp2, temp1)
            frustum.planes[5].normal.multiplyScalar(-1)
        } else if camera is OrthographicCamera {
            let left = min(start.x, end.x)
            let top = max(start.y, end.y)
            let right = max(start.x, end.x)
            let down = min(start.y, end.y)

            var vecTopLeft = Vector3(left, top, -1)
            var vecTopRight = Vector3(right, top, -1)
            var vecDownRight = Vector3(right, down, -1)
            var vecDownLeft = Vector3(left, down, -1)
            var vecFarTopLeft = Vector3(left, top, 1)
            var vecFarTopRight = Vector3(right, top, 1)
            var vecFarDownRight = Vector3(right, down, 1)
            var vecFarDownLeft = Vector3(left, down, 1)

            vecTopLeft.unproject(camera)
            vecTopRight.unproject(camera)
            vecDownRight.unproject(camera)
            vecDownLeft.unproject(camera)
            vecFarTopLeft.unproject(camera)
            vecFarTopRight.unproject(camera)
            vecFarDownRight.unproject(camera)
            vecFarDownLeft.unproject(camera)

            frustum.planes[0].setFromCoplanarPoints(vecTopLeft, vecFarTopLeft, vecFarTopRight)
            frustum.planes[1].setFromCoplanarPoints(vecTopRight, vecFarTopRight, vecFarDownRight)
            frustum.planes[2].setFromCoplanarPoints(vecFarDownRight, vecFarDownLeft, vecDownLeft)
            frustum.planes[3].setFromCoplanarPoints(vecFarDownLeft, vecFarTopLeft, vecTopLeft)
            frustum.planes[4].setFromCoplanarPoints(vecTopRight, vecDownRight, vecDownLeft)
            frustum.planes[5].setFromCoplanarPoints(vecFarDownRight, vecFarTopRight, vecFarTopLeft)
            frustum.planes[5].normal.multiplyScalar(-1)
        }
    }

    private func searchChildInFrustum(_ frustum: Frustum, _ object: Object3D) {
        if object is Mesh || object is Line || object is Points {
            if let instanced = object as? InstancedMesh {
                instances[instanced.uuid] = []
                var matrix = Matrix4()
                var center = Vector3()
                var quaternion = Quaternion()
                var scale = Vector3()
                for instanceId in 0..<instanced.count {
                    matrix = instanced.getMatrixAt(instanceId)
                    matrix.decompose(&center, &quaternion, &scale)
                    center.applyMatrix4(instanced.matrixWorld)
                    if frustum.containsPoint(center) {
                        instances[instanced.uuid]?.append(instanceId)
                    }
                }
            } else if let batched = object as? BatchedMesh {
                batches[batched.uuid] = []
                var instanceId = 0
                var count = 0
                while count < batched.instanceCount {
                    if (try? batched.validateInstanceId(instanceId)) == nil {
                        instanceId += 1
                        continue
                    }
                    count += 1
                    var matrix = (try? batched.getMatrixAt(instanceId)) ?? Matrix4()
                    var center = Vector3()
                    var quaternion = Quaternion()
                    var scale = Vector3()
                    matrix.decompose(&center, &quaternion, &scale)
                    center.applyMatrix4(batched.matrixWorld)
                    if frustum.containsPoint(center) {
                        batches[batched.uuid]?.append(instanceId)
                    }
                    instanceId += 1
                }
            } else {
                let geometry: BufferGeometry?
                if let mesh = object as? Mesh {
                    geometry = mesh.geometry
                } else if let line = object as? Line {
                    geometry = line.geometry
                } else if let points = object as? Points {
                    geometry = points.geometry
                } else {
                    geometry = nil
                }
                if let geometry {
                    if geometry.boundingSphere == nil {
                        geometry.computeBoundingSphere()
                    }
                    if let boundingSphere = geometry.boundingSphere {
                        var center = boundingSphere.center.clone()
                        center.applyMatrix4(object.matrixWorld)
                        if frustum.containsPoint(center) {
                            collection.append(object)
                        }
                    }
                }
            }
        }
        if !object.children.isEmpty {
            for child in object.children {
                searchChildInFrustum(frustum, child)
            }
        }
    }
}
