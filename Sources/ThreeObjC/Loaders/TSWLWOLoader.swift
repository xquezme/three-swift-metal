import Foundation
import ThreeSwift

@objc(TSWLWOLoadResult)
@MainActor
public final class TSWLWOLoadResult: NSObject {
    let result: LWOLoadResult

    init(result: LWOLoadResult) {
        self.result = result
        super.init()
    }

    @objc public var meshes: [TSWObject3D] { result.meshes.map { TSWObject3D(object: $0) } }
    @objc public var materials: [TSWMaterial] { result.materials.map { TSWMaterial(material: $0) } }
}

@objc(TSWLWOLoader)
@MainActor
public final class TSWLWOLoader: NSObject {
    private let loader = LWOLoader()

    @objc public override init() { super.init() }

    @objc(setPath:) public func setPath(_ path: String) -> TSWLWOLoader {
        _ = loader.setPath(path)
        return self
    }

    @objc(setResourcePath:) public func setResourcePath(_ path: String) -> TSWLWOLoader {
        loader.resourcePath = path
        return self
    }

    @objc(parseData:path:modelName:) public func parse(
        _ data: Data,
        path: String,
        modelName: String,
    ) -> TSWLWOLoadResult {
        TSWLWOLoadResult(result: loader.parse(data, path: path, modelName: modelName))
    }

    @objc(loadURL:onLoad:onError:)
    public func loadURL(
        _ url: String,
        onLoad: @escaping (TSWLWOLoadResult) -> Void,
        onError: @escaping (NSError) -> Void,
    ) {
        Task { @MainActor in
            do {
                let value = try await loader.loadAsync(url) as! LWOLoadResult
                onLoad(TSWLWOLoadResult(result: value))
            } catch {
                onError(
                    NSError(
                        domain: "ThreeSwift",
                        code: 1,
                        userInfo: [NSLocalizedDescriptionKey: String(describing: error)],
                    )
                )
            }
        }
    }
}
