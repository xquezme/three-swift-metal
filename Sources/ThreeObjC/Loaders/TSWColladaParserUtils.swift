import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWColladaParserUtils)
@MainActor
public final class TSWColladaParserUtils: NSObject {
    @objc(parseStrings:) public static func parseStrings(_ text: String) -> [String] {
        ThreeSwift.parseStrings(text)
    }
    @objc(parseId:) public static func parseId(_ text: String) -> String {
        ThreeSwift.parseId(text)
    }
    @objc(parseFloats:) public static func parseFloats(_ text: String) -> [CGFloat] {
        ThreeSwift.parseFloats(text)
    }
    @objc(parseInts:) public static func parseInts(_ text: String) -> [Int] {
        ThreeSwift.parseInts(text)
    }
    @objc(getElementsByTagName:name:) public static func getElementsByTagName(
        _ xml: TSWXMLNode,
        _ name: String,
    ) -> [TSWXMLNode] {
        ThreeSwift.getElementsByTagName(xml.node, name).map { TSWXMLNode(node: $0) }
    }
}
