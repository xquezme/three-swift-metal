import Testing
import ThreeCore
import ThreeHelpers
import ThreeMath
import ThreeObjects

@MainActor
@Suite("Volume")
struct VolumeTests {
    @Test("Indexes voxels and extracts a slice")
    func indexesAndExtracts() throws {
        let data = TypedArray.uint8([0, 1, 2, 3, 4, 5, 6, 7])
        let volume = try Volume(xLength: 2, yLength: 2, zLength: 2, type: "uint8", data: data)
        #expect(volume.getData(1, 0, 0) == 1)
        #expect(volume.reverseAccess(volume.access(1, 1, 1)) == [1, 1, 1])
        let range = volume.computeMinMax()
        #expect(range == [0, 7])
        let slice = volume.extractSlice(axis: "z", index: 0)
        #expect(slice.mesh is Mesh)
        #expect(volume.sliceList.count == 1)
    }
}
