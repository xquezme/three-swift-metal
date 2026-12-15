import Foundation
import ThreeSwift

@objc(TSWNRRDLoader)
@MainActor
public final class TSWNRRDLoader: NSObject {
    private let loader = NRRDLoader()
    @objc public override init() { super.init() }
    @objc public var segmentation: Bool {
        get { loader.segmentation }
        set { loader.setSegmentation(newValue) }
    }
    @objc(parseData:error:) public func parseData(_ data: Data) throws -> TSWVolume {
        TSWVolume(wrapping: try loader.parse(data))!
    }
    @objc(loadURL:onLoad:onError:)
    public func loadURL(_ url: String, onLoad: @escaping (TSWVolume) -> Void, onError: @escaping (NSError) -> Void) {
        loader.load(
            url,
            { volume in
                if let wrapped = TSWVolume(wrapping: volume) { onLoad(wrapped) }
            },
            nil,
            { error in onError(error as NSError) },
        )
    }
}
