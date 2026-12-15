import Foundation
import ThreeCore
import ThreeTextures

enum DefaultShaderSources {
    static let vertex =
        "\nvoid main() {\n\tgl_Position = projectionMatrix * modelViewMatrix * vec4( position, 1.0 );\n}\n"
    static let fragment = "\nvoid main() {\n\tgl_FragColor = vec4( 1.0, 0.0, 0.0, 1.0 );\n}\n"
}

@MainActor
enum MaterialSerialization {
    static func textureUUID(_ texture: Texture, meta: inout [String: Any]) -> String {
        var cache = meta["textures"] as? [String: Any] ?? [:]
        let uuid = texture.uuid
        if cache[uuid] == nil {
            cache[uuid] = [
                "uuid": uuid,
                "name": texture.name,
            ]
        }
        meta["textures"] = cache
        return uuid
    }

    static func cachedObjects(_ key: String, meta: inout [String: Any]) -> [[String: Any]] {
        guard let cache = meta[key] as? [String: Any] else { return [] }
        return cache.keys.sorted().compactMap { key -> [String: Any]? in
            guard var value = cache[key] as? [String: Any] else { return nil }
            value.removeValue(forKey: "metadata")
            return value
        }
    }
}
