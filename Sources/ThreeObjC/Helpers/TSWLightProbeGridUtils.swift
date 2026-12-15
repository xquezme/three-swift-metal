import Foundation
import ThreeSwift

@objc(TSWLightProbeGridReplacement)
@MainActor
public final class TSWLightProbeGridReplacement: NSObject {
    let replacement: LightProbeGridUtils.Replacement

    init(replacement: LightProbeGridUtils.Replacement) {
        self.replacement = replacement
        super.init()
    }

    @objc public var sunLight: TSWObject3D {
        TSWObject3D(object: replacement.sunLight)
    }

    @objc public var bakeLight: TSWObject3D {
        TSWObject3D(object: replacement.bakeLight)
    }
}

@objc(TSWLightProbeGridUtils)
@MainActor
public final class TSWLightProbeGridUtils: NSObject {
    @objc(replaceSunLights:)
    public static func replaceSunLights(_ scene: TSWScene) -> [TSWLightProbeGridReplacement]? {
        LightProbeGridUtils.replaceSunLights(scene.scene)?.map(TSWLightProbeGridReplacement.init(replacement:))
    }

    @objc(restoreSunLights:replacements:)
    public static func restoreSunLights(_ scene: TSWScene, replacements: [TSWLightProbeGridReplacement]) {
        LightProbeGridUtils.restoreSunLights(scene.scene, replacements.map(\.replacement))
    }
}
