import Testing
import ThreeCore

@Suite("SortUtils")
struct SortUtilsTests {
    @Test("Sorts unsigned values in both directions")
    func radixSort() {
        var values: [UInt32] = [5, 1, 0xFFFF_FFFF, 256, 2, 256, 0]
        SortUtils.radixSort(&values)
        #expect(values == [0, 1, 2, 5, 256, 256, 0xFFFF_FFFF])
        var reversed: [UInt32] = [5, 1, 300, 2]
        SortUtils.radixSort(&reversed, reversed: true)
        #expect(reversed == [300, 5, 2, 1])
    }

    @Test("Sorts keyed values and keeps stable order")
    func stableKeys() {
        struct Item {
            let key: UInt32
            let id: Int
        }
        var items: [Item] = [
            .init(key: 2, id: 0), .init(key: 1, id: 1), .init(key: 2, id: 2), .init(key: 0, id: 3),
        ]
        SortUtils.radixSort(&items) { $0.key }
        #expect(items.map(\.id) == [3, 1, 0, 2])
    }
}
