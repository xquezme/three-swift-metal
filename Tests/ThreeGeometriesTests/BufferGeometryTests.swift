import CoreGraphics
import Foundation
import Testing
import ThreeCore
import ThreeMath

@testable import ThreeGeometries

@MainActor
@Suite("BufferGeometry")
struct BufferGeometryTests {
    @Test("Extending")
    func extending() {
        let object = BufferGeometry()
        #expect((object as Any) is EventDispatcher, "BufferGeometry extends from EventDispatcher")
    }

    @Test("Instancing")
    func instancing() {
        let object = BufferGeometry()
        #expect(object.id >= 0)
    }

    @Test("type")
    func type() {
        let object = BufferGeometry()
        #expect(object.type == "BufferGeometry", "BufferGeometry.type should be BufferGeometry")
    }

    @Test("isBufferGeometry")
    func isBufferGeometry() {
        let object = BufferGeometry()
        #expect(object.isBufferGeometry, "BufferGeometry.isBufferGeometry should be true")
    }

    @Test("defaults")
    func defaults() {
        let geometry = BufferGeometry()
        #expect(geometry.name == "")
        #expect(geometry.index == nil)
        #expect(geometry.indirect == nil)
        #expect(geometry.indirectOffset == 0)
        #expect(geometry.attributes.isEmpty)
        #expect(geometry.morphAttributes.isEmpty)
        #expect(geometry.morphTargetsRelative == false)
        #expect(geometry.groups.isEmpty)
        #expect(geometry.boundingBox == nil)
        #expect(geometry.boundingSphere == nil)
        #expect(geometry.drawRange == DrawRange(start: 0, count: .infinity))
        #expect(geometry.drawRange.count == .infinity)
        #expect(geometry.userData.isEmpty)
        #expect(!geometry.uuid.isEmpty)
    }

    @Test("setIndex/getIndex")
    func setIndexGetIndex() {
        let a = BufferGeometry()
        let uint16 = [1, 2, 3]
        let uint32 = [65535, 65536, 65537]

        a.setIndex(uint16)
        #expect(a.getIndex() is Uint16BufferAttribute, "Index has the right type")
        #expect(a.getIndex()?.array.toArray() == [1, 2, 3], "Small index gets stored correctly")
        #expect(a.getIndex()?.array.kind == .uint16)

        a.setIndex(uint32)
        #expect(a.getIndex() is Uint32BufferAttribute, "Index has the right type")
        #expect(a.getIndex()?.array.toArray() == [65535, 65536, 65537], "Large index gets stored correctly")
        #expect(a.getIndex()?.array.kind == .uint32)
    }

    @Test("set / delete Attribute")
    func setDeleteAttribute() {
        let geometry = BufferGeometry()
        let attributeName = "position"

        #expect(geometry.attributes[attributeName] == nil, "no attribute defined")

        geometry.setAttribute(attributeName, BufferAttribute(TypedArray([1, 2, 3], kind: .float32), 1))
        #expect(geometry.attributes[attributeName] != nil, "attribute is defined")
        #expect(geometry.hasAttribute(attributeName))
        #expect(geometry.getAttribute(attributeName) != nil)

        geometry.deleteAttribute(attributeName)
        #expect(geometry.attributes[attributeName] == nil, "no attribute defined")
        #expect(!geometry.hasAttribute(attributeName))
    }

    @Test("attribute subscript")
    func attributeSubscript() {
        let geometry = BufferGeometry()
        let attribute = Float32BufferAttribute([1, 2, 3], 3)
        geometry["position"] = attribute
        #expect(geometry["position"] === attribute)
        geometry["position"] = nil
        #expect(geometry["position"] == nil)
    }

    @Test("addGroup")
    func addGroup() {
        let a = BufferGeometry()
        let expected = [
            GeometryGroup(start: 0, count: 1, materialIndex: 0),
            GeometryGroup(start: 1, count: 2, materialIndex: 2),
        ]

        a.addGroup(0, 1, 0)
        a.addGroup(1, 2, 2)

        #expect(a.groups == expected, "Check groups were stored correctly and in order")

        a.clearGroups()
        #expect(a.groups.isEmpty, "Check groups were deleted correctly")
    }

    @Test("setDrawRange")
    func setDrawRange() {
        let a = BufferGeometry()
        a.setDrawRange(1.0, 7)
        #expect(a.drawRange == DrawRange(start: 1, count: 7), "Check draw range was stored correctly")
    }

    @Test("applyMatrix4")
    func applyMatrix4() {
        let geometry = BufferGeometry()
        geometry.setAttribute(
            "position",
            BufferAttribute(TypedArray([CGFloat](repeating: 0, count: 6), kind: .float32), 3),
        )

        var matrix = Matrix4()
        matrix.set(
            1,
            0,
            0,
            1.5,
            0,
            1,
            0,
            -2,
            0,
            0,
            1,
            3,
            0,
            0,
            0,
            1,
        )
        geometry.applyMatrix4(matrix)

        let position = geometry.attributes["position"]!.array
        let m = matrix.elements
        #expect(
            position[0] == m[12] && position[1] == m[13] && position[2] == m[14],
            "position was extracted from matrix",
        )
        #expect(
            position[3] == m[12] && position[4] == m[13] && position[5] == m[14],
            "position was extracted from matrix twice",
        )
        #expect(
            (geometry.attributes["position"] as? BufferAttribute)?.version == 1,
            "version was increased during update",
        )
        #expect(geometry._transformed)
    }

    @Test("applyQuaternion")
    func applyQuaternion() {
        let geometry = BufferGeometry()
        geometry.setAttribute("position", BufferAttribute(TypedArray([1, 2, 3, 4, 5, 6], kind: .float32), 3))

        let q = Quaternion(0.5, 0.5, 0.5, 0.5)
        geometry.applyQuaternion(q)

        let pos = geometry.attributes["position"]!.array.toArray()

        expectElementsClose(pos, [3, 1, 2, 6, 4, 5], tolerance: 0.0001)
    }

    @Test("rotateX/Y/Z")
    func rotateXYZ() {
        let geometry = BufferGeometry()
        geometry.setAttribute("position", BufferAttribute(TypedArray([1, 2, 3, 4, 5, 6], kind: .float32), 3))

        let pos = geometry.attributes["position"]!.array

        geometry.rotateX(180 * DegToRad)
        expectElementsClose(pos.toArray(), [1, -2, -3, 4, -5, -6], tolerance: 0.0001)

        geometry.rotateY(180 * DegToRad)
        expectElementsClose(pos.toArray(), [-1, -2, 3, -4, -5, 6], tolerance: 0.0001)

        geometry.rotateZ(180 * DegToRad)
        expectElementsClose(pos.toArray(), [1, 2, 3, 4, 5, 6], tolerance: 0.0001)
    }

    @Test("translate")
    func translate() {
        let geometry = BufferGeometry()
        geometry.setAttribute("position", BufferAttribute(TypedArray([1, 2, 3, 4, 5, 6], kind: .float32), 3))

        let pos = geometry.attributes["position"]!.array

        geometry.translate(10, 20, 30)

        #expect(pos[0] == 11 && pos[1] == 22 && pos[2] == 33)
        #expect(pos[3] == 14 && pos[4] == 25 && pos[5] == 36)
    }

    @Test("scale")
    func scale() {
        let geometry = BufferGeometry()
        geometry.setAttribute("position", BufferAttribute(TypedArray([-1, -1, -1, 2, 2, 2], kind: .float32), 3))

        let pos = geometry.attributes["position"]!.array

        geometry.scale(1, 2, 3)

        #expect(pos[0] == -1 && pos[1] == -2 && pos[2] == -3)
        #expect(pos[3] == 2 && pos[4] == 4 && pos[5] == 6)
    }

    @Test("lookAt")
    func lookAt() {
        let a = BufferGeometry()
        let vertices: [CGFloat] = [
            -1, -1, 1,
            1, -1, 1,
            1, 1, 1,

            1, 1, 1,
            -1, 1, 1,
            -1, -1, 1,
        ]
        a.setAttribute("position", BufferAttribute(TypedArray(vertices, kind: .float32), 3))

        let sqrt2 = sqrt(CGFloat(2))
        let expected = BufferAttribute(
            TypedArray(
                [
                    1, 0, -sqrt2,
                    -1, 0, -sqrt2,
                    -1, sqrt2, 0,

                    -1, sqrt2, 0,
                    1, sqrt2, 0,
                    1, 0, -sqrt2,
                ],
                kind: .float32,
            ),
            3,
        )

        a.lookAt(Vector3(0, 1, -1))

        #expect(bufferAttributeEquals(a.attributes["position"]!, expected), "Rotation is correct")
    }

    @Test("center")
    func center() {
        let geometry = BufferGeometry()
        geometry.setAttribute(
            "position",
            BufferAttribute(
                TypedArray(
                    [
                        -1, -1, -1,
                        1, 1, 1,
                        4, 4, 4,
                    ],
                    kind: .float32,
                ),
                3,
            ),
        )

        geometry.center()

        let pos = geometry.attributes["position"]!.array
        #expect(pos[0] == -2.5 && pos[1] == -2.5 && pos[2] == -2.5)
        #expect(pos[3] == -0.5 && pos[4] == -0.5 && pos[5] == -0.5)
        #expect(pos[6] == 2.5 && pos[7] == 2.5 && pos[8] == 2.5)
    }

    @Test("setFromPoints")
    func setFromPoints() {
        let geometry = BufferGeometry()
        geometry.setFromPoints([Vector3(1, 2, 3), Vector3(4, 5, 6)])
        #expect(geometry.getAttribute("position")?.array.toArray() == [1, 2, 3, 4, 5, 6])
        geometry.setFromPoints([Vector3(-1, -2, -3)])
        #expect(geometry.getAttribute("position")?.array.toArray() == [-1, -2, -3, 4, 5, 6])
    }

    @Test("computeBoundingBox")
    func computeBoundingBox() {
        var bb = getBBForVertices([-1, -2, -3, 13, -2, -3.5, -1, -20, 0, -4, 5, 6])

        #expect(bb.min.x == -4 && bb.min.y == -20 && bb.min.z == -3.5, "min values are set correctly")
        #expect(bb.max.x == 13 && bb.max.y == 5 && bb.max.z == 6, "max values are set correctly")

        bb = getBBForVertices([-1, -1, -1])

        #expect(bb.min.x == bb.max.x && bb.min.y == bb.max.y && bb.min.z == bb.max.z)
        #expect(bb.min.x == -1 && bb.min.y == -1 && bb.min.z == -1)
    }

    @Test("computeBoundingSphere")
    func computeBoundingSphere() {
        var bs = getBSForVertices([-10, 0, 0, 10, 0, 0])

        #expect(bs.radius == 10, "radius is equal to deltaMinMax / 2")
        #expect(bs.center.x == 0 && bs.center.y == 0 && bs.center.z == 0)

        bs = getBSForVertices([-5, 11, -3, 5, -11, 3])
        let radius = Vector3(5, 11, 3).length()

        expectClose(bs.radius, radius, tolerance: 1e-5)
        #expect(bs.center.x == 0 && bs.center.y == 0 && bs.center.z == 0)
    }

    @Test("computeBoundingBox - Float16")
    func computeBoundingBoxFloat16() {
        let vertices: [CGFloat] = [-1, -2, -3, 13, -2, -3.5, -1, -20, 0, -4, 5, 6]
        let geometry = BufferGeometry()

        geometry.setAttribute(
            "position",
            Float16BufferAttribute(vertices.map { DataUtils.toHalfFloat($0) }, 3),
        )
        geometry.computeBoundingBox()

        let bb = geometry.boundingBox!
        #expect(bb.min.x == -4 && bb.min.y == -20 && bb.min.z == -3.5)
        #expect(bb.max.x == 13 && bb.max.y == 5 && bb.max.z == 6)
    }

    @Test("computeBoundingSphere - Float16")
    func computeBoundingSphereFloat16() {
        let vertices: [CGFloat] = [-10, 0, 0, 10, 0, 0]
        let geometry = BufferGeometry()

        geometry.setAttribute(
            "position",
            Float16BufferAttribute(vertices.map { DataUtils.toHalfFloat($0) }, 3),
        )
        geometry.computeBoundingSphere()

        let bs = geometry.boundingSphere!
        #expect(bs.radius == 10)
        #expect(bs.center.x == 0 && bs.center.y == 0 && bs.center.z == 0)
    }

    @Test("computeVertexNormals")
    func computeVertexNormals() {
        var normals = getNormalsForVertices([-1, 0, 0, 1, 0, 0, 0, 1, 0])
        #expect(normals[0] == 0 && normals[1] == 0 && normals[2] == 1)
        #expect(normals[3] == 0 && normals[4] == 0 && normals[5] == 1)
        #expect(normals[6] == 0 && normals[7] == 0 && normals[8] == 1)

        normals = getNormalsForVertices([1, 0, 0, -1, 0, 0, 0, 1, 0])
        #expect(normals[0] == 0 && normals[1] == 0 && normals[2] == -1)
        #expect(normals[3] == 0 && normals[4] == 0 && normals[5] == -1)
        #expect(normals[6] == 0 && normals[7] == 0 && normals[8] == -1)

        normals = getNormalsForVertices([0, 0, 1, 0, 0, -1, 1, 1, 0])
        var direction = Vector3(1, 1, 0)
        direction.normalize()
        let difference = direction.dot(Vector3(normals[0], normals[1], normals[2]))
        #expect(difference < CGFloat.ulpOfOne * 4)

        normals = getNormalsForVertices([1, 0, 0, -1, 0, 0])
        for normal in normals {
            #expect(normal.isNaN, "normals can't be calculated which is good")
        }
    }

    @Test("computeVertexNormals (indexed)")
    func computeVertexNormalsIndexed() {
        let sqrt2Half = 0.5 * sqrt(CGFloat(2))
        let normal = BufferAttribute(
            TypedArray(
                [
                    -1, 0, 0, -1, 0, 0, -1, 0, 0,
                    sqrt2Half, sqrt2Half, 0, sqrt2Half, sqrt2Half, 0, sqrt2Half, sqrt2Half, 0,
                ],
                kind: .float32,
            ),
            3,
        )
        let position = BufferAttribute(
            TypedArray(
                [
                    0.5, 0.5, 0.5, 0.5, 0.5, -0.5, 0.5, -0.5, 0.5,
                    0.5, -0.5, -0.5, -0.5, 0.5, -0.5, -0.5, 0.5, 0.5,
                ],
                kind: .float32,
            ),
            3,
        )

        let flippedNormals = normal.clone()
        var scale = Matrix4()
        scale.makeScale(-1, -1, -1)
        flippedNormals.applyMatrix4(scale)

        let index = BufferAttribute(TypedArray.uint16([0, 2, 1, 3, 5, 4]), 1)

        var a = BufferGeometry()
        a.setAttribute("position", position)
        a.computeVertexNormals()
        #expect(
            bufferAttributeEquals(normal, a.getAttribute("normal")!),
            "Regular geometry: first computed normals are correct",
        )

        a.computeVertexNormals()
        #expect(
            bufferAttributeEquals(normal, a.getAttribute("normal")!),
            "Regular geometry: second computed normals are correct",
        )

        a = BufferGeometry()
        a.setAttribute("position", position)
        a.setIndex(index)
        a.computeVertexNormals()
        #expect(
            bufferAttributeEquals(flippedNormals, a.getAttribute("normal")!),
            "Indexed geometry: computed normals are correct",
        )
    }

    @Test("computeTangents")
    func computeTangents() {
        let geometry = PlaneGeometry(1, 1)
        geometry.computeTangents()
        guard let tangent = geometry.getAttribute("tangent") as? BufferAttribute else {
            Issue.record("tangent attribute was created")
            return
        }
        #expect(tangent.itemSize == 4)
        #expect(tangent.count == geometry.getAttribute("position")!.count)
        for index in 0..<tangent.count {
            let x = tangent.getX(index)
            let y = tangent.getY(index)
            let z = tangent.getZ(index)
            let w = tangent.getW(index)
            expectClose(sqrt(x * x + y * y + z * z), 1, tolerance: 0.0001)
            expectClose(x, 1, tolerance: 0.0001)
            expectClose(y, 0, tolerance: 0.0001)
            expectClose(z, 0, tolerance: 0.0001)
            #expect(w == 1 || w == -1)
        }
        #expect(geometry._transformed)
    }

    @Test("computeTangents requires index, position, normal and uv")
    func computeTangentsMissingAttributes() {
        let geometry = BufferGeometry()
        geometry.setAttribute(
            "position",
            BufferAttribute(TypedArray([0, 0, 0, 1, 0, 0, 0, 1, 0], kind: .float32), 3),
        )
        geometry.computeTangents()
        #expect(geometry.getAttribute("tangent") == nil)
    }

    @Test("toNonIndexed")
    func toNonIndexed() {
        let geometry = BufferGeometry()
        let vertices: [CGFloat] = [
            0.5, 0.5, 0.5, 0.5, 0.5, -0.5, 0.5, -0.5, 0.5, 0.5, -0.5, -0.5,
        ]
        let index = BufferAttribute(TypedArray.uint16([0, 2, 1, 2, 3, 1]), 1)
        let expected: [CGFloat] = [
            0.5, 0.5, 0.5, 0.5, -0.5, 0.5, 0.5, 0.5, -0.5,
            0.5, -0.5, 0.5, 0.5, -0.5, -0.5, 0.5, 0.5, -0.5,
        ]

        geometry.setAttribute("position", BufferAttribute(TypedArray(vertices, kind: .float32), 3))
        geometry.setIndex(index)

        let nonIndexed = geometry.toNonIndexed()
        #expect(nonIndexed.getAttribute("position")!.array.toArray() == expected, "Expected vertices")
        #expect(nonIndexed.getIndex() == nil)

        let alreadyNonIndexed = BufferGeometry()
        #expect(alreadyNonIndexed.toNonIndexed() === alreadyNonIndexed)
    }

    @Test("toNonIndexed preserves morph attributes and groups")
    func toNonIndexedMorphAndGroups() {
        let geometry = BufferGeometry()
        geometry.setAttribute(
            "position",
            BufferAttribute(TypedArray([0, 0, 0, 1, 0, 0, 0, 1, 0], kind: .float32), 3),
        )
        let morph = BufferAttribute(TypedArray([0, 0, 0, 0, 1, 0, 0, 0, 1], kind: .float32), 3)
        geometry.morphAttributes["position"] = [morph]
        geometry.morphTargetsRelative = true
        geometry.addGroup(0, 3, 1)
        geometry.setIndex([0, 1, 2])

        let converted = geometry.toNonIndexed()
        #expect(converted.morphAttributes["position"]?.count == 1)
        #expect(converted.morphTargetsRelative == true)
        #expect(converted.groups == [GeometryGroup(start: 0, count: 3, materialIndex: 1)])
        #expect(converted.morphAttributes["position"]?[0].array.toArray() == [0, 0, 0, 0, 1, 0, 0, 0, 1])
    }

    @Test("toNonIndexed with interleaved attributes")
    func toNonIndexedInterleaved() {
        let buffer = InterleavedBuffer(
            TypedArray([0, 0, 0, 10, 1, 0, 0, 20, 0, 1, 0, 30], kind: .float32),
            4,
        )
        let position = InterleavedBufferAttribute(buffer, 3, 0)
        let geometry = BufferGeometry()
        geometry.setAttribute("position", position)
        geometry.setIndex([2, 1, 0])

        let converted = geometry.toNonIndexed()
        #expect(converted.getAttribute("position")!.array.toArray() == [0, 1, 0, 1, 0, 0, 0, 0, 0])
        #expect(converted.getAttribute("position")!.itemSize == 3)
    }

    @Test("toJSON")
    func toJSON() {
        let index = BufferAttribute(TypedArray.uint16([0, 1, 2, 3]), 1)
        let attribute1 = BufferAttribute(TypedArray.uint16([1, 3, 5, 7]), 1)
        attribute1.name = "attribute1"
        let a = BufferGeometry()
        a.name = "JSONQUnit.test"
        a.setAttribute("attribute1", attribute1)
        a.setIndex(index)
        a.addGroup(0, 1, 2)
        a.boundingSphere = Sphere(Vector3(x, y, z), 0.5)
        let j = a.toJSON()

        let metadata = j["metadata"] as? [String: Any]
        #expect(metadata?["version"] as? Double == 4.7)
        #expect(metadata?["type"] as? String == "BufferGeometry")
        #expect(metadata?["generator"] as? String == "BufferGeometry.toJSON")
        #expect(j["uuid"] as? String == a.uuid)
        #expect(j["type"] as? String == "BufferGeometry")
        #expect(j["name"] as? String == "JSONQUnit.test")

        let data = j["data"] as? [String: Any]
        let attributes = data?["attributes"] as? [String: Any]
        let savedAttribute = attributes?["attribute1"] as? [String: Any]
        #expect(savedAttribute?["itemSize"] as? Int == 1)
        #expect(savedAttribute?["type"] as? String == "Uint16Array")
        #expect(savedAttribute?["array"] as? [CGFloat] == [1, 3, 5, 7])
        #expect(savedAttribute?["normalized"] as? Bool == false)
        #expect(savedAttribute?["name"] as? String == "attribute1")
        #expect(savedAttribute?["usage"] as? Int == StaticDrawUsage.rawValue)
        #expect(savedAttribute?["gpuType"] as? Int == FloatType.rawValue)

        let savedIndex = data?["index"] as? [String: Any]
        #expect(savedIndex?["type"] as? String == "Uint16Array")
        #expect(savedIndex?["array"] as? [CGFloat] == [0, 1, 2, 3])

        let groups = data?["groups"] as? [[String: Any]]
        #expect(groups?.count == 1)
        #expect(groups?[0]["start"] as? Int == 0)
        #expect(groups?[0]["count"] as? Int == 1)
        #expect(groups?[0]["materialIndex"] as? Int == 2)

        let sphere = data?["boundingSphere"] as? [String: Any]
        #expect(sphere?["center"] as? [CGFloat] == [2, 3, 4])
        #expect(sphere?["radius"] as? CGFloat == 0.5)

        a.morphAttributes["attribute1"] = [attribute1.clone()]
        let j2 = a.toJSON()
        let data2 = j2["data"] as? [String: Any]
        let morphAttributes = data2?["morphAttributes"] as? [String: Any]
        let morphList = morphAttributes?["attribute1"] as? [[String: Any]]
        #expect(morphList?.count == 1)
        #expect(morphList?[0]["array"] as? [CGFloat] == [1, 3, 5, 7])
        #expect(data2?["morphTargetsRelative"] as? Bool == false)
    }

    @Test("toJSON transformed geometry")
    func toJSONTransformed() {
        let a = PlaneGeometry(2, 2)
        let untransformed = a.toJSON()
        #expect(untransformed["type"] as? String == "PlaneGeometry")
        #expect(untransformed["width"] as? CGFloat == 2)
        #expect(untransformed["height"] as? CGFloat == 2)
        #expect(untransformed["data"] == nil)

        a.translate(1, 0, 0)
        let transformed = a.toJSON()
        #expect(transformed["type"] as? String == "BufferGeometry")
        #expect(transformed["width"] == nil)
        let data = transformed["data"] as? [String: Any]
        let attributes = data?["attributes"] as? [String: Any]
        #expect(attributes?["position"] != nil)
    }

    @Test("clone")
    func clone() {
        let a = BufferGeometry()
        a.setAttribute("attribute1", BufferAttribute(TypedArray([1, 2, 3, 4, 5, 6], kind: .float32), 3))
        a.setAttribute("attribute2", BufferAttribute(TypedArray([0, 1, 3, 5, 6], kind: .float32), 1))
        a.addGroup(0, 1, 2)
        a.computeBoundingBox()
        a.computeBoundingSphere()
        a.setDrawRange(0, 1)
        let b = a.clone()

        #expect(b !== a, "A new object was created")
        #expect(b.id != a.id, "New object has a different GUID")
        #expect(a.attributes.count == b.attributes.count, "Both objects have the same amount of attributes")
        #expect(
            bufferAttributeEquals(a.getAttribute("attribute1")!, b.getAttribute("attribute1")!),
            "First attributes buffer is identical",
        )
        #expect(
            bufferAttributeEquals(a.getAttribute("attribute2")!, b.getAttribute("attribute2")!),
            "Second attributes buffer is identical",
        )
        #expect(a.groups == b.groups, "Groups are identical")
        #expect(a.boundingBox?.equals(b.boundingBox!) == true, "BoundingBoxes are equal")
        #expect(a.boundingSphere?.equals(b.boundingSphere!) == true, "BoundingSpheres are equal")
        #expect(a.drawRange.start == b.drawRange.start, "DrawRange start is identical")
        #expect(a.drawRange.count == b.drawRange.count, "DrawRange count is identical")
        #expect(a.equals(b))
    }

    @Test("copy")
    func copy() {
        let geometry = BufferGeometry()
        geometry.setAttribute("attrName", BufferAttribute(TypedArray([1, 2, 3, 4, 5, 6], kind: .float32), 3))
        geometry.setAttribute("attrName2", BufferAttribute(TypedArray([0, 1, 3, 5, 6], kind: .float32), 1))

        let copy = BufferGeometry().copy(geometry)

        #expect(copy !== geometry && geometry.id != copy.id, "new object was created")

        for (key, attribute) in geometry.attributes {
            #expect(copy.attributes[key] != nil, "all attributes where copied")
            #expect(
                copy.attributes[key]!.array.toArray() == attribute.array.toArray(),
                "values of the attribute are equal",
            )
        }
        #expect(geometry.equals(copy))
    }

    @Test("equals")
    func equals() {
        let a = PlaneGeometry(2, 2)
        let b = PlaneGeometry(2, 2)
        #expect(a.equals(b))
        b.translate(1, 0, 0)
        #expect(!a.equals(b))
        #expect(a.equals(a.clone()))
    }

    @Test("dispose")
    func dispose() {
        let object = BufferGeometry()
        var fired = 0
        var eventType = ""
        object.addEventListener("dispose") { event in
            fired += 1
            eventType = event.type
        }
        object.dispose()
        #expect(fired == 1)
        #expect(eventType == "dispose")
    }

    @Test("morph attribute bounding volumes")
    func morphAttributeBounds() {
        let geometry = BufferGeometry()
        geometry.setAttribute("position", BufferAttribute(TypedArray([-1, 0, 0, 1, 0, 0], kind: .float32), 3))
        geometry.morphAttributes["position"] = [
            BufferAttribute(TypedArray([0, 0, 0, 0, 2, 0], kind: .float32), 3)
        ]

        geometry.computeBoundingBox()
        #expect(geometry.boundingBox?.min == Vector3(-1, 0, 0))
        #expect(geometry.boundingBox?.max == Vector3(1, 2, 0))

        geometry.morphTargetsRelative = true
        geometry.computeBoundingBox()
        #expect(geometry.boundingBox?.min == Vector3(-1, 0, 0))
        #expect(geometry.boundingBox?.max == Vector3(1, 2, 0))

        geometry.computeBoundingSphere()
        #expect(geometry.boundingSphere != nil)
    }

    @Test("raycast")
    func raycast() {
        let geometry = PlaneGeometry(2, 2)
        let object = Object3D()
        geometry.computeBoundingBox()
        let localHit = Vector3(0.1, 0.2, 0)
        var raycaster = Raycaster(Vector3(0.1, 0.2, 5), Vector3(0, 0, -1))
        var intersects: [Raycaster.Intersection] = []
        geometry.raycast(raycaster, object, &intersects)

        #expect(intersects.count == 1)
        guard let hit = intersects.first else { return }
        expectClose(hit.distance, 5, tolerance: 0.0001)
        expectClose(hit.point, localHit, tolerance: 0.0001)
        #expect(hit.faceIndex == 0)
        #expect(hit.object === object)
        expectClose(hit.uv?.x ?? -1, 0.55, tolerance: 0.0001)
        expectClose(hit.uv?.y ?? -1, 0.6, tolerance: 0.0001)
        expectClose(hit.normal ?? Vector3(), Vector3(0, 0, 1), tolerance: 0.0001)
        let face = hit.face as? BufferGeometry.Face
        #expect(face?.a == 0)
        #expect(face?.b == 2)
        #expect(face?.c == 1)

        object.position.set(1, 0, 0)
        object.updateMatrixWorld(true)
        raycaster = Raycaster(Vector3(1.1, 0.2, 5), Vector3(0, 0, -1))
        let translatedHits = geometry.raycast(raycaster, object)
        #expect(translatedHits.count == 1)
        expectClose(translatedHits.first?.point ?? Vector3(), Vector3(1.1, 0.2, 0), tolerance: 0.0001)

        raycaster = Raycaster(Vector3(10, 10, 5), Vector3(0, 0, -1))
        #expect(geometry.raycast(raycaster, Object3D()).isEmpty)
    }

    @Test("raycast respects drawRange")
    func raycastDrawRange() {
        let geometry = PlaneGeometry(2, 2)
        geometry.computeBoundingSphere()
        geometry.computeBoundingBox()
        geometry.setDrawRange(3, 0)
        let raycaster = Raycaster(Vector3(0, 0, 5), Vector3(0, 0, -1))
        #expect(geometry.raycast(raycaster, Object3D()).isEmpty)
    }
}
