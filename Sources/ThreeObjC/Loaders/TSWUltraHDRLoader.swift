import Foundation
import ThreeSwift

@objc(TSWUltraHDRLoader)
@MainActor
public final class TSWUltraHDRLoader: NSObject {
    private let loader = UltraHDRLoader()
    @objc public override init() { super.init() }
    @objc public var type: Int {
        get { loader.type.rawValue }
        set { if let value = TextureDataType(rawValue: newValue) { loader.type = value } }
    }
    @objc(parseData:error:) public func parseData(_ data: Data) throws -> TSWDataTexture {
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
