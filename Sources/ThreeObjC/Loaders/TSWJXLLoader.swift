import Foundation
import ThreeSwift

@objc(TSWJXLLoader)
@MainActor
public final class TSWJXLLoader: NSObject {
    private let loader = JXLLoader()
    @objc public override init() { super.init() }
    @objc public func parseData(_ data: Data) throws -> TSWDataTexture {
        TSWDataTexture(texture: try loader.parse(data))
    }
    @objc(loadURL:onLoad:onError:)
    public func loadURL(
        _ url: String,
        onLoad: @escaping (TSWDataTexture) -> Void,
        onError: @escaping (NSError) -> Void,
    ) {
        Task { @MainActor in
            do {
                let texture = try await loader.loadAsync(url) as! DataTexture
                onLoad(TSWDataTexture(texture: texture))
            } catch {
                onError(error as NSError)
            }
        }
    }
}
