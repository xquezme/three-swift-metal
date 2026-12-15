import Testing
import ThreeCore
import ThreeGeometries
import ThreeHelpers
import ThreeMath

@MainActor
@Suite("GeometryCompressionUtils")
struct GeometryCompressionUtilsTests {
    @Test("Compresses normals with each encoding method")
    func compressNormals() {
        let defaultGeometry = BoxGeometry(1, 1, 1)
        GeometryCompressionUtils.compressNormals(defaultGeometry, "DEFAULT")
        let defaultNormal = defaultGeometry.attributes["normal"] as? BufferAttribute
        #expect(defaultNormal?.isPacked == true)
        #expect(defaultNormal?.packingMethod == "DEFAULT")
        #expect(defaultNormal?.itemSize == 3)
        #expect(defaultNormal?.normalized == true)
        #expect((defaultNormal?.bytes ?? -1) == (defaultNormal?.count ?? -1) * 3)
        let packedDefault = defaultNormal
        GeometryCompressionUtils.compressNormals(defaultGeometry, "DEFAULT")
        #expect(defaultGeometry.attributes["normal"] === packedDefault)

        let oct1 = BoxGeometry(1, 1, 1)
        GeometryCompressionUtils.compressNormals(oct1, "OCT1Byte")
        let oct1Normal = oct1.attributes["normal"] as? BufferAttribute
        #expect(oct1Normal?.itemSize == 2)
        #expect((oct1Normal?.bytes ?? -1) == (oct1Normal?.count ?? -1) * 2)

        let oct2 = BoxGeometry(1, 1, 1)
        GeometryCompressionUtils.compressNormals(oct2, "OCT2Byte")
        let oct2Normal = oct2.attributes["normal"] as? BufferAttribute
        #expect(oct2Normal?.itemSize == 2)
        #expect((oct2Normal?.bytes ?? -1) == (oct2Normal?.count ?? -1) * 4)

        let angles = BoxGeometry(1, 1, 1)
        GeometryCompressionUtils.compressNormals(angles, "ANGLES")
        let anglesNormal = angles.attributes["normal"] as? BufferAttribute
        #expect(anglesNormal?.packingMethod == "ANGLES")
        #expect((anglesNormal?.bytes ?? -1) == (anglesNormal?.count ?? -1) * 4)
    }

    @Test("Compresses positions and preserves bounds")
    func compressPositions() {
        let geometry = BoxGeometry(2, 2, 2)
        geometry.computeBoundingBox()
        let originalMin = geometry.boundingBox?.min
        GeometryCompressionUtils.compressPositions(geometry)
        let position = geometry.attributes["position"] as? BufferAttribute
        #expect(position?.isPacked == true)
        #expect((position?.bytes ?? -1) == (position?.count ?? -1) * 6)
        #expect(geometry.boundingSphere != nil)
        #expect(geometry.boundingBox?.min == originalMin)
    }

    @Test("Compresses UVs inside and outside the normalized range")
    func compressUvs() {
        let normalized = PlaneGeometry(1, 1)
        GeometryCompressionUtils.compressUvs(normalized)
        let normalizedUv = normalized.attributes["uv"] as? BufferAttribute
        #expect(normalizedUv?.isPacked == true)
        #expect(normalizedUv?.normalized == true)
        #expect((normalizedUv?.bytes ?? -1) == (normalizedUv?.count ?? -1) * 4)

        let large = BufferGeometry()
        large.setAttribute("uv", Float32BufferAttribute([0, 0, 4, 8, 2, 6], 2))
        GeometryCompressionUtils.compressUvs(large)
        let largeUv = large.attributes["uv"] as? BufferAttribute
        #expect(largeUv?.isPacked == true)
        #expect(largeUv?.normalized == false)
        #expect(largeUv?.bytes == 3 * 4)
    }
}
