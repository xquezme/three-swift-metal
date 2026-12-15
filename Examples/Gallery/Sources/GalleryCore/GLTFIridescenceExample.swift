import Foundation
import ThreeDSL
import ThreeSwift

@MainActor
enum GLTFIridescenceExample {
    static func make(assetRoot: URL, controls: GalleryControls) async throws -> GalleryScene {
        let camera = Object3D.perspectiveCamera(fov: 50, aspect: 16.0 / 10.0, near: 0.05, far: 20)
            .position(x: 0.35, y: 0.05, z: 0.35)
        camera.lookAt(0, 0.2, 0)
        let texture =
            try await HDRLoader().loadAsync(
                assetRoot.appendingPathComponent("textures/equirectangular/venice_sunset_1k.hdr").path
            ) as? DataTexture
        texture?.mapping = EquirectangularReflectionMapping
        let gltf = try await GLTFLoader().loadAsync(
            assetRoot.appendingPathComponent("models/gltf/IridescenceLamp.glb").path
        )
        let scene = Scene {
            gltf.scene
        }
        .background(texture)
        .environment(texture)
        return GalleryScene(
            scene: scene,
            camera: camera,
            configure: { renderer in
                renderer.toneMapping = ACESFilmicToneMapping
            },
            animate: { renderer, _ in
                renderer.toneMappingExposure = controls.exposure
            },
        )
    }
}
