import CoreGraphics
import Foundation

func animationSign(_ value: CGFloat) -> CGFloat {
    if value > 0 { return 1 }
    if value < 0 { return -1 }
    return 0
}
