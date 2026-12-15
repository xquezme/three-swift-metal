import Foundation

/// Anaglyph algorithm types for stereo anaglyph display.
public enum AnaglyphAlgorithm: String, CaseIterable, Sendable {
    case TRUE = "true"
    case GREY = "grey"
    case COLOUR = "colour"
    case HALF_COLOUR = "halfColour"
    case DUBOIS = "dubois"
    case OPTIMISED = "optimised"
    case COMPROMISE = "compromise"
}

/// Anaglyph color modes for stereo anaglyph display.
public enum AnaglyphColorMode: String, CaseIterable, Sendable {
    case RED_CYAN = "redCyan"
    case MAGENTA_CYAN = "magentaCyan"
    case MAGENTA_GREEN = "magentaGreen"
}
