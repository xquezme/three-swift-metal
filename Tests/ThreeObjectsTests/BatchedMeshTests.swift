import CoreGraphics
import Foundation
import Testing
import ThreeCore
import ThreeGeometries
import ThreeMaterials
import ThreeMath
import ThreeTextures

@testable import ThreeObjects

@MainActor
private func makeBatchedCamera() -> PerspectiveCamera {
    let camera = PerspectiveCamera()
    camera.updateMatrixWorld()
    return camera
}

@MainActor
private func makeTriangleGeometry(
    positions: [CGFloat] = [0, 0, 0, 1, 0, 0, 0, 1, 0],
    indices: [Int] = [0, 1, 2],
) -> BufferGeometry {
    let geometry = BufferGeometry()
    geometry.setAttribute("position", Float32BufferAttribute(positions, 3))
    geometry.setIndex(indices)
    return geometry
}

@MainActor
private func makeNonIndexedTriangleGeometry() -> BufferGeometry {
    let geometry = BufferGeometry()
    geometry.setAttribute(
        "position",
        Float32BufferAttribute([0, 0, 0, 1, 0, 0, 0, 1, 0], 3),
    )
    return geometry
}

@MainActor
private func makeTexturedTriangleGeometry(
    positions: [CGFloat] = [0, 0, 0, 1, 0, 0, 0, 1, 0],
    indices: [Int] = [0, 1, 2],
) -> BufferGeometry {
    let geometry = BufferGeometry()
    geometry.setAttribute("position", Float32BufferAttribute(positions, 3))
    geometry.setAttribute("normal", Float32BufferAttribute([0, 0, 1, 0, 0, 1, 0, 0, 1], 3))
    geometry.setAttribute("uv", Float32BufferAttribute([0, 0, 1, 0, 0, 1], 2))
    geometry.setIndex(indices)
    return geometry
}

@MainActor
@Suite("BatchedMesh")
struct BatchedMeshTests {
    @Test("Extending")
    func extending() {
        let object = BatchedMesh()
        let mesh: Mesh = object
        let root: Object3D = object
        #expect(mesh === object)
        #expect(root === object)
        #expect(object.id >= 0)
        #expect(!object.uuid.isEmpty)
    }

    @Test("isBatchedMesh")
    func isBatchedMesh() {
        let object = BatchedMesh()
        #expect(object.isBatchedMesh)
        #expect(object.isMesh)
        #expect(object.type == "BatchedMesh")
    }

    @Test("initializer")
    func initializer() {
        let material = MeshBasicMaterial()
        let batched = BatchedMesh(10, 5000, 10000, material)
        #expect(batched.maxInstanceCount == 10)
        #expect(batched.maxVertexCount == 5000)
        #expect(batched.maxIndexCount == 10000)
        #expect(batched.material === material)
        #expect(batched.instanceCount == 0)
        #expect(batched.geometryCount == 0)
        #expect(batched.unusedVertexCount == 5000)
        #expect(batched.unusedIndexCount == 10000)

        let defaultIndex = BatchedMesh(4, 250)
        #expect(defaultIndex.maxInstanceCount == 4)
        #expect(defaultIndex.maxVertexCount == 250)
        #expect(defaultIndex.maxIndexCount == 500)
        #expect(defaultIndex.type == "BatchedMesh")

        let arrayMaterial = BatchedMesh(2, 100, [material])
        #expect(arrayMaterial.materialArray?.count == 1)
        #expect(arrayMaterial.material === material)
    }

    @Test("defaults")
    func defaults() {
        let batched = BatchedMesh(4, 10, 20)
        #expect(batched.type == "BatchedMesh")
        #expect(batched.perObjectFrustumCulled)
        #expect(batched.sortObjects)
        #expect(batched.boundingBox == nil)
        #expect(batched.boundingSphere == nil)
        #expect(batched.customSort == nil)
        #expect(batched._geometryInitialized == false)
        #expect(batched._matricesTexture != nil)
        #expect(batched._indirectTexture != nil)
        #expect(batched._colorsTexture == nil)
        #expect(batched._matricesTexture?.width == 4)
        #expect(batched._matricesTexture?.height == 4)
        #expect(batched._indirectTexture?.width == 2)
        #expect(batched._indirectTexture?.height == 2)
        #expect(batched.multiDrawCount == 0)
        #expect(batched.mergedDrawCount == 0)
        #expect(batched.multiDrawStarts.isEmpty)
        #expect(batched.multiDrawCounts.isEmpty)
        #expect(batched.boundsIsBatchedMesh)
        #expect(batched.boundsIsMesh)
    }

    @Test("addGeometry")
    func addGeometry() throws {
        let batched = BatchedMesh(4, 1000, 2000)
        let first = BoxGeometry(1, 1, 1)
        let second = BoxGeometry(2, 2, 2)
        let firstId = try batched.addGeometry(first)
        let secondId = try batched.addGeometry(second)

        #expect(firstId == 0)
        #expect(secondId == 1)
        #expect(batched.geometryCount == 2)
        #expect(batched.unusedVertexCount == 1000 - 48)
        #expect(batched.unusedIndexCount == 2000 - 72)

        let firstRange = try batched.getGeometryRangeAt(firstId)
        #expect(firstRange.vertexStart == 0)
        #expect(firstRange.vertexCount == 24)
        #expect(firstRange.reservedVertexCount == 24)
        #expect(firstRange.indexStart == 0)
        #expect(firstRange.indexCount == 36)
        #expect(firstRange.reservedIndexCount == 36)
        #expect(firstRange.start == 0)
        #expect(firstRange.count == 36)

        let secondRange = try batched.getGeometryRangeAt(secondId)
        #expect(secondRange.vertexStart == 24)
        #expect(secondRange.vertexCount == 24)
        #expect(secondRange.indexStart == 36)
        #expect(secondRange.indexCount == 36)
        #expect(secondRange.start == 36)
        #expect(secondRange.count == 36)

        let target = BatchedMesh.GeometryRange()
        var rangeCopy = target
        _ = try batched.getGeometryRangeAt(secondId, &rangeCopy)
        #expect(rangeCopy == secondRange)

        #expect(batched.geometry.index?.array.kind == .uint16)
        #expect(batched.geometry.getAttribute("position")?.count == 1000)
        let pooledPosition = batched.geometry.getAttribute("position") as? BufferAttribute
        #expect(pooledPosition?.getX(0) == (first.getAttribute("position") as? BufferAttribute)?.getX(0))
        let pooledIndex = batched.geometry.index
        let sourceIndex = first.index
        #expect(pooledIndex?.getX(0) == sourceIndex?.getX(0))
        #expect(pooledIndex?.getX(36) == 24 + (second.index?.getX(0) ?? 0))
    }

    @Test("addGeometry reserved space")
    func addGeometryReservedSpace() throws {
        let batched = BatchedMesh(4, 1000, 2000)
        let box = BoxGeometry(1, 1, 1)
        let triangle = makeTexturedTriangleGeometry()
        let boxId = try batched.addGeometry(box, 30, 40)
        let triangleId = try batched.addGeometry(triangle)

        let boxRange = try batched.getGeometryRangeAt(boxId)
        #expect(boxRange.vertexCount == 24)
        #expect(boxRange.reservedVertexCount == 30)
        #expect(boxRange.indexCount == 36)
        #expect(boxRange.reservedIndexCount == 40)

        let triangleRange = try batched.getGeometryRangeAt(triangleId)
        #expect(triangleRange.vertexStart == 30)
        #expect(triangleRange.indexStart == 40)
        #expect(triangleRange.start == 40)
        #expect(triangleRange.count == 3)

        try batched.setGeometryAt(boxId, triangle)
        let replaced = try batched.getGeometryRangeAt(boxId)
        #expect(replaced.vertexCount == 3)
        #expect(replaced.indexCount == 3)
        #expect(replaced.reservedVertexCount == 30)
        #expect(replaced.reservedIndexCount == 40)
        #expect(replaced.start == 0)
        #expect(replaced.count == 3)

        #expect(throws: BatchedMeshError.reservedSpaceNotLargeEnough) {
            try batched.setGeometryAt(triangleId, box)
        }
    }

    @Test("addGeometry validation errors")
    func addGeometryValidation() throws {
        let indexed = BatchedMesh(4, 1000, 2000)
        _ = try indexed.addGeometry(BoxGeometry(1, 1, 1))
        #expect(throws: BatchedMeshError.indexConsistency) {
            try indexed.addGeometry(makeNonIndexedTriangleGeometry())
        }

        let missing = BatchedMesh(4, 1000, 2000)
        _ = try missing.addGeometry(BoxGeometry(1, 1, 1))
        do {
            let incomplete = BufferGeometry()
            incomplete.setAttribute("position", Float32BufferAttribute([0, 0, 0, 1, 0, 0, 0, 1, 0], 3))
            incomplete.setIndex([0, 1, 2])
            _ = try missing.addGeometry(incomplete)
            Issue.record("expected missing attribute error")
        } catch let error as BatchedMeshError {
            guard case .missingAttribute(let name) = error else {
                Issue.record("unexpected error \(error)")
                return
            }
            #expect(name == "normal" || name == "uv")
        } catch {
            Issue.record("unexpected error \(error)")
        }

        let inconsistent = BatchedMesh(4, 1000, 2000)
        _ = try inconsistent.addGeometry(makeTriangleGeometry())
        let geometry = BufferGeometry()
        geometry.setAttribute("position", Float32BufferAttribute([0, 0, 1, 1, 0, 1, 0, 1, 1], 2))
        geometry.setIndex([0, 1, 2])
        #expect(throws: BatchedMeshError.inconsistentAttribute("position")) {
            try inconsistent.addGeometry(geometry)
        }

        let normalizedMismatch = BatchedMesh(4, 1000, 2000)
        _ = try normalizedMismatch.addGeometry(makeTriangleGeometry())
        let normalizedGeometry = BufferGeometry()
        let attribute = Float32BufferAttribute([0, 0, 0, 1, 0, 0, 0, 1, 0], 3, true)
        normalizedGeometry.setAttribute("position", attribute)
        normalizedGeometry.setIndex([0, 1, 2])
        #expect(throws: BatchedMeshError.inconsistentAttribute("position")) {
            try normalizedMismatch.addGeometry(normalizedGeometry)
        }
    }

    @Test("capacity errors")
    func capacityErrors() throws {
        let vertexLimited = BatchedMesh(1, 4, 100)
        _ = try vertexLimited.addGeometry(makeTriangleGeometry())
        #expect(throws: BatchedMeshError.reservedSpaceExceedsBuffer) {
            try vertexLimited.addGeometry(makeTriangleGeometry())
        }

        let indexLimited = BatchedMesh(1, 100, 2)
        #expect(throws: BatchedMeshError.reservedSpaceExceedsBuffer) {
            try indexLimited.addGeometry(
                makeTriangleGeometry(positions: [0, 0, 0, 1, 0, 0, 0, 1, 0, 1, 1, 0], indices: [0, 1, 2, 1, 3, 2])
            )
        }

        let instances = BatchedMesh(2, 100, 200)
        let geometryId = try instances.addGeometry(makeTriangleGeometry())
        let first = try instances.addInstance(geometryId)
        let second = try instances.addInstance(geometryId)
        #expect(first == 0)
        #expect(second == 1)
        #expect(throws: BatchedMeshError.maximumItemCountReached) {
            try instances.addInstance(geometryId)
        }

        try instances.deleteInstance(first)
        let reused = try instances.addInstance(geometryId)
        #expect(reused == 0)
        #expect(instances.instanceCount == 2)
        #expect(throws: BatchedMeshError.invalidInstanceId(-1)) {
            try instances.deleteInstance(-1)
        }
        #expect(throws: BatchedMeshError.invalidInstanceId(5)) {
            try instances.getMatrixAt(5)
        }

        let geometryCapacity = BatchedMesh(4, 1000, 2000)
        _ = try geometryCapacity.addGeometry(BoxGeometry(1, 1, 1))
        #expect(throws: BatchedMeshError.maximumGeometryCountReached) {
            try geometryCapacity.setGeometryAt(4, BoxGeometry(1, 1, 1))
        }
    }

    @Test("deleteGeometry")
    func deleteGeometry() throws {
        let batched = BatchedMesh(4, 1000, 2000)
        let geometryId = try batched.addGeometry(BoxGeometry(1, 1, 1))
        let otherId = try batched.addGeometry(BoxGeometry(2, 2, 2))
        let instanceA = try batched.addInstance(geometryId)
        let instanceB = try batched.addInstance(otherId)
        let instanceC = try batched.addInstance(geometryId)

        batched.deleteGeometry(geometryId)
        #expect(batched.instanceCount == 1)
        #expect(batched._geometryInfo[geometryId].active == false)
        #expect(throws: BatchedMeshError.invalidGeometryId(geometryId)) {
            try batched.getGeometryRangeAt(geometryId)
        }
        #expect(throws: BatchedMeshError.invalidInstanceId(instanceA)) {
            try batched.getVisibleAt(instanceA)
        }
        #expect(throws: BatchedMeshError.invalidInstanceId(instanceC)) {
            try batched.getVisibleAt(instanceC)
        }
        #expect(try batched.getVisibleAt(instanceB))

        let repeated = batched.deleteGeometry(geometryId)
        #expect(repeated === batched)
        let outOfRange = batched.deleteGeometry(99)
        #expect(outOfRange === batched)
        #expect(batched.deleteGeometry(-1) === batched)

        let reusedGeometry = try batched.addGeometry(BoxGeometry(1, 1, 1))
        #expect(reusedGeometry == geometryId)
        let range = try batched.getGeometryRangeAt(reusedGeometry)
        #expect(range.vertexStart == 48)

        let reusedInstanceA = try batched.addInstance(reusedGeometry)
        let reusedInstanceB = try batched.addInstance(reusedGeometry)
        #expect(reusedInstanceA == instanceA)
        #expect(reusedInstanceB == instanceC)

        let otherInstance = try batched.addInstance(otherId)
        #expect(otherInstance == 3)
    }

    @Test("setGeometryAt")
    func setGeometryAt() throws {
        let batched = BatchedMesh(4, 1000, 2000)
        let triangle = makeTriangleGeometry()
        let geometryId = try batched.addGeometry(triangle, 24, 36)
        let instanceId = try batched.addInstance(geometryId)
        let replaced = makeTriangleGeometry(
            positions: [0, 0, 0, 2, 0, 0, 0, 2, 0],
            indices: [0, 1, 2],
        )
        try batched.setGeometryAt(geometryId, replaced)

        let range = try batched.getGeometryRangeAt(geometryId)
        #expect(range.vertexStart == 0)
        #expect(range.vertexCount == 3)
        #expect(range.indexStart == 0)
        #expect(range.indexCount == 3)
        #expect(range.reservedVertexCount == 24)
        #expect(range.reservedIndexCount == 36)

        var box = Box3()
        batched.getBoundingBoxAt(geometryId, &box)
        expectClose(box.min, Vector3(0, 0, 0))
        expectClose(box.max, Vector3(2, 2, 0))

        let pooledPosition = batched.geometry.getAttribute("position") as? BufferAttribute
        #expect(pooledPosition?.getX(1) == 2)
        #expect(pooledPosition?.getY(2) == 2)

        let otherId = try batched.addGeometry(makeTriangleGeometry())
        let liveInstance = try batched.addInstance(otherId)
        batched.deleteGeometry(geometryId)
        #expect(throws: BatchedMeshError.invalidGeometryId(geometryId)) {
            try batched.setGeometryIdAt(liveInstance, geometryId)
        }
        #expect(throws: BatchedMeshError.invalidInstanceId(instanceId)) {
            try batched.setGeometryIdAt(instanceId, otherId)
        }
    }

    @Test("setInstanceCount")
    func setInstanceCount() throws {
        let box = BoxGeometry(1, 1, 1)
        let material = MeshBasicMaterial(parameters: .init(color: 0x00ff00))
        let batchedMesh = BatchedMesh(4, 5000, 10000, material)
        let boxGeometryId = try batchedMesh.addGeometry(box)

        var boxInstanceIds: [Int] = []
        for _ in 0..<4 {
            boxInstanceIds.append(try batchedMesh.addInstance(boxGeometryId))
        }

        try batchedMesh.deleteInstance(boxInstanceIds[2])
        try batchedMesh.deleteInstance(boxInstanceIds[3])

        try batchedMesh.setInstanceCount(2)
        #expect(batchedMesh.instanceCount == 2)
    }

    @Test("setInstanceCount limits")
    func setInstanceCountLimits() throws {
        let batched = BatchedMesh(3, 100, 200)
        let geometryId = try batched.addGeometry(makeTriangleGeometry())
        let first = try batched.addInstance(geometryId)
        let second = try batched.addInstance(geometryId)
        _ = try batched.addInstance(geometryId)
        try batched.setMatrixAt(first, translationMatrix(1, 2, 3))
        try batched.setColorAt(first, Color(1, 0, 0))

        try batched.deleteInstance(second)
        #expect(throws: BatchedMeshError.instanceIdsOutsideRange(2)) {
            try batched.setInstanceCount(2)
        }

        try batched.setInstanceCount(6)
        #expect(batched.maxInstanceCount == 6)
        #expect(batched.instanceCount == 2)
        expectMatrixClose(try batched.getMatrixAt(first), translationMatrix(1, 2, 3))
        var color = Color()
        _ = try batched.getColorAt(first, &color)
        #expect(color == Color(1, 0, 0))
        #expect(try batched.addInstance(geometryId) == second)
        #expect(try batched.addInstance(geometryId) == 3)
        #expect(try batched.addInstance(geometryId) == 4)
        #expect(try batched.addInstance(geometryId) == 5)
        #expect(throws: BatchedMeshError.maximumItemCountReached) {
            try batched.addInstance(geometryId)
        }
        #expect(throws: BatchedMeshError.instanceIdsOutsideRange(-1)) {
            try batched.setInstanceCount(-1)
        }
    }

    @Test("setGeometrySize")
    func setGeometrySize() throws {
        let material = MeshBasicMaterial()
        let camera = PerspectiveCamera()
        camera.updateMatrixWorld()

        let batchedMesh = BatchedMesh(4, 1000, 2000, material)
        batchedMesh.perObjectFrustumCulled = false
        batchedMesh.sortObjects = false
        _ = try batchedMesh.addGeometry(BoxGeometry())
        let geometryId = try batchedMesh.addGeometry(BoxGeometry())
        _ = try batchedMesh.addInstance(geometryId)

        batchedMesh.updateDrawParameters(camera)

        try batchedMesh.setGeometrySize(70000, 2000)
        batchedMesh.updateDrawParameters(camera)

        let range = try batchedMesh.getGeometryRangeAt(geometryId)
        #expect(batchedMesh.geometry.index?.array.kind == .uint32)
        #expect(batchedMesh._multiDrawStarts[0] == range.start * 4)

        #expect(throws: BatchedMeshError.geometryVerticesInUse(10)) {
            try batchedMesh.setGeometrySize(10, 2000)
        }
        do {
            try batchedMesh.setGeometrySize(10, 2000)
            Issue.record("expected vertex range error")
        } catch {
            #expect(error.localizedDescription.contains("outside the range 10."))
        }
    }

    @Test("setGeometrySize limits")
    func setGeometrySizeLimits() throws {
        let batched = BatchedMesh(2, 100, 100)
        _ = try batched.addGeometry(
            makeTriangleGeometry(positions: [0, 0, 0, 1, 0, 0, 0, 1, 0, 1, 1, 0], indices: [0, 1, 2, 1, 3, 2])
        )
        #expect(throws: BatchedMeshError.geometryVerticesInUse(3)) {
            try batched.setGeometrySize(3, 100)
        }
        #expect(throws: BatchedMeshError.geometryIndicesInUse(5)) {
            try batched.setGeometrySize(100, 5)
        }
        try batched.setGeometrySize(50, 50)
        #expect(batched.maxVertexCount == 50)
        #expect(batched.maxIndexCount == 50)
        #expect(batched.unusedVertexCount == 46)
        #expect(batched.unusedIndexCount == 44)
    }

    @Test("optimize")
    func optimize() throws {
        let batched = BatchedMesh(4, 1000, 2000)
        let first = BoxGeometry(1, 1, 1)
        let second = BoxGeometry(1, 1, 1)
        let third = BoxGeometry(1, 1, 1)
        let firstId = try batched.addGeometry(first)
        let secondId = try batched.addGeometry(second)
        let thirdId = try batched.addGeometry(third)
        batched.deleteGeometry(secondId)

        let before = try batched.getGeometryRangeAt(thirdId)
        #expect(before.vertexStart == 48)
        #expect(before.indexStart == 72)

        batched.optimize()

        let firstRange = try batched.getGeometryRangeAt(firstId)
        #expect(firstRange.vertexStart == 0)
        #expect(firstRange.indexStart == 0)
        let thirdRange = try batched.getGeometryRangeAt(thirdId)
        #expect(thirdRange.vertexStart == 24)
        #expect(thirdRange.indexStart == 36)
        #expect(thirdRange.start == 36)
        #expect(thirdRange.count == 36)
        #expect(batched.unusedVertexCount == 1000 - 48)
        #expect(batched.unusedIndexCount == 2000 - 72)

        let sourceIndex = third.index
        let pooledIndex = batched.geometry.index
        let pooledPosition = batched.geometry.getAttribute("position") as? BufferAttribute
        let sourcePosition = third.getAttribute("position") as? BufferAttribute
        if let sourceIndex, let pooledIndex, let pooledPosition, let sourcePosition {
            for index in 0..<sourceIndex.count {
                #expect(pooledIndex.getX(36 + index) == 24 + sourceIndex.getX(index))
            }
            for index in 0..<sourcePosition.count {
                #expect(pooledPosition.getX(24 + index) == sourcePosition.getX(index))
                #expect(pooledPosition.getY(24 + index) == sourcePosition.getY(index))
                #expect(pooledPosition.getZ(24 + index) == sourcePosition.getZ(index))
            }
        } else {
            Issue.record("missing pooled attributes")
        }

        var box = Box3()
        batched.getBoundingBoxAt(thirdId, &box)
        expectClose(box.min, Vector3(-0.5, -0.5, -0.5))
        expectClose(box.max, Vector3(0.5, 0.5, 0.5))

        let fourthId = try batched.addGeometry(BoxGeometry(1, 1, 1))
        #expect(fourthId == secondId)
        let fourthRange = try batched.getGeometryRangeAt(fourthId)
        #expect(fourthRange.vertexStart == 48)
        #expect(fourthRange.indexStart == 72)
    }

    @Test("bounds")
    func bounds() throws {
        let batched = BatchedMesh(4, 1000, 2000)
        let unitBox = BoxGeometry(1, 1, 1)
        let doubledBox = BoxGeometry(2, 2, 2)
        let unitId = try batched.addGeometry(unitBox)
        let doubledId = try batched.addGeometry(doubledBox)
        let firstInstance = try batched.addInstance(unitId)
        let secondInstance = try batched.addInstance(doubledId)
        try batched.setMatrixAt(firstInstance, translationMatrix(-2, 0, 0))
        try batched.setMatrixAt(secondInstance, translationMatrix(4, 0, 0))

        var geometryBox = Box3()
        #expect(batched.getBoundingBoxAt(unitId, &geometryBox) != nil)
        expectClose(geometryBox.min, Vector3(-0.5, -0.5, -0.5))
        expectClose(geometryBox.max, Vector3(0.5, 0.5, 0.5))
        #expect(batched.getBoundingBoxAt(99) == nil)

        var geometrySphere = Sphere()
        #expect(batched.getBoundingSphereAt(unitId, &geometrySphere) != nil)
        expectClose(geometrySphere.center, Vector3(0, 0, 0))
        expectClose(geometrySphere.radius, (3.0 as CGFloat).squareRoot() / 2)
        #expect(batched.getBoundingSphereAt(99) == nil)

        #expect(batched.boundingBox == nil)
        batched.computeBoundingBox()
        #expect(batched.boundingBox != nil)
        expectClose(batched.boundingBox?.min ?? Vector3(), Vector3(-2.5, -1, -1))
        expectClose(batched.boundingBox?.max ?? Vector3(), Vector3(5, 1, 1))

        batched.computeBoundingSphere()
        #expect(batched.boundingSphere != nil)
        #expect(batched.boundingSphere?.isEmpty() == false)

        var objectBounds = Box3()
        objectBounds.setFromObject(batched)
        expectClose(objectBounds.min, Vector3(-2.5, -1, -1))
        expectClose(objectBounds.max, Vector3(5, 1, 1))
        #expect(batched.boundsBoundingBox != nil)
        #expect(batched.boundsBoundingSphere != nil)

        try batched.deleteInstance(firstInstance)
        batched.computeBoundingBox()
        expectClose(batched.boundingBox?.min ?? Vector3(), Vector3(3, -1, -1))
        expectClose(batched.boundingBox?.max ?? Vector3(), Vector3(5, 1, 1))
    }

    @Test("instance state")
    func instanceState() throws {
        let batched = BatchedMesh(4, 1000, 2000)
        let unitId = try batched.addGeometry(makeTriangleGeometry())
        let secondId = try batched.addGeometry(makeTriangleGeometry())
        let first = try batched.addInstance(unitId)
        let second = try batched.addInstance(unitId)

        expectMatrixClose(try batched.getMatrixAt(first), Matrix4())
        let matrix = translationMatrix(1, 2, 3)
        try batched.setMatrixAt(first, matrix)
        expectMatrixClose(try batched.getMatrixAt(first), matrix)
        var target = Matrix4()
        _ = try batched.getMatrixAt(first, &target)
        expectMatrixClose(target, matrix)
        #expect(throws: BatchedMeshError.invalidInstanceId(9)) {
            try batched.setMatrixAt(9, matrix)
        }

        var color = Color()
        _ = try batched.getColorAt(first, &color)
        #expect(color == Color(1, 1, 1))
        var vectorColor = Vector4()
        _ = try batched.getColorAt(first, &vectorColor)
        #expect(vectorColor == Vector4(1, 1, 1, 1))
        #expect(batched._colorsTexture == nil)

        try batched.setColorAt(second, Color(1, 0, 0))
        #expect(batched._colorsTexture != nil)
        _ = try batched.getColorAt(second, &color)
        #expect(color == Color(1, 0, 0))
        _ = try batched.getColorAt(second, &vectorColor)
        #expect(vectorColor == Vector4(1, 0, 0, 1))

        try batched.setColorAt(first, Vector4(0, 1, 0, 0.25))
        _ = try batched.getColorAt(first, &color)
        #expect(color == Color(0, 1, 0))
        _ = try batched.getColorAt(first, &vectorColor)
        #expect(vectorColor == Vector4(0, 1, 0, 0.25))
        var returnedColor = Color()
        returnedColor = try batched.getColorAt(first)
        #expect(returnedColor == Color(0, 1, 0))

        #expect(try batched.getVisibleAt(first))
        #expect(try batched.isVisibleAt(first))
        try batched.setVisibleAt(first, false)
        #expect(try batched.getVisibleAt(first) == false)
        try batched.setVisibleAt(first, false)
        try batched.setVisibleAt(first, true)
        #expect(try batched.isVisibleAt(first))
        #expect(throws: BatchedMeshError.invalidInstanceId(-1)) {
            try batched.setVisibleAt(-1, true)
        }

        #expect(try batched.getGeometryIdAt(first) == unitId)
        try batched.setGeometryIdAt(first, secondId)
        #expect(try batched.getGeometryIdAt(first) == secondId)
        #expect(throws: BatchedMeshError.invalidGeometryId(99)) {
            try batched.setGeometryIdAt(first, 99)
        }
        #expect(throws: BatchedMeshError.invalidInstanceId(99)) {
            try batched.setGeometryIdAt(99, secondId)
        }

        try batched.deleteInstance(second)
        let reused = try batched.addInstance(unitId)
        #expect(reused == second)
        _ = try batched.getColorAt(reused, &color)
        #expect(color == Color(1, 1, 1))
        expectMatrixClose(try batched.getMatrixAt(reused), Matrix4())
    }

    @Test("multi draw parameters")
    func multiDrawParameters() throws {
        let material = MeshBasicMaterial()
        let batched = BatchedMesh(4, 1000, 2000, material)
        let geometryId = try batched.addGeometry(BoxGeometry(1, 1, 1))
        let farInstance = try batched.addInstance(geometryId)
        let nearInstance = try batched.addInstance(geometryId)
        try batched.setMatrixAt(farInstance, translationMatrix(0, 0, -5))
        try batched.setMatrixAt(nearInstance, translationMatrix(0, 0, -2))
        let camera = makeBatchedCamera()

        batched.updateDrawParameters(camera)
        #expect(batched.multiDrawCount == 2)
        #expect(batched.multiDrawBytesPerElement == 2)
        #expect(batched.indirectInstanceIds == [nearInstance, farInstance])
        #expect(batched.multiDrawStarts == [0, 0])
        #expect(batched.multiDrawCounts == [36, 36])

        batched.updateDrawParameters(camera, batched.geometry, material, .merged)
        #expect(batched.multiDrawCount == 2)
        #expect(batched.mergedDrawCount == 1)
        #expect(batched.mergedDrawStarts == [0])
        #expect(batched.mergedDrawCounts == [36])
        #expect(batched.mergedDrawInstanceCounts == [2])

        batched.sortObjects = false
        batched.updateDrawParameters(camera)
        #expect(batched.indirectInstanceIds == [farInstance, nearInstance])

        batched.sortObjects = true
        material.transparent = true
        batched.updateDrawParameters(camera)
        #expect(batched.indirectInstanceIds == [farInstance, nearInstance])

        material.transparent = false
        try batched.setVisibleAt(nearInstance, false)
        batched.updateDrawParameters(camera)
        #expect(batched.multiDrawCount == 1)
        #expect(batched.indirectInstanceIds == [farInstance])

        try batched.setVisibleAt(nearInstance, true)
        var sortedIndices: [Int] = []
        batched.setCustomSort { list, sortCamera in
            #expect(sortCamera === camera)
            list.sort { $0.index < $1.index }
            sortedIndices = list.map(\.index)
        }
        batched.updateDrawParameters(camera)
        #expect(sortedIndices == [farInstance, nearInstance])
        #expect(batched.indirectInstanceIds == [farInstance, nearInstance])

        batched.setCustomSort(nil)
        #expect(batched.customSort == nil)
    }

    @Test("per-object frustum culling")
    func perObjectFrustumCulling() throws {
        let batched = BatchedMesh(4, 1000, 2000, MeshBasicMaterial())
        let geometryId = try batched.addGeometry(BoxGeometry(1, 1, 1))
        let visibleInstance = try batched.addInstance(geometryId)
        let behindInstance = try batched.addInstance(geometryId)
        try batched.setMatrixAt(visibleInstance, translationMatrix(0, 0, -3))
        try batched.setMatrixAt(behindInstance, translationMatrix(0, 0, 3))
        let camera = makeBatchedCamera()

        batched.perObjectFrustumCulled = true
        batched.updateDrawParameters(camera)
        #expect(batched.multiDrawCount == 1)
        #expect(batched.indirectInstanceIds == [visibleInstance])

        batched.perObjectFrustumCulled = false
        batched.updateDrawParameters(camera)
        #expect(batched.multiDrawCount == 2)
        #expect(Set(batched.indirectInstanceIds) == Set([visibleInstance, behindInstance]))
    }

    @Test("wireframe draw parameters")
    func wireframeDrawParameters() throws {
        let material = MeshBasicMaterial()
        material.wireframe = true
        let batched = BatchedMesh(2, 1000, 2000, material)
        let geometryId = try batched.addGeometry(BoxGeometry(1, 1, 1))
        _ = try batched.addInstance(geometryId)
        batched.perObjectFrustumCulled = false
        batched.sortObjects = false
        batched.updateDrawParameters(makeBatchedCamera())
        #expect(batched.multiDrawBytesPerElement == 2)
        #expect(batched.multiDrawCounts == [72])
    }

    @Test("array camera draw parameters")
    func arrayCameraDrawParameters() throws {
        let subCamera = PerspectiveCamera()
        subCamera.updateMatrixWorld()
        let camera = ArrayCamera([subCamera])
        camera.updateMatrixWorld()
        let batched = BatchedMesh(2, 1000, 2000, MeshBasicMaterial())
        let geometryId = try batched.addGeometry(BoxGeometry(1, 1, 1))
        let instanceId = try batched.addInstance(geometryId)
        try batched.setMatrixAt(instanceId, translationMatrix(0, 0, -2))
        batched.updateDrawParameters(camera)
        #expect(batched.multiDrawCount == 1)
        #expect(batched.indirectInstanceIds == [instanceId])
    }

    @Test("raycast")
    func raycast() throws {
        let batched = BatchedMesh(4, 1000, 2000, MeshBasicMaterial())
        let geometryId = try batched.addGeometry(BoxGeometry(1, 1, 1))
        _ = try batched.addInstance(geometryId)
        let second = try batched.addInstance(geometryId)
        try batched.setMatrixAt(second, translationMatrix(3, 0, 0))
        batched.updateMatrixWorld(true)

        let raycaster = Raycaster(Vector3(3, 0, 2), Vector3(0, 0, -1))
        var intersections: [Raycaster.Intersection] = []
        _ = batched.raycast(raycaster, &intersections)
        #expect(!intersections.isEmpty)
        if let hit = intersections.first {
            #expect(hit.batchId == second)
            #expect(hit.object === batched)
            expectClose(hit.distance, 1.5)
        }

        try batched.setVisibleAt(second, false)
        intersections = []
        _ = batched.raycast(raycaster, &intersections)
        #expect(intersections.isEmpty)

        try batched.setVisibleAt(second, true)
        let otherGeometryId = try batched.addGeometry(BoxGeometry(1, 1, 1))
        #expect(otherGeometryId == 1)
    }

    @Test("non-indexed geometry")
    func nonIndexedGeometry() throws {
        let batched = BatchedMesh(2, 100, 200)
        let firstId = try batched.addGeometry(makeNonIndexedTriangleGeometry())
        let secondId = try batched.addGeometry(makeNonIndexedTriangleGeometry())
        let firstRange = try batched.getGeometryRangeAt(firstId)
        #expect(firstRange.indexStart == -1)
        #expect(firstRange.indexCount == -1)
        #expect(firstRange.reservedIndexCount == -1)
        #expect(firstRange.vertexStart == 0)
        #expect(firstRange.vertexCount == 3)
        #expect(firstRange.start == 0)
        #expect(firstRange.count == 3)
        let secondRange = try batched.getGeometryRangeAt(secondId)
        #expect(secondRange.vertexStart == 3)
        #expect(secondRange.start == 3)
        #expect(secondRange.count == 3)
        #expect(batched.geometry.index == nil)

        let instanceId = try batched.addInstance(firstId)
        try batched.setMatrixAt(instanceId, translationMatrix(0, 0, 0))
        batched.perObjectFrustumCulled = false
        batched.updateDrawParameters(makeBatchedCamera())
        #expect(batched.multiDrawBytesPerElement == 1)
        #expect(batched.multiDrawCount == 1)
        #expect(batched.multiDrawStarts == [0])
        #expect(batched.multiDrawCounts == [3])

        var box = Box3()
        batched.getBoundingBoxAt(firstId, &box)
        expectClose(box.min, Vector3(0, 0, 0))
        expectClose(box.max, Vector3(1, 1, 0))
    }

    @Test("copy, clone, and dispose")
    func copyCloneDispose() throws {
        let source = BatchedMesh(4, 1000, 2000, MeshBasicMaterial())
        let firstGeometry = makeTriangleGeometry()
        let secondGeometry = makeTriangleGeometry(
            positions: [0, 0, 0, 2, 0, 0, 0, 2, 0],
            indices: [0, 1, 2],
        )
        let firstId = try source.addGeometry(firstGeometry)
        let secondId = try source.addGeometry(secondGeometry)
        let firstInstance = try source.addInstance(firstId)
        let secondInstance = try source.addInstance(secondId)
        try source.setMatrixAt(firstInstance, translationMatrix(1, 2, 3))
        try source.setColorAt(firstInstance, Color(1, 0, 0))
        try source.setVisibleAt(secondInstance, false)
        source.computeBoundingBox()
        source.computeBoundingSphere()
        var cachedBox = Box3()
        source.getBoundingBoxAt(firstId, &cachedBox)

        let clone = source.clone()
        #expect(clone !== source)
        #expect(clone.maxInstanceCount == 4)
        #expect(clone.maxVertexCount == 1000)
        #expect(clone.maxIndexCount == 2000)
        #expect(clone.instanceCount == 2)
        #expect(clone.type == "BatchedMesh")
        #expect(clone.geometry !== source.geometry)
        #expect(clone._matricesTexture !== source._matricesTexture)
        #expect(clone._indirectTexture !== source._indirectTexture)
        #expect(clone._colorsTexture !== source._colorsTexture)
        #expect(try clone.getGeometryRangeAt(firstId) == (try source.getGeometryRangeAt(firstId)))
        #expect(try clone.getGeometryRangeAt(secondId) == (try source.getGeometryRangeAt(secondId)))
        expectMatrixClose(try clone.getMatrixAt(firstInstance), translationMatrix(1, 2, 3))
        #expect(try clone.getVisibleAt(secondInstance) == false)
        var cloneColor = Color()
        _ = try clone.getColorAt(firstInstance, &cloneColor)
        #expect(cloneColor == Color(1, 0, 0))
        #expect(clone.boundingBox != nil)
        #expect(clone.boundingBox == source.boundingBox)
        #expect(clone.boundingSphere != nil)
        var cloneBox = Box3()
        clone.getBoundingBoxAt(firstId, &cloneBox)
        #expect(cloneBox == cachedBox)

        try clone.setMatrixAt(firstInstance, translationMatrix(9, 9, 9))
        expectMatrixClose(try source.getMatrixAt(firstInstance), translationMatrix(1, 2, 3))
        try clone.setColorAt(firstInstance, Color(0, 0, 1))
        var sourceColor = Color()
        _ = try source.getColorAt(firstInstance, &sourceColor)
        #expect(sourceColor == Color(1, 0, 0))

        let copied = BatchedMesh()
        copied.copy(source)
        #expect(copied.maxInstanceCount == 4)
        #expect(copied.instanceCount == 2)
        expectMatrixClose(try copied.getMatrixAt(firstInstance), translationMatrix(1, 2, 3))

        clone.dispose()
        #expect(clone._matricesTexture == nil)
        #expect(clone._indirectTexture == nil)
        #expect(clone._colorsTexture == nil)
        #expect(source._matricesTexture != nil)
        #expect(source._indirectTexture != nil)
        #expect(source._colorsTexture != nil)
    }

    @Test("json round trip")
    func jsonRoundTrip() throws {
        let source = BatchedMesh(4, 1000, 2000, MeshBasicMaterial())
        source.name = "batch"
        let firstGeometry = BoxGeometry(1, 1, 1)
        let secondGeometry = BoxGeometry(2, 2, 2)
        let firstId = try source.addGeometry(firstGeometry)
        let secondId = try source.addGeometry(secondGeometry)
        let firstInstance = try source.addInstance(firstId)
        let secondInstance = try source.addInstance(secondId)
        let thirdInstance = try source.addInstance(firstId)
        try source.setMatrixAt(firstInstance, translationMatrix(1, 0, 0))
        try source.setMatrixAt(secondInstance, translationMatrix(0, 2, 0))
        try source.setColorAt(firstInstance, Color(1, 0, 0))
        try source.setVisibleAt(secondInstance, false)
        try source.deleteInstance(thirdInstance)
        source.computeBoundingBox()
        source.computeBoundingSphere()
        var cachedBox = Box3()
        source.getBoundingBoxAt(firstId, &cachedBox)

        let json = source.toJSON()
        let metadata = json["metadata"] as? [String: Any]
        #expect(metadata?["generator"] as? String == "Object3D.toJSON")
        let object = json["object"] as? [String: Any]
        #expect(object?["type"] as? String == "BatchedMesh")
        #expect(object?["name"] as? String == "batch")
        #expect(object?["maxInstanceCount"] as? Int == 4)
        #expect(object?["geometryCount"] as? Int == 2)
        #expect((object?["geometryInfo"] as? [[String: Any]])?.count == 2)
        #expect((object?["instanceInfo"] as? [[String: Any]])?.count == 3)
        #expect(object?["geometry"] != nil)
        #expect(object?["matricesTexture"] != nil)
        #expect(object?["indirectTexture"] != nil)
        #expect(object?["colorsTexture"] != nil)
        #expect((object?["geometry"] != nil))
        #expect(JSONSerialization.isValidJSONObject(json))

        let data = try JSONSerialization.data(withJSONObject: json)
        let root = try JSONSerialization.jsonObject(with: data)
        let parsed = try #require(root as? [String: Any])

        let restored = BatchedMesh()
        restored.fromJSON(parsed)
        #expect(restored.type == "BatchedMesh")
        #expect(restored.name == "batch")
        #expect(restored.maxInstanceCount == 4)
        #expect(restored.maxVertexCount == 1000)
        #expect(restored.maxIndexCount == 2000)
        #expect(restored.instanceCount == 2)
        #expect(restored.geometryCount == 2)
        #expect(restored._availableInstanceIds == [thirdInstance])
        #expect(restored._geometryInitialized)
        #expect(restored.geometry !== source.geometry)
        #expect(try restored.getGeometryRangeAt(firstId) == (try source.getGeometryRangeAt(firstId)))
        #expect(try restored.getGeometryRangeAt(secondId) == (try source.getGeometryRangeAt(secondId)))
        expectMatrixClose(try restored.getMatrixAt(firstInstance), translationMatrix(1, 0, 0))
        expectMatrixClose(try restored.getMatrixAt(secondInstance), translationMatrix(0, 2, 0))
        #expect(try restored.getVisibleAt(secondInstance) == false)
        var color = Color()
        _ = try restored.getColorAt(firstInstance, &color)
        #expect(color == Color(1, 0, 0))
        #expect(restored.boundingBox == source.boundingBox)
        #expect(restored.boundingBox != nil)
        #expect(restored.boundingSphere != nil)
        var restoredBox = Box3()
        restored.getBoundingBoxAt(firstId, &restoredBox)
        #expect(restoredBox == cachedBox)
        #expect(try restored.addInstance(firstId) == thirdInstance)

        restored.perObjectFrustumCulled = false
        restored.updateDrawParameters(makeBatchedCamera())
        #expect(restored.multiDrawCount == 2)

        let raycaster = Raycaster(Vector3(1, 0, 2), Vector3(0, 0, -1))
        var intersections: [Raycaster.Intersection] = []
        _ = restored.raycast(raycaster, &intersections)
        #expect(!intersections.isEmpty)
        #expect(intersections.first?.batchId == firstInstance)
    }

    @Test("json malformed fields are tolerated")
    func jsonMalformed() {
        let batched = BatchedMesh()
        batched.fromJSON(["maxInstanceCount": "bad", "geometryInfo": "bad"])
        #expect(batched.maxInstanceCount == 0)
        #expect(batched.instanceCount == 0)
        #expect(batched._matricesTexture != nil)
        #expect(batched._indirectTexture != nil)
    }
}
