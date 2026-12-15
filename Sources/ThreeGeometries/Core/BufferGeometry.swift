import CoreGraphics
import Foundation
import ThreeCore
import ThreeCurves
import ThreeMacros
import ThreeMath

/// A representation of mesh, line, or point geometry.
///
/// Includes vertex positions, face indices, normals, colors, UVs, and custom
/// attributes within buffers, reducing the cost of passing all this data to the GPU.
///
/// ```js
/// const geometry = new THREE.BufferGeometry();
/// const vertices = new Float32Array( [
///   -1.0, -1.0, 1.0,
///    1.0, -1.0, 1.0,
///    1.0,  1.0, 1.0
/// ] );
/// geometry.setAttribute( 'position', new THREE.BufferAttribute( vertices, 3 ) );
/// ```
///
/// ```swift
/// let geometry = BufferGeometry()
/// let vertices: [CGFloat] = [
///     -1.0, -1.0, 1.0,
///      1.0, -1.0, 1.0,
///      1.0,  1.0, 1.0
/// ]
/// geometry.setAttribute("position", Float32BufferAttribute(vertices, 3))
/// ```
@MainActor
@ThreeFlag("isBufferGeometry")
open class BufferGeometry: EventDispatcher {
    private static var nextID = 0

    /// The ID of the geometry.
    public let id: Int

    /// The UUID of the geometry.
    public var uuid: String

    /// The name of the geometry.
    public var name: String = ""

    /// The type used for serialization and type detection.
    public var type: String = "BufferGeometry"

    /// The index attribute, or `nil` when the geometry is non-indexed.
    public var index: BufferAttribute?

    /// A storage buffer attribute that defines indirect draw calls.
    public var indirect: BufferAttribute?

    /// The byte offset into the indirect drawing buffer. The default is `0`.
    public var indirectOffset: Int = 0

    /// The attributes of this geometry keyed by attribute name.
    public var attributes: [String: any GeometryAttribute] = [:]

    /// The morph targets of the geometry keyed by attribute name.
    public var morphAttributes: [String: [any GeometryAttribute]] = [:]

    /// Whether morph target data are treated as relative offsets.
    public var morphTargetsRelative: Bool = false

    /// The draw groups that split the geometry across multiple materials.
    public var groups: [GeometryGroup] = []

    /// The bounding box, computed on demand by `computeBoundingBox()`.
    public var boundingBox: Box3?

    /// The bounding sphere, computed on demand by `computeBoundingSphere()`.
    public var boundingSphere: Sphere?

    /// The part of the geometry to render.
    public var drawRange: DrawRange = DrawRange()

    /// Custom data about the geometry.
    public var userData: [String: Any] = [:]

    var _transformed: Bool = false

    /// A face recorded on a raycast intersection.
    @ThreeMemberwiseInit
    public struct Face: Sendable, RaycastFace {
        /// The index of the first vertex.
        public var a: Int

        /// The index of the second vertex.
        public var b: Int

        /// The index of the third vertex.
        public var c: Int

        /// The face normal.
        @ThreeInit(default: Vector3())
        public var normal: Vector3

        /// The material array index of the face's group.
        @ThreeInit(default: 0)
        public var materialIndex: Int
    }

    public override init() {
        id = BufferGeometry.nextID
        BufferGeometry.nextID += 1
        uuid = MathUtils.generateUUID()
        super.init()
    }

    /// Returns the index of this geometry.
    public func getIndex() -> BufferAttribute? {
        index
    }

    /// Sets a buffer attribute as the index of this geometry.
    @discardableResult
    public func setIndex(_ index: BufferAttribute?) -> Self {
        self.index = index
        return self
    }

    /// Creates an index attribute from integer indices, choosing 16-bit or 32-bit storage.
    @discardableResult
    public func setIndex(_ index: [Int]) -> Self {
        if indexNeedsUint32(index) {
            self.index = Uint32BufferAttribute(index.map { UInt32($0) }, 1)
        } else {
            self.index = Uint16BufferAttribute(index.map { UInt16($0) }, 1)
        }
        return self
    }

    /// Sets the indirect draw attribute and its byte offset.
    @discardableResult
    public func setIndirect(_ indirect: BufferAttribute?, _ indirectOffset: Int = 0) -> Self {
        self.indirect = indirect
        self.indirectOffset = indirectOffset
        return self
    }

    /// Returns the indirect draw attribute of this geometry.
    public func getIndirect() -> BufferAttribute? {
        indirect
    }

    /// Returns the buffer attribute for the given name.
    public func getAttribute(_ name: String) -> (any GeometryAttribute)? {
        attributes[name]
    }

    /// Sets the given attribute for the given name.
    @discardableResult
    public func setAttribute(_ name: String, _ attribute: any GeometryAttribute) -> Self {
        attributes[name] = attribute
        return self
    }

    /// Deletes the attribute for the given name.
    @discardableResult
    public func deleteAttribute(_ name: String) -> Self {
        attributes.removeValue(forKey: name)
        return self
    }

    /// Returns `true` if this geometry has an attribute for the given name.
    public func hasAttribute(_ name: String) -> Bool {
        attributes[name] != nil
    }

    /// Reads or writes an attribute by name.
    public subscript(name: String) -> (any GeometryAttribute)? {
        get { attributes[name] }
        set {
            if let newValue {
                attributes[name] = newValue
            } else {
                attributes.removeValue(forKey: name)
            }
        }
    }

    /// Adds a group to this geometry.
    public func addGroup(_ start: Int, _ count: Int, _ materialIndex: Int = 0) {
        groups.append(GeometryGroup(start: start, count: count, materialIndex: materialIndex))
    }

    /// Clears all groups.
    public func clearGroups() {
        groups = []
    }

    /// Sets the draw range for this geometry.
    public func setDrawRange(_ start: Int, _ count: CGFloat) {
        drawRange.start = start
        drawRange.count = count
    }

    /// Sets the draw range for this geometry from numeric values.
    public func setDrawRange(_ start: CGFloat, _ count: CGFloat) {
        drawRange.start = Int(start)
        drawRange.count = count
    }

    /// Applies the given 4x4 transformation matrix to the geometry.
    @discardableResult
    open func applyMatrix4(_ matrix: Matrix4) -> Self {
        if let position = attributes["position"] {
            applyMatrix4ToAttribute(position, matrix)
            position.needsUpdate = true
        }

        if let normal = attributes["normal"] {
            var normalMatrix = Matrix3()
            normalMatrix.getNormalMatrix(matrix)
            applyNormalMatrixToAttribute(normal, normalMatrix)
            normal.needsUpdate = true
        }

        if let tangent = attributes["tangent"] {
            applyDirectionToAttribute(tangent, matrix)
            tangent.needsUpdate = true
        }

        if boundingBox != nil {
            computeBoundingBox()
        }

        if boundingSphere != nil {
            computeBoundingSphere()
        }

        _transformed = true
        return self
    }

    /// Applies the rotation represented by the quaternion to the geometry.
    @discardableResult
    public func applyQuaternion(_ q: Quaternion) -> Self {
        var matrix = Matrix4()
        matrix.makeRotationFromQuaternion(q)
        return applyMatrix4(matrix)
    }

    /// Rotates the geometry about the X axis.
    @discardableResult
    public func rotateX(_ angle: CGFloat) -> Self {
        var matrix = Matrix4()
        matrix.makeRotationX(angle)
        return applyMatrix4(matrix)
    }

    /// Rotates the geometry about the Y axis.
    @discardableResult
    public func rotateY(_ angle: CGFloat) -> Self {
        var matrix = Matrix4()
        matrix.makeRotationY(angle)
        return applyMatrix4(matrix)
    }

    /// Rotates the geometry about the Z axis.
    @discardableResult
    public func rotateZ(_ angle: CGFloat) -> Self {
        var matrix = Matrix4()
        matrix.makeRotationZ(angle)
        return applyMatrix4(matrix)
    }

    /// Translates the geometry.
    @discardableResult
    public func translate(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat) -> Self {
        var matrix = Matrix4()
        matrix.makeTranslation(x, y, z)
        return applyMatrix4(matrix)
    }

    /// Scales the geometry.
    @discardableResult
    public func scale(_ x: CGFloat, _ y: CGFloat, _ z: CGFloat) -> Self {
        var matrix = Matrix4()
        matrix.makeScale(x, y, z)
        return applyMatrix4(matrix)
    }

    /// Rotates the geometry to face a point in 3D space.
    @discardableResult
    public func lookAt(_ vector: Vector3) -> Self {
        let object = Object3D()
        object.lookAt(vector)
        object.updateMatrix()
        return applyMatrix4(object.matrix)
    }

    /// Centers the geometry based on its bounding box.
    @discardableResult
    public func center() -> Self {
        computeBoundingBox()
        var offset = Vector3()
        boundingBox?.getCenter(&offset)
        offset.negate()
        return translate(offset.x, offset.y, offset.z)
    }

    /// Defines a geometry by creating or updating a `position` attribute from points.
    @discardableResult
    open func setFromPoints(_ points: [Vector3]) -> Self {
        guard let existing = attributes["position"] else {
            var position: [CGFloat] = []
            position.reserveCapacity(points.count * 3)
            for point in points {
                position.append(point.x)
                position.append(point.y)
                position.append(point.z)
            }
            return setAttribute("position", Float32BufferAttribute(position, 3))
        }

        let count = existing.count
        let limit = Swift.min(points.count, count)
        for index in 0..<limit {
            let point = points[index]
            setAttributeXYZ(existing, index, point.x, point.y, point.z)
        }
        existing.needsUpdate = true
        return self
    }

    /// Computes the bounding box of the geometry and updates `boundingBox`.
    open func computeBoundingBox() {
        var box = boundingBox ?? Box3()
        guard let position = attributes["position"], let readable = readableAttribute(position) else {
            box.makeEmpty()
            boundingBox = box
            return
        }

        box.setFromBufferAttribute(readable)
        if let morphPositions = morphAttributes["position"] {
            for morphAttribute in morphPositions {
                guard let morphReadable = readableAttribute(morphAttribute) else { continue }
                var morphBox = Box3()
                morphBox.setFromBufferAttribute(morphReadable)
                if morphTargetsRelative {
                    var vector = Vector3()
                    vector.addVectors(box.min, morphBox.min)
                    box.expandByPoint(vector)
                    vector.addVectors(box.max, morphBox.max)
                    box.expandByPoint(vector)
                } else {
                    box.expandByPoint(morphBox.min)
                    box.expandByPoint(morphBox.max)
                }
            }
        }
        boundingBox = box
    }

    /// Computes the bounding sphere of the geometry and updates `boundingSphere`.
    open func computeBoundingSphere() {
        var sphere = boundingSphere ?? Sphere()
        guard let position = attributes["position"], let readable = readableAttribute(position) else {
            boundingSphere = sphere
            return
        }

        var box = Box3()
        box.setFromBufferAttribute(readable)

        if let morphPositions = morphAttributes["position"] {
            for morphAttribute in morphPositions {
                guard let morphReadable = readableAttribute(morphAttribute) else { continue }
                var morphBox = Box3()
                morphBox.setFromBufferAttribute(morphReadable)
                if morphTargetsRelative {
                    var vector = Vector3()
                    vector.addVectors(box.min, morphBox.min)
                    box.expandByPoint(vector)
                    vector.addVectors(box.max, morphBox.max)
                    box.expandByPoint(vector)
                } else {
                    box.expandByPoint(morphBox.min)
                    box.expandByPoint(morphBox.max)
                }
            }
        }

        var center = Vector3()
        box.getCenter(&center)
        sphere.center.copy(center)

        var maxRadiusSq: CGFloat = 0
        var vector = Vector3()
        for index in 0..<position.count {
            vector.fromBufferAttribute(readable, index)
            maxRadiusSq = Swift.max(maxRadiusSq, center.distanceToSquared(vector))
        }

        if let morphPositions = morphAttributes["position"] {
            for morphAttribute in morphPositions {
                guard let morphReadable = readableAttribute(morphAttribute) else { continue }
                for index in 0..<morphAttribute.count {
                    vector.fromBufferAttribute(morphReadable, index)
                    if morphTargetsRelative {
                        var offset = Vector3()
                        offset.fromBufferAttribute(readable, index)
                        vector.add(offset)
                    }
                    maxRadiusSq = Swift.max(maxRadiusSq, center.distanceToSquared(vector))
                }
            }
        }

        sphere.radius = maxRadiusSq.squareRoot()
        boundingSphere = sphere
    }

    /// Calculates and adds a tangent attribute to this geometry.
    public func computeTangents() {
        guard let index,
            let positionAttribute = attributes["position"],
            let normalAttribute = attributes["normal"],
            let uvAttribute = attributes["uv"],
            let positionReadable = readableAttribute(positionAttribute),
            let normalReadable = readableAttribute(normalAttribute),
            let uvReadable = readableAttribute(uvAttribute)
        else { return }

        let tangentAttribute: BufferAttribute
        if let existing = attributes["tangent"] as? BufferAttribute,
            existing.count == positionAttribute.count
        {
            tangentAttribute = existing
        } else {
            let created = BufferAttribute(
                TypedArray(kind: .float32, length: 4 * positionAttribute.count),
                4,
            )
            attributes["tangent"] = created
            tangentAttribute = created
        }

        let count = positionAttribute.count
        var tan1 = [Vector3](repeating: Vector3(), count: count)
        var tan2 = [Vector3](repeating: Vector3(), count: count)
        var used = [Bool](repeating: false, count: count)

        var vA = Vector3()
        var vB = Vector3()
        var vC = Vector3()
        var uvA = Vector2()
        var uvB = Vector2()
        var uvC = Vector2()
        var sdir = Vector3()
        var tdir = Vector3()

        func handleTriangle(_ a: Int, _ b: Int, _ c: Int) {
            used[a] = true
            used[b] = true
            used[c] = true

            vA.fromBufferAttribute(positionReadable, a)
            vB.fromBufferAttribute(positionReadable, b)
            vC.fromBufferAttribute(positionReadable, c)

            uvA.fromBufferAttribute(uvReadable, a)
            uvB.fromBufferAttribute(uvReadable, b)
            uvC.fromBufferAttribute(uvReadable, c)

            vB.sub(vA)
            vC.sub(vA)

            uvB.sub(uvA)
            uvC.sub(uvA)

            let r = 1.0 / (uvB.x * uvC.y - uvC.x * uvB.y)
            if !r.isFinite { return }

            sdir.copy(vB)
            sdir.multiplyScalar(uvC.y)
            sdir.addScaledVector(vC, -uvB.y)
            sdir.multiplyScalar(r)
            tdir.copy(vC)
            tdir.multiplyScalar(uvB.x)
            tdir.addScaledVector(vB, -uvC.x)
            tdir.multiplyScalar(r)

            tan1[a].add(sdir)
            tan1[b].add(sdir)
            tan1[c].add(sdir)

            tan2[a].add(tdir)
            tan2[b].add(tdir)
            tan2[c].add(tdir)
        }

        var tangentGroups = groups
        if tangentGroups.isEmpty {
            tangentGroups = [GeometryGroup(start: 0, count: index.count, materialIndex: 0)]
        }

        for group in tangentGroups {
            let start = group.start
            let end = start + group.count
            var j = start
            while j < end {
                handleTriangle(
                    Int(index.getX(j)),
                    Int(index.getX(j + 1)),
                    Int(index.getX(j + 2)),
                )
                j += 3
            }
        }

        var tmp = Vector3()
        var tmp2 = Vector3()
        var n = Vector3()
        var n2 = Vector3()

        func handleVertex(_ v: Int) {
            n.fromBufferAttribute(normalReadable, v)
            n2.copy(n)

            let t = tan1[v]
            tmp.copy(t)
            n.multiplyScalar(n.dot(t))
            tmp.sub(n)
            tmp.normalize()

            tmp2.crossVectors(n2, t)
            let test = tmp2.dot(tan2[v])
            let w: CGFloat = test < 0 ? -1 : 1

            tangentAttribute.setXYZW(v, tmp.x, tmp.y, tmp.z, w)
        }

        for index in 0..<count where used[index] {
            handleVertex(index)
        }

        _transformed = true
    }

    /// Computes vertex normals for the geometry.
    public func computeVertexNormals() {
        guard let positionAttribute = attributes["position"],
            let positionReadable = readableAttribute(positionAttribute)
        else { return }

        let normalAttribute: any GeometryAttribute
        if let existing = attributes["normal"], existing.count == positionAttribute.count {
            normalAttribute = existing
            for index in 0..<existing.count {
                setAttributeXYZ(existing, index, 0, 0, 0)
            }
        } else {
            let created = BufferAttribute(
                TypedArray(kind: .float32, length: positionAttribute.count * 3),
                3,
            )
            attributes["normal"] = created
            normalAttribute = created
        }
        guard let normalReadable = readableAttribute(normalAttribute) else { return }

        var pA = Vector3()
        var pB = Vector3()
        var pC = Vector3()
        var nA = Vector3()
        var nB = Vector3()
        var nC = Vector3()
        var cb = Vector3()
        var ab = Vector3()

        if let index {
            var i = 0
            while i < index.count {
                let vA = Int(index.getX(i + 0))
                let vB = Int(index.getX(i + 1))
                let vC = Int(index.getX(i + 2))

                pA.fromBufferAttribute(positionReadable, vA)
                pB.fromBufferAttribute(positionReadable, vB)
                pC.fromBufferAttribute(positionReadable, vC)

                cb.subVectors(pC, pB)
                ab.subVectors(pA, pB)
                cb.cross(ab)

                nA.fromBufferAttribute(normalReadable, vA)
                nB.fromBufferAttribute(normalReadable, vB)
                nC.fromBufferAttribute(normalReadable, vC)

                nA.add(cb)
                nB.add(cb)
                nC.add(cb)

                setAttributeXYZ(normalAttribute, vA, nA.x, nA.y, nA.z)
                setAttributeXYZ(normalAttribute, vB, nB.x, nB.y, nB.z)
                setAttributeXYZ(normalAttribute, vC, nC.x, nC.y, nC.z)

                i += 3
            }
        } else {
            let count = positionAttribute.count
            var i = 0
            while i < count {
                if i + 2 >= count {
                    for j in i..<count {
                        setAttributeXYZ(normalAttribute, j, .nan, .nan, .nan)
                    }
                    break
                }

                pA.fromBufferAttribute(positionReadable, i + 0)
                pB.fromBufferAttribute(positionReadable, i + 1)
                pC.fromBufferAttribute(positionReadable, i + 2)

                cb.subVectors(pC, pB)
                ab.subVectors(pA, pB)
                cb.cross(ab)

                setAttributeXYZ(normalAttribute, i + 0, cb.x, cb.y, cb.z)
                setAttributeXYZ(normalAttribute, i + 1, cb.x, cb.y, cb.z)
                setAttributeXYZ(normalAttribute, i + 2, cb.x, cb.y, cb.z)

                i += 3
            }
        }

        normalizeNormals()
        normalAttribute.needsUpdate = true
    }

    /// Normalizes every normal vector in the geometry to unit length.
    public func normalizeNormals() {
        guard let normals = attributes["normal"], let readable = readableAttribute(normals) else { return }
        for index in 0..<normals.count {
            var vector = Vector3()
            vector.fromBufferAttribute(readable, index)
            vector.normalize()
            setAttributeXYZ(normals, index, vector.x, vector.y, vector.z)
        }
    }

    /// Returns a non-indexed copy of this geometry. Returns `self` when already non-indexed.
    public func toNonIndexed() -> BufferGeometry {
        guard let index else { return self }

        let indices = index.array.toArray().map { Int($0) }
        let geometry = BufferGeometry()

        for (name, attribute) in attributes {
            geometry.setAttribute(name, convertAttribute(attribute, indices: indices))
        }

        for (name, morphArray) in morphAttributes {
            var converted: [any GeometryAttribute] = []
            for attribute in morphArray {
                converted.append(convertAttribute(attribute, indices: indices))
            }
            geometry.morphAttributes[name] = converted
        }

        geometry.morphTargetsRelative = morphTargetsRelative

        for group in groups {
            geometry.addGroup(group.start, group.count, group.materialIndex)
        }

        return geometry
    }

    /// Serializes the geometry into a JSON-compatible dictionary.
    public func toJSON() -> [String: Any] {
        var data: [String: Any] = [
            "metadata": [
                "version": 4.7,
                "type": "BufferGeometry",
                "generator": "BufferGeometry.toJSON",
            ],
            "uuid": uuid,
            "type": (parameterValues != nil && _transformed) ? "BufferGeometry" : type,
            "name": name,
        ]

        if !userData.isEmpty {
            data["userData"] = userData
        }

        if let parameters = parameterValues, !_transformed {
            for (key, value) in parameters {
                data[key] = value
            }
            return data
        }

        var body: [String: Any] = [:]
        var serializedAttributes: [String: Any] = [:]
        for (name, attribute) in attributes {
            serializedAttributes[name] = attribute.toJSON()
        }
        body["attributes"] = serializedAttributes

        if let index {
            body["index"] = [
                "type": typedArrayConstructorName(index.array.kind),
                "array": index.array.elements,
            ]
        }

        var serializedMorph: [String: Any] = [:]
        for (name, morphArray) in morphAttributes where !morphArray.isEmpty {
            serializedMorph[name] = morphArray.map { $0.toJSON() }
        }
        if !serializedMorph.isEmpty {
            body["morphAttributes"] = serializedMorph
            body["morphTargetsRelative"] = morphTargetsRelative
        }

        if !groups.isEmpty {
            body["groups"] = groups.map { group in
                [
                    "start": group.start,
                    "count": group.count,
                    "materialIndex": group.materialIndex,
                ] as [String: Any]
            }
        }

        if let boundingSphere {
            body["boundingSphere"] =
                [
                    "center": boundingSphere.center.toArray(),
                    "radius": boundingSphere.radius,
                ] as [String: Any]
        }

        data["data"] = body
        return data
    }

    /// Returns a new geometry with copied values from this instance.
    open func clone() -> BufferGeometry {
        let cloned = BufferGeometry()
        return cloned.copy(self)
    }

    /// Copies the values of the given geometry to this instance.
    @discardableResult
    open func copy(_ source: BufferGeometry) -> Self {
        index = nil
        attributes = [:]
        morphAttributes = [:]
        groups = []
        boundingBox = nil
        boundingSphere = nil

        name = source.name
        if let sourceIndex = source.index {
            setIndex(sourceIndex.clone())
        }

        var context = InterleavedBuffer.CloneData()
        for (name, attribute) in source.attributes {
            if let interleaved = attribute as? InterleavedBufferAttribute {
                setAttribute(name, interleaved.clone(&context))
            } else {
                setAttribute(name, attribute.clone())
            }
        }

        for (name, morphArray) in source.morphAttributes {
            var copied: [any GeometryAttribute] = []
            for attribute in morphArray {
                if let interleaved = attribute as? InterleavedBufferAttribute {
                    copied.append(interleaved.clone(&context))
                } else {
                    copied.append(attribute.clone())
                }
            }
            morphAttributes[name] = copied
        }

        morphTargetsRelative = source.morphTargetsRelative

        for group in source.groups {
            addGroup(group.start, group.count, group.materialIndex)
        }

        if let sourceBox = source.boundingBox {
            boundingBox = sourceBox.clone()
        }
        if let sourceSphere = source.boundingSphere {
            boundingSphere = sourceSphere.clone()
        }

        drawRange.start = source.drawRange.start
        drawRange.count = source.drawRange.count
        userData = source.userData
        _transformed = source._transformed
        return self
    }

    /// Returns `true` if the given geometry has the same attributes, index, groups,
    /// morph targets, draw range, and bounds as this geometry.
    public func equals(_ geometry: BufferGeometry) -> Bool {
        guard type == geometry.type,
            attributes.count == geometry.attributes.count,
            morphAttributes.count == geometry.morphAttributes.count,
            groups == geometry.groups,
            drawRange == geometry.drawRange,
            morphTargetsRelative == geometry.morphTargetsRelative
        else { return false }

        for (name, attribute) in attributes {
            guard let other = geometry.attributes[name], attributesEqual(attribute, other) else {
                return false
            }
        }

        for (name, morphArray) in morphAttributes {
            guard let otherArray = geometry.morphAttributes[name],
                morphArray.count == otherArray.count
            else { return false }
            for index in 0..<morphArray.count {
                guard attributesEqual(morphArray[index], otherArray[index]) else { return false }
            }
        }

        switch (index, geometry.index) {
        case (nil, nil):
            break
        case (let lhs?, let rhs?):
            if !lhs.equals(rhs) { return false }
        default:
            return false
        }

        switch (boundingBox, geometry.boundingBox) {
        case (nil, nil):
            break
        case (let lhs?, let rhs?):
            if !lhs.equals(rhs) { return false }
        default:
            return false
        }

        switch (boundingSphere, geometry.boundingSphere) {
        case (nil, nil):
            break
        case (let lhs?, let rhs?):
            if !lhs.equals(rhs) { return false }
        default:
            return false
        }

        return true
    }

    /// Raycasts the geometry using the object's world matrix.
    ///
    /// Intersections are appended to `intersects` with the hit face, interpolated
    /// UVs and normals when those attributes are present.
    public func raycast(
        _ raycaster: Raycaster,
        _ object: Object3D,
        _ intersects: inout [Raycaster.Intersection],
    ) {
        if boundingSphere == nil {
            computeBoundingSphere()
        }
        guard var sphere = boundingSphere else { return }
        let matrixWorld = object.matrixWorld
        sphere.applyMatrix4(matrixWorld)

        var testRay = raycaster.ray
        testRay.recast(raycaster.near)
        if !sphere.containsPoint(testRay.origin) {
            var hitPoint = Vector3()
            if testRay.intersectSphere(sphere, &hitPoint) == nil { return }
            let distanceSquared = testRay.origin.distanceToSquared(hitPoint)
            let maxDistance = raycaster.far - raycaster.near
            if distanceSquared > maxDistance * maxDistance { return }
        }

        var inverse = Matrix4()
        inverse.copy(matrixWorld)
        inverse.invert()
        var localRay = raycaster.ray
        localRay.applyMatrix4(inverse)

        if let boundingBox, !localRay.intersectsBox(boundingBox) {
            return
        }

        guard let positionAttribute = attributes["position"],
            let positionReadable = readableAttribute(positionAttribute)
        else { return }

        let indexAttribute = index
        let uvAttribute = attributes["uv"]
        let uv1Attribute = attributes["uv1"]
        let normalAttribute = attributes["normal"]

        let totalCount = indexAttribute?.count ?? positionAttribute.count
        let ranges: [GeometryGroup]
        if groups.isEmpty {
            ranges = [GeometryGroup(start: 0, count: totalCount, materialIndex: 0)]
        } else {
            ranges = groups
        }

        let drawStart = drawRange.start
        let drawCount = drawRange.count
        let drawLimit = drawCount.isFinite ? Int(CGFloat(drawStart) + drawCount) : Int.max

        for range in ranges {
            let groupStart = Swift.max(range.start, drawStart)
            let groupLimit = range.start + range.count
            let start = Swift.max(groupStart, 0)
            let end = Swift.min(totalCount, Swift.min(groupLimit, drawLimit))

            var i = start
            while i < end {
                let a: Int
                let b: Int
                let c: Int
                if let indexAttribute {
                    a = Int(indexAttribute.getX(i + 0))
                    b = Int(indexAttribute.getX(i + 1))
                    c = Int(indexAttribute.getX(i + 2))
                } else {
                    a = i
                    b = i + 1
                    c = i + 2
                }

                if a >= 0, b >= 0, c >= 0, a < positionAttribute.count, b < positionAttribute.count,
                    c < positionAttribute.count
                {
                    var pA = Vector3()
                    var pB = Vector3()
                    var pC = Vector3()
                    pA.fromBufferAttribute(positionReadable, a)
                    pB.fromBufferAttribute(positionReadable, b)
                    pC.fromBufferAttribute(positionReadable, c)

                    var localPoint = Vector3()
                    if localRay.intersectTriangle(pA, pB, pC, false, &localPoint) != nil {
                        var worldPoint = Vector3()
                        worldPoint.copy(localPoint)
                        worldPoint.applyMatrix4(matrixWorld)

                        let distance = raycaster.ray.origin.distanceTo(worldPoint)
                        if distance >= raycaster.near, distance <= raycaster.far {
                            var intersection = Raycaster.Intersection(
                                distance: distance,
                                point: worldPoint,
                                object: object,
                            )
                            intersection.faceIndex = i / 3

                            var barycoord = Vector3()
                            if Triangle.getBarycoord(localPoint, pA, pB, pC, &barycoord) != nil {
                                if let uvAttribute, let uvReadable = readableAttribute(uvAttribute) {
                                    intersection.uv = interpolateVector2(uvReadable, a, b, c, barycoord)
                                }
                                if let uv1Attribute, let uv1Readable = readableAttribute(uv1Attribute) {
                                    intersection.uv1 = interpolateVector2(uv1Readable, a, b, c, barycoord)
                                }
                            }

                            if let normalAttribute, let normalReadable = readableAttribute(normalAttribute) {
                                var normal = Vector3()
                                normal.setScalar(0)
                                var v0 = Vector3()
                                var v1 = Vector3()
                                var v2 = Vector3()
                                v0.fromBufferAttribute(normalReadable, a)
                                v1.fromBufferAttribute(normalReadable, b)
                                v2.fromBufferAttribute(normalReadable, c)
                                normal.addScaledVector(v0, barycoord.x)
                                normal.addScaledVector(v1, barycoord.y)
                                normal.addScaledVector(v2, barycoord.z)
                                if normal.dot(localRay.direction) > 0 {
                                    normal.multiplyScalar(-1)
                                }
                                intersection.normal = normal
                            }

                            var faceNormal = Vector3()
                            Triangle.getNormal(pA, pB, pC, &faceNormal)
                            let face = Face(
                                a: a,
                                b: b,
                                c: c,
                                normal: faceNormal,
                                materialIndex: range.materialIndex,
                            )
                            intersection.face = face
                            intersects.append(intersection)
                        }
                    }
                }

                i += 3
            }
        }
    }

    /// Raycasts the geometry and returns the intersections.
    @discardableResult
    public func raycast(_ raycaster: Raycaster, _ object: Object3D) -> [Raycaster.Intersection] {
        var intersects: [Raycaster.Intersection] = []
        raycast(raycaster, object, &intersects)
        return intersects
    }

    /// Frees the GPU-related resources allocated by this instance.
    public func dispose() {
        dispatchEvent("dispose")
    }

    var parameterValues: [String: Any]? { nil }

    private func applyMatrix4ToAttribute(_ attribute: any GeometryAttribute, _ matrix: Matrix4) {
        if let attribute = attribute as? BufferAttribute {
            attribute.applyMatrix4(matrix)
        } else if let attribute = attribute as? InterleavedBufferAttribute {
            attribute.applyMatrix4(matrix)
        }
    }

    private func applyNormalMatrixToAttribute(_ attribute: any GeometryAttribute, _ matrix: Matrix3) {
        if let attribute = attribute as? BufferAttribute {
            attribute.applyNormalMatrix(matrix)
        } else if let attribute = attribute as? InterleavedBufferAttribute {
            attribute.applyNormalMatrix(matrix)
        }
    }

    private func applyDirectionToAttribute(_ attribute: any GeometryAttribute, _ matrix: Matrix4) {
        if let attribute = attribute as? BufferAttribute {
            attribute.transformDirection(matrix)
        } else if let attribute = attribute as? InterleavedBufferAttribute {
            attribute.transformDirection(matrix)
        }
    }

    private func setAttributeXYZ(
        _ attribute: any GeometryAttribute,
        _ index: Int,
        _ x: CGFloat,
        _ y: CGFloat,
        _ z: CGFloat,
    ) {
        if let attribute = attribute as? BufferAttribute {
            attribute.setXYZ(index, x, y, z)
        } else if let attribute = attribute as? InterleavedBufferAttribute {
            attribute.setXYZ(index, x, y, z)
        }
    }

    private func convertAttribute(_ attribute: any GeometryAttribute, indices: [Int]) -> BufferAttribute {
        let itemSize = attribute.itemSize
        let normalized = attribute.normalized
        if let interleaved = attribute as? InterleavedBufferAttribute {
            let source = interleaved.data.array
            let output = TypedArray(kind: source.kind, length: indices.count * itemSize)
            var index2 = 0
            for sourceIndex in indices {
                let start = sourceIndex * interleaved.data.stride + interleaved.offset
                for component in 0..<itemSize {
                    output.setElement(at: index2, source[start + component])
                    index2 += 1
                }
            }
            return BufferAttribute(output, itemSize, normalized)
        }

        let source = attribute.array
        let output = TypedArray(kind: source.kind, length: indices.count * itemSize)
        var index2 = 0
        for sourceIndex in indices {
            let start = sourceIndex * itemSize
            for component in 0..<itemSize {
                output.setElement(at: index2, source[start + component])
                index2 += 1
            }
        }
        return BufferAttribute(output, itemSize, normalized)
    }

    private func attributesEqual(_ lhs: any GeometryAttribute, _ rhs: any GeometryAttribute) -> Bool {
        if let lhs = lhs as? BufferAttribute, let rhs = rhs as? BufferAttribute {
            return lhs.equals(rhs)
        }
        guard lhs.itemSize == rhs.itemSize,
            lhs.normalized == rhs.normalized,
            lhs.count == rhs.count
        else { return false }
        return flattenedValues(lhs) == flattenedValues(rhs)
    }

    private func flattenedValues(_ attribute: any GeometryAttribute) -> [CGFloat] {
        if let interleaved = attribute as? InterleavedBufferAttribute {
            var values: [CGFloat] = []
            values.reserveCapacity(interleaved.count * interleaved.itemSize)
            let source = interleaved.data.array
            for index in 0..<interleaved.count {
                let start = index * interleaved.data.stride + interleaved.offset
                for component in 0..<interleaved.itemSize {
                    values.append(source[start + component])
                }
            }
            return values
        }
        if let buffer = attribute as? BufferAttribute {
            return buffer.toArray()
        }
        return []
    }

    private func interpolateVector2(
        _ attribute: any BufferAttributeReadable,
        _ a: Int,
        _ b: Int,
        _ c: Int,
        _ barycoord: Vector3,
    ) -> Vector2 {
        var result = Vector2()
        result.x =
            attribute.getX(a) * barycoord.x
            + attribute.getX(b) * barycoord.y
            + attribute.getX(c) * barycoord.z
        result.y =
            attribute.getY(a) * barycoord.x
            + attribute.getY(b) * barycoord.y
            + attribute.getY(c) * barycoord.z
        return result
    }
}
