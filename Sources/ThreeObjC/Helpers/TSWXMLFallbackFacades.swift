#if os(iOS) || os(tvOS) || os(visionOS)
    import Foundation
    import ThreeLoaders

    /// Objective-C facade for XML element fallback types.
    @objc(TSWXMLElement) public final class TSWXMLElement: TSWXMLNode {}

    /// Objective-C facade for the XML document fallback.
    @objc(TSWXMLDocument) public final class TSWXMLDocument: TSWXMLNode {}

    /// Objective-C facade for fallback XML node kinds.
    @objc(TSWXMLNodeKind) public final class TSWXMLNodeKind: NSObject {
        /// The wrapped kind.
        public let kind: XMLNodeKind

        /// Creates a facade around a node kind.
        public init(kind: XMLNodeKind) {
            self.kind = kind
        }

        /// The element kind constant.
        @objc public static var element: TSWXMLNodeKind { TSWXMLNodeKind(kind: .element) }
    }
#endif
