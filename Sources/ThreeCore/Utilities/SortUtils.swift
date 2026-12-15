/// Unsigned 32-bit radix sort helpers.
///
/// ```js
/// SortUtils.radixSort( array, { get: ( item ) => item.key } );
/// ```
///
/// ```swift
/// SortUtils.radixSort(&array) { $0.key }
/// ```
public enum SortUtils: Sendable {
    /// Sorts values by unsigned 32-bit keys with a stable LSD radix sort.
    /// Set `reversed` to `true` for descending order.
    public static func radixSort<T>(
        _ array: inout [T],
        reversed: Bool = false,
        get: (T) -> UInt32,
    ) {
        let count = array.count
        guard count > 1 else { return }
        var source = array
        for pass in 0..<4 {
            let shift = UInt32(pass * 8)
            var counts = [Int](repeating: 0, count: 256)
            for value in source {
                let key = get(value)
                let adjusted = reversed ? ~key : key
                counts[Int((adjusted >> shift) & 0xFF)] += 1
            }
            var positions = [Int](repeating: 0, count: 256)
            var total = 0
            for index in 0..<256 {
                positions[index] = total
                total += counts[index]
            }
            var placed = [T](repeating: source[0], count: count)
            for value in source {
                let key = get(value)
                let adjusted = reversed ? ~key : key
                let digit = Int((adjusted >> shift) & 0xFF)
                placed[positions[digit]] = value
                positions[digit] += 1
            }
            source = placed
        }
        array = source
    }

    /// Sorts unsigned 32-bit values in ascending order. Set `reversed` for descending order.
    public static func radixSort(_ array: inout [UInt32], reversed: Bool = false) {
        radixSort(&array, reversed: reversed) { $0 }
    }
}
