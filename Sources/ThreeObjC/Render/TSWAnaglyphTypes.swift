import Foundation
import ThreeSwift

@objc(TSWAnaglyphAlgorithm)
@MainActor
public final class TSWAnaglyphAlgorithm: NSObject {
    @objc(anaglyphTrue) public static let TRUE = AnaglyphAlgorithm.TRUE.rawValue
    @objc(anaglyphGrey) public static let GREY = AnaglyphAlgorithm.GREY.rawValue
    @objc(anaglyphColour) public static let COLOUR = AnaglyphAlgorithm.COLOUR.rawValue
    @objc(anaglyphHalfColour) public static let HALF_COLOUR = AnaglyphAlgorithm.HALF_COLOUR.rawValue
    @objc(anaglyphDubois) public static let DUBOIS = AnaglyphAlgorithm.DUBOIS.rawValue
    @objc(anaglyphOptimised) public static let OPTIMISED = AnaglyphAlgorithm.OPTIMISED.rawValue
    @objc(anaglyphCompromise) public static let COMPROMISE = AnaglyphAlgorithm.COMPROMISE.rawValue
}

@objc(TSWAnaglyphColorMode)
@MainActor
public final class TSWAnaglyphColorMode: NSObject {
    @objc(redCyan) public static let RED_CYAN = AnaglyphColorMode.RED_CYAN.rawValue
    @objc(magentaCyan) public static let MAGENTA_CYAN = AnaglyphColorMode.MAGENTA_CYAN.rawValue
    @objc(magentaGreen) public static let MAGENTA_GREEN = AnaglyphColorMode.MAGENTA_GREEN.rawValue
}
