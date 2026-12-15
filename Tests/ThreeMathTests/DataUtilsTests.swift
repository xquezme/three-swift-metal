import CoreGraphics
import Testing

@testable import ThreeMath

@Suite("DataUtils")
struct DataUtilsTests {
    @Test("toHalfFloat")
    func toHalfFloat() {
        #expect(DataUtils.toHalfFloat(0) == 0)
        #expect(DataUtils.toHalfFloat(100000) == 31743)
        #expect(DataUtils.toHalfFloat(-100000) == 64511)
        #expect(DataUtils.toHalfFloat(65504) == 31743)
        #expect(DataUtils.toHalfFloat(-65504) == 64511)
        #expect(DataUtils.toHalfFloat(CGFloat.pi) == 16968)
        #expect(DataUtils.toHalfFloat(-CGFloat.pi) == 49736)
    }

    @Test("fromHalfFloat")
    func fromHalfFloat() {
        #expect(DataUtils.fromHalfFloat(0) == 0)
        #expect(DataUtils.fromHalfFloat(31744) == CGFloat.infinity)
        #expect(DataUtils.fromHalfFloat(64512) == -CGFloat.infinity)
        #expect(DataUtils.fromHalfFloat(31743) == 65504)
        #expect(DataUtils.fromHalfFloat(64511) == -65504)
        #expect(DataUtils.fromHalfFloat(16968) == 3.140625)
        #expect(DataUtils.fromHalfFloat(49736) == -3.140625)
    }
}
