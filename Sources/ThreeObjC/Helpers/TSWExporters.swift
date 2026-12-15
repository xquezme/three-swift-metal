import Foundation
import ThreeSwift

@objc(TSWOBJExporter)
@MainActor
public final class TSWOBJExporter: NSObject {
    private let exporter = OBJExporter()
    @objc public override init() { super.init() }
    @objc(parseObject:) public func parse(_ object: TSWObject3D) -> String {
        exporter.parse(object.object)
    }
}

@objc(TSWSTLExporter)
@MainActor
public final class TSWSTLExporter: NSObject {
    private let exporter = STLExporter()
    private let binary: Bool
    @objc(initWithBinary:) public init(binary: Bool) {
        self.binary = binary
        super.init()
    }
    @objc public override convenience init() {
        self.init(binary: false)
    }
    @objc(parseObject:) public func parse(_ object: TSWObject3D) -> String? {
        exporter.parse(object.object, STLExporter.Options(binary: binary)).string
    }
    @objc(binaryDataForObject:) public func binaryData(for object: TSWObject3D) -> Data? {
        exporter.parse(object.object, STLExporter.Options(binary: true)).data
    }
}

@objc(TSWPLYExporter)
@MainActor
public final class TSWPLYExporter: NSObject {
    private let exporter = PLYExporter()
    private let binary: Bool
    @objc(initWithBinary:) public init(binary: Bool) {
        self.binary = binary
        super.init()
    }
    @objc public override convenience init() {
        self.init(binary: false)
    }
    @objc(parseObject:) public func parse(_ object: TSWObject3D) -> String? {
        exporter.parse(object.object, options: PLYExporter.Options(binary: binary))?.string
    }
    @objc(binaryDataForObject:) public func binaryData(for object: TSWObject3D) -> Data? {
        exporter.parse(object.object, options: PLYExporter.Options(binary: true))?.data
    }
}

@objc(TSWGLTFExporter)
@MainActor
public final class TSWGLTFExporter: NSObject {
    private let exporter = GLTFExporter()
    @objc public override init() { super.init() }
    @objc(exportJSONForScene:) public func exportJSON(for scene: TSWScene) -> String? {
        var output: String?
        exporter.parse(
            input: scene.scene,
            options: .init(binary: false),
            onDone: { result in
                if let data = result as? Data {
                    output = String(data: data, encoding: .utf8)
                } else if let dictionary = result as? [String: Any],
                    let data = try? JSONSerialization.data(withJSONObject: dictionary)
                {
                    output = String(data: data, encoding: .utf8)
                } else if let string = result as? String {
                    output = string
                }
            },
        )
        return output
    }
    @objc(exportBinaryDataForScene:) public func exportBinaryData(for scene: TSWScene) -> Data? {
        var output: Data?
        exporter.parse(
            input: scene.scene,
            options: .init(binary: true),
            onDone: { result in
                output = result as? Data
            },
        )
        return output
    }
}

@objc(TSWKTX2Exporter)
@MainActor
public final class TSWKTX2Exporter: NSObject {
    private let exporter = KTX2Exporter()
    @objc public override init() { super.init() }
    @objc(exportTexture:completion:) public func export(texture: TSWTexture, completion: @escaping (Data?) -> Void) {
        Task { @MainActor in
            completion(try? exporter.parse(texture.texture))
        }
    }
}

@objc(TSWEXRExporter)
@MainActor
public final class TSWEXRExporter: NSObject {
    private let exporter = EXRExporter()
    @objc public override init() { super.init() }
    @objc(exportTexture:completion:) public func export(texture: TSWTexture, completion: @escaping (Data?) -> Void) {
        Task { @MainActor in
            completion(try? await exporter.parse(texture.texture))
        }
    }
}
