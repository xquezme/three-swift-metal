import Foundation
import ThreeSwift

@objc(TSWIFFParser)
@MainActor
public final class TSWIFFParser: NSObject {
    private let value: IFFParser
    var parser: IFFParser { value }
    public override init() {
        self.value = IFFParser()
        super.init()
    }
    @objc(parseData:) public func parse(_ data: Data) -> [String: Any] {
        value.parse(data)
    }
}

@objc(TSWLWO2Parser)
@MainActor
public final class TSWLWO2Parser: NSObject {
    private let value: LWO2Parser
    @objc(initWithParser:) public init(_ parser: TSWIFFParser) {
        self.value = LWO2Parser(parser.parser)
        super.init()
    }
    @objc public func parseBlock() { value.parseBlock() }
}

@objc(TSWLWO3Parser)
@MainActor
public final class TSWLWO3Parser: NSObject {
    private let value: LWO3Parser
    @objc(initWithParser:) public init(_ parser: TSWIFFParser) {
        self.value = LWO3Parser(parser.parser)
        super.init()
    }
    @objc public func parseBlock() { value.parseBlock() }
}
