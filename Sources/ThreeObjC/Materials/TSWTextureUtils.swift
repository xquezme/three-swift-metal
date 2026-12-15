import Foundation
import ThreeSwift

@objc(TSWWebGLTextureUtils)
@MainActor
public final class TSWWebGLTextureUtils: NSObject {
    @objc(decompress:maxTextureSize:error:)
    public static func decompress(_ texture: TSWTexture, maxTextureSize: Int) throws -> TSWTexture {
        TSWTexture(texture: try WebGLTextureUtils.decompress(texture.texture, maxTextureSize: maxTextureSize))
    }
}

@objc(TSWWebGPUTextureUtils)
@MainActor
public final class TSWWebGPUTextureUtils: NSObject {
    @objc(decompress:maxTextureSize:completion:)
    public static func decompress(
        _ texture: TSWTexture,
        maxTextureSize: Int,
        completion: @escaping (TSWTexture?, Error?) -> Void,
    ) {
        let source = texture.texture
        Task { @MainActor in
            do {
                let result = try await WebGPUTextureUtils.decompress(source, maxTextureSize: maxTextureSize)
                completion(TSWTexture(texture: result), nil)
            } catch {
                completion(nil, error)
            }
        }
    }
}
