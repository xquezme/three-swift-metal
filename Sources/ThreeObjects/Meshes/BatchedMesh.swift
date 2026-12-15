import CoreGraphics
import Foundation
import ThreeCore
import ThreeGeometries
import ThreeMacros
import ThreeMaterials
import ThreeMath
import ThreeTextures

/// Errors thrown by `BatchedMesh` capacity and identifier validation.
///
/// ```js
/// try {
///   batchedMesh.addInstance( geometryId );
/// } catch ( error ) {
///   console.error( error.message );
/// }
/// ```
///
/// ```swift
/// do {
///     try batchedMesh.addInstance(geometryId)
/// } catch {
///     print(error.localizedDescription)
/// }
/// ```
public enum BatchedMeshError: Swift.Error, Sendable, Equatable, LocalizedError {
    /// A geometry does not consistently use an index buffer.
    case indexConsistency

    /// A geometry is missing an attribute required by the batch.
    case missingAttribute(String)

    /// A geometry attribute has a different item size or normalized flag.
    case inconsistentAttribute(String)

    /// The maximum number of instances has been reached.
    case maximumItemCountReached

    /// The maximum geometry slot count has been reached.
    case maximumGeometryCountReached

    /// Reserving space would exceed the batch vertex or index capacity.
    case reservedSpaceExceedsBuffer

    /// The geometry does not fit the reserved batch space.
    case reservedSpaceNotLargeEnough

    /// The instance identifier is out of range or deleted.
    case invalidInstanceId(Int)

    /// The geometry identifier is out of range or deleted.
    case invalidGeometryId(Int)

    /// Instance identifiers outside the requested capacity are in use.
    case instanceIdsOutsideRange(Int)

    /// Geometry vertex ranges outside the requested capacity are in use.
    case geometryVerticesInUse(Int)

    /// Geometry index ranges outside the requested capacity are in use.
    case geometryIndicesInUse(Int)

    public var errorDescription: String? {
        switch self {
        case .indexConsistency:
            return "THREE.BatchedMesh: All geometries must consistently have \"index\"."
        case .missingAttribute(let name):
            return
                "THREE.BatchedMesh: Added geometry missing \"\(name)\". All geometries must have consistent attributes."
        case .inconsistentAttribute(let name):
            return
                "THREE.BatchedMesh: Added geometry attribute \"\(name)\" has an inconsistent itemSize or normalized value."
        case .maximumItemCountReached:
            return "THREE.BatchedMesh: Maximum item count reached."
        case .maximumGeometryCountReached:
            return "THREE.BatchedMesh: Maximum geometry count reached."
        case .reservedSpaceExceedsBuffer:
            return "THREE.BatchedMesh: Reserved space request exceeds the maximum buffer size."
        case .reservedSpaceNotLargeEnough:
            return "THREE.BatchedMesh: Reserved space not large enough for provided geometry."
        case .invalidInstanceId(let instanceId):
            return
                "THREE.BatchedMesh: Invalid instanceId \(instanceId). Instance is either out of range or has been deleted."
        case .invalidGeometryId(let geometryId):
            return
                "THREE.BatchedMesh: Invalid geometryId \(geometryId). Geometry is either out of range or has been deleted."
        case .instanceIdsOutsideRange(let maxInstanceCount):
            return
                "THREE.BatchedMesh: Instance ids outside the range \(maxInstanceCount) are being used. Cannot shrink instance count."
        case .geometryVerticesInUse(let maxVertexCount):
            return
                "THREE.BatchedMesh: Geometry vertex values are being used outside the range \(maxVertexCount). Cannot shrink further."
        case .geometryIndicesInUse(let maxIndexCount):
            return
                "THREE.BatchedMesh: Geometry index values are being used outside the range \(maxIndexCount). Cannot shrink further."
        }
    }
}

/// A special version of a mesh with multi draw batch rendering support.
///
/// Use this class when rendering a large number of objects with the same material but
/// different geometries or world transformations. The batch pools vertex and index data
/// into shared buffers and stores per-instance matrices, colors, and visibility.
///
/// ```js
/// const box = new THREE.BoxGeometry( 1, 1, 1 );
/// const sphere = new THREE.SphereGeometry( 1, 12, 12 );
/// const material = new THREE.MeshBasicMaterial( { color: 0x00ff00 } );
///
/// const batchedMesh = new BatchedMesh( 10, 5000, 10000, material );
/// const boxGeometryId = batchedMesh.addGeometry( box );
/// const sphereGeometryId = batchedMesh.addGeometry( sphere );
///
/// const boxInstancedId = batchedMesh.addInstance( boxGeometryId );
/// const sphereInstancedId = batchedMesh.addInstance( sphereGeometryId );
///
/// batchedMesh.setMatrixAt( boxInstancedId, boxMatrix );
/// batchedMesh.setMatrixAt( sphereInstancedId, sphereMatrix );
///
/// scene.add( batchedMesh );
/// ```
///
/// ```swift
/// let box = BoxGeometry(1, 1, 1)
/// let sphere = SphereGeometry(1, 12, 12)
/// let material = MeshBasicMaterial(parameters: .init(color: 0x00ff00))
///
/// let batchedMesh = BatchedMesh(10, 5000, 10000, material)
/// let boxGeometryId = try batchedMesh.addGeometry(box)
/// let sphereGeometryId = try batchedMesh.addGeometry(sphere)
///
/// let boxInstancedId = try batchedMesh.addInstance(boxGeometryId)
/// let sphereInstancedId = try batchedMesh.addInstance(sphereGeometryId)
///
/// batchedMesh.setMatrixAt(boxInstancedId, boxMatrix)
/// batchedMesh.setMatrixAt(sphereInstancedId, sphereMatrix)
///
/// scene.add(batchedMesh)
/// ```
///
/// The first geometry added defines the layout of the batch. All subsequent geometries must
/// match its index usage and provide attributes with the same item size and normalized value.
/// Additional attributes on later geometries are ignored.
@MainActor
@ThreeFlag("isBatchedMesh")
open class BatchedMesh: Mesh {
    /// A single entry in the list passed to a custom sort closure.
    ///
    /// ```js
    /// const item = { start: 0, count: 36, z: 1.5, index: 0 };
    /// ```
    ///
    /// ```swift
    /// let item = BatchedMesh.SortItem(start: 0, count: 36, z: 1.5, index: 0)
    /// ```
    @ThreeMemberwiseInit
    public struct SortItem: Sendable, Equatable {
        /// The first index or vertex of the geometry range.
        @ThreeInit(default: -1)
        public var start: Int

        /// The number of indices or vertices in the geometry range.
        @ThreeInit(default: -1)
        public var count: Int

        /// The depth used for sorting relative to the camera.
        @ThreeInit(default: -1)
        public var z: CGFloat

        /// The instance index.
        @ThreeInit(default: -1)
        public var index: Int
    }

    /// A closure that sorts batch draw items before rendering.
    ///
    /// ```js
    /// batchedMesh.setCustomSort( ( list, camera ) => {
    ///   list.sort( ( a, b ) => a.z - b.z );
    /// } );
    /// ```
    ///
    /// ```swift
    /// batchedMesh.setCustomSort { list, camera in
    ///     list.sort { $0.z < $1.z }
    /// }
    /// ```
    public typealias CustomSort = @MainActor (inout [SortItem], Camera) -> Void

    /// The format of the draw ranges computed by `updateDrawParameters(_:_:_:_:)`.
    public enum DrawFormat: Sendable {
        /// One draw range per instance.
        case multiDraw

        /// Consecutive identical draw ranges merged into instanced draws.
        case merged
    }

    /// The pooled buffer ranges and draw range assigned to a geometry.
    ///
    /// ```js
    /// const range = batchedMesh.getGeometryRangeAt( geometryId );
    /// console.log( range.vertexStart, range.start, range.count );
    /// ```
    ///
    /// ```swift
    /// let range = try batchedMesh.getGeometryRangeAt(geometryId)
    /// print(range.vertexStart, range.start, range.count)
    /// ```
    public struct GeometryRange: Sendable, Equatable {
        /// The first vertex in the pooled vertex buffers.
        public var vertexStart: Int = -1

        /// The number of vertices used by the geometry.
        public var vertexCount: Int = -1

        /// The number of vertices reserved in the pooled vertex buffers.
        public var reservedVertexCount: Int = -1

        /// The first index in the pooled index buffer.
        public var indexStart: Int = -1

        /// The number of indices used by the geometry.
        public var indexCount: Int = -1

        /// The number of indices reserved in the pooled index buffer.
        public var reservedIndexCount: Int = -1

        /// The first element of the geometry's draw range.
        public var start: Int = -1

        /// The number of elements in the geometry's draw range.
        public var count: Int = -1

        public init() {}
    }

    struct InstanceInfo: Sendable {
        var visible: Bool = true
        var active: Bool = true
        var geometryIndex: Int = 0
    }

    struct GeometryInfo: Sendable {
        var vertexStart: Int = -1
        var vertexCount: Int = -1
        var reservedVertexCount: Int = -1
        var indexStart: Int = -1
        var indexCount: Int = -1
        var reservedIndexCount: Int = -1
        var start: Int = -1
        var count: Int = -1
        var boundingBox: Box3?
        var boundingSphere: Sphere?
        var active: Bool = true
    }

    /// Whether the individual instances of the batch are frustum culled.
    public var perObjectFrustumCulled: Bool = true

    /// Whether the individual instances are sorted before sorting.
    ///
    /// When `true`, opaque instances are sorted front to back and transparent instances
    /// are sorted back to front.
    public var sortObjects: Bool = true

    /// The bounding box of the batched mesh, computed on demand.
    public var boundingBox: Box3?

    /// The bounding sphere of the batched mesh, computed on demand.
    public var boundingSphere: Sphere?

    /// A custom closure that sorts draw items before rendering.
    public var customSort: CustomSort?

    var _instanceInfo: [InstanceInfo] = []
    var _geometryInfo: [GeometryInfo] = []
    var _availableInstanceIds: [Int] = []
    var _availableGeometryIds: [Int] = []
    var _nextIndexStart: Int = 0
    var _nextVertexStart: Int = 0
    var _geometryCount: Int = 0
    var _visibilityChanged: Bool = true
    var _geometryInitialized: Bool = false
    var _maxInstanceCount: Int = 0
    var _maxVertexCount: Int = 0
    var _maxIndexCount: Int = 0
    var _multiDrawCounts: [Int] = []
    var _multiDrawStarts: [Int] = []
    var _multiDrawCount: Int = 0
    var _multiDrawBytesPerElement: Int = 1
    var _mergedDrawCounts: [Int] = []
    var _mergedDrawStarts: [Int] = []
    var _mergedDrawInstanceCounts: [Int] = []
    var _mergedDrawCount: Int = 0
    var _matricesTexture: DataTexture?
    var _indirectTexture: DataTexture?
    var _colorsTexture: DataTexture?

    /// Creates an empty batched mesh. Use `copy(_:recursive:)` or `fromJSON(_:)` to populate it.
    public required init() {
        super.init()
        type = "BatchedMesh"
        geometry = BufferGeometry()
        material = MeshBasicMaterial()
        _configure(0, 0, 0)
    }

    /// Creates a batched mesh with the given capacities and material.
    ///
    /// - Parameters:
    ///   - maxInstanceCount: The maximum number of individual instances.
    ///   - maxVertexCount: The maximum number of vertices used by all unique geometries.
    ///   - maxIndexCount: The maximum number of indices used by all unique geometries.
    ///   - material: The mesh material.
    public convenience init(
        _ maxInstanceCount: Int,
        _ maxVertexCount: Int,
        _ maxIndexCount: Int,
        _ material: Material = MeshBasicMaterial(),
    ) {
        self.init()
        self.material = material
        self.materialArray = nil
        _configure(maxInstanceCount, maxVertexCount, maxIndexCount)
    }

    /// Creates a batched mesh whose index capacity is twice its vertex capacity.
    ///
    /// ```js
    /// const batchedMesh = new BatchedMesh( 10, 5000, material );
    /// ```
    ///
    /// ```swift
    /// let batchedMesh = BatchedMesh(10, 5000, material)
    /// ```
    public convenience init(
        _ maxInstanceCount: Int,
        _ maxVertexCount: Int,
        _ material: Material = MeshBasicMaterial(),
    ) {
        self.init(maxInstanceCount, maxVertexCount, maxVertexCount * 2, material)
    }

    /// Creates a batched mesh with the given capacities and material array.
    public convenience init(
        _ maxInstanceCount: Int,
        _ maxVertexCount: Int,
        _ maxIndexCount: Int,
        _ materials: [Material],
    ) {
        self.init()
        self.material = materials.first ?? MeshBasicMaterial()
        self.materialArray = materials
        _configure(maxInstanceCount, maxVertexCount, maxIndexCount)
    }

    /// Creates a batched mesh with a material array and an index capacity twice its vertex capacity.
    public convenience init(
        _ maxInstanceCount: Int,
        _ maxVertexCount: Int,
        _ materials: [Material],
    ) {
        self.init(maxInstanceCount, maxVertexCount, maxVertexCount * 2, materials)
    }

    /// The maximum number of individual instances that can be stored in the batch.
    public var maxInstanceCount: Int { _maxInstanceCount }

    /// The maximum number of vertices that can be stored in the batch.
    public var maxVertexCount: Int { _maxVertexCount }

    /// The maximum number of indices that can be stored in the batch.
    public var maxIndexCount: Int { _maxIndexCount }

    /// The number of active instances.
    public var instanceCount: Int { _instanceInfo.count - _availableInstanceIds.count }

    /// The number of geometry slots allocated so far.
    public var geometryCount: Int { _geometryCount }

    /// The number of unused vertices.
    public var unusedVertexCount: Int { _maxVertexCount - _nextVertexStart }

    /// The number of unused indices.
    public var unusedIndexCount: Int { _maxIndexCount - _nextIndexStart }

    /// The number of multi-draw ranges produced by the latest draw parameter update.
    public var multiDrawCount: Int { _multiDrawCount }

    /// The number of merged draw ranges produced by the latest draw parameter update.
    public var mergedDrawCount: Int { _mergedDrawCount }

    /// The index element size used for the latest multi-draw ranges.
    public var multiDrawBytesPerElement: Int { _multiDrawBytesPerElement }

    /// The active multi-draw start offsets, in bytes for indexed geometry.
    public var multiDrawStarts: [Int] { Array(_multiDrawStarts.prefix(_multiDrawCount)) }

    /// The active multi-draw element counts.
    public var multiDrawCounts: [Int] { Array(_multiDrawCounts.prefix(_multiDrawCount)) }

    /// The active merged draw start offsets.
    public var mergedDrawStarts: [Int] { Array(_mergedDrawStarts.prefix(_mergedDrawCount)) }

    /// The active merged draw element counts.
    public var mergedDrawCounts: [Int] { Array(_mergedDrawCounts.prefix(_mergedDrawCount)) }

    /// The number of instances grouped into each merged draw range.
    public var mergedDrawInstanceCounts: [Int] { Array(_mergedDrawInstanceCounts.prefix(_mergedDrawCount)) }

    /// The instance identifiers stored in the indirect texture for each multi-draw range.
    public var indirectInstanceIds: [Int] {
        guard let data = textureArray(_indirectTexture) else { return [] }
        return (0..<_multiDrawCount).map { Int(data[$0]) }
    }

    open override var boundsIsBatchedMesh: Bool { true }

    open override var boundsBoundingBox: Box3? {
        if boundingBox == nil {
            computeBoundingBox()
        }
        return boundingBox
    }

    open override var boundsBoundingSphere: Sphere? {
        if boundingSphere == nil {
            computeBoundingSphere()
        }
        return boundingSphere
    }

    private func _configure(_ maxInstanceCount: Int, _ maxVertexCount: Int, _ maxIndexCount: Int) {
        precondition(
            maxInstanceCount >= 0 && maxVertexCount >= 0 && maxIndexCount >= 0,
            "BatchedMesh capacities must be non-negative.",
        )
        _maxInstanceCount = maxInstanceCount
        _maxVertexCount = maxVertexCount
        _maxIndexCount = maxIndexCount
        _instanceInfo = []
        _geometryInfo = []
        _availableInstanceIds = []
        _availableGeometryIds = []
        _nextIndexStart = 0
        _nextVertexStart = 0
        _geometryCount = 0
        _visibilityChanged = true
        _geometryInitialized = false
        _multiDrawCounts = [Int](repeating: 0, count: maxInstanceCount)
        _multiDrawStarts = [Int](repeating: 0, count: maxInstanceCount)
        _multiDrawCount = 0
        _multiDrawBytesPerElement = 1
        _mergedDrawCounts = [Int](repeating: 0, count: maxInstanceCount)
        _mergedDrawStarts = [Int](repeating: 0, count: maxInstanceCount)
        _mergedDrawInstanceCounts = [Int](repeating: 0, count: maxInstanceCount)
        _mergedDrawCount = 0
        _matricesTexture = nil
        _indirectTexture = nil
        _colorsTexture = nil
        _initMatricesTexture()
        _initIndirectTexture()
    }

    func _initMatricesTexture() {
        let rawSize = Double(max(0, _maxInstanceCount) * 4).squareRoot()
        let size = max(Int(ceil(rawSize / 4)) * 4, 4)
        let matricesArray = TypedArray(kind: .float32, length: size * size * 4)
        _matricesTexture = DataTexture(matricesArray, size, size, RGBAFormat, FloatType)
    }

    func _initIndirectTexture() {
        let size = Int(ceil(Double(max(0, _maxInstanceCount)).squareRoot()))
        let indirectArray = TypedArray(kind: .uint32, length: size * size)
        _indirectTexture = DataTexture(indirectArray, size, size, RedIntegerFormat, UnsignedIntType)
    }

    func _initColorsTexture() {
        let size = Int(ceil(Double(max(0, _maxInstanceCount)).squareRoot()))
        let colorsArray = TypedArray([CGFloat](repeating: 1, count: size * size * 4), kind: .float32)
        let colorsTexture = DataTexture(colorsArray, size, size, RGBAFormat, FloatType)
        colorsTexture.colorSpace = ColorManagement.workingColorSpace
        _colorsTexture = colorsTexture
    }

    func _initializeGeometry(_ reference: BufferGeometry) {
        guard !_geometryInitialized else { return }
        let batchGeometry = geometry
        for (attributeName, srcAttribute) in reference.attributes {
            let dstArray = TypedArray(
                kind: srcAttribute.array.kind,
                length: _maxVertexCount * srcAttribute.itemSize,
            )
            let dstAttribute = BufferAttribute(dstArray, srcAttribute.itemSize, srcAttribute.normalized)
            batchGeometry.setAttribute(attributeName, dstAttribute)
        }
        if reference.getIndex() != nil {
            let kind: MathUtils.TypedArrayKind = _maxVertexCount > 65535 ? .uint32 : .uint16
            let indexArray = TypedArray(kind: kind, length: _maxIndexCount)
            batchGeometry.setIndex(BufferAttribute(indexArray, 1))
        }
        _geometryInitialized = true
    }

    func _validateGeometry(_ geometry: BufferGeometry) throws {
        let batchGeometry = self.geometry
        if (geometry.getIndex() != nil) != (batchGeometry.getIndex() != nil) {
            throw BatchedMeshError.indexConsistency
        }
        for (attributeName, _) in batchGeometry.attributes {
            guard let srcAttribute = geometry.attributes[attributeName] else {
                throw BatchedMeshError.missingAttribute(attributeName)
            }
            guard let dstAttribute = batchGeometry.attributes[attributeName] else { continue }
            if srcAttribute.itemSize != dstAttribute.itemSize || srcAttribute.normalized != dstAttribute.normalized {
                throw BatchedMeshError.inconsistentAttribute(attributeName)
            }
        }
    }

    /// Validates that an instance identifier is in range and active.
    ///
    /// ```js
    /// batchedMesh.validateInstanceId( instanceId );
    /// ```
    ///
    /// ```swift
    /// try batchedMesh.validateInstanceId(instanceId)
    /// ```
    public func validateInstanceId(_ instanceId: Int) throws {
        if instanceId < 0 || instanceId >= _instanceInfo.count || !_instanceInfo[instanceId].active {
            throw BatchedMeshError.invalidInstanceId(instanceId)
        }
    }

    /// Validates that a geometry identifier is in range and active.
    ///
    /// ```js
    /// batchedMesh.validateGeometryId( geometryId );
    /// ```
    ///
    /// ```swift
    /// try batchedMesh.validateGeometryId(geometryId)
    /// ```
    public func validateGeometryId(_ geometryId: Int) throws {
        if geometryId < 0 || geometryId >= _geometryInfo.count || !_geometryInfo[geometryId].active {
            throw BatchedMeshError.invalidGeometryId(geometryId)
        }
    }

    /// Sets a custom sort closure that runs before rendering.
    ///
    /// ```js
    /// batchedMesh.setCustomSort( ( list, camera ) => list.sort( ( a, b ) => b.z - a.z ) );
    /// ```
    ///
    /// ```swift
    /// batchedMesh.setCustomSort { list, camera in
    ///     list.sort { $0.z > $1.z }
    /// }
    /// ```
    @discardableResult
    public func setCustomSort(_ function: CustomSort?) -> Self {
        customSort = function
        return self
    }

    /// Computes the bounding box of all active instances.
    ///
    /// ```js
    /// batchedMesh.computeBoundingBox();
    /// console.log( batchedMesh.boundingBox );
    /// ```
    ///
    /// ```swift
    /// batchedMesh.computeBoundingBox()
    /// print(batchedMesh.boundingBox as Any)
    /// ```
    public func computeBoundingBox() {
        var box = boundingBox ?? Box3()
        box.makeEmpty()
        for index in 0..<_instanceInfo.count {
            let instance = _instanceInfo[index]
            if !instance.active { continue }
            var matrix = Matrix4()
            do {
                try getMatrixAt(index, &matrix)
            } catch {
                continue
            }
            var instanceBox = Box3()
            if getBoundingBoxAt(instance.geometryIndex, &instanceBox) != nil {
                instanceBox.applyMatrix4(matrix)
                box.union(instanceBox)
            }
        }
        boundingBox = box
    }

    /// Computes the bounding sphere of all active instances.
    ///
    /// ```js
    /// batchedMesh.computeBoundingSphere();
    /// console.log( batchedMesh.boundingSphere );
    /// ```
    ///
    /// ```swift
    /// batchedMesh.computeBoundingSphere()
    /// print(batchedMesh.boundingSphere as Any)
    /// ```
    public func computeBoundingSphere() {
        var sphere = boundingSphere ?? Sphere()
        sphere.makeEmpty()
        for index in 0..<_instanceInfo.count {
            let instance = _instanceInfo[index]
            if !instance.active { continue }
            var matrix = Matrix4()
            do {
                try getMatrixAt(index, &matrix)
            } catch {
                continue
            }
            var instanceSphere = Sphere()
            if getBoundingSphereAt(instance.geometryIndex, &instanceSphere) != nil {
                instanceSphere.applyMatrix4(matrix)
                sphere.union(instanceSphere)
            }
        }
        boundingSphere = sphere
    }

    /// Adds a new instance using the geometry of the given identifier.
    ///
    /// Freed instance identifiers are reused in ascending order before allocating new ones.
    ///
    /// ```js
    /// const instanceId = batchedMesh.addInstance( geometryId );
    /// ```
    ///
    /// ```swift
    /// let instanceId = try batchedMesh.addInstance(geometryId)
    /// ```
    @discardableResult
    public func addInstance(_ geometryId: Int) throws -> Int {
        let atCapacity = _instanceInfo.count >= maxInstanceCount
        if atCapacity && _availableInstanceIds.isEmpty {
            throw BatchedMeshError.maximumItemCountReached
        }
        let info = InstanceInfo(visible: true, active: true, geometryIndex: geometryId)
        let drawId: Int
        if !_availableInstanceIds.isEmpty {
            _availableInstanceIds.sort()
            drawId = _availableInstanceIds.removeFirst()
            _instanceInfo[drawId] = info
        } else {
            drawId = _instanceInfo.count
            _instanceInfo.append(info)
        }
        if let data = textureArray(_matricesTexture) {
            var identity = Matrix4()
            identity.identity()
            data.set(identity.toArray(), offset: drawId * 16)
            _matricesTexture?.needsUpdate = true
        }
        if let data = textureArray(_colorsTexture) {
            let offset = drawId * 4
            data.setElement(at: offset, 1)
            data.setElement(at: offset + 1, 1)
            data.setElement(at: offset + 2, 1)
            _colorsTexture?.needsUpdate = true
        }
        _visibilityChanged = true
        return drawId
    }

    /// Adds a geometry to the batch and returns its geometry identifier.
    ///
    /// The first geometry defines the pooled attribute layout and index usage. The optional
    /// reserved counts preallocate space so a larger geometry can replace it later with
    /// `setGeometryAt(_:_:)`.
    ///
    /// ```js
    /// const geometryId = batchedMesh.addGeometry( geometry );
    /// ```
    ///
    /// ```swift
    /// let geometryId = try batchedMesh.addGeometry(geometry)
    /// ```
    @discardableResult
    public func addGeometry(
        _ geometry: BufferGeometry,
        _ reservedVertexCount: Int = -1,
        _ reservedIndexCount: Int = -1,
    ) throws -> Int {
        guard let positionAttribute = geometry.getAttribute("position") else {
            throw BatchedMeshError.missingAttribute("position")
        }
        _initializeGeometry(geometry)
        try _validateGeometry(geometry)
        var info = GeometryInfo()
        info.vertexStart = _nextVertexStart
        info.reservedVertexCount = reservedVertexCount == -1 ? positionAttribute.count : reservedVertexCount
        let index = geometry.getIndex()
        let hasIndex = index != nil
        if let index {
            info.indexStart = _nextIndexStart
            info.reservedIndexCount = reservedIndexCount == -1 ? index.count : reservedIndexCount
        }
        if (info.indexStart != -1 && info.indexStart + info.reservedIndexCount > _maxIndexCount)
            || info.vertexStart + info.reservedVertexCount > _maxVertexCount
        {
            throw BatchedMeshError.reservedSpaceExceedsBuffer
        }
        let geometryId: Int
        if !_availableGeometryIds.isEmpty {
            _availableGeometryIds.sort()
            geometryId = _availableGeometryIds.removeFirst()
            _geometryInfo[geometryId] = info
        } else {
            geometryId = _geometryCount
            _geometryCount += 1
            _geometryInfo.append(info)
        }
        try setGeometryAt(geometryId, geometry)
        let stored = _geometryInfo[geometryId]
        _nextVertexStart = stored.vertexStart + stored.reservedVertexCount
        if hasIndex {
            _nextIndexStart = stored.indexStart + stored.reservedIndexCount
        }
        return geometryId
    }

    /// Replaces the geometry at the given identifier with the provided geometry.
    ///
    /// ```js
    /// batchedMesh.setGeometryAt( geometryId, geometry );
    /// ```
    ///
    /// ```swift
    /// try batchedMesh.setGeometryAt(geometryId, geometry)
    /// ```
    @discardableResult
    public func setGeometryAt(_ geometryId: Int, _ geometry: BufferGeometry) throws -> Int {
        if geometryId < 0 || geometryId >= _geometryCount {
            throw BatchedMeshError.maximumGeometryCountReached
        }
        try _validateGeometry(geometry)
        let batchGeometry = self.geometry
        let hasIndex = batchGeometry.getIndex() != nil
        let dstIndex = batchGeometry.getIndex()
        let srcIndex = geometry.getIndex()
        var info = _geometryInfo[geometryId]
        guard let positionAttribute = geometry.getAttribute("position") else {
            throw BatchedMeshError.missingAttribute("position")
        }
        if (hasIndex && (srcIndex?.count ?? 0) > info.reservedIndexCount)
            || positionAttribute.count > info.reservedVertexCount
        {
            throw BatchedMeshError.reservedSpaceNotLargeEnough
        }
        let vertexStart = info.vertexStart
        let reservedVertexCount = info.reservedVertexCount
        info.vertexCount = positionAttribute.count
        for (attributeName, dstRaw) in batchGeometry.attributes {
            guard let srcAttribute = geometry.attributes[attributeName],
                let dstAttribute = dstRaw as? BufferAttribute
            else { continue }
            copyAttributeData(srcAttribute, dstAttribute, vertexStart)
            let itemSize = srcAttribute.itemSize
            if srcAttribute.count < reservedVertexCount {
                for i in srcAttribute.count..<reservedVertexCount {
                    let index = vertexStart + i
                    for component in 0..<itemSize {
                        dstAttribute.setComponent(index, component, 0)
                    }
                }
            }
            dstAttribute.needsUpdate = true
            dstAttribute.addUpdateRange(vertexStart * itemSize, reservedVertexCount * itemSize)
        }
        if hasIndex, let dstIndex, let srcIndex {
            let indexStart = info.indexStart
            let reservedIndexCount = info.reservedIndexCount
            info.indexCount = srcIndex.count
            for i in 0..<srcIndex.count {
                dstIndex.setX(indexStart + i, CGFloat(vertexStart) + srcIndex.getX(i))
            }
            if srcIndex.count < reservedIndexCount {
                for i in srcIndex.count..<reservedIndexCount {
                    dstIndex.setX(indexStart + i, CGFloat(vertexStart))
                }
            }
            dstIndex.needsUpdate = true
            dstIndex.addUpdateRange(indexStart, reservedIndexCount)
        }
        info.start = hasIndex ? info.indexStart : info.vertexStart
        info.count = hasIndex ? info.indexCount : info.vertexCount
        info.boundingBox = geometry.boundingBox?.clone()
        info.boundingSphere = geometry.boundingSphere?.clone()
        _geometryInfo[geometryId] = info
        _visibilityChanged = true
        return geometryId
    }

    /// Deletes the geometry with the given identifier and any instances using it.
    ///
    /// Inactive geometry slots are reused by later `addGeometry(_:_:_:)` calls.
    ///
    /// ```js
    /// batchedMesh.deleteGeometry( geometryId );
    /// ```
    ///
    /// ```swift
    /// batchedMesh.deleteGeometry(geometryId)
    /// ```
    @discardableResult
    public func deleteGeometry(_ geometryId: Int) -> Self {
        guard geometryId >= 0, geometryId < _geometryInfo.count, _geometryInfo[geometryId].active else {
            return self
        }
        for index in 0..<_instanceInfo.count
        where _instanceInfo[index].active && _instanceInfo[index].geometryIndex == geometryId {
            markInstanceDeleted(index)
        }
        _geometryInfo[geometryId].active = false
        _availableGeometryIds.append(geometryId)
        _visibilityChanged = true
        return self
    }

    /// Deletes the instance with the given identifier.
    ///
    /// ```js
    /// batchedMesh.deleteInstance( instanceId );
    /// ```
    ///
    /// ```swift
    /// try batchedMesh.deleteInstance(instanceId)
    /// ```
    @discardableResult
    public func deleteInstance(_ instanceId: Int) throws -> Self {
        try validateInstanceId(instanceId)
        markInstanceDeleted(instanceId)
        return self
    }

    private func markInstanceDeleted(_ instanceId: Int) {
        _instanceInfo[instanceId].active = false
        _availableInstanceIds.append(instanceId)
        _visibilityChanged = true
    }

    /// Repacks the active geometries to remove unused reserved space.
    ///
    /// ```js
    /// batchedMesh.optimize();
    /// ```
    ///
    /// ```swift
    /// batchedMesh.optimize()
    /// ```
    @discardableResult
    public func optimize() -> Self {
        var nextVertexStart = 0
        var nextIndexStart = 0
        let geometryInfoList = _geometryInfo
        let indices = geometryInfoList.indices.sorted {
            geometryInfoList[$0].vertexStart < geometryInfoList[$1].vertexStart
        }
        let batchGeometry = geometry
        for index in indices {
            var info = geometryInfoList[index]
            if !info.active { continue }
            if let batchIndex = batchGeometry.index {
                if info.indexStart != nextIndexStart {
                    let delta = nextVertexStart - info.vertexStart
                    for element in info.indexStart..<(info.indexStart + info.reservedIndexCount) {
                        batchIndex.array.setElement(at: element, batchIndex.array[element] + CGFloat(delta))
                    }
                    copyWithin(
                        batchIndex.array,
                        target: nextIndexStart,
                        start: info.indexStart,
                        end: info.indexStart + info.reservedIndexCount,
                    )
                    batchIndex.addUpdateRange(nextIndexStart, info.reservedIndexCount)
                    batchIndex.needsUpdate = true
                    info.indexStart = nextIndexStart
                }
                nextIndexStart += info.reservedIndexCount
            }
            if info.vertexStart != nextVertexStart {
                for (_, attributeRaw) in batchGeometry.attributes {
                    guard let attribute = attributeRaw as? BufferAttribute else { continue }
                    let itemSize = attribute.itemSize
                    copyWithin(
                        attribute.array,
                        target: nextVertexStart * itemSize,
                        start: info.vertexStart * itemSize,
                        end: (info.vertexStart + info.reservedVertexCount) * itemSize,
                    )
                    attribute.addUpdateRange(nextVertexStart * itemSize, info.reservedVertexCount * itemSize)
                    attribute.needsUpdate = true
                }
                info.vertexStart = nextVertexStart
            }
            nextVertexStart += info.reservedVertexCount
            info.start = batchGeometry.index != nil ? info.indexStart : info.vertexStart
            _geometryInfo[index] = info
        }
        _nextIndexStart = nextIndexStart
        _nextVertexStart = nextVertexStart
        _visibilityChanged = true
        return self
    }

    /// Returns the bounding box of the given geometry.
    ///
    /// ```js
    /// const box = batchedMesh.getBoundingBoxAt( geometryId, new THREE.Box3() );
    /// ```
    ///
    /// ```swift
    /// var box = Box3()
    /// batchedMesh.getBoundingBoxAt(geometryId, &box)
    /// ```
    @discardableResult
    public func getBoundingBoxAt(_ geometryId: Int, _ target: inout Box3) -> Box3? {
        guard geometryId >= 0, geometryId < _geometryCount else { return nil }
        var info = _geometryInfo[geometryId]
        if let cached = info.boundingBox {
            target.copy(cached)
            return target
        }
        var box = Box3()
        if let position = readableGeometryAttribute(geometry, "position"),
            info.start >= 0, info.count >= 0
        {
            let index = geometry.index
            var vector = Vector3()
            for element in info.start..<(info.start + info.count) {
                let vertex: Int
                if let index {
                    vertex = Int(index.getX(element))
                } else {
                    vertex = element
                }
                vector.fromBufferAttribute(position, vertex)
                box.expandByPoint(vector)
            }
        }
        info.boundingBox = box
        _geometryInfo[geometryId] = info
        target.copy(box)
        return target
    }

    /// Returns the bounding box of the given geometry.
    public func getBoundingBoxAt(_ geometryId: Int) -> Box3? {
        var box = Box3()
        return getBoundingBoxAt(geometryId, &box)
    }

    /// Returns the bounding sphere of the given geometry.
    ///
    /// ```js
    /// const sphere = batchedMesh.getBoundingSphereAt( geometryId, new THREE.Sphere() );
    /// ```
    ///
    /// ```swift
    /// var sphere = Sphere()
    /// batchedMesh.getBoundingSphereAt(geometryId, &sphere)
    /// ```
    @discardableResult
    public func getBoundingSphereAt(_ geometryId: Int, _ target: inout Sphere) -> Sphere? {
        guard geometryId >= 0, geometryId < _geometryCount else { return nil }
        if let cached = _geometryInfo[geometryId].boundingSphere {
            target.copy(cached)
            return target
        }
        var box = Box3()
        _ = getBoundingBoxAt(geometryId, &box)
        let info = _geometryInfo[geometryId]
        var center = Vector3()
        box.getCenter(&center)
        var sphere = Sphere()
        sphere.center.copy(center)
        var maxRadiusSq: CGFloat = 0
        if let position = readableGeometryAttribute(geometry, "position"),
            info.start >= 0, info.count >= 0
        {
            let index = geometry.index
            var vector = Vector3()
            for element in info.start..<(info.start + info.count) {
                let vertex: Int
                if let index {
                    vertex = Int(index.getX(element))
                } else {
                    vertex = element
                }
                vector.fromBufferAttribute(position, vertex)
                maxRadiusSq = max(maxRadiusSq, sphere.center.distanceToSquared(vector))
            }
        }
        sphere.radius = maxRadiusSq.squareRoot()
        _geometryInfo[geometryId].boundingSphere = sphere
        target.copy(sphere)
        return target
    }

    /// Returns the bounding sphere of the given geometry.
    public func getBoundingSphereAt(_ geometryId: Int) -> Sphere? {
        var sphere = Sphere()
        return getBoundingSphereAt(geometryId, &sphere)
    }

    /// Sets the local transformation matrix of the given instance.
    ///
    /// ```js
    /// batchedMesh.setMatrixAt( instanceId, matrix );
    /// ```
    ///
    /// ```swift
    /// try batchedMesh.setMatrixAt(instanceId, matrix)
    /// ```
    @discardableResult
    public func setMatrixAt(_ instanceId: Int, _ matrix: Matrix4) throws -> Self {
        try validateInstanceId(instanceId)
        if let data = textureArray(_matricesTexture) {
            data.set(matrix.toArray(), offset: instanceId * 16)
            _matricesTexture?.needsUpdate = true
        }
        return self
    }

    /// Gets the local transformation matrix of the given instance.
    ///
    /// ```js
    /// batchedMesh.getMatrixAt( instanceId, matrix );
    /// ```
    ///
    /// ```swift
    /// try batchedMesh.getMatrixAt(instanceId, &matrix)
    /// ```
    @discardableResult
    public func getMatrixAt(_ instanceId: Int, _ matrix: inout Matrix4) throws -> Matrix4 {
        try validateInstanceId(instanceId)
        if let data = textureArray(_matricesTexture) {
            var values = [CGFloat](repeating: 0, count: 16)
            let offset = instanceId * 16
            for index in 0..<16 {
                values[index] = data[offset + index]
            }
            matrix.fromArray(values)
        }
        return matrix
    }

    /// Gets the local transformation matrix of the given instance.
    public func getMatrixAt(_ instanceId: Int) throws -> Matrix4 {
        var matrix = Matrix4()
        return try getMatrixAt(instanceId, &matrix)
    }

    /// Sets the color of the given instance.
    ///
    /// The first color write allocates the per-instance color texture, initialized to white.
    ///
    /// ```js
    /// batchedMesh.setColorAt( instanceId, color );
    /// ```
    ///
    /// ```swift
    /// try batchedMesh.setColorAt(instanceId, color)
    /// ```
    @discardableResult
    public func setColorAt(_ instanceId: Int, _ color: Color) throws -> Self {
        try validateInstanceId(instanceId)
        if _colorsTexture == nil {
            _initColorsTexture()
        }
        if let data = textureArray(_colorsTexture) {
            let offset = instanceId * 4
            data.setElement(at: offset, color.r)
            data.setElement(at: offset + 1, color.g)
            data.setElement(at: offset + 2, color.b)
            _colorsTexture?.needsUpdate = true
        }
        return self
    }

    /// Sets the color and alpha of the given instance from a vector.
    ///
    /// ```js
    /// batchedMesh.setColorAt( instanceId, new THREE.Vector4( 1, 0, 0, 0.5 ) );
    /// ```
    ///
    /// ```swift
    /// try batchedMesh.setColorAt(instanceId, Vector4(1, 0, 0, 0.5))
    /// ```
    @discardableResult
    public func setColorAt(_ instanceId: Int, _ color: Vector4) throws -> Self {
        try validateInstanceId(instanceId)
        if _colorsTexture == nil {
            _initColorsTexture()
        }
        if let data = textureArray(_colorsTexture) {
            let offset = instanceId * 4
            data.setElement(at: offset, color.x)
            data.setElement(at: offset + 1, color.y)
            data.setElement(at: offset + 2, color.z)
            data.setElement(at: offset + 3, color.w)
            _colorsTexture?.needsUpdate = true
        }
        return self
    }

    /// Gets the color of the given instance, returning white when no colors are set.
    ///
    /// ```js
    /// batchedMesh.getColorAt( instanceId, color );
    /// ```
    ///
    /// ```swift
    /// try batchedMesh.getColorAt(instanceId, &color)
    /// ```
    @discardableResult
    public func getColorAt(_ instanceId: Int, _ color: inout Color) throws -> Color {
        try validateInstanceId(instanceId)
        guard let data = textureArray(_colorsTexture) else {
            return color.setRGB(1, 1, 1)
        }
        let offset = instanceId * 4
        return color.set(data[offset], data[offset + 1], data[offset + 2])
    }

    /// Gets the color of the given instance.
    public func getColorAt(_ instanceId: Int) throws -> Color {
        var color = Color()
        return try getColorAt(instanceId, &color)
    }

    /// Gets the color and alpha of the given instance from a vector.
    ///
    /// ```js
    /// batchedMesh.getColorAt( instanceId, vector4 );
    /// ```
    ///
    /// ```swift
    /// try batchedMesh.getColorAt(instanceId, &vector4)
    /// ```
    @discardableResult
    public func getColorAt(_ instanceId: Int, _ color: inout Vector4) throws -> Vector4 {
        try validateInstanceId(instanceId)
        guard let data = textureArray(_colorsTexture) else {
            return color.set(1, 1, 1, 1)
        }
        let offset = instanceId * 4
        return color.set(
            data[offset],
            data[offset + 1],
            data[offset + 2],
            data[offset + 3],
        )
    }

    /// Sets the visibility of the given instance.
    ///
    /// ```js
    /// batchedMesh.setVisibleAt( instanceId, false );
    /// ```
    ///
    /// ```swift
    /// try batchedMesh.setVisibleAt(instanceId, false)
    /// ```
    @discardableResult
    public func setVisibleAt(_ instanceId: Int, _ visible: Bool) throws -> Self {
        try validateInstanceId(instanceId)
        if _instanceInfo[instanceId].visible == visible { return self }
        _instanceInfo[instanceId].visible = visible
        _visibilityChanged = true
        return self
    }

    /// Gets the visibility of the given instance.
    ///
    /// ```js
    /// const visible = batchedMesh.getVisibleAt( instanceId );
    /// ```
    ///
    /// ```swift
    /// let visible = try batchedMesh.getVisibleAt(instanceId)
    /// ```
    public func getVisibleAt(_ instanceId: Int) throws -> Bool {
        try validateInstanceId(instanceId)
        return _instanceInfo[instanceId].visible
    }

    /// Gets the visibility of the given instance.
    public func isVisibleAt(_ instanceId: Int) throws -> Bool {
        try getVisibleAt(instanceId)
    }

    /// Sets the geometry identifier used by the given instance.
    ///
    /// ```js
    /// batchedMesh.setGeometryIdAt( instanceId, geometryId );
    /// ```
    ///
    /// ```swift
    /// try batchedMesh.setGeometryIdAt(instanceId, geometryId)
    /// ```
    @discardableResult
    public func setGeometryIdAt(_ instanceId: Int, _ geometryId: Int) throws -> Self {
        try validateInstanceId(instanceId)
        try validateGeometryId(geometryId)
        _instanceInfo[instanceId].geometryIndex = geometryId
        _visibilityChanged = true
        return self
    }

    /// Gets the geometry identifier used by the given instance.
    ///
    /// ```js
    /// const geometryId = batchedMesh.getGeometryIdAt( instanceId );
    /// ```
    ///
    /// ```swift
    /// let geometryId = try batchedMesh.getGeometryIdAt(instanceId)
    /// ```
    public func getGeometryIdAt(_ instanceId: Int) throws -> Int {
        try validateInstanceId(instanceId)
        return _instanceInfo[instanceId].geometryIndex
    }

    /// Gets the pooled buffer ranges and draw range of the given geometry.
    ///
    /// ```js
    /// const range = batchedMesh.getGeometryRangeAt( geometryId );
    /// ```
    ///
    /// ```swift
    /// let range = try batchedMesh.getGeometryRangeAt(geometryId)
    /// ```
    public func getGeometryRangeAt(_ geometryId: Int) throws -> GeometryRange {
        var range = GeometryRange()
        return try getGeometryRangeAt(geometryId, &range)
    }

    /// Gets the pooled buffer ranges and draw range of the given geometry.
    @discardableResult
    public func getGeometryRangeAt(_ geometryId: Int, _ target: inout GeometryRange) throws -> GeometryRange {
        try validateGeometryId(geometryId)
        let info = _geometryInfo[geometryId]
        target.vertexStart = info.vertexStart
        target.vertexCount = info.vertexCount
        target.reservedVertexCount = info.reservedVertexCount
        target.indexStart = info.indexStart
        target.indexCount = info.indexCount
        target.reservedIndexCount = info.reservedIndexCount
        target.start = info.start
        target.count = info.count
        return target
    }

    /// Resizes the instance capacity and per-instance textures.
    ///
    /// Shrinking requires every instance beyond the new capacity to be deleted first.
    ///
    /// ```js
    /// batchedMesh.setInstanceCount( 10 );
    /// ```
    ///
    /// ```swift
    /// try batchedMesh.setInstanceCount(10)
    /// ```
    public func setInstanceCount(_ maxInstanceCount: Int) throws {
        guard maxInstanceCount >= 0 else {
            throw BatchedMeshError.instanceIdsOutsideRange(maxInstanceCount)
        }
        _availableInstanceIds.sort()
        while let last = _availableInstanceIds.last,
            !_instanceInfo.isEmpty,
            last == _instanceInfo.count - 1
        {
            _instanceInfo.removeLast()
            _availableInstanceIds.removeLast()
        }
        if maxInstanceCount < _instanceInfo.count {
            throw BatchedMeshError.instanceIdsOutsideRange(maxInstanceCount)
        }
        _multiDrawCounts = resizedArray(_multiDrawCounts, to: maxInstanceCount)
        _multiDrawStarts = resizedArray(_multiDrawStarts, to: maxInstanceCount)
        _mergedDrawCounts = resizedArray(_mergedDrawCounts, to: maxInstanceCount)
        _mergedDrawStarts = resizedArray(_mergedDrawStarts, to: maxInstanceCount)
        _mergedDrawInstanceCounts = resizedArray(_mergedDrawInstanceCounts, to: maxInstanceCount)
        _maxInstanceCount = maxInstanceCount
        if let oldData = textureArray(_indirectTexture) {
            _indirectTexture?.dispose()
            _initIndirectTexture()
            if let newData = textureArray(_indirectTexture) {
                copyArrayContents(oldData, newData)
            }
        } else {
            _indirectTexture?.dispose()
            _initIndirectTexture()
        }
        if let oldData = textureArray(_matricesTexture) {
            _matricesTexture?.dispose()
            _initMatricesTexture()
            if let newData = textureArray(_matricesTexture) {
                copyArrayContents(oldData, newData)
            }
        } else {
            _matricesTexture?.dispose()
            _initMatricesTexture()
        }
        if _colorsTexture != nil {
            if let oldData = textureArray(_colorsTexture) {
                _colorsTexture?.dispose()
                _initColorsTexture()
                if let newData = textureArray(_colorsTexture) {
                    copyArrayContents(oldData, newData)
                }
            } else {
                _colorsTexture?.dispose()
                _initColorsTexture()
            }
        }
    }

    /// Resizes the pooled vertex and index buffers to the given capacities.
    ///
    /// Shrinking requires the active geometry ranges to fit within the new capacities.
    ///
    /// ```js
    /// batchedMesh.setGeometrySize( 5000, 10000 );
    /// ```
    ///
    /// ```swift
    /// try batchedMesh.setGeometrySize(5000, 10000)
    /// ```
    public func setGeometrySize(_ maxVertexCount: Int, _ maxIndexCount: Int) throws {
        let validRanges = _geometryInfo.filter { $0.active }
        let requiredVertexLength = validRanges.map { $0.vertexStart + $0.reservedVertexCount }.max() ?? 0
        if requiredVertexLength > maxVertexCount {
            throw BatchedMeshError.geometryVerticesInUse(maxVertexCount)
        }
        if geometry.index != nil {
            let requiredIndexLength = validRanges.map { $0.indexStart + $0.reservedIndexCount }.max() ?? 0
            if requiredIndexLength > maxIndexCount {
                throw BatchedMeshError.geometryIndicesInUse(maxIndexCount)
            }
        }
        let oldGeometry = geometry
        oldGeometry.dispose()
        _maxVertexCount = maxVertexCount
        _maxIndexCount = maxIndexCount
        if _geometryInitialized {
            _geometryInitialized = false
            geometry = BufferGeometry()
            _initializeGeometry(oldGeometry)
        }
        let newGeometry = geometry
        if let oldIndex = oldGeometry.index, let newIndex = newGeometry.index {
            copyArrayContents(oldIndex.array, newIndex.array)
        }
        for (key, oldRaw) in oldGeometry.attributes {
            guard let oldAttribute = oldRaw as? BufferAttribute,
                let newRaw = newGeometry.attributes[key],
                let newAttribute = newRaw as? BufferAttribute
            else { continue }
            copyArrayContents(oldAttribute.array, newAttribute.array)
        }
        _visibilityChanged = true
    }

    /// Casts a ray against the visible active instances.
    ///
    /// Intersections carry the batch instance identifier in `batchId` and the batched mesh
    /// in `object`.
    ///
    /// ```js
    /// raycaster.intersectObject( batchedMesh );
    /// ```
    ///
    /// ```swift
    /// raycaster.intersectObject(batchedMesh)
    /// ```
    @discardableResult
    open override func raycast(
        _ raycaster: Raycaster,
        _ intersects: inout [Raycaster.Intersection],
    ) -> Bool {
        let batchGeometry = geometry
        let matrixWorld = matrixWorld
        let mesh = Mesh()
        mesh.material = material
        let proxyGeometry = BufferGeometry()
        proxyGeometry.index = batchGeometry.index
        proxyGeometry.attributes = batchGeometry.attributes
        mesh.geometry = proxyGeometry
        for index in 0..<_instanceInfo.count {
            let instance = _instanceInfo[index]
            if !instance.visible || !instance.active { continue }
            let geometryId = instance.geometryIndex
            guard geometryId >= 0, geometryId < _geometryInfo.count else { continue }
            let info = _geometryInfo[geometryId]
            if info.start < 0 || info.count < 0 { continue }
            proxyGeometry.setDrawRange(info.start, CGFloat(info.count))
            var localMatrix = Matrix4()
            do {
                try getMatrixAt(index, &localMatrix)
            } catch {
                continue
            }
            mesh.matrixWorld.multiplyMatrices(matrixWorld, localMatrix)
            var box = Box3()
            if getBoundingBoxAt(geometryId, &box) != nil {
                proxyGeometry.boundingBox = box
            }
            var sphere = Sphere()
            if getBoundingSphereAt(geometryId, &sphere) != nil {
                proxyGeometry.boundingSphere = sphere
            }
            var batchIntersects: [Raycaster.Intersection] = []
            _ = mesh.raycast(raycaster, &batchIntersects)
            for var intersect in batchIntersects {
                intersect.object = self
                intersect.batchId = index
                intersects.append(intersect)
            }
        }
        return true
    }

    /// Updates draw ranges for the next draw, including optional per-instance frustum
    /// culling and sorting.
    ///
    /// This exposes the batch draw preparation used by the Three.js renderer. The Metal renderer
    /// calls it with the active camera before drawing a `BatchedMesh` and issues one draw per
    /// active multi-draw range with the resolved per-instance transform and color.
    ///
    /// ```js
    /// batchedMesh._updateDrawParameters( camera, batchedMesh.geometry, material );
    /// ```
    ///
    /// ```swift
    /// batchedMesh.updateDrawParameters(camera)
    /// ```
    @discardableResult
    public func updateDrawParameters(
        _ camera: Camera,
        _ geometry: BufferGeometry? = nil,
        _ material: Material? = nil,
        _ drawFormat: DrawFormat = .multiDraw,
    ) -> Self {
        if !_visibilityChanged && !perObjectFrustumCulled && !sortObjects {
            return self
        }
        let batchGeometry = geometry ?? self.geometry
        let drawMaterial = material ?? self.material
        let index = batchGeometry.getIndex()
        var bytesPerElement = index.map { byteSize(of: $0.array.kind) } ?? 1
        let positionCount = batchGeometry.attributes["position"]?.count ?? 0
        var multiDrawMultiplier = 1
        if materialIsWireframe(drawMaterial) {
            multiDrawMultiplier = 2
            bytesPerElement = positionCount > 65535 ? 4 : 2
        }
        let isArrayCamera = camera is ArrayCamera
        var frustum = Frustum()
        var frustumArray = FrustumArray()
        if perObjectFrustumCulled {
            if let arrayCamera = camera as? ArrayCamera {
                frustumArray.setFromArrayCamera(arrayCamera)
            } else {
                var matrix = Matrix4()
                matrix.multiplyMatrices(camera.projectionMatrix, camera.matrixWorldInverse)
                matrix.multiply(matrixWorld)
                frustum.setFromProjectionMatrix(
                    matrix,
                    camera.coordinateSystem,
                    camera.reversedDepth,
                )
            }
        }
        var multiDrawCount = 0
        var mergedDrawCount = 0
        guard let indirectData = textureArray(_indirectTexture) else {
            _multiDrawCount = 0
            _mergedDrawCount = 0
            _multiDrawBytesPerElement = bytesPerElement
            _visibilityChanged = false
            return self
        }
        if sortObjects {
            var inverse = Matrix4()
            inverse.copy(matrixWorld)
            inverse.invert()
            var cameraPosition = Vector3()
            cameraPosition.setFromMatrixPosition(camera.matrixWorld)
            cameraPosition.applyMatrix4(inverse)
            var forward = Vector3(0, 0, -1)
            forward.transformDirection(camera.matrixWorld)
            forward.transformDirection(inverse)
            var list: [SortItem] = []
            for index in 0..<_instanceInfo.count {
                let instance = _instanceInfo[index]
                if !instance.visible || !instance.active { continue }
                let geometryId = instance.geometryIndex
                guard geometryId >= 0, geometryId < _geometryInfo.count else { continue }
                var localMatrix = Matrix4()
                do {
                    try getMatrixAt(index, &localMatrix)
                } catch {
                    continue
                }
                var sphere = Sphere()
                guard getBoundingSphereAt(geometryId, &sphere) != nil else { continue }
                sphere.applyMatrix4(localMatrix)
                if isCulled(
                    sphere,
                    frustum: frustum,
                    frustumArray: frustumArray,
                    isArrayCamera: isArrayCamera,
                ) {
                    continue
                }
                let info = _geometryInfo[geometryId]
                var offset = Vector3()
                offset.subVectors(sphere.center, cameraPosition)
                let z = offset.dot(forward)
                list.append(SortItem(start: info.start, count: info.count, z: z, index: index))
            }
            if let customSort {
                customSort(&list, camera)
            } else if drawMaterial.transparent {
                list.sort { lhs, rhs in
                    if lhs.z == rhs.z { return lhs.index < rhs.index }
                    return lhs.z > rhs.z
                }
            } else {
                list.sort { lhs, rhs in
                    if lhs.z == rhs.z { return lhs.index < rhs.index }
                    return lhs.z < rhs.z
                }
            }
            for item in list {
                recordDraw(
                    start: item.start,
                    count: item.count,
                    instanceIndex: item.index,
                    bytesPerElement: bytesPerElement,
                    multiDrawMultiplier: multiDrawMultiplier,
                    drawFormat: drawFormat,
                    indirectData: indirectData,
                    multiDrawCount: &multiDrawCount,
                    mergedDrawCount: &mergedDrawCount,
                )
            }
        } else {
            for index in 0..<_instanceInfo.count {
                let instance = _instanceInfo[index]
                if !instance.visible || !instance.active { continue }
                let geometryId = instance.geometryIndex
                guard geometryId >= 0, geometryId < _geometryInfo.count else { continue }
                if perObjectFrustumCulled {
                    var localMatrix = Matrix4()
                    do {
                        try getMatrixAt(index, &localMatrix)
                    } catch {
                        continue
                    }
                    var sphere = Sphere()
                    guard getBoundingSphereAt(geometryId, &sphere) != nil else { continue }
                    sphere.applyMatrix4(localMatrix)
                    if isCulled(
                        sphere,
                        frustum: frustum,
                        frustumArray: frustumArray,
                        isArrayCamera: isArrayCamera,
                    ) {
                        continue
                    }
                }
                let info = _geometryInfo[geometryId]
                recordDraw(
                    start: info.start,
                    count: info.count,
                    instanceIndex: index,
                    bytesPerElement: bytesPerElement,
                    multiDrawMultiplier: multiDrawMultiplier,
                    drawFormat: drawFormat,
                    indirectData: indirectData,
                    multiDrawCount: &multiDrawCount,
                    mergedDrawCount: &mergedDrawCount,
                )
            }
        }
        _indirectTexture?.needsUpdate = true
        _multiDrawCount = multiDrawCount
        _mergedDrawCount = mergedDrawCount
        _multiDrawBytesPerElement = bytesPerElement
        _visibilityChanged = false
        return self
    }

    private func recordDraw(
        start: Int,
        count: Int,
        instanceIndex: Int,
        bytesPerElement: Int,
        multiDrawMultiplier: Int,
        drawFormat: DrawFormat,
        indirectData: TypedArray,
        multiDrawCount: inout Int,
        mergedDrawCount: inout Int,
    ) {
        let adjustedStart = start * bytesPerElement * multiDrawMultiplier
        let adjustedCount = count * multiDrawMultiplier
        if drawFormat == .merged {
            if mergedDrawCount > 0,
                _mergedDrawStarts[mergedDrawCount - 1] == adjustedStart,
                _mergedDrawCounts[mergedDrawCount - 1] == adjustedCount
            {
                _mergedDrawInstanceCounts[mergedDrawCount - 1] += 1
            } else {
                _mergedDrawStarts[mergedDrawCount] = adjustedStart
                _mergedDrawCounts[mergedDrawCount] = adjustedCount
                _mergedDrawInstanceCounts[mergedDrawCount] = 1
                mergedDrawCount += 1
            }
        } else {
            _multiDrawStarts[multiDrawCount] = adjustedStart
            _multiDrawCounts[multiDrawCount] = adjustedCount
        }
        if multiDrawCount < indirectData.length {
            indirectData.setElement(at: multiDrawCount, CGFloat(instanceIndex))
        }
        multiDrawCount += 1
    }

    private func isCulled(
        _ sphere: Sphere,
        frustum: Frustum,
        frustumArray: FrustumArray,
        isArrayCamera: Bool,
    ) -> Bool {
        guard perObjectFrustumCulled else { return false }
        if isArrayCamera {
            return !frustumArray.intersectsSphere(sphere)
        }
        return !frustum.intersectsSphere(sphere)
    }

    private func byteSize(of kind: MathUtils.TypedArrayKind) -> Int {
        switch kind {
        case .float64:
            return 8
        case .float32, .uint32, .int32:
            return 4
        case .uint16, .int16:
            return 2
        case .uint8, .uint8Clamped, .int8:
            return 1
        }
    }

    private func materialIsWireframe(_ material: Material) -> Bool {
        if let material = material as? MeshBasicMaterial { return material.wireframe }
        if let material = material as? MeshLambertMaterial { return material.wireframe }
        if let material = material as? MeshPhongMaterial { return material.wireframe }
        if let material = material as? MeshStandardMaterial { return material.wireframe }
        if let material = material as? MeshPhysicalMaterial { return material.wireframe }
        if let material = material as? MeshNormalMaterial { return material.wireframe }
        if let material = material as? MeshMatcapMaterial { return material.wireframe }
        if let material = material as? MeshToonMaterial { return material.wireframe }
        if let material = material as? MeshDepthMaterial { return material.wireframe }
        if let material = material as? ShaderMaterial { return material.wireframe }
        return false
    }

    private func textureArray(_ texture: DataTexture?) -> TypedArray? {
        guard let texture, case .typedArray(let data?, _, _, _) = texture.image else { return nil }
        return data
    }

    private func copyAttributeData(_ source: any GeometryAttribute, _ target: BufferAttribute, _ targetOffset: Int = 0)
    {
        let itemSize = target.itemSize
        if let sourceBuffer = source as? BufferAttribute, sourceBuffer.array.kind == target.array.kind {
            target.array.set(sourceBuffer.array, offset: targetOffset * itemSize)
        } else {
            for index in 0..<source.count {
                for component in 0..<itemSize {
                    target.setComponent(index + targetOffset, component, attributeComponent(source, index, component))
                }
            }
        }
        target.needsUpdate = true
    }

    private func attributeComponent(_ attribute: any GeometryAttribute, _ index: Int, _ component: Int) -> CGFloat {
        if let attribute = attribute as? BufferAttribute {
            return attribute.getComponent(index, component)
        }
        if let attribute = attribute as? InterleavedBufferAttribute {
            return attribute.getComponent(index, component)
        }
        return 0
    }

    private func copyArrayContents(_ source: TypedArray, _ target: TypedArray) {
        let length = min(source.length, target.length)
        for index in 0..<length {
            target.setElement(at: index, source[index])
        }
    }

    private func copyWithin(_ array: TypedArray, target: Int, start: Int, end: Int) {
        let count = end - start
        if count <= 0 || target == start { return }
        if target < start {
            for index in 0..<count {
                array.setElement(at: target + index, array[start + index])
            }
        } else {
            for index in stride(from: count - 1, through: 0, by: -1) {
                array.setElement(at: target + index, array[start + index])
            }
        }
    }

    private func resizedArray(_ array: [Int], to count: Int) -> [Int] {
        if count <= array.count {
            return Array(array.prefix(count))
        }
        return array + [Int](repeating: 0, count: count - array.count)
    }

    /// Copies values from the given batched mesh.
    @discardableResult
    open override func copy(_ source: Object3D, recursive: Bool = true) -> Self {
        super.copy(source, recursive: recursive)
        guard let source = source as? BatchedMesh else { return self }
        geometry = source.geometry.clone()
        perObjectFrustumCulled = source.perObjectFrustumCulled
        sortObjects = source.sortObjects
        boundingBox = source.boundingBox?.clone()
        boundingSphere = source.boundingSphere?.clone()
        _geometryInfo = source._geometryInfo
        _instanceInfo = source._instanceInfo
        _availableInstanceIds = source._availableInstanceIds
        _availableGeometryIds = source._availableGeometryIds
        _nextIndexStart = source._nextIndexStart
        _nextVertexStart = source._nextVertexStart
        _geometryCount = source._geometryCount
        _maxInstanceCount = source._maxInstanceCount
        _maxVertexCount = source._maxVertexCount
        _maxIndexCount = source._maxIndexCount
        _geometryInitialized = source._geometryInitialized
        _multiDrawCounts = source._multiDrawCounts
        _multiDrawStarts = source._multiDrawStarts
        _multiDrawCount = source._multiDrawCount
        _multiDrawBytesPerElement = source._multiDrawBytesPerElement
        _mergedDrawCounts = source._mergedDrawCounts
        _mergedDrawStarts = source._mergedDrawStarts
        _mergedDrawInstanceCounts = source._mergedDrawInstanceCounts
        _mergedDrawCount = source._mergedDrawCount
        _matricesTexture?.dispose()
        _indirectTexture?.dispose()
        _colorsTexture?.dispose()
        _matricesTexture = nil
        _indirectTexture = nil
        _colorsTexture = nil
        _initMatricesTexture()
        if let sourceData = textureArray(source._matricesTexture),
            let data = textureArray(_matricesTexture)
        {
            copyArrayContents(sourceData, data)
        }
        _initIndirectTexture()
        if let sourceData = textureArray(source._indirectTexture),
            let data = textureArray(_indirectTexture)
        {
            copyArrayContents(sourceData, data)
        }
        if source._colorsTexture != nil {
            _initColorsTexture()
            if let sourceData = textureArray(source._colorsTexture),
                let data = textureArray(_colorsTexture)
            {
                copyArrayContents(sourceData, data)
            }
        }
        _visibilityChanged = true
        return self
    }

    /// Frees the batched geometry and per-instance textures.
    ///
    /// ```js
    /// batchedMesh.dispose();
    /// ```
    ///
    /// ```swift
    /// batchedMesh.dispose()
    /// ```
    open override func dispose() {
        super.dispose()
        geometry.dispose()
        _matricesTexture?.dispose()
        _matricesTexture = nil
        _indirectTexture?.dispose()
        _indirectTexture = nil
        if _colorsTexture != nil {
            _colorsTexture?.dispose()
            _colorsTexture = nil
        }
    }

    /// Serializes the batched mesh into the object JSON format.
    ///
    /// ```js
    /// const json = batchedMesh.toJSON();
    /// ```
    ///
    /// ```swift
    /// let json = batchedMesh.toJSON()
    /// ```
    open override func toJSON() -> [String: Any] {
        var meta: [String: Any] = [
            "geometries": [String: Any](),
            "materials": [String: Any](),
            "textures": [String: Any](),
            "images": [String: Any](),
            "shapes": [String: Any](),
            "skeletons": [String: Any](),
            "animations": [String: Any](),
            "nodes": [String: Any](),
        ]
        var result = toJSON(&meta)
        result["metadata"] =
            [
                "version": 4.7,
                "type": "Object",
                "generator": "Object3D.toJSON",
            ] as [String: Any]
        return result
    }

    /// Serializes the batched mesh into the given metadata context.
    open override func toJSON(_ meta: inout [String: Any]) -> [String: Any] {
        let result = super.toJSON(&meta)
        guard var object = result["object"] as? [String: Any] else { return result }
        object["type"] = "BatchedMesh"
        object["perObjectFrustumCulled"] = perObjectFrustumCulled
        object["sortObjects"] = sortObjects
        object["geometryInfo"] = _geometryInfo.map { info -> [String: Any] in
            var dict: [String: Any] = [
                "vertexStart": info.vertexStart,
                "vertexCount": info.vertexCount,
                "reservedVertexCount": info.reservedVertexCount,
                "indexStart": info.indexStart,
                "indexCount": info.indexCount,
                "reservedIndexCount": info.reservedIndexCount,
                "start": info.start,
                "count": info.count,
                "active": info.active,
            ]
            if let box = info.boundingBox {
                dict["boundingBox"] = ["min": box.min.toArray(), "max": box.max.toArray()] as [String: Any]
            }
            if let sphere = info.boundingSphere {
                dict["boundingSphere"] = ["center": sphere.center.toArray(), "radius": sphere.radius] as [String: Any]
            }
            return dict
        }
        object["instanceInfo"] = _instanceInfo.map { info -> [String: Any] in
            [
                "visible": info.visible,
                "active": info.active,
                "geometryIndex": info.geometryIndex,
            ]
        }
        object["availableInstanceIds"] = _availableInstanceIds
        object["availableGeometryIds"] = _availableGeometryIds
        object["nextIndexStart"] = _nextIndexStart
        object["nextVertexStart"] = _nextVertexStart
        object["geometryCount"] = _geometryCount
        object["maxInstanceCount"] = _maxInstanceCount
        object["maxVertexCount"] = _maxVertexCount
        object["maxIndexCount"] = _maxIndexCount
        object["geometryInitialized"] = _geometryInitialized
        if let matrices = textureJSON(_matricesTexture) {
            object["matricesTexture"] = matrices
        }
        if let indirect = textureJSON(_indirectTexture) {
            object["indirectTexture"] = indirect
        }
        if let colors = textureJSON(_colorsTexture) {
            object["colorsTexture"] = colors
        }
        if let sphere = boundingSphere {
            object["boundingSphere"] = ["center": sphere.center.toArray(), "radius": sphere.radius] as [String: Any]
        }
        if let box = boundingBox {
            object["boundingBox"] = ["min": box.min.toArray(), "max": box.max.toArray()] as [String: Any]
        }
        object["geometry"] = geometry.toJSON()
        return ["object": object]
    }

    /// Restores batched mesh state from serialized JSON.
    ///
    /// Accepts either a top-level `toJSON()` result or its `"object"` dictionary. The pooled
    /// geometry buffers, ranges, instance state, matrices, colors, and bounds are restored.
    ///
    /// ```js
    /// const object = new THREE.ObjectLoader().parse( json );
    /// ```
    ///
    /// ```swift
    /// batchedMesh.fromJSON(json)
    /// ```
    @discardableResult
    public func fromJSON(_ json: [String: Any]) -> Self {
        let object = json["object"] as? [String: Any] ?? json
        if let value = object["uuid"] as? String { uuid = value }
        if let value = object["name"] as? String { name = value }
        if let value = jsonBool(object["visible"]) { visible = value }
        if let value = jsonBool(object["castShadow"]) { castShadow = value }
        if let value = jsonBool(object["receiveShadow"]) { receiveShadow = value }
        if let value = jsonBool(object["frustumCulled"]) { frustumCulled = value }
        if let value = jsonInt(object["renderOrder"]) { renderOrder = value }
        if let value = jsonBool(object["matrixAutoUpdate"]) { matrixAutoUpdate = value }
        if let value = jsonBool(object["static"]) { self.static = value }
        if let value = jsonInt(object["layers"]) { layers.mask = UInt32(truncatingIfNeeded: value) }
        if let data = object["userData"] as? [String: Any] { userData = data }
        if let values = jsonFloats(object["matrix"]), values.count >= 16 {
            var matrix = Matrix4()
            matrix.fromArray(values)
            self.matrix.copy(matrix)
            var position = Vector3()
            var quaternion = Quaternion()
            var scale = Vector3()
            matrix.decompose(&position, &quaternion, &scale)
            self.position = position
            self.quaternion = quaternion
            self.scale = scale
            matrixWorldNeedsUpdate = true
        }
        _maxInstanceCount = max(0, jsonInt(object["maxInstanceCount"]) ?? _maxInstanceCount)
        _maxVertexCount = max(0, jsonInt(object["maxVertexCount"]) ?? _maxVertexCount)
        _maxIndexCount = max(0, jsonInt(object["maxIndexCount"]) ?? _maxIndexCount)
        perObjectFrustumCulled = jsonBool(object["perObjectFrustumCulled"]) ?? perObjectFrustumCulled
        sortObjects = jsonBool(object["sortObjects"]) ?? sortObjects
        _nextIndexStart = jsonInt(object["nextIndexStart"]) ?? 0
        _nextVertexStart = jsonInt(object["nextVertexStart"]) ?? 0
        _geometryCount = jsonInt(object["geometryCount"]) ?? 0
        _geometryInitialized = jsonBool(object["geometryInitialized"]) ?? false
        _availableInstanceIds = jsonInts(object["availableInstanceIds"]) ?? []
        _availableGeometryIds = jsonInts(object["availableGeometryIds"]) ?? []
        if let geometryJSON = object["geometry"] as? [String: Any],
            let restored = parseGeometryJSON(geometryJSON)
        {
            geometry = restored
        }
        if let raw = object["geometryInfo"] as? [[String: Any]] {
            _geometryInfo = raw.map { dict in
                var info = GeometryInfo()
                info.vertexStart = jsonInt(dict["vertexStart"]) ?? -1
                info.vertexCount = jsonInt(dict["vertexCount"]) ?? -1
                info.reservedVertexCount = jsonInt(dict["reservedVertexCount"]) ?? -1
                info.indexStart = jsonInt(dict["indexStart"]) ?? -1
                info.indexCount = jsonInt(dict["indexCount"]) ?? -1
                info.reservedIndexCount = jsonInt(dict["reservedIndexCount"]) ?? -1
                info.start = jsonInt(dict["start"]) ?? -1
                info.count = jsonInt(dict["count"]) ?? -1
                info.active = jsonBool(dict["active"]) ?? true
                if let boxDict = dict["boundingBox"] as? [String: Any] {
                    info.boundingBox = parseBoxJSON(boxDict)
                }
                if let sphereDict = dict["boundingSphere"] as? [String: Any] {
                    info.boundingSphere = parseSphereJSON(sphereDict)
                }
                return info
            }
        } else {
            _geometryInfo = []
        }
        if let raw = object["instanceInfo"] as? [[String: Any]] {
            _instanceInfo = raw.map { dict in
                InstanceInfo(
                    visible: jsonBool(dict["visible"]) ?? true,
                    active: jsonBool(dict["active"]) ?? true,
                    geometryIndex: jsonInt(dict["geometryIndex"]) ?? 0,
                )
            }
        } else {
            _instanceInfo = []
        }
        boundingBox = nil
        if let dict = object["boundingBox"] as? [String: Any] {
            boundingBox = parseBoxJSON(dict)
        }
        boundingSphere = nil
        if let dict = object["boundingSphere"] as? [String: Any] {
            boundingSphere = parseSphereJSON(dict)
        }
        _matricesTexture?.dispose()
        _indirectTexture?.dispose()
        _colorsTexture?.dispose()
        _matricesTexture = nil
        _indirectTexture = nil
        _colorsTexture = nil
        _matricesTexture = parseTextureJSON(
            object["matricesTexture"] as? [String: Any],
            RGBAFormat,
            FloatType,
        )
        if _matricesTexture == nil {
            _initMatricesTexture()
        }
        _indirectTexture = parseTextureJSON(
            object["indirectTexture"] as? [String: Any],
            RedIntegerFormat,
            UnsignedIntType,
        )
        if _indirectTexture == nil {
            _initIndirectTexture()
        }
        if let dict = object["colorsTexture"] as? [String: Any] {
            _colorsTexture = parseTextureJSON(
                dict,
                RGBAFormat,
                FloatType,
                colorSpace: ColorManagement.workingColorSpace,
            )
        }
        _multiDrawCounts = [Int](repeating: 0, count: _maxInstanceCount)
        _multiDrawStarts = [Int](repeating: 0, count: _maxInstanceCount)
        _mergedDrawCounts = [Int](repeating: 0, count: _maxInstanceCount)
        _mergedDrawStarts = [Int](repeating: 0, count: _maxInstanceCount)
        _mergedDrawInstanceCounts = [Int](repeating: 0, count: _maxInstanceCount)
        _multiDrawCount = 0
        _mergedDrawCount = 0
        _multiDrawBytesPerElement = 1
        _visibilityChanged = true
        return self
    }

    private func parseBoxJSON(_ dict: [String: Any]) -> Box3? {
        guard let minValues = jsonFloats(dict["min"]),
            let maxValues = jsonFloats(dict["max"]),
            minValues.count >= 3,
            maxValues.count >= 3
        else { return nil }
        return Box3(
            Vector3(minValues[0], minValues[1], minValues[2]),
            Vector3(maxValues[0], maxValues[1], maxValues[2]),
        )
    }

    private func parseSphereJSON(_ dict: [String: Any]) -> Sphere? {
        guard let centerValues = jsonFloats(dict["center"]),
            centerValues.count >= 3,
            let radius = jsonFloat(dict["radius"])
        else { return nil }
        return Sphere(
            Vector3(centerValues[0], centerValues[1], centerValues[2]),
            radius,
        )
    }

    private func textureJSON(_ texture: DataTexture?) -> [String: Any]? {
        guard let texture,
            case .typedArray(let data?, let width, let height, _) = texture.image
        else { return nil }
        return [
            "width": width,
            "height": height,
            "type": typedArrayKindName(data.kind),
            "array": data.elements,
        ]
    }

    private func parseTextureJSON(
        _ dict: [String: Any]?,
        _ format: TextureFormat,
        _ type: TextureDataType,
        colorSpace: ColorSpace = NoColorSpace,
    ) -> DataTexture? {
        guard let dict,
            let values = jsonFloats(dict["array"])
        else { return nil }
        let kind = typedArrayKind(dict["type"] as? String) ?? .float32
        let width = jsonInt(dict["width"]) ?? 1
        let height = jsonInt(dict["height"]) ?? 1
        return DataTexture(
            TypedArray(values, kind: kind),
            width,
            height,
            format,
            type,
            UVMapping,
            ClampToEdgeWrapping,
            ClampToEdgeWrapping,
            NearestFilter,
            NearestFilter,
            Texture.DEFAULT_ANISOTROPY,
            colorSpace,
        )
    }

    private func parseGeometryJSON(_ json: [String: Any]) -> BufferGeometry? {
        guard let data = json["data"] as? [String: Any] else { return nil }
        let geometry = BufferGeometry()
        if let attributes = data["attributes"] as? [String: Any] {
            for (name, raw) in attributes {
                guard let dict = raw as? [String: Any],
                    let itemSize = jsonInt(dict["itemSize"]),
                    let values = jsonFloats(dict["array"]),
                    let kind = typedArrayKind(dict["type"] as? String)
                else { continue }
                let normalized = jsonBool(dict["normalized"]) ?? false
                let attribute = BufferAttribute(TypedArray(values, kind: kind), itemSize, normalized)
                if let attributeName = dict["name"] as? String {
                    attribute.name = attributeName
                }
                geometry.setAttribute(name, attribute)
            }
        }
        if let indexDict = data["index"] as? [String: Any],
            let values = jsonFloats(indexDict["array"]),
            let kind = typedArrayKind(indexDict["type"] as? String)
        {
            geometry.setIndex(BufferAttribute(TypedArray(values, kind: kind), 1))
        }
        return geometry
    }

    private func typedArrayKindName(_ kind: MathUtils.TypedArrayKind) -> String {
        switch kind {
        case .float32:
            return "Float32Array"
        case .float64:
            return "Float64Array"
        case .uint32:
            return "Uint32Array"
        case .uint16:
            return "Uint16Array"
        case .uint8:
            return "Uint8Array"
        case .uint8Clamped:
            return "Uint8ClampedArray"
        case .int32:
            return "Int32Array"
        case .int16:
            return "Int16Array"
        case .int8:
            return "Int8Array"
        }
    }

    private func typedArrayKind(_ name: String?) -> MathUtils.TypedArrayKind? {
        switch name {
        case "Float32Array":
            return .float32
        case "Float64Array":
            return .float64
        case "Uint32Array":
            return .uint32
        case "Uint16Array":
            return .uint16
        case "Uint8Array":
            return .uint8
        case "Uint8ClampedArray":
            return .uint8Clamped
        case "Int32Array":
            return .int32
        case "Int16Array":
            return .int16
        case "Int8Array":
            return .int8
        default:
            return nil
        }
    }

    private func jsonFloat(_ value: Any?) -> CGFloat? {
        if let value = value as? CGFloat { return value }
        if let value = value as? Double { return CGFloat(value) }
        if let value = value as? Int { return CGFloat(value) }
        if let value = value as? NSNumber { return value.doubleValue }
        return nil
    }

    private func jsonInt(_ value: Any?) -> Int? {
        if let value = value as? Int { return value }
        if let value = value as? NSNumber { return value.intValue }
        if let value = value as? Double { return Int(value) }
        if let value = value as? CGFloat { return Int(value) }
        return nil
    }

    private func jsonBool(_ value: Any?) -> Bool? {
        if let value = value as? Bool { return value }
        if let value = value as? NSNumber { return value.boolValue }
        return nil
    }

    private func jsonFloats(_ value: Any?) -> [CGFloat]? {
        if let values = value as? [CGFloat] { return values }
        if let values = value as? [Double] { return values.map { CGFloat($0) } }
        if let values = value as? [Int] { return values.map { CGFloat($0) } }
        if let values = value as? [NSNumber] { return values.map { CGFloat($0.doubleValue) } }
        if let values = value as? [Any] {
            var result: [CGFloat] = []
            result.reserveCapacity(values.count)
            for item in values {
                guard let value = jsonFloat(item) else { return nil }
                result.append(value)
            }
            return result
        }
        return nil
    }

    private func jsonInts(_ value: Any?) -> [Int]? {
        if let values = value as? [Int] { return values }
        if let values = value as? [NSNumber] { return values.map { $0.intValue } }
        if let values = value as? [Any] {
            var result: [Int] = []
            result.reserveCapacity(values.count)
            for item in values {
                guard let value = jsonInt(item) else { return nil }
                result.append(value)
            }
            return result
        }
        return nil
    }
}
