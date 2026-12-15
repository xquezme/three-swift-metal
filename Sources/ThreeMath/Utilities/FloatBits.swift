import CoreGraphics

package func cgFloatFromString<S: StringProtocol>(_ text: S) -> CGFloat? {
    Double(text).map { CGFloat($0) }
}

extension CGFloat {
    /// Parses a decimal or exponent string as a CGFloat value.
    package init?<S: StringProtocol>(_ text: S) {
        guard let value = Double(text) else { return nil }
        self.init(value)
    }

    /// Creates a value from an IEEE-754 single-precision bit pattern.
    package init<Bits: BinaryInteger>(floatBits: Bits) {
        self.init(Float(bitPattern: UInt32(truncatingIfNeeded: floatBits)))
    }

    /// The IEEE-754 single-precision bit pattern of this value.
    package var floatBitPattern: UInt32 {
        Float(self).bitPattern
    }
}
