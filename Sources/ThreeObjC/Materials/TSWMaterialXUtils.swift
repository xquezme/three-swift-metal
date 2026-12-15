import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWMaterialXUtils)
@MainActor
public final class TSWMaterialXUtils: NSObject {
    @objc(normalizeSpaceNameWithValue:fallback:) public static func normalizeSpaceName(
        _ value: String?,
        fallback: String,
    ) -> String {
        MaterialXUtils.normalizeSpaceName(value, fallback: fallback)
    }
    @objc public static func isBooleanNode(_ nodeType: String?) -> Bool {
        MaterialXUtils.isBooleanNode(nodeType)
    }
    @objc public static func toBooleanNode(_ value: CGFloat) -> Bool {
        MaterialXUtils.toBooleanNode(value)
    }
    @objc public static func getComponentCountForType(_ type: String) -> Int {
        MaterialXUtils.getComponentCountForType(type)
    }
    @objc public static func toVec3Channels(_ input: TSWVector4) -> TSWVector3 {
        TSWVector3(value: MaterialXUtils.toVec3Channels(input.value))
    }
    @objc public static func resolveTextureAddressMode(_ value: String?) -> String? {
        MaterialXUtils.resolveTextureAddressMode(value)
    }
    @objc public static var textureAddressModes: [String] {
        MaterialXUtils.TEXTURE_ADDRESS_MODE_WRAPPING.keys.sorted()
    }
}
