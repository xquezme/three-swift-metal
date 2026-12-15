import CoreGraphics
import Foundation
import ThreeSwift

@objc(TSWWoodPreset)
@MainActor
public final class TSWWoodPreset: NSObject {
    let preset: WoodPreset
    @objc(initWithGenus:finish:) public init(genus: String, finish: String) {
        self.preset = GetWoodPreset(genus, finish)
        super.init()
    }
    @objc public var genus: String { preset.genus }
    @objc public var finish: String { preset.finish }
    @objc public var centerSize: CGFloat { preset.centerSize }
    @objc public var ringThickness: CGFloat { preset.ringThickness }
    @objc public var clearcoat: CGFloat { preset.clearcoat }
    @objc public var clearcoatRoughness: CGFloat { preset.clearcoatRoughness }
    @objc public var clearcoatDarken: CGFloat { preset.clearcoatDarken }
}

@objc(TSWWoodNodeMaterial)
@MainActor
public final class TSWWoodNodeMaterial: TSWMaterial {
    private var wood: WoodNodeMaterial { material as! WoodNodeMaterial }
    public override init() { super.init(material: WoodNodeMaterial()) }
    @objc(initWithGenus:finish:) public init(genus: String, finish: String) {
        super.init(material: WoodNodeMaterial(genus: genus, finish: finish))
    }
    @objc(initWithPreset:) public init(preset: TSWWoodPreset) {
        super.init(material: WoodNodeMaterial(preset: preset.preset))
    }
    @objc(fromPresetGenus:finish:) public static func fromPreset(genus: String, finish: String) -> TSWWoodNodeMaterial {
        TSWWoodNodeMaterial(genus: genus, finish: finish)
    }
    @objc public var isWoodNodeMaterial: Bool { wood.isWoodNodeMaterial }
    @objc public var genus: String { wood.genus }
    @objc public var finish: String { wood.finish }
    @objc public var clearcoat: CGFloat { wood.clearcoat }
    @objc public var clearcoatRoughness: CGFloat { wood.clearcoatRoughness }
}
