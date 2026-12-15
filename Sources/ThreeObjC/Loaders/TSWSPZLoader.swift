import Foundation
import ThreeSwift

@objc(TSWSPZLoader)
@MainActor
public final class TSWSPZLoader: NSObject {
    private let loader = SPZLoader()
    @objc public override init() { super.init() }
    @objc(parseData:error:) public func parseData(_ data: Data) throws -> TSWGeometry {
        TSWGeometry(geometry: try loader.parse(data))
    }
    @objc(loadURL:onLoad:onError:)
    public func loadURL(_ url: String, onLoad: @escaping (TSWGeometry) -> Void, onError: @escaping (NSError) -> Void) {
        loader.load(
            url,
            { geometry in onLoad(TSWGeometry(geometry: geometry)) },
            nil,
            { error in onError(error as NSError) },
        )
    }
}
