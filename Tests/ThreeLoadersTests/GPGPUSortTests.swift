import Foundation
import Testing
import ThreeCore
import ThreeLoaders

@MainActor
@Suite("GPGPUSort")
struct GPGPUSortTests {
    @Test("Counting sort orders indices by bin on CPU")
    func counting() {
        let sort = CountingSort(8, binCount: 4)
        sort.computeCPU { index in index % 4 }
        let order = sort.orderAttribute.toArray().map { Int($0) }
        #expect(order.count == 8)
        #expect(order.map { $0 % 4 } == order.map { $0 % 4 }.sorted())
    }

    @Test("Bitonic sort orders the data buffer on CPU")
    func bitonic() {
        let data = BufferAttribute(TypedArray.uint32([4, 1, 3, 2]), 1)
        let sort = BitonicSort(dataBuffer: data, options: .init(workgroupSize: 2))
        sort.compute()
        let values = data.toArray().map { Int($0) }
        #expect(values == [1, 2, 3, 4])
        #expect(sort.swapOpCount >= 0)
        #expect(sort.stepCount >= 1)
    }
}
