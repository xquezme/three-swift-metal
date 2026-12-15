import Foundation
import ThreeSwift

@objc(TSWMaterialXArchive)
@MainActor
public final class TSWMaterialXArchive: NSObject {
    let value: MaterialXArchive
    init(value: MaterialXArchive) {
        self.value = value
        super.init()
    }
    @objc public var text: String { value.text }
    @objc public var mtlxPath: String { value.mtlxPath }
    @objc public var fileCount: Int { value.files.count }
}

@objc(TSWMaterialXArchiveResolver)
@MainActor
public final class TSWMaterialXArchiveResolver: NSObject {
    private let value: MaterialXArchiveResolver
    init(value: MaterialXArchiveResolver) {
        self.value = value
        super.init()
    }
    @objc(resolveURI:) public func resolve(_ uri: String) -> Data? { value.resolve(uri) }
    @objc public func dispose() { value.dispose() }
}

@objc(TSWMaterialXArchiveUtilities)
@MainActor
public final class TSWMaterialXArchiveUtilities: NSObject {
    @objc public static func isZipBuffer(_ data: Data) -> Bool { ThreeLoaders.isZipBuffer(data) }
    @objc(readMtlxArchiveData:error:) public static func readMtlxArchive(_ data: Data) throws -> TSWMaterialXArchive {
        TSWMaterialXArchive(value: try ThreeLoaders.readMtlxArchive(data))
    }
    @objc(createArchiveResolverWithFiles:) public static func createArchiveResolver(
        _ files: [String: Data]
    ) -> TSWMaterialXArchiveResolver {
        TSWMaterialXArchiveResolver(value: ThreeLoaders.createArchiveResolver(files: files))
    }
}
