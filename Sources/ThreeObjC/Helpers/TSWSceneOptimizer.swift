import Foundation
import ThreeSwift

@objc(TSWSceneOptimizer)
@MainActor
public final class TSWSceneOptimizer: NSObject {
    private let optimizer: SceneOptimizer

    @objc(initWithScene:)
    public init(scene: TSWScene) {
        optimizer = SceneOptimizer(scene.scene)
        super.init()
    }

    @objc(initWithScene:debug:)
    public init(scene: TSWScene, debug: Bool) {
        optimizer = SceneOptimizer(scene.scene, options: .init(debug: debug))
        super.init()
    }

    @objc public var debug: Bool {
        get { optimizer.debug }
        set { optimizer.debug = newValue }
    }

    @objc(toBatchedMesh)
    @discardableResult
    public func toBatchedMesh() -> TSWScene {
        TSWScene(scene: optimizer.toBatchedMesh())
    }

    @objc(removeEmptyNodes:)
    public func removeEmptyNodes(_ object: TSWObject3D) {
        optimizer.removeEmptyNodes(object.object)
    }

    @objc(disposeMeshes:)
    public func disposeMeshes(_ meshes: [TSWMesh]) {
        optimizer.disposeMeshes(meshes.map(\.mesh))
    }

    @objc(toInstancingMeshAndReturnError:)
    public func toInstancingMesh() throws -> TSWScene {
        TSWScene(scene: try optimizer.toInstancingMesh())
    }
}
