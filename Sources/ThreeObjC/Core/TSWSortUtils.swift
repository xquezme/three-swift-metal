import Foundation
import ThreeSwift

@objc(TSWSortUtils)
@MainActor
public final class TSWSortUtils: NSObject {
    @objc(radixSortNumbers:reversed:)
    public static func radixSortNumbers(_ numbers: [NSNumber], reversed: Bool) -> [NSNumber] {
        var values = numbers
        SortUtils.radixSort(&values, reversed: reversed) { $0.uint32Value }
        return values
    }
}
